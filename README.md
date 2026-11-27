# Multi-Subcarrier FDM Communication System

**Data Communications (1502340)** Project @ University of Sharjah.

**Instructor:** Muhammad Faizan Mysorewala [mmysorewala@sharjah.ac.ae](mailto:mmysorewala@sharjah.ac.ae)

Our project implements an end-to-end **Frequency Division Multiplexing (FDM)** communication system in MATLAB. We transmit three independent binary streams using BPSK modulation, combine them into a shared signal, introduce noise and multipath propagation, and recover the original data at the receiver.

We use an equivalent intermediate-frequency (IF) representation of our assigned 5 MHz RF allocation in the 5G NR n78 band. Through six experiments and a bonus investigation, we examine bandwidth, signal distortion, bit error rate (BER), intersymbol interference (ISI), and inter-carrier interference (ICI).

## Project Deliverables

- [Technical Report (PDF)](report/Technical%20Report.pdf) — final eight-page report.
- [Presentation (HTML)](presentation/index.html) — interactive presentation covering the five project phases.

The MATLAB source, generated results, report and presentation are included in the project folder. Download or clone the repository before opening the presentation so it can access the MATLAB figures in `results/`.

## Group Members & Contributions

| Member | Student ID | Contribution |
| --- | --- | --- |
| Mohammad Hajjiri | U24100182 | BER and performance analysis |
| Mohammad Barbuor | U24103179 | Transmitter and FDM implementation |
| Omar Khuffash | U23104116 | System architecture and allocation |
| Omar Mustafa | U24103051 | Channel and receiver implementation |
| Ahmed Alblooshi | U23201434 | End-to-end bit recovery |

## Input, Output & Method

- **Input:** Three random binary streams and system parameters.
- **Output:** Recovered bits, BER, time- and frequency-domain plots, and eye diagrams.
- **Method:** BPSK mapping, RRC pulse shaping, FDM multiplexing, AWGN and multipath, coherent demodulation and matched filtering.

**System flow:** Three independent bit streams → Polar BPSK mapping → RRC pulse shaping → Modulation on three IF carriers → FDM multiplexing → AWGN and multipath channel → Coherent downconversion → Matched RRC filtering → Symbol sampling and bit decisions → Recovered streams and BER.

## System Parameters

| Parameter | Value |
| --- | --- |
| RF allocation | 3422.5–3427.5 MHz |
| RF center | 3425 MHz |
| RF carriers | 3423.8, 3425.0, 3426.2 MHz |
| IF carriers | 3.8, 5.0, 6.2 MHz |
| IF center | 5 MHz |
| Sampling frequency | 20 MHz |
| Bit rate | 500 kbps per stream |
| Total bit rate | 1.5 Mbps |
| Samples per symbol | 40 |
| RRC roll-off factor | 0.35 |
| RRC filter span | 12 symbols |
| Nominal carrier spacing | 1.2 MHz |
| Nominal per-stream bandwidth | 0.675 MHz |
| Nominal combined bandwidth | 3.075 MHz |
| Inter-carrier guard | 0.525 MHz |
| Outer guard | 0.9625 MHz per side |
| Echo amplitude | 0.6 |
| Baseline echo delay | 1.5 µs (30 samples) |
| Fixed experiment Eb/N0 | 8 dB |
| Random seed | 2026 |

## Signal Processing

**Transmitter.** We map bits `0` and `1` to `-1` and `+1`, respectively, insert zeros between symbols, and apply a unit-energy root-raised-cosine (RRC) filter. Each shaped stream is multiplied by its synchronized cosine carrier, and the three passband signals are added together. Rectangular pulses are also normalized to unit energy for comparison.

**Channel.** Our real IF channel model adds a delayed copy of the transmitted signal and additive white Gaussian noise (AWGN). We calculate noise variance as $\sigma^2 = P_s f_s/(2R_b\gamma)$, where $\gamma = 10^{(E_b/N_0)_{\mathrm{dB}}/10}$ and $P_s$ is the measured pre-channel average power of the first stream. The normalized pulses give the three streams the same nominal power. Comparative fixed-SNR cases reuse the same noise realization.

**Receiver.** We multiply the received signal by twice each synchronized cosine, apply matched RRC filtering and sample at the aligned decision instants. The transmit and receive filters together introduce a delay of 480 samples; MATLAB's first decision index is `length(h)`. We use direct-path symbol timing and no equalizer. The matched pair approximates a raised-cosine response, with small residual ISI due to finite filter length.

**Frequency analysis.** We translate positive IF frequencies to RF by adding 3420 MHz. Spectrum plots use finite-record DFT power per bin, `abs(fft(x)/N).^2`, rather than continuous PSD; the mapped-waveform plot uses FFT magnitude. We measure 99% occupied bandwidth using the full record, excluding 0.5% of power from each tail. Baseband measurements include both sides of the spectrum, whereas RF measurements use positive IF frequencies. Spectral plots use a central record of up to 32,768 samples. Finite windows and filter truncation can introduce spectral leakage.

## Experiments

| No. | Experiment | Analysis |
| --- | --- | --- |
| 1 | **Pulse Shaping & Bandwidth** | Rectangular and RRC pulses, polar mapping, spectra, occupied bandwidth and matched-filter eyes. |
| 2 | **FDM Allocation** | Individual carriers, combined FDM waveform, RF spectra, band edges and guard bands. |
| 3 | **AWGN & BER** | BER at 0, 2, 4, 6, 8 and 10 dB, compared with theoretical coherent BPSK. |
| 4 | **Multipath & ISI** | Ideal, AWGN-only and multipath channels with delays of 0, 0.25, 0.75 and 1 symbol periods. |
| 5 | **Subcarrier Spacing** | Spectral overlap, ICI RMS and BER at spacings of 1.2, 0.8 and 0.6 MHz. |
| 6 | **End-to-End Bit Recovery** | Mixer outputs, matched filtering, decision samples, eye diagrams and original versus recovered bits. |
| Bonus | **Physical RF Complex-Envelope Channel** | Comparison of equivalent-IF and physical RF echo phases and BER at integer and fractional sample delays. |

