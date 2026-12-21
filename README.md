Title: ECG Signal Denoising and Its Effect on Arrhythmia Detection

Summary:
An ECG records the heart's electrical activity, but it is easily corrupted by noise such as baseline drift (breathing), 50 Hz mains hum and muscle noise. This project compares three denoising methods on real ECG from the MIT-BIH Arrhythmia Database: a classical filter (band-pass plus notch), wavelet denoising, and a hybrid of the two. Known noise was added at 0, 5, 10 and 15 dB so each method's output could be measured against the true signal, using SNR, PRD, RMSE and correlation.

The project then tests whether denoising helps arrhythmia detection. About 95,000 heartbeats from 42 records were classified as normal, supraventricular or ventricular using an SVM trained on beat shape and rhythm timing, and tested on 20 unseen patients.

Main findings:

No single filter is best at every noise level. The hybrid works best under heavy noise, and wavelet-only works best under light noise.
At 5 dB noise, filtering did not clearly improve SVM detection. Macro F1 stayed within a few points for all inputs.
Ventricular beats were detected well (about 94% recall), while supraventricular beats were the hardest class (about 50-55% recall).

Tools: MATLAB (Signal Processing, Wavelet, and Statistics and Machine Learning toolboxes).
