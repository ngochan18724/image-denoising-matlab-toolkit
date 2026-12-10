function noisyImg = add_noise(img, noiseType, level)
% ADD_NOISE Thêm nhiễu chuẩn hóa cho ảnh 2D (tự dự phòng nếu thiếu Image Processing Toolbox)
if nargin < 2 || isempty(noiseType)
    noiseType = 'gaussian';
end
if nargin < 3 || isempty(level)
    level = 0.05;
end
if isempty(img)
    error('add_noise:EmptyInput', 'Ảnh đầu vào không được rỗng.');
end

nType = lower(strtrim(noiseType));

% Dùng imnoise nếu có Image Processing Toolbox
if exist('imnoise', 'file') == 2
    switch nType
        case 'gaussian'
            noisyImg = imnoise(img, 'gaussian', 0, level);
            return;
        case {'salt & pepper', 'salt_and_pepper', 's&p'}
            noisyImg = imnoise(img, 'salt & pepper', level);
            return;
        case 'speckle'
            noisyImg = imnoise(img, 'speckle', level);
            return;
        case 'poisson'
            noisyImg = imnoise(img, 'poisson');
            return;
    end
end

% Fallback thuần MATLAB (không cần Image Processing Toolbox)
imgDouble = double(img);
maxVal = 255;
if ~isa(img, 'uint8')
    if max(imgDouble(:)) <= 1 && min(imgDouble(:)) >= 0
        maxVal = 1;
    else
        maxVal = max(imgDouble(:));
        if maxVal == 0, maxVal = 1; end
    end
end

switch nType
    case 'gaussian'
        sigma = sqrt(max(level, 0)) * maxVal;
        outDouble = imgDouble + sigma * randn(size(imgDouble));
    case {'salt & pepper', 'salt_and_pepper', 's&p'}
        outDouble = imgDouble;
        prob = min(max(level, 0), 1);
        r = rand(size(imgDouble));
        outDouble(r < prob/2) = 0;
        outDouble(r >= prob/2 & r < prob) = maxVal;
    case 'speckle'
        outDouble = imgDouble + imgDouble .* (sqrt(max(level, 0)) * randn(size(imgDouble)));
    case 'poisson'
        if maxVal == 1
            scaled = imgDouble * 255;
            outDouble = (scaled + sqrt(max(scaled, 0)) .* randn(size(scaled))) / 255;
        else
            outDouble = imgDouble + sqrt(max(imgDouble, 0)) .* randn(size(imgDouble));
        end
    otherwise
        error('add_noise:UnsupportedNoise', 'Loại nhiễu không hỗ trợ: %s', noiseType);
end

if isa(img, 'uint8')
    noisyImg = uint8(min(max(outDouble, 0), 255));
else
    noisyImg = cast(min(max(outDouble, 0), maxVal), class(img));
end
end
