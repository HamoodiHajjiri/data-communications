function received = channel(signal, power, ebn0, a, delay, noise, p)
    % Apply a delayed copy of the real IF waveform.
    delayed = [zeros(1, delay), signal(1:end-delay)];
    received = signal + a * delayed;

    % Noise variance uses the measured power of ONE transmitted stream.
    gamma = 10^(ebn0 / 10);
    variance = power * p.fs / (2 * p.Rb * gamma);

    received = received + sqrt(variance) * noise;
end
