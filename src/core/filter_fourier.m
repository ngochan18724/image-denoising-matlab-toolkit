function denoisedImg = filter_fourier(noisyImg, d0)
% FILTER_FOURIER Lọc thông thấp Gaussian 2D trong miền tần số Fourier
%   denoisedImg = filter_fourier(noisyImg, d0)
%   d0: bán kính tần số cắt (pixel), mặc định 65

if nargin < 2 || isempty(d0)
    d0 = 65;
end
if isempty(noisyImg)
    error('filter_fourier:EmptyInput', 'Ảnh nhiễu đầu vào không được rỗng.');
end
if d0 <= 0
    error('filter_fourier:InvalidCutoff', 'd0 phải lớn hơn 0.');
end

imgDouble = double(noisyImg);
[rows, cols, channels] = size(imgDouble);

u = (0:cols-1) - floor(cols/2);
v = (0:rows-1) - floor(rows/2);
[U, V] = meshgrid(u, v);
D = sqrt(U.^2 + V.^2);
H = exp(-(D.^2) ./ (2 * (d0^2)));

outDouble = zeros(size(imgDouble));
for c = 1:channels
    F_shift = fftshift(fft2(imgDouble(:, :, c)));
    F_filtered = F_shift .* H;
    outDouble(:, :, c) = real(ifft2(ifftshift(F_filtered)));
end

denoisedImg = cast(min(max(outDouble, 0), 255), class(noisyImg));
end
