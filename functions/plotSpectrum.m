function plotSpectrum(signal, p, axisType)
    % Plot finite-record power per FFT bin, not a continuous PSD.
    N = min(length(signal), 32768);
    first = floor((length(signal) - N) / 2) + 1;

    [f, power] = spectrumData(signal(first:first+N-1), p.fs);

    if strcmp(axisType, 'RF')
        % Translate positive IF frequencies to the assigned RF allocation.
        positive = f >= 0;
        f = f(positive) + p.rfCenter - p.ifCenter;
        power = power(positive);
    end

    plot(f / 1e6, 10 * log10(power + eps));
    plotLabels([axisType ' frequency (MHz)'], 'Power per FFT bin (dB)', '');
end
