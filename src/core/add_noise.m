function noisyImg = add_noise(img, noiseType, level)
% ADD_NOISE Thêm nhiễu chuẩn hóa cho ảnh 2D (Grayscale hoặc RGB)
%   noisyImg = add_noise(img, noiseType, level)
%   noiseType: 'gaussian' | 'salt & pepper' | 'speckle' | 'poisson'
%   level: mức nhiễu (mặc định 0.05 cho gaussian/salt & pepper/speckle)

if nargin < 2 || isempty(noiseType)
    noiseType = 'gaussian';
end
if nargin < 3 || isempty(level)
    level = 0.05;
end
if isempty(img)
    error('add_noise:EmptyInput', 'Ảnh đầu vào không được rỗng.');
end

switch lower(strtrim(noiseType))
    case 'gaussian'
        noisyImg = imnoise(img, 'gaussian', 0, level);
    case {'salt & pepper', 'salt_and_pepper', 's&p'}
        noisyImg = imnoise(img, 'salt & pepper', level);
    case 'speckle'
        noisyImg = imnoise(img, 'speckle', level);
    case 'poisson'
        noisyImg = imnoise(img, 'poisson');
    otherwise
        error('add_noise:UnsupportedNoise', 'Loại nhiễu không hỗ trợ: %s', noiseType);
end
end
