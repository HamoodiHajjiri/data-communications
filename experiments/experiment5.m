function experiment5(p, h)
    % Experiment 5: Effect of changing the subcarrier spacing.
    fprintf('Experiment 5: Subcarrier spacing\n');

    rng(p.seed + 5);
    bits = randi([0 1], 3, p.analysisBits);
    noise = randn(1, p.analysisBits*p.sps + length(h)-1);

    ber = zeros(3, 3);
    ici = zeros(3, 3);
    overlap = zeros(3, 1);

    fig = figure('Visible', 'off');

    for i = 1:length(p.spacings)
        spacing = p.spacings(i);
        carriers = p.ifCenter + [-1 0 1] * spacing;

        [signal, branches, ~, t] = transmitter(bits, carriers, h, p);
        power = mean(branches(1, :).^2);

        % Keep the noise and bits fixed for a fair spacing comparison.
        received = channel(signal, power, p.ebn0, 0, 0, noise, p);
        [detected, filtered, ~, indices] = receiver(received, carriers, h, p, p.analysisBits);

        ber(i, :) = mean(bits ~= detected, 2)';
        overlap(i) = max(0, p.bandwidth - spacing);

        % Remove the desired stream and measure interference alone.
        for k = 1:3
            otherStreams = signal - branches(k, :);
            mixed = 2 * otherStreams .* cos(2 * pi * carriers(k) * t);
            interference = conv(mixed, h);

            ici(i, k) = sqrt(mean(interference(indices).^2));
        end

        subplot(3, 2, 2*i-1);
        hold on;

        for k = 1:3
            plotSpectrum(branches(k, :), p, 'RF');
        end

        xlim(p.rfBand / 1e6);
        legend('Stream 1', 'Stream 2', 'Stream 3');
        title(sprintf('Spacing %.1f MHz | overlap %.3f MHz', spacing/1e6, overlap(i)/1e6));

        subplot(3, 2, 2*i);
        eyePlot(filtered(2, :), indices, p);
        title(sprintf('Stream 2 eye | BER %.4g', ber(i, 2)));

        fprintf('  %.1f MHz | ICI RMS [%g %g %g]\n', spacing/1e6, ici(i, :));
        fprintf('    AWGN BER [%g %g %g]\n', ber(i, :));
    end

    sgtitle(sprintf('Spacing comparison | %g dB | ICI isolated without multipath', p.ebn0));

    saveFigure(fig, p, '05_spacing');

    fig = figure('Visible', 'off');

    subplot(2, 1, 1);
    plot(p.spacings/1e6, ici, 'o-');
    plotLabels('Carrier spacing (MHz)', 'ICI RMS at sampling instants', 'Smaller spacing increases cross-channel interference');
    legend('Stream 1', 'Stream 2', 'Stream 3');

    subplot(2, 1, 2);
    plot(p.spacings/1e6, ber, 'o-');
    plotLabels('Carrier spacing (MHz)', 'BER', 'BER under AWGN at fixed E_b/N_0');
    legend('Stream 1', 'Stream 2', 'Stream 3');

    saveFigure(fig, p, '05_ici_and_ber');

    saveResults(p, '05_spacing', [p.spacings'/1e6 overlap/1e6 ici ber], {'Spacing_MHz', 'NominalOverlap_MHz', 'ICI1', 'ICI2', 'ICI3', 'BER1', 'BER2', 'BER3'});
end
