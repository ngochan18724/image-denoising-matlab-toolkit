function denoisedImg = filter_spatial(noisyImg, method, winSize)
% FILTER_SPATIAL Các bộ lọc không gian đối chứng: Median và Wiener
%   denoisedImg = filter_spatial(noisyImg, method, winSize)
%   method: 'median' | 'wiener'
%   winSize: kích thước cửa sổ [m n] hoặc số lẻ k, mặc định [3 3]

if nargin < 2 || isempty(method)
    method = 'median';
end
if nargin < 3 || isempty(winSize)
    winSize = [3 3];
end
if isscalar(winSize)
    winSize = [winSize winSize];
end
if isempty(noisyImg)
    error('filter_spatial:EmptyInput', 'Ảnh nhiễu đầu vào không được rỗng.');
end

[~, ~, channels] = size(noisyImg);
denoisedImg = zeros(size(noisyImg), 'like', noisyImg);

switch lower(strtrim(method))
    case 'median'
        for c = 1:channels
            denoisedImg(:, :, c) = medfilt2(noisyImg(:, :, c), winSize);
        end
    case 'wiener'
        for c = 1:channels
            chFiltered = wiener2(double(noisyImg(:, :, c)), winSize);
            denoisedImg(:, :, c) = cast(min(max(chFiltered, 0), 255), 'like', noisyImg);
        end
    otherwise
        error('filter_spatial:UnsupportedMethod', 'Phương pháp không hỗ trợ: %s', method);
end
end
