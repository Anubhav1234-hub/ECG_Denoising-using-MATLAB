%% Step 4: Method A - classical filter (band-pass 0.5-40 Hz + 50 Hz notch)
clear; clc; close all;
load('noisy_data.mat');                 % gives clean, noisy, noise, fs, snr_target
N = numel(clean);  t = (0:N-1)'/fs;

%% 1. Design the filters
[z,p,k] = butter(4, [0.5 40]/(fs/2), 'bandpass');   % 4th-order Butterworth band-pass
[sos,g] = zp2sos(z,p,k);                            % stable second-order sections
sos(1,1:3) = sos(1,1:3)*g;  g = 1;                  % fold the gain into the first section

wo = 50/(fs/2);                                     % 50 Hz, normalised
[bn,an] = iirnotch(wo, wo/35);                      % notch with quality factor Q = 35

A = @(s) filtfilt(bn,an, filtfilt(sos,g,s));        % full classical filter, zero-phase

%% 2. Apply it
yA = A(noisy);

%% 3. Metrics
snrf  = @(r,y) 10*log10(sum(r.^2)/sum((r-y).^2));
prdf  = @(r,y) 100*sqrt(sum((r-y).^2)/sum(r.^2));
rmsef = @(r,y) sqrt(mean((r-y).^2));

fprintf('--- Whole noisy ECG (%d dB input) ---\n', snr_target);
fprintf('Noisy        : SNR %6.2f dB | PRD %6.2f %% | RMSE %.4f\n', snrf(clean,noisy), prdf(clean,noisy), rmsef(clean,noisy));
fprintf('Classical (A): SNR %6.2f dB | PRD %6.2f %% | RMSE %.4f\n', snrf(clean,yA), prdf(clean,yA), rmsef(clean,yA));

fprintf('\n--- Distortion check: filter applied to the clean ECG ---\n');
fprintf('SNR after filtering clean ECG: %.2f dB (the ceiling for this filter)\n', snrf(clean, A(clean)));

%% 4. Which noise does it remove? Test each noise type alone
[~,parts] = makeNoise(clean, fs, snr_target, 1);
names = {'baseline wander','50 Hz powerline','broadband'};
comp  = {parts.bw, parts.pl, parts.wn};
fprintf('\n--- Each noise type separately ---\n');
for i = 1:3
    xi = clean + comp{i};
    fprintf('%-16s input SNR %6.2f dB -> output SNR %6.2f dB\n', names{i}, snrf(clean,xi), snrf(clean,A(xi)));
end

%% 5. Figures
w = 1:5*fs;
figure('Name','Waveforms','Position',[100 100 1000 700]);
subplot(3,1,1); plot(t(w),clean(w)); title('Reference ECG'); ylabel('mV'); grid on; ylim([-3 3]);
subplot(3,1,2); plot(t(w),noisy(w)); title(sprintf('Noisy ECG (%d dB)',snr_target)); ylabel('mV'); grid on; ylim([-3 3]);
subplot(3,1,3); plot(t(w),clean(w),'Color',[.7 .7 .7],'LineWidth',2); hold on; plot(t(w),yA(w));
title('Classical filter output (blue) over reference (grey)'); ylabel('mV'); xlabel('Time (s)'); grid on; ylim([-3 3]);
saveas(gcf, fullfile('..','results','step4_waveforms.png'));

[h1,f] = freqz(sos,4096,fs);  h2 = freqz(bn,an,4096,fs);
Hmag = 20*log10(abs(h1.*h2).^2 + eps);              % filtfilt squares the magnitude
figure('Name','Frequency response');
plot(f,Hmag,'LineWidth',1.5); grid on; xlim([0 100]); ylim([-80 5]);
xlabel('Frequency (Hz)'); ylabel('Gain (dB)'); title('Frequency response of the classical filter (zero-phase)');
saveas(gcf, fullfile('..','results','step4_filter_response.png'));

[p0,fp] = pwelch(clean,512,256,1024,fs); p1 = pwelch(noisy,512,256,1024,fs); p2 = pwelch(yA,512,256,1024,fs);
figure('Name','Spectrum');
semilogy(fp,p0,fp,p1,fp,p2,'LineWidth',1.2); grid on; xlim([0 100]);
legend('Reference','Noisy','Classical output'); xlabel('Frequency (Hz)'); ylabel('Power'); title('Power spectrum');
saveas(gcf, fullfile('..','results','step4_spectrum.png'));

