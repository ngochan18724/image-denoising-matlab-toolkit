function metricsOut = evaluate_metrics(refImg, testImg)
% EVALUATE_METRICS Tính MSE, PSNR, SNR và SSIM với fallback thuần MATLAB
if isempty(refImg) || isempty(testImg)
    error('evaluate_metrics:EmptyInput', 'Ảnh tham chiếu và ảnh kiểm tra không được rỗng.');
end
if ~isequal(size(refImg), size(testImg))
    error('evaluate_metrics:SizeMismatch', 'Kích thước hai ảnh không khớp nhau.');
end

refD = double(refImg);
testD = double(testImg);

if isa(refImg, 'uint8')
    peakVal = 255;
elseif isa(refImg, 'uint16')
    peakVal = 65535;
else
    mx = max(abs(refD(:)));
    if mx <= 1
        peakVal = 1;
    else
        peakVal = mx;
    end
end

% MSE
if exist('immse', 'file') == 2
    mseVal = immse(refD, testD);
else
    mseVal = mean((refD(:) - testD(:)).^2);
end

% PSNR (dB)
if mseVal <= eps
    psnrVal = Inf;
elseif exist('psnr', 'file') == 2
    psnrVal = psnr(testImg, refImg, peakVal);
else
    psnrVal = 10 * log10((peakVal^2) / mseVal);
end

% SNR (dB)
sigPower = mean(refD(:).^2);
noisePower = mseVal;
if noisePower <= eps
    snrVal = Inf;
else
    snrVal = 10 * log10(max(sigPower, eps) / noisePower);
end

% SSIM
if exist('ssim', 'file') == 2
    ssimVal = ssim(testImg, refImg);
else
    ssimVal = ssim_fallback(refD, testD, peakVal);
end

metricsOut = struct();
metricsOut.MSE = mseVal;
metricsOut.PSNR_dB = psnrVal;
metricsOut.SNR_dB = snrVal;
metricsOut.SSIM = ssimVal;
end

function ssimScore = ssim_fallback(img1, img2, L)
% Tính SSIM trung bình trên các kênh 2D bằng công thức chuẩn
if L <= 0
    L = 255;
end
C1 = (0.01 * L)^2;
C2 = (0.03 * L)^2;

if ndims(img1) == 3
    nCh = size(img1, 3);
    vals = zeros(nCh, 1);
    for c = 1:nCh
        vals(c) = ssim_2d(img1(:, :, c), img2(:, :, c), C1, C2);
    end
    ssimScore = mean(vals);
else
    ssimScore = ssim_2d(img1, img2, C1, C2);
end
end

function val = ssim_2d(x, y, C1, C2)
% Cửa sổ 8x8 đơn giản không cần toolbox
w = ones(8, 8) / 64;
if size(x, 1) < 8 || size(x, 2) < 8
    muX = mean(x(:));
    muY = mean(y(:));
    sigX2 = var(x(:), 1);
    sigY2 = var(y(:), 1);
    covXY = mean((x(:) - muX) .* (y(:) - muY));
    val = ((2*muX*muY + C1) * (2*covXY + C2)) / ((muX^2 + muY^2 + C1) * (sigX2 + sigY2 + C2));
    return;
end

muX = conv2(x, w, 'valid');
muY = conv2(y, w, 'valid');
muX2 = muX.^2;
muY2 = muY.^2;
muXY = muX .* muY;

sigX2 = conv2(x.^2, w, 'valid') - muX2;
sigY2 = conv2(y.^2, w, 'valid') - muY2;
sigXY = conv2(x.*y, w, 'valid') - muXY;

sigX2 = max(sigX2, 0);
sigY2 = max(sigY2, 0);

num = (2 * muXY + C1) .* (2 * sigXY + C2);
den = (muX2 + muY2 + C1) .* (sigX2 + sigY2 + C2);
ssimMap = num ./ max(den, eps);
val = mean(ssimMap(:));
end
