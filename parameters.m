% Sampling and symbol parameters (Hz and seconds).
p.fs = 20e6;
p.Rb = 500e3;
p.Ts = 1 / p.Rb;
p.sps = p.fs / p.Rb;

p.alpha = 0.35;
p.span = 12;

p.seed = 2026;

% Assigned RF allocation and equivalent IF carriers.
p.rfCenter = 3425e6;
p.ifCenter = 5e6;
p.rfBand = [3422.5 3427.5] * 1e6;

p.spacing = 1.2e6;
p.carriers = p.ifCenter + [-1 0 1] * p.spacing;
p.rfCarriers = p.rfCenter + p.carriers - p.ifCenter;

p.bandwidth = (1 + p.alpha) * p.Rb;

% Channel parameters.
p.echo = 0.6;
p.delay = 0.75;
p.ebn0 = 8;

% Experiment parameters.
p.plotBits = 4096;
p.analysisBits = 20000;
p.batchBits = 20000;

p.snrValues = 0:2:10;
p.berBits = [20000 20000 20000 60000 1000000 1000000];

p.delays = [0 0.25 0.75 1];
p.spacings = [1.2 0.8 0.6] * 1e6;

p.results = fullfile(root, 'results');
