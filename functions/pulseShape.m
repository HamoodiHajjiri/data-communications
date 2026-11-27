function shaped = pulseShape(symbols, h, sps)
    % Insert zeros between symbols, then apply the pulse-shaping filter.
    upsampled = zeros(1, length(symbols) * sps);
    upsampled(1:sps:end) = symbols;

    shaped = conv(upsampled, h);
end
