function [width, lower, upper] = bandwidth99(f, power)
    % Equal-tail occupied bandwidth: exclude 0.5% power on each side.
    cumulative = cumsum(power) / sum(power);
    
    lower = f(find(cumulative >= 0.005, 1));
    upper = f(find(cumulative >= 0.995, 1));

    width = upper - lower;
end
