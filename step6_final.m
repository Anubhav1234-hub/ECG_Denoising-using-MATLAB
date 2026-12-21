%% Step 6: final results for the slides
clear; clc; close all;
load('noisy_data.mat');                      % clean, noisy, fs
load('methodsABCD.mat');                     % yA yB yC yD best res levelsIn
N = numel(clean); t = (0:N-1)'/fs;
snrf  = @(r,y) 10*log10(sum(r.^2)/sum((r-y).^2));
prdf  = @(r,y) 100*sqrt(sum((r-y).^2)/sum(r.^2));
rmsef = @(r,y) sqrt(mean((r-y).^2));
ccf   = @(r,y) corr(r(:), y(:));

names = ["Noisy (no denoising)"; "A: Classical"; "B: Wavelet only"; "C: Classical then wavelet"; "D: Wavelet then classical"];
outs  = {noisy, yA, yB, yC, yD};

%% 1. Settings that were chosen
fprintf('Chosen wavelet settings (tuned on a separate noise sample):\n');
for p = 1:3, disp(best{p}); end

%% 2. Metrics at 10 dB input
SNR  = cellfun(@(y) snrf(clean,y),  outs)';
PRD  = cellfun(@(y) prdf(clean,y),  outs)';
RMSE = cellfun(@(y) rmsef(clean,y), outs)';
CC   = cellfun(@(y) ccf(clean,y),   outs)';
fprintf('Results at 10 dB input:\n');
disp(table(names, round(SNR,2), round(PRD,2), round(RMSE,4), round(CC,4), ...
     'VariableNames', {'Method','SNR_dB','PRD_percent','RMSE','Correlation'}));

%% 3. QRS peak preservation (important for later beat classification)
S = load('mit200.mat');  ann = double(S.ann(:));  ann = ann(ann>15 & ann<N-15);
pk = @(y) arrayfun(@(i) max(abs(y(i-10:i+10))), ann);
pr = pk(clean);
fprintf('Average error in QRS peak amplitude (%%), over %d beats:\n', numel(ann));
for k = 1:5
    fprintf('  %-28s %5.1f %%\n', names(k), mean(abs(pk(outs{k})-pr)./pr)*100);
end

%% 4. Gain over the noisy input at every level
imp = res(:,2:5) - res(:,1);
fprintf('\nSNR improvement over the noisy input (dB):\n');
disp(array2table(round(imp,2), 'VariableNames', {'A_Classical','B_Wavelet','C_Class_then_Wav','D_Wav_then_Class'}, ...
     'RowNames', cellstr(strcat(string(levelsIn'),' dB input'))));

%% 5. Save a table you can paste into Excel / slides
Tall = array2table(round(res,2), 'VariableNames', {'Noisy','A_Classical','B_Wavelet','C_Class_then_Wav','D_Wav_then_Class'});
Tall = addvars(Tall, levelsIn(:), 'Before', 1, 'NewVariableNames', 'Input_SNR_dB');
writetable(Tall, fullfile('..','results','step6_results.csv'));

%% 6. Figures
w = 1:5*fs;
figure('Name','Waveforms','Position',[100 100 1000 950]);
Y = [{clean}, outs];  T = ["Reference ECG"; names];
for k = 1:6
    subplot(6,1,k); plot(t(w), Y{k}(w)); ylim([-3 3]); grid on; title(T(k)); ylabel('mV');
end
xlabel('Time (s)');
saveas(gcf, fullfile('..','results','step6_waveforms.png'));

z = round(1.1*fs):round(1.7*fs);
figure('Name','Zoom on one beat');
plot(t(z), clean(z), 'k', 'LineWidth', 2); hold on;
plot(t(z), yA(z)); plot(t(z), yB(z)); plot(t(z), yC(z)); grid on;
legend('Reference','A: Classical','B: Wavelet','C: Hybrid'); xlabel('Time (s)'); ylabel('mV');
title('Zoom on one beat: is the QRS preserved?');
saveas(gcf, fullfile('..','results','step6_zoom_beat.png'));

figure('Name','Output SNR by method');
bar(categorical(levelsIn), res); grid on;
xlabel('Input SNR (dB)'); ylabel('Output SNR (dB)');
legend('Noisy (no denoising)','A: Classical','B: Wavelet','C: Classical then wavelet','D: Wavelet then classical','Location','northwest');
title('Output SNR for each method and noise level');
saveas(gcf, fullfile('..','results','step6_bar_chart.png'));

disp('Saved step6_results.csv and 3 figures in the results folder.');