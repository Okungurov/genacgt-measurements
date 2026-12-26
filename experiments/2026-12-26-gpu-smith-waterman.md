# Smith-Waterman on the GPU, the CPU, and both (26 December 2026)

**Status:** Go for CPU and GPU sharing a batch of short pairs; No-Go for the GPU alone from 1 kbp on

## Goal
Know which work of an aligner is worth moving to a Mac's GPU, before anyone writes an aligner for it. Hypotheses G1 (its M1 control), G2, G3 and G4.

## Hypothesis
In [HYPOTHESES.md](../HYPOTHESES.md), with the thresholds, since before the runs: the GPU at least 1.2x the fastest CPU version from some batch size on, with at most twice
its memory; and hard regions take at least a fifth of that lead away.

## Setup
M5 Pro (18 cores, 20 GPU cores, 24 GB) and M1 Pro (10 cores, 16 GPU cores, 16 GB), macOS 27.3, 25 December 2026. Bench: `applegpu-bio-bench`, step 2 (to be opened with these
results). minibwa's scoring (two-piece affine gaps). 90 sets a Mac: 150 bp, 500 to 1,000 bp and 1 to 10 kbp; 1,000, 10,000 and (up to 1 kbp) 100,000 pairs cut from T2T-CHM13 with
HG002's own variants; ordinary, hard and mixed sequence; the whole table, a band, a band with Z-drop, and a CIGAR on top. And minibwa's own calls on real reads: 289,842 from a
Sequencing.com kit, 460,251 from HG002 NovaSeq PCR-free. Versions: `ksw2`; ours in C++ with NEON, 16 pairs side by side; the GPU with 32 pairs a SIMD group and every difference in bit
planes; CPU and GPU sharing a batch. Every answer equal to a plain 32-bit reference. Medians of 20 rounds (at least 10 for the long sets).

## Numbers
G1, triad in memory: M5 Pro CPU 247.9, GPU 216.1 GB/s (0.87x); M1 Pro CPU 142.6, GPU 160.4 GB/s (1.12x).

The largest batch, mixed sequence:

| Length | Work | M5 Pro: GPU / best CPU | memory | both / better alone | M1 Pro: GPU / best CPU | memory | both / better alone |
|---|---|---:|---:|---:|---:|---:|---:|
| 150 bp | scores only | 1.41x | 3.1x | 1.59x | 1.22x | 1.8x | 1.81x |
| 150 bp | band | 1.10x | 3.1x | 1.78x | 0.94x | 1.8x | 2.00x |
| 150 bp | band, Z-drop, CIGAR | 1.78x | 2.4x | 1.37x | 1.25x | 1.9x | 1.77x |
| 500 to 1,000 bp | scores only | 1.35x | 2.7x | 1.67x | 1.32x | 2.3x | 1.74x |
| 500 to 1,000 bp | band, Z-drop, CIGAR | 1.68x | 2.5x | 1.36x | 0.68x | 2.5x | 1.19x |
| 1 to 10 kbp | band | 0.61x | 6.6x | 1.53x | 0.62x | 7.1x | 1.58x |
| 1 to 10 kbp | band, Z-drop, CIGAR | 0.25x | 3.3x | 0.59x | 0.22x | 3.8x | 0.56x |

(The last line went through the memory compressor on both Macs and does not count as a timing. 1,000 pairs: the GPU is behind everywhere, 0.26x to 0.51x.)

minibwa's own calls, ms, and against minibwa as shipped in GenACGT 26.5:

| Version | Sequencing.com, M5 Pro | M1 Pro | HG002 NovaSeq, M5 Pro | M1 Pro |
|---|---:|---:|---:|---:|
| minibwa as shipped | 42.5 | 113.5 | 72.3 | 190.0 |
| ours, 16 calls side by side | 41.8 (1.02x) | 98.7 (1.15x) | 72.0 (1.01x) | 169.6 (1.12x) |
| minibwa's shortcut for narrow bands, then ours | 31.9 (1.33x) | 82.9 (1.37x) | 52.6 (1.38x) | 133.5 (1.42x) |
| GPU | 32.5 (1.31x) | 97.0 (1.17x) | 50.7 (1.43x) | 164.0 (1.16x) |
| **CPU and GPU sharing the calls** | **16.2 (2.62x)** | **44.5 (2.55x)** | **25.5 (2.83x)** | **75.7 (2.51x)** |
| minibwa's own GPU kernel | 119.1 (0.36x) | - | 202.2 (0.36x) | - |

Peak memory on the M5 Pro: 538 and 759 MB together, 319 and 513 MB as shipped. No swap.

G4, the GPU's lead on hard sequence as a share of its lead on ordinary sequence: 0.99 to 1.02 without Z-drop; with it 0.84 to 0.87 at 150 bp, 0.79 to 1.38 at 500 to 1,000 bp, about 4 at
1 to 10 kbp.

## Verdict
**G1** refuted on the M5 Pro, between the thresholds on the M1 Pro. **G2** confirmed on the M1 Pro; on the M5 Pro the speed is there and the memory is not, because Metal alone takes 62 MB of a
new process there and the CPU needs 43 MB in all. **G3**: at 150 bp with CIGAR as G2; with a band alone refuted; at 500 to 1,000 bp speed but not memory on the M5 Pro, refuted with CIGAR on the
M1 Pro; from 1 kbp on refuted on both. **G4** refuted as a rule: hard sequence costs the GPU a sixth of its lead on short pairs with Z-drop and nothing without it, and on longer pairs it costs
the CPU more, which loses its early exit.

The useful answer is one we had not put on the list as a claim: neither side is bound by the bus, so the two add up. For the extension step of a short-read aligner that is 2.5 to 2.8 times what we ship.

## Do not retry because
- One pair spread over a SIMD group (minibwa's way): 0.36x of its own CPU kernel on real calls, and on the M1 Pro batches over a second that macOS cuts short.
- The GPU for pairs of 1 to 10 kbp with Z-drop: 0.22x to 0.40x. `ksw2` leaves a hopeless pair at once; 32 pairs in step wait for the last.
- Batches of 1,000 pairs: 0.5x at best.
- The GPU for its bandwidth: there is no more of it than the CPU has.

## Next
Whether 2.5x on this step is worth an aligner of our own is hypothesis A5's question; the step is 30 to 58% of minibwa's time. Before it may go into minibwa itself: 8 of 750,093 calls get another
alignment of the same score, and records must not change.
