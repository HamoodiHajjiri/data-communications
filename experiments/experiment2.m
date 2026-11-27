function experiment2(p, h)
    % Experiment 2: RF allocation and occupied bandwidth.
    fprintf('Experiment 2: FDM allocation\n');

    rng(p.seed + 2);
    bits = randi([0 1], 3, p.plotBits);

    [signal, branches, ~, t] = transmitter(bits, p.carriers, h, p);
    widths = zeros(4, 3);

    indices = p.span * p.sps + (1:4*p.sps);

    fig = figure('Visible', 'off');

    for k = 1:4
        if k <= 3
            waveform = branches(k, :);
            name = sprintf('Stream %d (%.1f MHz RF)', k, p.rfCarriers(k) / 1e6);
        else
            waveform = signal;
            name = 'Combined FDM signal';
        end

        subplot(4, 2, 2*k-1);
        plot((t(indices) - t(indices(1))) * 1e6, waveform(indices));
        plotLabels('Time (us)', 'Amplitude', name);

        subplot(4, 2, 2*k);
        plotSpectrum(waveform, p, 'RF');
        hold on;
        xline(p.rfBand(1) / 1e6, '--k');
        xline(p.rfBand(2) / 1e6, '--k');
        xlim((p.rfBand + [-1 1]*1e6) / 1e6);
        title([name ' | assigned band edges']);

        [f, power] = spectrumData(waveform, p.fs);
        positive = f >= 0;
        [width, lower, upper] = bandwidth99(f(positive), power(positive));
        offset = p.rfCenter - p.ifCenter;
        widths(k, :) = [width lower+offset upper+offset] / 1e6;
    end

    sgtitle('FDM allocation | separated spectra at nominal 1.2 MHz spacing');

    saveFigure(fig, p, '02_fdm_allocation');

    guard = p.spacing - p.bandwidth;
    nominal = 2 * p.spacing + p.bandwidth;
    edgeGuard = (diff(p.rfBand) - nominal) / 2;

    fprintf('  Per-stream nominal bandwidth: %.3f MHz\n', p.bandwidth / 1e6);
    fprintf('  Inter-carrier guard: %.3f MHz; edge guard: %.4f MHz\n', guard / 1e6, edgeGuard / 1e6);
    fprintf('  Combined 99%% bandwidth: %.4f MHz; nominal %.3f MHz\n', widths(4, 1), nominal / 1e6);

    assert(widths(4, 2) >= p.rfBand(1)/1e6 && widths(4, 3) <= p.rfBand(2)/1e6, 'Measured FDM band exceeds allocation.');

    saveResults(p, '02_bandwidth', [(1:4)' widths], {'Stream_4MeansFDM', 'Width_MHz', 'Lower_RF_MHz', 'Upper_RF_MHz'});
    saveResults(p, '02_guards', [p.spacing guard edgeGuard nominal] / 1e6, {'Spacing_MHz', 'CarrierGuard_MHz', 'EdgeGuard_MHz', 'NominalWidth_MHz'});
end
