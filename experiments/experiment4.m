function experiment4(p, h)
    % Experiment 4: Compare ideal, AWGN and multipath channels.
    fprintf('Experiment 4: Multipath and ISI\n');

    rng(p.seed + 4);
    bits = randi([0 1], 3, p.analysisBits);

    [signal, branches, ~, t] = transmitter(bits, p.carriers, h, p);

    power = mean(branches(1, :).^2);
    noise = randn(size(signal));

    labels = {'Ideal', 'AWGN only', 'Echo 0 Ts', 'Echo 0.25 Ts', 'Echo 0.75 Ts', 'Echo 1 Ts'};
    ber = zeros(6, 3);

    awgn = channel(signal, power, p.ebn0, 0, 0, noise, p);
    echo = channel(signal, power, p.ebn0, p.echo, round(p.delay * p.sps), noise, p);

    for c = 1:6
        if c == 1
            received = signal;
        elseif c == 2
            received = awgn;
        else
            delay = round(p.delays(c-2) * p.sps);
            received = channel(signal, power, p.ebn0, p.echo, delay, noise, p);
        end

        [detected, filtered, ~, indices] = receiver(received, p.carriers, h, p, p.analysisBits);

        ber(c, :) = mean(bits ~= detected, 2)';

        fprintf('  %-12s | BER [%g %g %g]\n', labels{c}, ber(c, :));

        fig = figure('Visible', 'off');

        for k = 1:3
            subplot(3, 2, 2*k-1);
            plotSamples(filtered(k, :), indices, p, sprintf('Stream %d: decision samples', k));

            subplot(3, 2, 2*k);
            eyePlot(filtered(k, :), indices, p);
            title(sprintf('Stream %d: eye, BER %.4g', k, ber(c, k)));
        end

        sgtitle(sprintf('%s | a = %.1f for echo cases | impaired cases %g dB', labels{c}, p.echo, p.ebn0));

        saveFigure(fig, p, sprintf('04_case_%d', c));
    end

    % Representative waveform and power spectrum at baseline echo.
    waves = {signal, awgn, echo};
    names = {'Clean FDM', 'AWGN only', 'AWGN + 0.75 Ts echo'};
    section = p.span * p.sps + (1:4*p.sps);

    fig = figure('Visible', 'off');

    for j = 1:3
        subplot(3, 2, 2*j-1);
        plot((t(section)-t(section(1))) * 1e6, waves{j}(section));
        plotLabels('Time (us)', 'Amplitude', names{j});

        subplot(3, 2, 2*j);
        plotSpectrum(waves{j}, p, 'RF');
        xline(p.rfBand(1)/1e6, '--k');
        xline(p.rfBand(2)/1e6, '--k');
        title([names{j} ' | received power spectrum']);
    end

    sgtitle(sprintf('Shared channel | E_b/N_0 = %g dB | noise and echo distortion', p.ebn0));

    saveFigure(fig, p, '04_channel_waveforms');

    fig = figure('Visible', 'off');
    bar(ber);
    grid on;
    xticks(1:6);
    xticklabels(labels);
    xtickangle(25);
    ylabel('BER');
    legend('Stream 1', 'Stream 2', 'Stream 3');
    title('Multipath: carrier-dependent phase and ISI');

    saveFigure(fig, p, '04_ber');

    saveResults(p, '04_ber', [(1:6)' [NaN; NaN; p.delays'] ber], {'Case', 'Delay_Ts', 'BER1', 'BER2', 'BER3'});
end
