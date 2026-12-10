function metrics = evaluate_metrics(refImg, testImg, elapsedSec)
% EVALUATE_METRICS Tính PSNR, SNR, SSIM và thời gian thực thi
%   metrics = evaluate_metrics(refImg, testImg, elapsedSec)

if nargin < 3
    elapsedSec = NaN;
end
if ~isequal(size(refImg), size(testImg))
    error('evaluate_metrics:SizeMismatch', 'Kích thước ảnh tham chiếu và ảnh kiểm tra không khớp.');
end

refD = double(refImg);
testD = double(testImg);

[psnrVal, snrVal] = psnr(testImg, refImg);

if size(refImg, 3) == 3
    ssimVal = ssim(rgb2gray(refImg), rgb2gray(testImg));
else
    ssimVal = ssim(refImg, testImg);
end

mseVal = mean((refD(:) - testD(:)).^2);

metrics = struct( ...
    'MSE', mseVal, ...
    'PSNR_dB', psnrVal, ...
    'SNR_dB', snrVal, ...
    'SSIM', ssimVal, ...
    'Elapsed_s', elapsedSec ...
);
end
