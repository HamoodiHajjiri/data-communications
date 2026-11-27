function [f, power] = spectrumData(signal, fs)
    % Two-sided finite-record DFT; sum(power) = mean(abs(signal).^2).
    N = length(signal);

    X = fftshift(fft(signal)) / N;
    f = (-floor(N / 2):ceil(N / 2)-1) * fs / N;
    power = abs(X).^2;
end
