function [signal, branches, baseband, t] = transmitter(bits, carriers, h, p)
    % Convert binary data to polar BPSK symbols.
    symbols = 2 * bits - 1;

    N = size(bits, 2) * p.sps + length(h) - 1;
    t = (0:N-1) / p.fs;

    baseband = zeros(3, N);
    branches = zeros(3, N);

    % Shape and modulate each stream independently.
    for k = 1:3
        baseband(k, :) = pulseShape(symbols(k, :), h, p.sps);

        carrier = cos(2 * pi * carriers(k) * t);
        branches(k, :) = baseband(k, :) .* carrier;
    end

    % FDM multiplexing.
    signal = sum(branches, 1);
end
