function eyePlot(signal, indices, p)
    % Overlay two-symbol intervals centered on the decision instant.
    t = (-p.sps:p.sps) / p.sps;

    hold on;

    for i = 20:min(119, length(indices)-1)
        center = indices(i);
        plot(t, signal(center-p.sps:center+p.sps), 'b');
    end

    xline(0, '--k');
    yline(0, ':k');

    plotLabels('Time / symbol period', 'Amplitude', '');
    
    hold off;
end
