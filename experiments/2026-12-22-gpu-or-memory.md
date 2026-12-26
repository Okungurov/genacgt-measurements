# What decides minibwa's GPU modes: the GPU's speed, or memory?

> **Correction, 26 December 2026.** In `labs-reads-1M-pairs` Nebula is not a sample of the genome but one piece of it,
> **chromosome 20, 30 to 45 Mb**, with the hard reads beside the centromere. Its rows describe that piece of the genome only: a pair costs about 1.9 times the CPU of one
> drawn from the whole kit, most of it extension, so the GPU was waited for more than it is in a build. The order of the modes on the M1 Pro is measured again on the new page.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** answered for the M1 Pro and the M5 Pro on 1M pairs · whole builds on the M1 run in the night of 22–23 Dec

**Date:** 22 Dec 2026 · **Macs:** M1 Pro (10 cores, 16 GB, `-t 8`), M5 Pro (18 cores, 24 GB, `-t 16`) · **Build:** GenACGT 202612221715 · **Tools:** the app's `minibwa map` (it says samtools-rs 0.2.0), and C minibwa `apple-gpu` 2fb00e0 (the GPU job in chunks; George, Okungurov/GenACGT#31) · `-Y -K 50m`, GRCh38 no-ALT
**Input:** 1M read pairs of two labs. `SAMTOOLS_RS_GPU_STATS=1`. The SAM was the same in every mode on both Macs (b75d1393, 18031ccf).
**Scripts:** `tools/gpu-diag.zsh`, `tools/gpu-diag-lean.zsh`

## The GPU's own time (port, gpu-extd2, 2 rounds)

| | kit | CPU mode, wall s | extd2, wall s | GPU busy s | threads waited s | RSS GB, CPU → extd2 |
|---|---|---|---|---|---|---|
| M1 Pro | Sequencing.com | 11.4, 11.2 | 20.3, 20.2 | 13.3, 13.3 | 9.6, 9.7 | 6.3 → 7.9 |
| M1 Pro | Nebula | 18.6, 18.5 | 55.6, 55.4 | 46.3, 46.3 | 39.7, 40.7 | 6.4 → 9.1 |
| M5 Pro | Sequencing.com | 4.2, 4.0 | 4.2, 4.1 | 1.3, 1.4 | 0.2, 0.2 | 6.3 → 8.1 |
| M5 Pro | Nebula | 6.6, 6.6 | 7.7, 7.7 | 4.5, 4.4 | 2.8, 2.8 | 6.4 → 9.6 |

- **M1 Pro: the GPU is too slow.** The M5 Pro's does the same work 10x faster. The GPU's time alone is longer than the whole run on the CPU; memory was not short (swap did not grow in these runs).
- **M4 Pro (George's, samtools-rs#10):** the threads waited under 1 s for the GPU, so there it was not the GPU. His explanation is memory: +3 GB on a Mac with 3.5 GB already in swap and other work running. Not tested by us.
- **M5 Pro:** the GPU keeps up with an MGI kit and is waited for on the Illumina one. On 1M pairs that costs Nebula 17%, though its whole build came out faster with extd2 (one run); the night's pair decides.

## The chunked GPU version (C 2fb00e0) against the same program on the CPU

| | kit | CPU | extd2 in chunks | GPU's share of the work |
|---|---|---|---|---|
| M1 Pro | Sequencing.com | 14.7, 13.2 | 18.1, 17.1 | 0.64, 0.72 |
| M1 Pro | Nebula | 21.8, 21.4 | 33.0, 31.2 | 0.43, 0.38 |
| M5 Pro | Sequencing.com | 4.8, 4.4 | 4.3, 3.9 | 0.88, 0.88 |
| M5 Pro | Nebula | 7.2, 7.2 | 6.7, 6.8 | 0.84, 0.81 |

- On the M1 it cuts the loss from 3x to 1.5x, and still loses. It saves no memory (9.0–9.3 GB). 1M pairs are only 6 batches, so its fallback (after 3 batches, off for 16) hardly shows; a long run would lose less.
- On the M5 it wins on both kits (−6 to −11%): worth having in the port.
- On the M1, macOS stopped some GPU jobs in 2 of the 4 "both" runs ("Impacting Interactivity"); the CPU computed them and the SAM stayed the same.

## Mate rescue, and its memory (port, M1 Pro)

| mode | Sequencing.com, wall s | Nebula, wall s | CPU s | RSS GB |
|---|---|---|---|---|
| CPU | 11.3, 11.5, 11.6 | 19.0, 18.5, 20.0 | 78 / 138 | 6.3 / 6.4 |
| CPU, `--inflight 2 --mem=0` | 12.3, 11.9, 12.6 | 19.7, 19.8, 20.1 | 78 / 136 | 6.0 / 6.1 |
| gpu-rescue `--mem=0` | 9.9, 9.8, 10.2 (**−14%**) | 17.2, 17.6, 17.7 (**−7%**) | 64 / 122 | 6.6 / 6.8 |
| gpu-rescue `--inflight 2 --mem=0` | 11.4, 11.4, 11.8 (0%) | 18.7, 19.1, 19.2 (0%) | 63 / 122 | **6.1 / 6.2** |

(gpu-rescue without the options: 10.0, 9.7 and 17.1, 17.1 s; 6.8 / 7.0 GB. On the M5 Pro: 3.9, 3.6 and 6.2, 6.2 s against 4.2, 4.0 and 6.6, 6.6 on the CPU.)

- `--mem=0` takes 0.2 GB off gpu-rescue at no cost in time.
- `--inflight 2` takes off 0.6 GB more: less memory than the CPU mode, its wall time, and 11–19% less CPU, which a build can give to fixmate and the bins.
- Most of the memory is the index, which no setting here makes smaller.

## What running out of memory looks like

By mistake two of these runs overlapped on the 16 GB M1 (RSS 6.4 and 9.5 GB): both took about 470–480 s instead of 18–48, two thirds of it in the kernel, with swap at only 0.5 GB. **Not a measurement of any mode**, but it shows that on a 16 GB Mac the edge is a cliff, not a slope, and that swap used does not show it.

## For the app

Two conditions, both needed: the GPU's time on a piece of work well under the CPU's wall time for it, and enough memory free for the mode. Macs we have measured take their settings from those measurements; an unknown one is tested quietly; without an answer, the CPU.
