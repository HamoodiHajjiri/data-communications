function plotSamples(signal, indices, p, heading)
    % Show six symbol periods and the seven decision instants.
    samples = indices(20:26);
    section = samples(1):samples(end);

    time = (section - section(1)) / p.fs * 1e6;
    sampleTime = (samples - section(1)) / p.fs * 1e6;

    plot(time, signal(section), sampleTime, signal(samples), 'ro');
    yline(0, ':k');
    plotLabels('Aligned time (us)', 'Amplitude', heading);
end
