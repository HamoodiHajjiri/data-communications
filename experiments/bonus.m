function bonus(p, h)
    % Bonus: compare IF and physical RF complex-envelope echo phases.
    fprintf('Bonus: Physical RF complex-envelope channel\n');

    rng(p.seed + 7);
    bits = randi([0 1], 3, p.analysisBits);

    [signal, branches, baseband, t] = transmitter(bits, p.carriers, h, p);

    power = mean(branches(1, :).^2);
    variance = power * p.fs / (2 * p.Rb * 10^(p.ebn0/10));
    noise = sqrt(variance) * randn(size(signal));

    delays = [p.delay*p.sps, p.delay*p.sps + 0.25];
    n = 0:length(signal) - 1;

    berIF = zeros(2, 3);
    berRF = zeros(2, 3);

    difference = zeros(2, 1);
    
    phaseIF = zeros(2, 3);
    phaseRF = zeros(2, 3);

    fig = figure('Visible', 'off');

    for i = 1:2
        D = delays(i);
        tau = D / p.fs;

        signalIF = signal;
        signalRF = signal;

        for k = 1:3
            % Interpolate only the slow envelope, never the RF carrier.
            delayed = interp1(n, baseband(k, :), n-D, 'linear', 0);
            oscillator = exp(1i * 2 * pi * p.carriers(k) * t);

            gainIF = p.echo * exp(-1i * 2 * pi * p.carriers(k) * tau);
            gainRF = p.echo * exp(-1i * 2 * pi * p.rfCarriers(k) * tau);

            signalIF = signalIF + real(gainIF * delayed .* oscillator);
            signalRF = signalRF + real(gainRF * delayed .* oscillator);

            phaseIF(i, k) = angle(gainIF) * 180 / pi;
            phaseRF(i, k) = angle(gainRF) * 180 / pi;
        end

        % For the integer delay, compare with the actual baseline IF channel.
        if i == 1
            baseline = channel(signal, power, Inf, p.echo, D, noise, p);

            assert(max(abs(signalIF-baseline)) < 1e-8, 'IF envelope comparison failed.');
        end

        difference(i) = sqrt(mean((signalIF-signalRF).^2));

        detectedIF = receiver(signalIF+noise, p.carriers, h, p, p.analysisBits);
        detectedRF = receiver(signalRF+noise, p.carriers, h, p, p.analysisBits);

        berIF(i, :) = mean(bits ~= detectedIF, 2)';
        berRF(i, :) = mean(bits ~= detectedRF, 2)';

        subplot(2, 2, 2*i-1);
        bar([phaseIF(i, :)' phaseRF(i, :)']);
        plotLabels('Stream', 'Wrapped phase (degrees)', sprintf('%.2f samples: echo phase', D));
        legend('IF phase', 'RF phase');

        subplot(2, 2, 2*i);
        bar([berIF(i, :)' berRF(i, :)']);
        plotLabels('Stream', 'BER', sprintf('%.2f samples: BER | waveform RMS diff %.3g', D, difference(i)));
        legend('IF model', 'RF model');

        fprintf('  %.2f samples | waveform difference RMS %.3g\n', D, difference(i));
        fprintf('    IF BER [%g %g %g]\n', berIF(i, :));
        fprintf('    RF BER [%g %g %g]\n', berRF(i, :));
    end

    sgtitle(sprintf('Complex envelopes | shared noise, %g dB | fractional delay is interpolated', p.ebn0));

    saveFigure(fig, p, '07_bonus');
    saveResults(p, '07_bonus', [delays' difference phaseIF phaseRF berIF berRF], {'DelaySamples', 'WaveformRMSDifference', 'IFPhase1', 'IFPhase2', 'IFPhase3', 'RFPhase1', 'RFPhase2', 'RFPhase3', 'IFBER1', 'IFBER2', 'IFBER3', 'RFBER1', 'RFBER2', 'RFBER3'});
end
