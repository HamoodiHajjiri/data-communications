function [bits, filtered, mixed, indices] = receiver(signal, carriers, h, p, nBits)
    t = (0:length(signal)-1) / p.fs;

    % The transmit and receive filters each delay by half the RRC span.
    delay = length(h) - 1;
    indices = delay + 1 + (0:nBits-1) * p.sps;

    mixed = zeros(3, length(signal));
    filtered = zeros(3, length(signal) + length(h) - 1);
    bits = zeros(3, nBits);

    for k = 1:3
        % Coherent downconversion.
        carrier = cos(2 * pi * carriers(k) * t);
        mixed(k, :) = 2 * signal .* carrier;

        % Matched filtering and aligned sampling.
        filtered(k, :) = conv(mixed(k, :), h);
        samples = filtered(k, indices);

        % Positive samples represent 1; negative samples represent 0.
        bits(k, :) = samples >= 0;
    end
end
