%% Step 1: check tools
fprintf('MATLAB version: %s\n\n', version);

tools = {'butter','filtfilt','iirnotch','pwelch','wdenoise'};
for i = 1:numel(tools)
    if ~isempty(which(tools{i}))
        fprintf('OK       %s\n', tools{i});
    else
        fprintf('MISSING  %s\n', tools{i});
    end
end

if exist('mit200.mat','file') > 0
    fprintf('\nOK       sample ECG file mit200 found\n');
else
    fprintf('\nMISSING  sample ECG file mit200\n');
end