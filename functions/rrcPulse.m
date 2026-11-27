function h = rrcPulse(alpha, span, sps)
    % Root-raised-cosine pulse, with time in symbol periods.
    t = (-span * sps / 2 : span * sps / 2) / sps;
    h = zeros(size(t));

    for i = 1:length(t)
        x = t(i);

        if abs(x) < 1e-12
            h(i) = 1 + alpha * (4 / pi - 1);
        elseif abs(abs(x) - 1 / (4 * alpha)) < 1e-12
            h(i) = alpha / sqrt(2) * ((1 + 2 / pi) * sin(pi / (4 * alpha)) + (1 - 2 / pi) * cos(pi / (4 * alpha)));
        else
            numerator = sin(pi * x * (1 - alpha)) + 4 * alpha * x * cos(pi * x * (1 + alpha));
            denominator = pi * x * (1 - (4 * alpha * x)^2);
            h(i) = numerator / denominator;
        end
    end

    % Normalize the filter to unit energy.
    h = h / sqrt(sum(h.^2));
end
