%% Step 2b: what is 'ann'?
clear; clc; close all;
S = load('mit200.mat');
x = S.ecgsig(:); fs = 360; t = (0:numel(x)-1)'/fs;
a = S.ann;

fprintf('class: %s | size: %s | count: %d\n', class(a), mat2str(size(a)), numel(a));
first = a(:);
first = first(1:min(10,numel(first)));
fprintf('First values: '); disp(first');

a = double(a(:));
if all(a>=1) && max(a)<=numel(x) && issorted(a)
    disp('ann looks like beat positions (sample numbers).');
    rr = diff(a)/fs;
    fprintf('Beats found: %d\n', numel(a));
    fprintf('Average heart rate: %.0f beats per minute\n', 60/mean(rr));
    figure; plot(t(1:10*fs), x(1:10*fs)); hold on;
    idx = a(a<=10*fs);
    plot(t(idx), x(idx), 'rv', 'MarkerFaceColor','r');
    xlabel('Time (s)'); ylabel('Amplitude (mV)'); grid on;
    title('First 10 s with annotated beats'); legend('ECG','ann');
    saveas(gcf, fullfile('..','results','step2b_beats.png'));
else
    disp('ann is not a sorted list of sample positions - send me the output above.');
end