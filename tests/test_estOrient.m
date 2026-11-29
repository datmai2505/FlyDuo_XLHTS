clear; clc; close all;

[X, Y] = meshgrid(1:256, 1:256);
cx = 128; cy = 160;
theta_true = mod(atan2(Y - cy, X - cx) + pi/2, pi);
R = sqrt((X - cx).^2 + (Y - cy).^2);
I_clean = 0.5 + 0.45 * cos(2 * pi * R / 9);
mask = true(size(I_clean));

[theta_est, coh_est] = estOrient(I_clean, mask);

assert(isequal(size(theta_est), size(I_clean)), 'Error: theta size mismatch');
assert(isequal(size(coh_est), size(I_clean)), 'Error: coh size mismatch');
assert(all(theta_est(:) >= 0 & theta_est(:) < pi), 'Error: theta out of [0, pi)');
assert(all(coh_est(:) >= 0 & coh_est(:) <= 1), 'Error: coh out of [0, 1]');

validRoi = R > 30 & X > 20 & X < 236 & Y > 20 & Y < 236;
diffAngle = abs(theta_est(validRoi) - theta_true(validRoi));
mae_deg = rad2deg(mean(min(diffAngle, pi - diffAngle)));

fprintf('Check M1 OK!\n');
fprintf('- Size theta & coh: %dx%d\n', size(theta_est, 1), size(theta_est, 2));
fprintf('- MAE angle: %.2f deg\n', mae_deg);
fprintf('- Mean Coherence: %.3f\n', mean(coh_est(validRoi)));

figure('Name', 'M1 - Orientation & Coherence', 'Position', [100 100 850 380]);

subplot(1, 2, 1);
imshow(I_clean); hold on;
step = 16;
[cGrid, rGrid] = meshgrid(16:step:240, 16:step:240);
u = cos(theta_est(16:step:240, 16:step:240)) * 6;
v = sin(theta_est(16:step:240, 16:step:240)) * 6;
quiver(cGrid - u, rGrid - v, 2*u, 2*v, 0, 'r', 'LineWidth', 1.3);
title('Ridge Orientation \theta (16x16)');

subplot(1, 2, 2);
imagesc(coh_est, [0 1]); axis image off; colorbar;
title('Coherence Map [0, 1]');

function [theta, coh] = estOrient(I, mask, blockSize, sigmaSmooth)
if nargin < 2 || isempty(mask)
    mask = true(size(I));
else
    mask = logical(mask);
end
if nargin < 3 || isempty(blockSize)
    blockSize = 16;
end
if nargin < 4 || isempty(sigmaSmooth)
    sigmaSmooth = 1.5;
end

I = double(I);

hPre = gaussianKernel2D(5, 1.0);
I_smooth = conv2(I, hPre, 'same');

sobelX = [-1 0 1; -2 0 2; -1 0 1] / 8;
sobelY = [-1 -2 -1; 0 0 0; 1 2 1] / 8;
Gx = conv2(I_smooth, sobelX, 'same');
Gy = conv2(I_smooth, sobelY, 'same');

hBlock = gaussianKernel2D(blockSize, blockSize / 3);
Gxx = conv2(Gx.^2, hBlock, 'same');
Gyy = conv2(Gy.^2, hBlock, 'same');
Gxy = conv2(Gx .* Gy, hBlock, 'same');

sin2Phi = 2 * Gxy;
cos2Phi = Gxx - Gyy;

kSize = 2 * ceil(3 * sigmaSmooth) + 1;
hSmooth = gaussianKernel2D(kSize, sigmaSmooth * (blockSize / 2));
sin2Phi_s = conv2(sin2Phi, hSmooth, 'same');
cos2Phi_s = conv2(cos2Phi, hSmooth, 'same');

thetaGrad = 0.5 * atan2(sin2Phi_s, cos2Phi_s);
theta = mod(thetaGrad + pi/2, pi);

denom = conv2(Gxx + Gyy, hBlock, 'same') + eps;
num = sqrt(sin2Phi_s.^2 + cos2Phi_s.^2);
coh = min(max(num ./ denom, 0), 1);

theta(~mask) = 0;
coh(~mask) = 0;
end

function h = gaussianKernel2D(kSize, sigma)
half = floor(kSize / 2);
[x, y] = meshgrid(-half:half, -half:half);
h = exp(-(x.^2 + y.^2) / (2 * sigma^2));
h = h / sum(h(:));
end
