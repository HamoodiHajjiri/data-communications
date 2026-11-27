function saveFigure(fig, p, name)
    theme(fig, 'light');

    set(fig, 'Position', [100 100 1150 900]);
    set(fig, 'PaperPositionMode', 'auto');

    print(fig, fullfile(p.results, [name '.png']), '-dpng', '-r300');
    savefig(fig, fullfile(p.results, [name '.fig']));

    close(fig);
end