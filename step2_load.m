%% Step 2: Load and look at the ECG
clear; clc; close all;

S = load('mit200.mat');
disp('Variables inside mit200.mat:'); disp(fieldnames(S))

x  = S.ecgsig(:);          % the ECG signal (one long column)
fs = 360;                  % sampling rate of MIT-BIH data, in Hz
N  = numel(x);
t  = (0:N-1)'/fs;          % time axis in seconds

%% Basic facts about the signal
fprintf('\nSampling rate     : %d Hz\n', fs);
fprintf('Number of samples : %d\n', N);
fprintf('Duration          : %.1f s (%.1f min)\n', N/fs, N/fs/60);
fprintf('Minimum / Maximum : %.3f / %.3f\n', min(x), max(x));
fprintf('Mean / Std dev    : %.3f / %.3f\n', mean(x), std(x));

%% Beat labels (annotations), if the file has them
hasAnn = isfield(S,'ann') && isfield(S,'anntype');
if hasAnn
    ann   = double(S.ann(:));
    types = cellstr(S.anntype(:));
    fprintf('\nNumber of labelled beats: %d\n', numel(ann));
    [u,~,k] = unique(types);
    disp(table(u, accumarray(k,1), 'VariableNames', {'Symbol','Count'}));
    rr = diff(ann)/fs;                       % time between beats, seconds
    fprintf('Average heart rate: %.0f beats per minute\n', 60/mean(rr));
end

%% Figure 1: first 10 seconds, with beat positions marked
figure('Name','ECG overview','Position',[100 100 1000 600]);
subplot(2,1,1);
w = 1:10*fs;
plot(t(w), x(w)); hold on;
if hasAnn
    idx = ann(ann>=1 & ann<=10*fs);
    plot(t(idx), x(idx), 'rv', 'MarkerFaceColor','r');
    legend('ECG','Labelled beats');
end
xlabel('Time (s)'); ylabel('Amplitude (mV)'); title('First 10 seconds of ECG'); grid on;

%% Figure 2: zoom on about 2 seconds to see the beat shape
subplot(2,1,2);
w2 = 1:2*fs;
plot(t(w2), x(w2), 'LineWidth',1.2);
xlabel('Time (s)'); ylabel('Amplitude (mV)'); title('Zoom: 2 seconds (look for P, QRS, T)'); grid on;

saveas(gcf, fullfile('..','results','step2_ecg_overview.png'));

%% Save the data for the next steps
save('ecg_data.mat','x','fs');
disp('Saved ecg_data.mat and results\step2_ecg_overview.png');