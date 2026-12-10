function denoisedImg = filter_spatial(noisyImg, filterType, winSize)
% FILTER_SPATIAL Lọc không gian 2D/3D (median, wiener, average) với fallback thuần MATLAB
if nargin < 2 || isempty(filterType)
    filterType = 'median';
end
if nargin < 3 || isempty(winSize)
    winSize = [3 3];
end
if isempty(noisyImg)
    error('filter_spatial:EmptyInput', 'Ảnh đầu vào không được rỗng.');
end

if isscalar(winSize)
    kSize = [max(round(winSize), 1), max(round(winSize), 1)];
else
    kSize = [max(round(winSize(1)), 1), max(round(winSize(2)), 1)];
end

fType = lower(strtrim(filterType));
nd = ndims(noisyImg);
nChannels = 1;
if nd == 3
    nChannels = size(noisyImg, 3);
end

denoisedDouble = zeros(size(noisyImg), 'double');

for c = 1:nChannels
    if nd == 3
        ch = noisyImg(:, :, c);
    else
        ch = noisyImg;
    end
    chDouble = double(ch);

    switch fType
        case {'median', 'med'}
            if exist('medfilt2', 'file') == 2
                res = double(medfilt2(ch, kSize, 'symmetric'));
            else
                res = median_2d_fallback(chDouble, kSize);
            end

        case {'wiener', 'wiener2'}
            if exist('wiener2', 'file') == 2
                res = double(wiener2(ch, kSize));
            else
                res = wiener_2d_fallback(chDouble, kSize);
            end

        case {'average', 'mean', 'box'}
            kernel = ones(kSize) / numel(kSize);
            res = conv2_symmetric(chDouble, kernel);

        otherwise
            error('filter_spatial:UnsupportedFilter', 'Bộ lọc không gian không hỗ trợ: %s', filterType);
    end

    if nd == 3
        denoisedDouble(:, :, c) = res;
    else
        denoisedDouble = res;
    end
end

if isa(noisyImg, 'uint8')
    denoisedImg = uint8(min(max(denoisedDouble, 0), 255));
elseif isa(noisyImg, 'uint16')
    denoisedImg = uint16(min(max(denoisedDouble, 0), 65535));
elseif isfloat(noisyImg)
    denoisedImg = cast(denoisedDouble, class(noisyImg));
else
    denoisedImg = cast(denoisedDouble, class(noisyImg));
end
end

function out = median_2d_fallback(x, kSize)
rHalf = floor(kSize(1) / 2);
cHalf = floor(kSize(2) / 2);
padded = pad_symmetric_2d(x, [rHalf, cHalf]);
[rows, cols] = size(x);
out = zeros(rows, cols);

for r = 1:rows
    for c = 1:cols
        patch = padded(r : r + 2*rHalf, c : c + 2*cHalf);
        out(r, c) = median(patch(:));
    end
end
end

function out = wiener_2d_fallback(x, kSize)
localMean = conv2_symmetric(x, ones(kSize) / prod(kSize));
localVar  = conv2_symmetric((x - localMean).^2, ones(kSize) / prod(kSize));
noiseVar  = median(localVar(:));
if noiseVar < eps
    out = x;
    return;
end
gain = max(0, localVar - noiseVar) ./ max(localVar, eps);
out = localMean + gain .* (x - localMean);
end

function out = conv2_symmetric(x, h)
rHalf = floor(size(h, 1) / 2);
cHalf = floor(size(h, 2) / 2);
padded = pad_symmetric_2d(x, [rHalf, cHalf]);
out = conv2(padded, h, 'valid');
end

function out = pad_symmetric_2d(x, padSize)
if exist('padarray', 'file') == 2
    out = padarray(x, padSize, 'symmetric', 'both');
    return;
end
rPad = padSize(1);
cPad = padSize(2);
[rows, cols] = size(x);

if cPad > 0
    left = x(:, min(cPad, cols):-1:1);
    if size(left, 2) < cPad
        left = [repmat(x(:, 1), 1, cPad - size(left, 2)), left];
    end
    right = x(:, cols:-1:max(1, cols - cPad + 1));
    if size(right, 2) < cPad
        right = [right, repmat(x(:, cols), 1, cPad - size(right, 2))];
    end
    x = [left, x, right];
    cols = size(x, 2);
end

if rPad > 0
    top = x(min(rPad, rows):-1:1, :);
    if size(top, 1) < rPad
        top = [repmat(x(1, :), rPad - size(top, 1), 1); top];
    end
    bot = x(rows:-1:max(1, rows - rPad + 1), :);
    if size(bot, 1) < rPad
        bot = [bot; repmat(x(rows, :), rPad - size(bot, 1), 1)];
    end
    x = [top; x; bot];
end
out = x;
end
