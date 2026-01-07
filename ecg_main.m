clc;
clear;
close all;


fs = 360;              
t = 0:1/fs:10;         


ecg = 1.2*sin(2*pi*1.2*t) ...        
      + 0.25*sin(2*pi*2.4*t) ...      
      + 0.1*randn(size(t));           

figure;
plot(t, ecg);
xlabel('Time (s)');
ylabel('Amplitude');
title('Raw ECG Signal (Synthetic)');
grid on;


saveas(gcf, 'ECG_HeartRate_Project/results/raw_ecg.png');


hpFilt = designfilt('highpassiir', ...
    'FilterOrder', 4, ...
    'HalfPowerFrequency', 0.5, ...
    'SampleRate', fs);

ecg_hp = filtfilt(hpFilt, ecg);


lpFilt = designfilt('lowpassiir', ...
    'FilterOrder', 4, ...
    'HalfPowerFrequency', 40, ...
    'SampleRate', fs);

ecg_filt = filtfilt(lpFilt, ecg_hp);


figure;
plot(t, ecg_filt);
xlabel('Time (s)');
ylabel('Amplitude');
title('Filtered ECG Signal');
grid on;

scriptDir = fileparts(mfilename('fullpath'));
resultsDir = fullfile(scriptDir, '..', 'results');

if ~exist(resultsDir, 'dir')
    mkdir(resultsDir);
end

saveas(gcf, fullfile(resultsDir, 'filtered_ecg.png'));

threshold = 0.5 * max(ecg_filt);


[peaks, locs] = findpeaks(ecg_filt, ...
    'MinPeakHeight', threshold, ...
    'MinPeakDistance', round(0.6 * fs));


figure;
plot(t, ecg_filt);
hold on;
plot(t(locs), peaks, 'ro', 'MarkerSize', 6);
xlabel('Time (s)');
ylabel('Amplitude');
title('QRS Detection (R-peaks)');
legend('Filtered ECG', 'R-peaks');
grid on;


scriptDir = fileparts(mfilename('fullpath'));
resultsDir = fullfile(scriptDir, '..', 'results');
saveas(gcf, fullfile(resultsDir, 'qrs_detection.png'));


RR_intervals = diff(locs) / fs;


heart_rate = 60 ./ RR_intervals;
avg_heart_rate = mean(heart_rate);


fprintf('Average Heart Rate: %.2f BPM\n', avg_heart_rate);


figure;
plot(heart_rate, '-o', 'LineWidth', 1.5);
xlabel('Beat Number');
ylabel('Heart Rate (BPM)');
title('Heart Rate Variation');
grid on;


scriptDir = fileparts(mfilename('fullpath'));
resultsDir = fullfile(scriptDir, '..', 'results');
saveas(gcf, fullfile(resultsDir, 'heart_rate.png'));


