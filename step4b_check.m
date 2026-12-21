%% Step 4b: edge-effect check for the classical filter
clear; clc; close all;
load('noisy_data.mat');                          % clean, noisy, noise, fs, snr_target
N = numel(clean); t = (0:N-1)'/fs;
in = fs+1 : N-fs;                                % interior: drop first and last second
snrf = @(r,y) 10*log10(sum(r.^2)/sum((r-y).^2));

tests = {'Noisy input', @(s) s; ...
         'Classical, no padding', @(s) plainFilter(s,fs); ...
         'Classical, with padding', @(s) classicalFilter(s,fs)};
fprintf('10 dB noisy ECG:\n');
for i = 1:3
    f = tests{i,2};  y = f(noisy);
    fprintf('%-26s whole: %6.2f dB | interior: %6.2f dB\n', tests{i,1}, snrf(clean,y), snrf(clean(in),y(in)));
end

y0 = plainFilter(clean,fs);  y1 = classicalFilter(clean,fs);
fprintf('\nDistortion check (filter applied to the reference ECG):\n');
fprintf('no padding: %.2f dB | with padding: %.2f dB (whole signal)\n', snrf(clean,y0), snrf(clean,y1));

fprintf('\nPadded classical filter at four noise levels (whole signal):\n');
for L = [0 5 10 15]
    xn = clean + makeNoise(clean, fs, L, 1);  y = classicalFilter(xn, fs);
    fprintf('%2d dB input -> %6.2f dB output\n', L, snrf(clean,y));
end

w = 1:3*fs;
figure; plot(t(w),clean(w),'Color',[.7 .7 .7],'LineWidth',2); hold on;
plot(t(w),y0(w)); plot(t(w),y1(w)); grid on;
legend('Reference','No padding','With padding'); xlabel('Time (s)'); ylabel('mV');
title('Start-up transient of the zero-phase filter (noise-free input)');
saveas(gcf, fullfile('..','results','step4b_edge_effect.png'));

function y = plainFilter(x, fs)     % the Step 4 version, without padding
    [z,p,k] = butter(4,[0.5 40]/(fs/2),'bandpass'); [sos,g] = zp2sos(z,p,k);
    [bn,an] = iirnotch(50/(fs/2), (50/(fs/2))/35);
    y = filtfilt(bn,an, filtfilt(sos,g,x(:)));
end