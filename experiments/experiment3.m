function experiment3(p, h)
    % Experiment 3: BER under AWGN at nominal carrier spacing.
    fprintf('Experiment 3: AWGN and BER\n');

    rng(p.seed + 3);

    errors = zeros(length(p.snrValues), 3);

    for i = 1:length(p.snrValues)
        ebn0 = p.snrValues(i);
        nBits = p.berBits(i);

        % Fixed-size batches avoid allocating a million-bit waveform at once.
        for j = 1:nBits/p.batchBits
            bits = randi([0 1], 3, p.batchBits);
            [signal, branches] = transmitter(bits, p.carriers, h, p);

            power = mean(branches(1, :).^2);
            noise = randn(size(signal));

            received = channel(signal, power, ebn0, 0, 0, noise, p);
            detected = receiver(received, p.carriers, h, p, p.batchBits);

            errors(i, :) = errors(i, :) + sum(bits ~= detected, 2)';
        end

        ber = errors(i, :) / nBits;

        fprintf('  %2d dB | %d bits/stream | BER [%g %g %g]\n', ebn0, nBits, ber);
        fprintf('    Error counts: [%d %d %d]\n', errors(i, :));

        if any(errors(i, :) < 100)
            fprintf('    Fewer than 100 errors on at least one stream; high uncertainty.\n');
        end

        if any(errors(i, :) == 0)
            fprintf('    Zero observed errors do not establish zero true BER.\n');
        end
    end

    ber = errors ./ p.berBits';
    theory = 0.5 * erfc(sqrt(10.^(p.snrValues / 10)));

    % Keep zero BER in the CSV, but omit it on the logarithmic plot.
    measured = ber;
    measured(measured == 0) = NaN;

    fig = figure('Visible', 'off');
    semilogy(p.snrValues, theory, 'k--', 'LineWidth', 1.5);
    hold on;
    semilogy(p.snrValues', measured, 'o-');
    plotLabels('E_b/N_0 (dB)', 'BER', 'AWGN | nominal spacing | compare simulated BER with theory');
    legend('BPSK theory', 'Stream 1', 'Stream 2', 'Stream 3', 'Location', 'southwest');

    saveFigure(fig, p, '03_ber');

    saveResults(p, '03_ber', [p.snrValues' p.berBits' errors ber theory'], {'EbN0_dB', 'BitsPerStream', 'Errors1', 'Errors2', 'Errors3', 'BER1', 'BER2', 'BER3', 'Theory'});
end
