function experiment1(p, h)
    % Experiment 1: Rectangular and RRC pulse shaping.
    fprintf('Experiment 1: Pulse shaping and bandwidth\n');

    rng(p.seed + 1);
    bits = randi([0 1], 3, p.plotBits);
    symbols = 2 * bits - 1;

    rect = ones(1, p.sps) / sqrt(p.sps);

    % Compare occupied bandwidth on all three streams.
    widths = zeros(3, 2);
    rectangular = zeros(3, p.plotBits * p.sps + length(rect) - 1);
    shaped = zeros(3, p.plotBits * p.sps + length(h) - 1);

    for k = 1:3
        rectangular(k, :) = pulseShape(symbols(k, :), rect, p.sps);
        shaped(k, :) = pulseShape(symbols(k, :), h, p.sps);

        [f, power] = spectrumData(rectangular(k, :), p.fs);
        widths(k, 1) = bandwidth99(f, power);

        [f, power] = spectrumData(shaped(k, :), p.fs);
        widths(k, 2) = bandwidth99(f, power);
    end

    saveResults(p, '01_bandwidth', [(1:3)' widths / 1e6], {'Stream', 'Rectangular_MHz', 'RRC_MHz'});
    fprintf('  Stream 1 bandwidth: rectangular %.4f MHz, RRC %.4f MHz\n', widths(1, :) / 1e6);

    % Binary data and polar mapping on all streams.
    fig = figure('Visible', 'off');

    for k = 1:3
        subplot(3, 2, 2*k-1);
        stairs(0:19, bits(k, 1:20));
        ylim([-0.3 1.3]);
        plotLabels('Symbol index', 'Bit', sprintf('Stream %d: binary data', k));

        subplot(3, 2, 2*k);
        stairs(0:19, symbols(k, 1:20));
        ylim([-1.3 1.3]);
        plotLabels('Symbol index', 'Symbol', sprintf('Stream %d: polar mapping (0 to -1, 1 to +1)', k));
    end

    saveFigure(fig, p, '01_bits_and_symbols');

    % Compare the pulse shapes and matched-filter outputs of stream 1.
    fig = figure('Visible', 'off');

    rectTime = ((0:p.sps - 1) - (p.sps - 1) / 2) / p.sps;
    rrcTime = (-p.span*p.sps/2:p.span*p.sps/2) / p.sps;

    subplot(3, 2, 1);
    plot(rectTime, rect, rrcTime, h);
    plotLabels('Time / symbol period', 'Amplitude', 'Unit-energy pulses: RRC extends over several symbols');
    legend('Rectangular', 'RRC');

    mapped = repelem(symbols(1, :), p.sps);
    [f, power] = spectrumData(mapped, p.fs);

    subplot(3, 2, 2);
    plot(f / 1e6, sqrt(power));
    plotLabels('Baseband frequency (MHz)', '|FFT| / N', 'Finite-record FFT of mapped NRZ waveform');

    time = (0:8*p.sps-1) / p.fs * 1e6;
    start = p.span * p.sps / 2;

    subplot(3, 2, 3);
    plot(time, rectangular(1, 1:8*p.sps), time, shaped(1, start+1:start+8*p.sps));
    plotLabels('Time (us)', 'Amplitude', 'Transmit waveforms (RRC delay removed)');
    legend('Rectangular', 'RRC');

    subplot(3, 2, 4);
    plotSpectrum(rectangular(1, :), p, 'Baseband');
    hold on;
    plotSpectrum(shaped(1, :), p, 'Baseband');
    legend('Rectangular', 'RRC');
    title('RRC reduces spectral sidelobes');

    output = conv(rectangular(1, :), rect);
    indices = length(rect) + (0:p.plotBits-1) * p.sps;

    subplot(3, 2, 5);
    eyePlot(output, indices, p);
    title('Rectangular matched-filter eye');

    output = conv(shaped(1, :), h);
    indices = length(h) + (0:p.plotBits-1) * p.sps;

    subplot(3, 2, 6);
    eyePlot(output, indices, p);
    title('RRC pair: open eye at aligned samples');

    sgtitle(sprintf('Pulse shaping | roll-off %.2f | %d samples/symbol', p.alpha, p.sps));

    saveFigure(fig, p, '01_pulse_comparison');

    % Show each stream's shaped baseband spectrum separately.
    fig = figure('Visible', 'off');

    for k = 1:3
        subplot(3, 1, k);
        plotSpectrum(shaped(k, :), p, 'Baseband');
        xlim([-1 1]);
        title(sprintf('Stream %d | RRC 99%% width %.3f MHz', k, widths(k, 2)/1e6));
    end

    sgtitle('RRC baseband spectra | roll-off 0.35');

    saveFigure(fig, p, '01_shaped_spectra');
end
