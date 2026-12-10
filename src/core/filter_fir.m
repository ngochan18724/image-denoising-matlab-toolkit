function filteredImg = filter_fir(img, cutoffFreq, filterOrder)
% FILTER_FIR Lọc thông thấp FIR 2D tách trục (thuần MATLAB, không phụ thuộc toolbox)
if nargin < 2 || isempty(cutoffFreq)
    cutoffFreq = 0.25; % Tần số cắt chuẩn hóa (0 < fc < 1, với 1 là Nyquist)
end
if nargin < 3 || isempty(filterOrder)
    filterOrder = 31;
end
if isempty(img)
    error('filter_fir:EmptyInput', 'Ảnh đầu vào không được rỗng.');
end

cutoffFreq = min(max(double(cutoffFreq), 1e-4), 0.999);
filterOrder = max(round(double(filterOrder)), 1);

if exist('fir1', 'file') == 2
    h1D = fir1(filterOrder, cutoffFreq, 'low');
else
    % Thiết kế FIR low-pass 1D bằng cửa sổ Hann + sinc chuẩn hóa
    fcNorm = cutoffFreq / 2;
    n = 0:filterOrder;
    m = n - filterOrder / 2;
    hSinc = 2 * fcNorm * sinc_fallback(2 * fcNorm * m);
    wHann = 0.5 - 0.5 * cos(2 * pi * n / filterOrder);
    h1D = hSinc .* wHann;
    s = sum(h1D);
    if abs(s) > eps
        h1D = h1D / s;
    else
        h1D = ones(1, filterOrder + 1) / (filterOrder + 1);
    end
end

imgDouble = double(img);
padLen = floor(length(h1D) / 2);
paddedRow = padarray_fallback(imgDouble, [0, padLen]);
tmpRow = conv2(paddedRow, h1D, 'valid');

paddedCol = padarray_fallback(tmpRow, [padLen, 0]);
outDouble = conv2(paddedCol, h1D(:), 'valid');

if isa(img, 'uint8')
    filteredImg = uint8(min(max(outDouble, 0), 255));
else
    filteredImg = cast(min(max(outDouble, 0), max(imgDouble(:))), class(img));
end
end

function y = sinc_fallback(x)
% Normalized sinc: sin(pi*x)/(pi*x), bằng 1 khi x == 0
pix = pi * x;
y = ones(size(x));
nz = abs(x) > eps;
y(nz) = sin(pix(nz)) ./ pix(nz);
end

function out = padarray_fallback(x, padSize)
if exist('padarray', 'file') == 2
    out = padarray(x, padSize, 'replicate', 'both');
    return;
end
rPad = padSize(1);
cPad = padSize(2);
[rows, cols] = size(x);

if cPad > 0
    left = repmat(x(:, 1), 1, cPad);
    right = repmat(x(:, cols), 1, cPad);
    x = [left, x, right];
    cols = size(x, 2);
end

if rPad > 0
    top = repmat(x(1, :), rPad, 1);
    bot = repmat(x(rows, :), rPad, 1);
    x = [top; x; bot];
end
out = x;
end