### Experimental Conventions

- **BER:** We transmit 20,000, 20,000, 20,000, 60,000, 1,000,000 and 1,000,000 bits per stream at the respective Eb/N0 points, using 20,000-bit batches. At high SNR, fewer than 100 errors can result in substantial statistical uncertainty. Zero observed errors are retained in the CSV and omitted from logarithmic plots.
- **Multipath:** A zero-delay echo changes the gain, while nonzero delays may introduce ISI. The baseline delay is applied to the real IF waveform, so its echo phase depends on the IF carrier. AWGN alone is not ISI.
- **ICI:** At 0.6 MHz carrier spacing, the nominal spectra overlap by 0.075 MHz. We isolate the interference from the other streams and measure its RMS value at the receiver's sampling instants.
- **Mixer products:** At 20 MHz sampling, the doubled carrier terms appear at 7.6, 10 and 7.6 MHz, respectively, with the last folding back from 12.4 MHz.
- **Bonus:** We use complex echo gains $a e^{-j2\pi f\tau}$ and reconstruct the real IF waveform. The RF-to-IF offset equals 171 times the sampling frequency, so integer-sample delays give identical carrier phases in our allocation. A 30.25-sample delay, implemented by linear envelope interpolation, illustrates the phase difference for a fractional delay.

## Project Structure

```text
data-communications/
├── main.m
├── parameters.m
├── functions/
├── experiments/
├── results/
├── report/
│   └── Technical Report.pdf
├── presentation/
│   └── index.html
├── .gitignore
└── README.md
```

| File / Directory | Purpose |
| --- | --- |
| `main.m` | Main entry point, ideal-channel verification and experiment execution. |
| `parameters.m` | Shared simulation parameters, carrier allocation and experiment settings. |
| `functions/` | Transmitter, channel, receiver, pulse shaping, spectral analysis and plotting helpers. |
| `experiments/` | Six mandatory experiments and the bonus. |
| `results/` | Automatically generated figures, measurements and recovered data. |
| `report/` | Final technical report (PDF). |
| `presentation/` | Interactive HTML presentation using the saved MATLAB results. |

## Getting Started

**Requirements:** MATLAB R2025a or later. No additional toolboxes are required. The figure-export helper uses the [`theme`](https://www.mathworks.com/help/matlab/ref/theme.html) function, introduced in R2025a.

1. Open the `data-communications` directory in MATLAB.
2. Run the following command in the Command Window: `main`.
3. Open `results/` to view the generated figures and numerical measurements.

The ideal-channel check runs first, followed by all six experiments and the bonus. The million-bit BER sweeps may take longer than the other experiments. Running `main` again regenerates the outputs using the same random seeds.

## Key Results

| Measurement | Result |
| --- | --- |
| Total raw throughput | 1.5 Mbps |
| Ideal-channel bit errors | 0 across all three streams |
| Measured combined 99% occupied bandwidth | 2.9396 MHz |
| Nominal combined bandwidth | 3.075 MHz within the assigned 5 MHz channel |
| Nominal overlap at 0.6 MHz carrier spacing | 0.075 MHz |
| Overall BER at 8 dB (AWGN only, Experiment 6) | 0.00814% |
| Overall BER at 8 dB (AWGN + multipath, Experiment 6) | 2.60417% |

The results show that RRC pulse shaping reduces occupied bandwidth, the three streams fit within the assigned RF allocation, and multipath and tighter carrier spacing can reduce receiver performance. This is an educational equivalent-IF FDM model, not a complete 5G NR implementation.

## Generated Results

Our simulation exports **PNG** figures for viewing and reporting, editable **FIG** figures for MATLAB, **CSV** files for numerical measurements, and **MAT** files for configuration and recovered data. Figures are saved without opening separate windows; use `openfig` to inspect an editable figure.

| Output prefix | Contents |
| --- | --- |
| `01_` | Bit mapping, pulse shaping, spectra and bandwidth measurements. |
| `02_` | FDM allocation, occupied bandwidth and guard bands. |
| `03_` | AWGN BER curves, error counts and theoretical BER. |
| `04_` | Channel waveforms, multipath eye diagrams and BER. |
| `05_` | Carrier spacing, spectral overlap, ICI and BER. |
| `06_` | Receiver checkpoints, bit comparisons and recovered sequences. |
| `07_` | Bonus echo-phase, waveform difference and BER comparisons. |

*For the CSV outputs:* experiment 4 cases 1–6 correspond to ideal, AWGN, and echo delays of 0, 0.25, 0.75 and 1 symbol periods; NaN denotes no echo. Experiment 6 BER rows correspond to AWGN only and AWGN with multipath, respectively.

## References & Acknowledgments

- Multi-Subcarrier FDM Communication System — project specification, University of Sharjah.
- **Data Communications lecture material:**
  - Chapter 4 — Frequency Analysis.
  - Chapter 5 — Channel Analysis.
  - Chapter 6 — Baseband Transmission.
  - Chapter 7 — Passband Transmission.
- **3GPP technical specifications** (NR band n78 frequency allocation):
  - 3GPP TS 38.101-1.
  - 3GPP TS 38.104.

We used ChatGPT for assistance with MATLAB implementation, code organization, numerical cross-checks, and report and presentation preparation.
