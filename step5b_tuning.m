%% Step 5b: test variants of the wavelet stage
clear; clc; close all;
load('noisy_data.mat');                              % clean, noisy, fs
snrf = @(r,y) 10*log10(sum(r.^2)/sum((r-y).^2));
levelsIn = [0 5 10 15];
tuneSets = cell(1,4);
for i = 1:4, tuneSets{i} = clean + makeNoise(clean, fs, levelsIn(i), 2); end   % tuning noise (seed 2)

pipes = {'B wavelet only','C classical->wavelet','D wavelet->classical'};
ests  = {'LevelDependent','LevelIndependent'};
meths = {'UniversalThreshold','SURE','Bayes'};
wavs  = {'db4','sym4'};
levs  = [3 4 5];

rows = {}; k = 0;
for p = 1:3
 for e = 1:2
  for m = 1:3
   for w = 1:2
    for l = 1:3
      s = zeros(1,4);
      try
        for i = 1:4
          x = tuneSets{i};
          switch p
            case 1, y = waveDenoise2(x, wavs{w}, levs(l), meths{m}, ests{e});
            case 2, y = waveDenoise2(classicalFilter(x,fs), wavs{w}, levs(l), meths{m}, ests{e});
            case 3, y = classicalFilter(waveDenoise2(x, wavs{w}, levs(l), meths{m}, ests{e}), fs);
          end
          s(i) = snrf(clean, y);
        end
      catch
        s(:) = NaN;
      end
      k = k + 1;
      rows(k,:) = {pipes{p}, ests{e}, meths{m}, wavs{w}, levs(l), mean(s)}; %#ok<SAGROW>
    end
   end
  end
 end
end
T = cell2table(rows, 'VariableNames', {'Pipeline','NoiseEstimate','Method','Wavelet','Level','MeanSNR'});

%% Hypothesis check: which noise estimate is better overall?
fprintf('Average over all settings (tuning noise, mean of 0/5/10/15 dB):\n');
for e = 1:2
    fprintf('  %-17s %.2f dB\n', ests{e}, mean(T.MeanSNR(strcmp(T.NoiseEstimate,ests{e})), 'omitnan'));
end
sA = arrayfun(@(i) snrf(clean, classicalFilter(tuneSets{i},fs)), 1:4);
fprintf('Reference: A (classical only) = %.2f dB\n\n', mean(sA));

%% Best setting per pipeline
best = cell(1,3);
fprintf('Best setting per pipeline:\n');
for p = 1:3
    Tp = T(strcmp(T.Pipeline, pipes{p}), :);
    [~,ix] = max(Tp.MeanSNR);  best{p} = Tp(ix,:);
    disp(best{p});
end

%% Final test on the ORIGINAL noise (seed 1)
res = zeros(4,5);
for i = 1:4
    x = clean + makeNoise(clean, fs, levelsIn(i), 1);
    res(i,:) = [snrf(clean,x), snrf(clean,classicalFilter(x,fs)), ...
                snrf(clean,applyPipe(best{1},1,x,fs)), ...
                snrf(clean,applyPipe(best{2},2,x,fs)), ...
                snrf(clean,applyPipe(best{3},3,x,fs))];
end
fprintf('\nFinal test: output SNR (dB):\n');
disp(array2table(round(res,2), 'VariableNames', {'Noisy','A_Classical','B_Wavelet','C_Class_then_Wav','D_Wav_then_Class'}, ...
     'RowNames', cellstr(strcat(string(levelsIn'),' dB input'))));

fprintf('Ceilings (method applied to the reference ECG): A %.2f | B %.2f | C %.2f | D %.2f dB\n', ...
    snrf(clean,classicalFilter(clean,fs)), snrf(clean,applyPipe(best{1},1,clean,fs)), ...
    snrf(clean,applyPipe(best{2},2,clean,fs)), snrf(clean,applyPipe(best{3},3,clean,fs)));

%% Figure and saved outputs for the 10 dB case
figure; plot(levelsIn, res, '-o', 'LineWidth', 1.5); grid on;
xlabel('Input SNR (dB)'); ylabel('Output SNR (dB)');
legend('Noisy (no denoising)','A: Classical','B: Wavelet','C: Classical then wavelet','D: Wavelet then classical','Location','northwest');
title('Denoising performance after tuning');
saveas(gcf, fullfile('..','results','step5b_snr_vs_level.png'));

yA = classicalFilter(noisy,fs);  yB = applyPipe(best{1},1,noisy,fs);
yC = applyPipe(best{2},2,noisy,fs);  yD = applyPipe(best{3},3,noisy,fs);
save('methodsABCD.mat','yA','yB','yC','yD','best','res','levelsIn');
disp('Saved methodsABCD.mat and the figure.');

function y = applyPipe(b, p, x, fs)
    w = b.Wavelet{1}; l = b.Level; m = b.Method{1}; e = b.NoiseEstimate{1};
    switch p
        case 1, y = waveDenoise2(x, w, l, m, e);
        case 2, y = waveDenoise2(classicalFilter(x,fs), w, l, m, e);
        case 3, y = classicalFilter(waveDenoise2(x, w, l, m, e), fs);
    end
end