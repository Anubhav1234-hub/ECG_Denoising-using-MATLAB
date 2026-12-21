function y = classicalFilter(x, fs)
% Method A: zero-phase band-pass 0.5-40 Hz + 50 Hz notch, with edge padding
    x = x(:);  L = 2*fs;                                  % pad 2 seconds at each end
    xp = [2*x(1)  - flipud(x(2:L+1)); x; 2*x(end) - flipud(x(end-L:end-1))];  % odd reflection
    [z,p,k] = butter(4,[0.5 40]/(fs/2),'bandpass');  [sos,g] = zp2sos(z,p,k);
    [bn,an] = iirnotch(50/(fs/2), (50/(fs/2))/35);
    yp = filtfilt(bn,an, filtfilt(sos,g,xp));
    y  = yp(L+1:end-L);                                   % trim the padding
end