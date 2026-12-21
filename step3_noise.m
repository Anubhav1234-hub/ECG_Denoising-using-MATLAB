%% Step 3: add noise to the ECG
clear; clc; close all;
load('ecg_data.mat');                  % gives x and fs
clean = x(:) - mean(x);                % reference ECG with the DC offset removed
N = numel(clean);  t = (0:N-1)'/fs;

%% Make one noisy version at 10 dB SNR
snr_target = 10;
[noise, parts] = makeNoise(clean, fs, snr_target, 1);
noisy = clean + noise;

%% Check the numbers
snr_measured = 10*log10(sum(clean.^2)/sum(noise.^2));
fprintf('Signal power          : %.4f\n', mean(clean.^2));
fprintf('Noise power           : %.4f\n', mean(noise.^2));
fprintf('Target SNR            : %d dB\n', snr_target);
fprintf('Measured SNR          : %.2f dB\n', snr_measured);
fprintf('Power of each noise   : baseline %.4f | 50 Hz %.4f | broadband %.4f\n', ...
        mean(parts.bw.^2), mean(parts.pl.^2), mean(parts.wn.^2));

%% Figure 1: effect of each noise type (first 5 seconds)
figure('Name','Noise types','Position',[100 100 1000 800]);
w = 1:5*fs;
sets  = {clean, clean+parts.bw, clean+parts.pl, clean+parts.wn, noisy};
names = {'Reference ECG','+ baseline wander only','+ 50 Hz powerline only', ...
         '+ broadband (muscle-like) noise only','All three combined (10 dB SNR)'};
for i = 1:5
    subplot(5,1,i); plot(t(w), sets{i}(w)); ylim([-3 3]); grid on;
    title(names{i}); ylabel('mV');
end
xlabel('Time (s)');
saveas(gcf, fullfile('..','results','step3_noise_types.png'));

%% Figure 2: four noise levels
levels = [0 5 10 15];
figure('Name','Noise levels','Position',[100 100 1000 700]);
for i = 1:4
    nz = makeNoise(clean, fs, levels(i), 1);
    subplot(4,1,i); plot(t(w), clean(w)+nz(w)); ylim([-3 3]); grid on;
    title(sprintf('Noisy ECG at %d dB SNR', levels(i))); ylabel('mV');
end
xlabel('Time (s)');
saveas(gcf, fullfile('..','results','step3_noise_levels.png'));

%% Save for the next steps
save('noisy_data.mat','clean','noisy','noise','fs','snr_target');
disp('Saved noisy_data.mat and two figures in the results folder.');