% Data Communications (1502340)
% Multi-Subcarrier FDM Communication System

% Group Members & Contributions

% Member #1: Mohammad Hajjiri (U24100182) | TBD
% Member #2: Mohammad Barbuor (U24103179) | TBD
% Member #3: Omar Khuffash (U23104116) | TBD
% Member #4: Omar Mustafa (U24103051) | TBD
% Member #5: Ahmed Alblooshi (U23201434) | TBD

% Input: Three Random Binary Streams & System Parameters
% Output: Recovered Bits, BER, Time/Frequency-Domain Plots & Eye Diagrams

% Method: BPSK Mapping, RRC Pulse Shaping, FDM Multiplexing,
% AWGN & Multipath, Coherent Demodulation and Matched Filtering.

clear;
clc;
close all;

% Load the project files and parameters.
root = fileparts(mfilename('fullpath'));

addpath(fullfile(root, 'functions'));
addpath(fullfile(root, 'experiments'));

run(fullfile(root, 'parameters.m'));

if ~exist(p.results, 'dir')
    mkdir(p.results);
end

% Verify the ideal channel before running the experiments.
rng(p.seed);
h = rrcPulse(p.alpha, p.span, p.sps);

bits = randi([0 1], 3, p.plotBits);

signal = transmitter(bits, p.carriers, h, p);
detected = receiver(signal, p.carriers, h, p, p.plotBits);

ber = mean(bits ~= detected, 2);

fprintf('Multi-Subcarrier FDM Communication System\n');
fprintf('RF allocation: %.1f - %.1f MHz\n', p.rfBand / 1e6);
fprintf('Ideal BER: [%g %g %g]\n\n', ber);

assert(all(ber == 0), 'Ideal channel recovery failed.');

save(fullfile(p.results, 'configuration.mat'), 'p', 'h', 'ber');

% Run the six mandatory experiments and the bonus.
experiment1(p, h);
experiment2(p, h);
experiment3(p, h);
experiment4(p, h);
experiment5(p, h);
experiment6(p, h);
bonus(p, h);

fprintf('\nAll experiments completed.\n');
fprintf('Results: %s\n', p.results);
