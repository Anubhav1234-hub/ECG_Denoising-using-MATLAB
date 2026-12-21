function y = waveDenoise(x, wname, lev)
% Wavelet denoising: soft thresholding with the universal threshold,
% noise level estimated separately at every level.
    y = wdenoise(x(:), lev, 'Wavelet', wname, ...
        'DenoisingMethod','UniversalThreshold', ...
        'ThresholdRule','Soft', 'NoiseEstimate','LevelDependent');
end