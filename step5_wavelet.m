%% Step 5: Method B (wavelet) and Method C (hybrid)
clear; clc; close all;
load('noisy_data.mat');                       % clean, noisy, noise, fs, snr_target
N = numel(clean); t = (0:N-1)'/fs;
snrf  = @(r,y) 10*log10(sum(r.^2)/sum((r-y).^2));
prdf  = @(r,y) 100*sqrt(sum((r-y).^2)/sum(r.^2));
rmsef = @(r,y) sqrt(mean((r-y).^2));

%% 1. Choose wavelet and level using a DIFFERENT noise sample (seed 2)
%    (so the final test on seed 1 is not tuned to its own noise)
tune = clean + makeNoise(clean, fs, 10, 2);
wavs = {'db4','sym4','sym8','coif3'};  levs = [4 6 8];
R = zeros(numel(wavs), numel(levs));
for i = 1:numel(wavs)
    for j = 1:numel(levs)
        R(i,j) = snrf(clean, waveDenoise(classicalFilter(tune,fs), wavs{i}, levs(j)));
    end
end
fprintf('Hybrid output SNR (dB) on the tuning noise:\n');
disp(array2table(round(R,2), 'VariableNames', strcat('Level',string(levs)), 'RowNames', wavs));
[~,ix] = max(R(:));  [bi,bj] = ind2sub(size(R), ix);
bestW = wavs{bi};  bestL = levs(bj);
fprintf('Chosen setting: %s, level %d\n\n', bestW, bestL);

%% 2. Apply the three methods to the 10 dB noisy ECG (seed 1)
yA = classicalFilter(noisy, fs);
yB = waveDenoise(noisy, bestW, bestL);
yC = waveDenoise(yA, bestW, bestL);

names = {'Noisy';'A: Classical';'B: Wavelet only';'C: Hybrid'};
outs  = {noisy, yA, yB, yC};
SNR  = cellfun(@(y) snrf(clean,y),  outs)';
PRD  = cellfun(@(y) prdf(clean,y),  outs)';
RMSE = cellfun(@(y) rmsef(clean,y), outs)';
fprintf('Results at 10 dB input:\n');
disp(table(names, round(SNR,2), round(PRD,2), round(RMSE,4), ...
     'VariableNames', {'Method','SNR_dB','PRD_percent','RMSE'}));

%% 3. Distortion ceiling of each method (applied to the noise-free reference)
fprintf('Ceiling (method applied to the reference ECG):\n');
fprintf('A: %.2f dB | B: %.2f dB | C: %.2f dB\n\n', snrf(clean,classicalFilter(clean,fs)), ...
        snrf(clean,waveDenoise(clean,bestW,bestL)), snrf(clean,waveDenoise(classicalFilter(clean,fs),bestW,bestL)));

%% 4. Each noise type alone
[~,parts] = makeNoise(clean, fs, snr_target, 1);
nm = {'baseline wander','50 Hz powerline','broadband'};  cp = {parts.bw, parts.pl, parts.wn};
fprintf('Each noise alone (output SNR in dB):\n');
for i = 1:3
    xi = clean + cp{i};
    a = classicalFilter(xi,fs); b = waveDenoise(xi,bestW,bestL); c = waveDenoise(a,bestW,bestL);
    fprintf('%-16s in %5.2f | A %5.2f | B %5.2f | C %5.2f\n', nm{i}, snrf(clean,xi), snrf(clean,a), snrf(clean,b), snrf(clean,c));
end

%% 5. Four input noise levels
levels = [0 5 10 15];  res = zeros(numel(levels),4);
for i = 1:numel(levels)
    xi = clean + makeNoise(clean, fs, levels(i), 1);
    a = classicalFilter(xi,fs); b = waveDenoise(xi,bestW,bestL); c = waveDenoise(a,bestW,bestL);
    res(i,:) = [snrf(clean,xi) snrf(clean,a) snrf(clean,b) snrf(clean,c)];
end
fprintf('\nOutput SNR (dB) at each input level:\n');
disp(array2table(round(res,2), 'VariableNames', {'Noisy','A_Classical','B_Wavelet','C_Hybrid'}, ...
     'RowNames', strcat(string(levels'),' dB input')));

%% 6. Figures
w = 1:5*fs;
figure('Name','Waveforms','Position',[100 100 1000 900]);
Y = {clean,noisy,yA,yB,yC};
T = {'Reference ECG','Noisy ECG (10 dB)','A: Classical','B: Wavelet only','C: Hybrid'};
for k = 1:5
    subplot(5,1,k); plot(t(w), Y{k}(w)); ylim([-3 3]); grid on; title(T{k}); ylabel('mV');
end
xlabel('Time (s)');
saveas(gcf, fullfile('..','results','step5_waveforms.png'));

z = round(1.1*fs):round(1.7*fs);                    % zoom on one beat
figure('Name','Zoom on one beat');
plot(t(z),clean(z),'k','LineWidth',2); hold on;
plot(t(z),yA(z),'LineWidth',1.2); plot(t(z),yB(z),'LineWidth',1.2); plot(t(z),yC(z),'LineWidth',1.2);
grid on; legend('Reference','A: Classical','B: Wavelet','C: Hybrid');
xlabel('Time (s)'); ylabel('mV'); title('Zoom on one beat: how well is the QRS preserved?');
saveas(gcf, fullfile('..','results','step5_zoom_beat.png'));

figure('Name','SNR vs input level');
plot(levels, res, '-o', 'LineWidth', 1.5); grid on;
xlabel('Input SNR (dB)'); ylabel('Output SNR (dB)');
legend('Noisy (no denoising)','A: Classical','B: Wavelet','C: Hybrid','Location','northwest');
title('Denoising performance');
saveas(gcf, fullfile('..','results','step5_snr_vs_level.png'));

[p0,f] = pwelch(clean,512,256,1024,fs);
figure('Name','Spectrum');
semilogy(f,p0,f,pwelch(noisy,512,256,1024,fs),f,pwelch(yB,512,256,1024,fs),f,pwelch(yC,512,256,1024,fs),'LineWidth',1.1);
grid on; xlim([0 100]); legend('Reference','Noisy','B: Wavelet','C: Hybrid');
xlabel('Frequency (Hz)'); ylabel('Power'); title('Power spectrum');
saveas(gcf, fullfile('..','results','step5_spectrum.png'));

save('methodsABC.mat','yA','yB','yC','bestW','bestL');
disp('Saved methodsABC.mat and 4 figures in the results folder.');