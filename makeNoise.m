function [nz, parts] = makeNoise(clean, fs, snr_dB, seed)
% Builds a mixture of 3 noise types, scaled to reach a chosen SNR (in dB).
    if nargin > 3, rng(seed); end
    clean = clean(:);
    N = numel(clean);
    t = (0:N-1)'/fs;

    bw = sin(2*pi*0.3*t);        % baseline wander: slow drift (breathing), 0.3 Hz
    pl = sin(2*pi*50*t);         % powerline interference: 50 Hz mains hum
    wn = randn(N,1);             % broadband noise: stands in for muscle artifact

    bw = bw/std(bw);  pl = pl/std(pl);  wn = wn/std(wn);   % give each equal strength
    raw = bw + pl + wn;

    Pn = mean(clean.^2) / 10^(snr_dB/10);   % noise power allowed for the target SNR
    k  = sqrt(Pn / mean(raw.^2));           % scaling factor

    parts.bw = k*bw;  parts.pl = k*pl;  parts.wn = k*wn;
    nz = k*raw;                             % total noise
end