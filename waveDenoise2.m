function y = waveDenoise2(x, wname, lev, method, noiseEst)
    y = wdenoise(x(:), lev, 'Wavelet', wname, 'DenoisingMethod', method, ...
                 'ThresholdRule','Soft', 'NoiseEstimate', noiseEst);
end