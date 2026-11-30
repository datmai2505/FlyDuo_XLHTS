# Điều khoản dữ liệu
TUẦN 1 
I. Cách đọc license socofing/fvc
-Quan trọng là phải biết được nguồn dữ liệu, phải biết được rằng 3 điều:
+ Được phép làm gì? (may, permitted, freely available for)
+ Cấm làm gì? (not, prohibited, only, no)
+ Điều kiện đi kèm (provided that, must, shall, any publications ... must cite)
  Thường mục đích dành cho việc nghiên cứu chủ yếu
ví dụ: "This dataset is provided AS IS for noncommercial not-for-profit research purposes only."
  Được phép: dùng dữ liệu để nghiên cứu.
  Bị cấm: dùng thương mại, dùng vì lợi nhuận, dùng ngoài nghiên cứu.
  Điều kiện: tác giả không bảo hành.
  được dùng. Ảnh sau khi lọc là "derivative", nên cũng nên giữ trong nhóm, không đăng công khai.
  II. Link dữ liệu đi kèm
  FVC 2004: http://bias.csr.unibo.it/fvc2004/download.asp
  gồm file zip archive và DB2 (tương tự với các file DB khác)
  Socofing data: https://www.kaggle.com/datasets/ruizgara/socofing
Phần kiểm tra kích thước: phụ thuộc A7 do dữ liệu ảnh trên kaggle các size bằng nhau.
Đã gửi và trao đổi ảnh với A8.

TUẦN 2
I. Ảnh turning và 30 ảnh test 
- 10 ảnh turning: gồm từ 101_1 đến 102_2 trong file zip DB2 và 30 ảnh test 107_3 đến 110_8 (lưu ý ảnh turning được phép thay đổi tham số nha).
II. Viết Prepimage (nhớ để tệp chung với 2 file zip)
 % Kiem thu prepImage tren anh tong hop co dap an dung (ROI that biet truoc).
% Chay: >> test_prepImage
function test_prepImage()
ok = true;
cases = {'sach', 0.0, 235; 'AWGN 0.10', 0.10, 235; 'nen toi', 0.0, 30};

for c = 1:size(cases, 1)
    [img, truth] = synthetic(192, 160, cases{c,3}, cases{c,2});
    [n, roi, info] = prepImage(img);
    d = 2 * nnz(roi & truth) / (nnz(roi) + nnz(truth));
    inRange = min(n(:)) >= 0 && max(n(:)) <= 1;
    mRoi = mean(n(roi));
    sRoi = std(n(roi), 1);
    fprintf('[%-10s] Dice ROI=%.3f  roiRatio=%.2f  TB(ROI)=%.3f  std(ROI)=%.3f  trong[0,1]=%d\n', ...
        cases{c,1}, d, info.roiRatio, mRoi, sRoi, inRange);
    ok = ok && d > 0.85 && inRange && abs(mRoi - 0.5) < 0.05;
end

% Thang 0-255 va 0-1 phai cho ket qua nhu nhau
[img, ~] = synthetic(192, 160, 235, 0);
a = prepImage(img);
b = prepImage(img / 255);
same = max(abs(a(:) - b(:))) < 1e-6;
fprintf('[thang 0-255 vs 0-1 giong nhau] %d\n', same);
ok = ok && same;

% Anh phang khong duoc gay loi
n = prepImage(128 * ones(64, 64)); %#ok<NASGU>
fprintf('[anh phang] chay duoc\n');

if ok
    disp('TAT CA DAT');
else
    disp('CO MUC KHONG DAT');
end

% Xem bang mat: anh goc, ROI chong len anh, anh chuan hoa
[img, ~] = synthetic(192, 160, 235, 0.05);
[n, roi] = prepImage(img);
figure;
subplot(1,3,1); imshow(img, []);             title('Goc');
subplot(1,3,2); imshow(labeloverlay(uint8(img), roi)); title('ROI');
subplot(1,3,3); imshow(n);                   title('Chuan hoa');
end

function [img, ell] = synthetic(h, w, bg, noise)
rng(0);
[xx, yy] = meshgrid(0:w-1, 0:h-1);
ridge = 0.5 + 0.5 * sin(2*pi*(xx*0.9 + yy*0.4) / 9);
ell = ((xx - w/2) / (w*0.38)).^2 + ((yy - h/2) / (h*0.40)).^2 < 1;
img = bg * ones(h, w);
img(ell) = 60 + 140 * ridge(ell);
img = img + randn(h, w) * noise * 255;
img = min(max(img, 0), 255);
end

*FVC2004: tải được, giải nén OK, đủ ảnh (khoảng 80 ảnh TIFF, đã kiểm bằng check_sizes.py đã gửi A1).
Hiện mới tải DB2_B. Link: http://bias.csr.unibo.it/fvc2004/download.asp 
Lưu ý: mỗi bộ DB chỉ có 10 ngón, nên DB2 một mình không đủ 40 ngón (10 tuning + 30 test khác ngón). 
Đề xuất:  tải thêm DB1, DB3, DB4 của FVC2004 (DB4 là ảnh tổng hợp, dùng làm ảnh sạch). 
