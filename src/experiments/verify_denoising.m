% VERIFY_DENOISING - Kiểm chứng các hàm xử lý nhiễu & xuất kết quả
clc; close all;

thisDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(thisDir));
addpath(genpath(fullfile(repoRoot, 'src')));

outDir = fullfile(repoRoot, 'results');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

imgPath = fullfile(repoRoot, 'assets', 'sample_test.png');
refImg = [];
if exist(imgPath, 'file') == 2
    try
        tmpImg = imread(imgPath);
        if ~isempty(tmpImg)
            if size(tmpImg, 3) == 3
                refImg = uint8(0.2989 * double(tmpImg(:, :, 1)) + ...
                               0.5870 * double(tmpImg(:, :, 2)) + ...
                               0.1140 * double(tmpImg(:, :, 3)));
            else
                refImg = tmpImg;
            end
        end
    catch
        refImg = [];
    end
end

if isempty(refImg)
    [X, Y] = meshgrid(1:256, 1:256);
    imgDouble = 128 + 40 * sin(2*pi*X/64) .* cos(2*pi*Y/64);
    imgDouble(50:180, 50:140) = 210;
    imgDouble(110:220, 120:210) = 45;
    refImg = uint8(min(max(imgDouble, 0), 255));
end

% Thêm nhiễu
noisyGauss = add_noise(refImg, 'gaussian', 0.02);
noisySP    = add_noise(refImg, 'salt & pepper', 0.05);

% Lọc nhiễu
outFIR     = filter_fir(noisyGauss, 0.25, 50);
outFourier = filter_fourier(noisyGauss, 65);
outMedian  = filter_spatial(noisySP, 'median', [3 3]);
outWiener  = filter_spatial(noisyGauss, 'wiener', [5 5]);

% Tính chỉ số đánh giá
mFIR     = evaluate_metrics(refImg, outFIR);
mFourier = evaluate_metrics(refImg, outFourier);
mMedian  = evaluate_metrics(refImg, outMedian);
mWiener  = evaluate_metrics(refImg, outWiener);

fprintf('FIR     -> PSNR: %.2f dB | SNR: %.2f dB | SSIM: %.4f\n', mFIR.PSNR_dB, mFIR.SNR_dB, mFIR.SSIM);
fprintf('Fourier -> PSNR: %.2f dB | SNR: %.2f dB | SSIM: %.4f\n', mFourier.PSNR_dB, mFourier.SNR_dB, mFourier.SSIM);
fprintf('Median  -> PSNR: %.2f dB | SNR: %.2f dB | SSIM: %.4f\n', mMedian.PSNR_dB, mMedian.SNR_dB, mMedian.SSIM);
fprintf('Wiener  -> PSNR: %.2f dB | SNR: %.2f dB | SSIM: %.4f\n', mWiener.PSNR_dB, mWiener.SNR_dB, mWiener.SSIM);

% Xuất ảnh so sánh
fig = figure('Visible', 'off', 'Position', [100 100 1100 650]);
subplot(2, 3, 1); imshow(refImg); title('Original');
subplot(2, 3, 2); imshow(noisyGauss); title('Gaussian Noise (0.02)');
subplot(2, 3, 3); imshow(outFourier); title(sprintf('Fourier LPF (%.2f dB)', mFourier.PSNR_dB));
subplot(2, 3, 4); imshow(noisySP); title('Salt & Pepper (0.05)');
subplot(2, 3, 5); imshow(outMedian); title(sprintf('Median 3x3 (%.2f dB)', mMedian.PSNR_dB));
subplot(2, 3, 6); imshow(outWiener); title(sprintf('Wiener 5x5 (%.2f dB)', mWiener.PSNR_dB));

saveas(fig, fullfile(outDir, 'denoising_results.png'));
close(fig);
disp('Verification completed successfully.');
