function experiment6(p, h)
    % Experiment 6: Follow every receiver checkpoint and recover the bits.
    fprintf('Experiment 6: End-to-end bit recovery\n');

    rng(p.seed + 6);
    bits = randi([0 1], 3, p.plotBits);

    [signal, branches] = transmitter(bits, p.carriers, h, p);

    power = mean(branches(1, :).^2);
    noise = randn(size(signal));
    delay = round(p.delay * p.sps);

    awgn = channel(signal, power, p.ebn0, 0, 0, noise, p);
    received = channel(signal, power, p.ebn0, p.echo, delay, noise, p);

    cleanBits = receiver(awgn, p.carriers, h, p, p.plotBits);
    [detected, filtered, mixed, indices] = receiver(received, p.carriers, h, p, p.plotBits);

    berAWGN = mean(bits ~= cleanBits, 2);
    berEcho = mean(bits ~= detected, 2);

    section = indices(20):indices(26);
    time = (section - section(1)) / p.fs * 1e6;

    for k = 1:3
        mixerFrequency = min(2*p.carriers(k), p.fs-2*p.carriers(k)) / 1e6;
        errors = find(bits(k, 20:59) ~= detected(k, 20:59));

        fig = figure('Visible', 'off');

        subplot(4, 2, 1);
        plot(time, mixed(k, section));
        plotLabels('Time (us)', 'Amplitude', 'Coherent mixer output');

        subplot(4, 2, 2);
        plotSpectrum(mixed(k, :), p, 'IF');
        hold on;
        xline(-mixerFrequency, '--r');
        xline(mixerFrequency, '--r');
        title(sprintf('Mixer: baseband and +/- %.1f MHz products', mixerFrequency));

        subplot(4, 2, 3);
        plotSamples(filtered(k, :), indices, p, 'Matched filter and decision samples');

        subplot(4, 2, 4);
        plotSpectrum(filtered(k, :), p, 'Baseband');
        hold on;
        xline(-mixerFrequency, '--r');
        xline(mixerFrequency, '--r');
        title('Matched filter suppresses mixer images');

        subplot(4, 2, 5);
        eyePlot(filtered(k, :), indices, p);
        title('Eye at decision instant');

        subplot(4, 2, 6);
        stem(0:19, filtered(k, indices(20:39)), 'filled');
        hold on;
        yline(0, ':k');
        plotLabels('Relative symbol index', 'Decision amplitude', 'Sign detection');

        subplot(4, 2, [7 8]);
        stairs(0:39, bits(k, 20:59), 'k', 'LineWidth', 1.5);
        hold on;
        stairs(0:39, cleanBits(k, 20:59), '--b');
        stairs(0:39, detected(k, 20:59), ':r', 'LineWidth', 1.5);
        plot(errors-1, detected(k, errors+19), 'ro');
        ylim([-0.3 1.3]);
        plotLabels('Relative symbol index', 'Bit', 'Original and recovered bits (red circles mark echo errors)');
        legend('Original', 'AWGN', 'AWGN + echo');

        sgtitle(sprintf('Stream %d | IF %.1f MHz | %g dB | echo BER %.4g', k, p.carriers(k)/1e6, p.ebn0, berEcho(k)));

        saveFigure(fig, p, sprintf('06_receiver_stream_%d', k));
    end

    fprintf('  AWGN BER [%g %g %g]\n', berAWGN);
    fprintf('  Echo BER [%g %g %g]\n', berEcho);
    fprintf('  Overall BER: AWGN %g, echo %g\n', mean(berAWGN), mean(berEcho));

    saveResults(p, '06_ber', [berAWGN' mean(berAWGN); berEcho' mean(berEcho)], {'BER1', 'BER2', 'BER3', 'OverallBER'});
    saveResults(p, '06_bits', [(0:p.plotBits-1)' bits' cleanBits' detected'], {'Symbol', 'Original1', 'Original2', 'Original3', 'AWGN1', 'AWGN2', 'AWGN3', 'Echo1', 'Echo2', 'Echo3'});

    save(fullfile(p.results, '06_bits.mat'), 'bits', 'cleanBits', 'detected');
end