%% 6. Save for later steps
save('methodA.mat','yA');
disp('Saved methodA.mat and 3 figures in the results folder.');%% Step 4: Method A - classical filter (band-pass 0.5-40 Hz + 50 Hz notch)
clear; clc; close all;
load('noisy_data.mat');                 % gives clean, noisy, noise, fs, snr_target
N = numel(clean);  t = (0:N-1)'/fs;

%% 1. Design the filters
[z,p,k] = butter(4, [0.5 40]/(fs/2), 'bandpass');   % 4th-order Butterworth band-pass
[sos,g] = zp2sos(z,p,k);                            % stable second-order sections
sos(1,1:3) = sos(1,1:3)*g;  g = 1;                  % fold the gain into the first section

wo = 50/(fs/2);                                     % 50 Hz, normalised
[bn,an] = iirnotch(wo, wo/35);                      % notch with quality factor Q = 35

A = @(s) filtfilt(bn,an, filtfilt(sos,g,s));        % full classical filter, zero-phase

%% 2. Apply it
yA = A(noisy);

%% 3. Metrics
snrf  = @(r,y) 10*log10(sum(r.^2)/sum((r-y).^2));
prdf  = @(r,y) 100*sqrt(sum((r-y).^2)/sum(r.^2));
rmsef = @(r,y) sqrt(mean((r-y).^2));

fprintf('--- Whole noisy ECG (%d dB input) ---\n', snr_target);
fprintf('Noisy        : SNR %6.2f dB | PRD %6.2f %% | RMSE %.4f\n', snrf(clean,noisy), prdf(clean,noisy), rmsef(clean,noisy));
fprintf('Classical (A): SNR %6.2f dB | PRD %6.2f %% | RMSE %.4f\n', snrf(clean,yA), prdf(clean,yA), rmsef(clean,yA));

fprintf('\n--- Distortion check: filter applied to the clean ECG ---\n');
fprintf('SNR after filtering clean ECG: %.2f dB (the ceiling for this filter)\n', snrf(clean, A(clean)));

%% 4. Which noise does it remove? Test each noise type alone
[~,parts] = makeNoise(clean, fs, snr_target, 1);
names = {'baseline wander','50 Hz powerline','broadband'};
comp  = {parts.bw, parts.pl, parts.wn};
fprintf('\n--- Each noise type separately ---\n');
for i = 1:3
    xi = clean + comp{i};
    fprintf('%-16s input SNR %6.2f dB -> output SNR %6.2f dB\n', names{i}, snrf(clean,xi), snrf(clean,A(xi)));
end

%% 5. Figures
w = 1:5*fs;
figure('Name','Waveforms','Position',[100 100 1000 700]);
subplot(3,1,1); plot(t(w),clean(w)); title('Reference ECG'); ylabel('mV'); grid on; ylim([-3 3]);
subplot(3,1,2); plot(t(w),noisy(w)); title(sprintf('Noisy ECG (%d dB)',snr_target)); ylabel('mV'); grid on; ylim([-3 3]);
subplot(3,1,3); plot(t(w),clean(w),'Color',[.7 .7 .7],'LineWidth',2); hold on; plot(t(w),yA(w));
title('Classical filter output (blue) over reference (grey)'); ylabel('mV'); xlabel('Time (s)'); grid on; ylim([-3 3]);
saveas(gcf, fullfile('..','results','step4_waveforms.png'));

[h1,f] = freqz(sos,4096,fs);  h2 = freqz(bn,an,4096,fs);
Hmag = 20*log10(abs(h1.*h2).^2 + eps);              % filtfilt squares the magnitude
figure('Name','Frequency response');
plot(f,Hmag,'LineWidth',1.5); grid on; xlim([0 100]); ylim([-80 5]);
xlabel('Frequency (Hz)'); ylabel('Gain (dB)'); title('Frequency response of the classical filter (zero-phase)');
saveas(gcf, fullfile('..','results','step4_filter_response.png'));

[p0,fp] = pwelch(clean,512,256,1024,fs); p1 = pwelch(noisy,512,256,1024,fs); p2 = pwelch(yA,512,256,1024,fs);
figure('Name','Spectrum');
semilogy(fp,p0,fp,p1,fp,p2,'LineWidth',1.2); grid on; xlim([0 100]);
legend('Reference','Noisy','Classical output'); xlabel('Frequency (Hz)'); ylabel('Power'); title('Power spectrum');
saveas(gcf, fullfile('..','results','step4_spectrum.png'));

%% 6. Save for later steps
save('methodA.mat','yA');
disp('Saved methodA.mat and 3 figures in the results folder.');