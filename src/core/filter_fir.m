function denoisedImg = filter_fir(noisyImg, cutoffFreq, filterOrder)
% FILTER_FIR Lọc thông thấp FIR 2D tách kênh cho ảnh xám hoặc RGB
%   denoisedImg = filter_fir(noisyImg, cutoffFreq, filterOrder)
%   cutoffFreq: tần số cắt chuẩn hóa trong (0, 1), mặc định 0.25
%   filterOrder: bậc bộ lọc FIR (số nguyên dương), mặc định 50

if nargin < 2 || isempty(cutoffFreq)
    cutoffFreq = 0.25;
end
if nargin < 3 || isempty(filterOrder)
    filterOrder = 50;
end
if isempty(noisyImg)
    error('filter_fir:EmptyInput', 'Ảnh nhiễu đầu vào không được rỗng.');
end
if cutoffFreq <= 0 || cutoffFreq >= 1
    error('filter_fir:InvalidCutoff', 'cutoffFreq phải nằm trong khoảng (0, 1).');
end

imgDouble = double(noisyImg);
[~, ~, channels] = size(imgDouble);

h1D = fir1(filterOrder, cutoffFreq, 'low');
kernel2D = h1D' * h1D;

outDouble = zeros(size(imgDouble));
for c = 1:channels
    outDouble(:, :, c) = imfilter(imgDouble(:, :, c), kernel2D, 'replicate');
end

denoisedImg = cast(min(max(outDouble, 0), 255), class(noisyImg));
end
