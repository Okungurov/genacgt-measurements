# minibwa without what the cores wait for or compute for nothing (24 December 2026)

**Status:** Go on both Macs, in the pipe and in whole builds; in GenACGT 26.5

**Tools:** samtools-rs 0.2.3 (George Gaál's Rust port of minibwa, MIT) and our branch on top of it, seven commits; Rust 1.97.0

## Goal
In a whole build the aligner takes most of the time. Where do its cores wait, and what do they compute that nobody needs? The output
must not change by one byte.

## Setup
- 8M pairs of HG002 NovaSeq 2x150 and 8M of a Sequencing.com kit, to GRCh38 no-alt, through the app's own pipe:
  `minibwa map -Y -K 50m | genacgt-bins split`, all cores.
- M5 Pro (6 Super + 12 Performance, 20 GPU cores, 24 GB) and M1 Pro (8 + 2, 16 GPU cores, 16 GB). macOS 27.3.
- The GPU does Smith-Waterman only: seed extension on the M5 (`gpu-extd2`), mate rescue on the M1 (`gpu-rescue`).
- Same output = MD5 of the whole pipe's bytes, both kits, before any time is read.

## What changed
1. The GPU's batch is gathered by all threads straight into its buffers (one thread did it while the others waited).
2. Mate rescue on the cores: a kernel for its 8-bit windows, 2.2 to 2.4 times faster; four rows at a time where no gap can open.
3. Rescue finds its diagonals from the 2-bit reference: no bases unpacked.
4. The index search moves 192 reads side by side without branches: 6.5 to 3.3 us a read at 18 threads.
5. A GPU job ends where the GPU will be when the threads come for it.
6. Seed extension first in a band of 16 diagonals, with a proof that nothing outside can win; else the wide band as before.

## Numbers

8M pairs in the pipe, s; every row has the same bytes.

| Mac, mode | NovaSeq before | after | Sequencing.com before | after |
|---|---|---|---|---|
| M5 Pro, GPU extends | 29.03 | **20.94** (-28%) | 21.96 | **15.09** (-31%) |
| M5 Pro, GPU rescues | | 21.45 | | 16.04 |
| M5 Pro, no GPU | | 23.44 | | 17.39 |
| M5 Pro, GPU does both | | 33.26 | | 22.01 |
| M1 Pro, GPU rescues | 79.02 | **53.2** (-33%) | 56.4 | **40.8** (-28%) |
| M1 Pro, no GPU | | 61.33 | | 45.37 |

Whole builds from a lab's CRAM to a sorted, marked CRAM, the same records, one run each:

| Mac | kit | before, min | changes 1 to 4, min | all six, min |
|---|---|---|---|---|
| M5 Pro | Nebula 35x | 32.93 | 26.83 (-18.5%) | **23.4** (-29%), parts on disk and in bins |
| M1 Pro | WeGene 26x, reads kept in bins | 58.46 | **51.1** (-12.6%) | no valid time |

The M5's last column also changed the way of the reads (parts on disk instead of streamed), so not all of its gain is the aligner's. The
M1's run with all six took 72.79 min with the lid closed and 16 min of sleep: the same records, the time counts for nothing.

## Verdict
Go. One GPU job at a time: with both, the GPU is the slower hand and the cores wait.

## Do not retry because
- Extension and rescue on the GPU together: 33.3 s against 20.9 on the M5.
- A narrow band without the proof: corpus tests passed, the whole pipe gave other bytes.

## Next
Nothing open here. The next step, pairs without `collate`: `2026-12-24-pairs-without-collate.md`.
