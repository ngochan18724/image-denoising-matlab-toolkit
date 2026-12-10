% RUN_BENCHMARK Chạy đánh giá so sánh các bộ lọc trên tập ảnh mẫu
clc; clear; close all;

thisDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(thisDir));
addpath(fullfile(repoRoot, 'src', 'core'));

sampleDir = fullfile(repoRoot, 'assets', 'sample_images');
outDir = fullfile(repoRoot, 'results');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

imgFiles = dir(fullfile(sampleDir, '*.*'));
imgFiles = imgFiles(~[imgFiles.isdir]);

noiseConfigs = {
    'gaussian', 0.02;
    'gaussian', 0.05;
    'salt & pepper', 0.05
};

filterNames = {'FIR_LPF', 'Fourier_Gaussian_LPF', 'Median_3x3', 'Wiener_5x5'};
rows = {};

for i = 1:numel(imgFiles)
    imgPath = fullfile(sampleDir, imgFiles(i).name);
    try
        refImg = imread(imgPath);
    catch
        continue;
    end

    for nIdx = 1:size(noiseConfigs, 1)
        nType = noiseConfigs{nIdx, 1};
        nLevel = noiseConfigs{nIdx, 2};
        noisyImg = add_noise(refImg, nType, nLevel);

        for fIdx = 1:numel(filterNames)
            fName = filterNames{fIdx};
            tStart = tic;
            switch fName
                case 'FIR_LPF'
                    outImg = filter_fir(noisyImg, 0.25, 50);
                case 'Fourier_Gaussian_LPF'
                    outImg = filter_fourier(noisyImg, 65);
                case 'Median_3x3'
                    outImg = filter_spatial(noisyImg, 'median', [3 3]);
                case 'Wiener_5x5'
                    outImg = filter_spatial(noisyImg, 'wiener', [5 5]);
            end
            dt = toc(tStart);
            m = evaluate_metrics(refImg, outImg, dt);

            rows(end+1, :) = { ...
                imgFiles(i).name, nType, nLevel, fName, ...
                m.PSNR_dB, m.SNR_dB, m.SSIM, m.Elapsed_s ...
            }; %#ok<SAGROW>
        end
    end
end

if ~isempty(rows)
    T = cell2table(rows, 'VariableNames', { ...
        'Image', 'NoiseType', 'NoiseLevel', 'Filter', ...
        'PSNR_dB', 'SNR_dB', 'SSIM', 'Time_s' ...
    });
    disp(T);
    writetable(T, fullfile(outDir, 'benchmark_results.csv'));
else
    warning('Không tìm thấy ảnh hợp lệ trong assets/sample_images.');
end

