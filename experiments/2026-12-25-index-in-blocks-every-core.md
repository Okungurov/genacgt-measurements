# A genome's index in 20 seconds: blocks of suffixes on every core (25 December 2026)

**Status:** Go

## Goal
Build minibwa's index of a human genome on the person's own Mac, with 8 GB of memory too, when it can't be downloaded or the
genome is their own. Until now: 34 to 36 minutes on one core.

## Hypothesis
Most suffixes of a genome differ within 24 bases, so a radix sort of short keys settles them, block by block, on every core;
only repeats need more. A difference cover bounds what the longest repeat can cost. No code of bwtgen, bwa or libsais.

## Setup
`fmblocks` (C++, one file, 25 December): text at 2 bits a base; ranks of a difference cover (40 of every 1,024 suffixes); then
all 6.2 billion suffixes of both strands, a range of 10-mers at a time, 8 bytes each (14 bases more, the base before, the
place); ties read 32 bases a round, then the cover's ranks. Each finished block is written at its place in the file.
Input `.l2b`, output `.mbw`. macOS 27.3 (M5), 27.3.1 (M1), internal disks, one run each. Same = `cmp` with the file from the
archive published on Zenodo; on the M1 its SHA-256.

## Numbers

| Mac | genome | block | wall, s | CPU, s | peak footprint, GB | the published bytes |
|---|---|---:|---:|---:|---:|---|
| M5 Pro | GRCh38 no ALT | 4 GB | 19.1 | 271 | 7.94 | yes |
| M5 Pro | GRCh38 no ALT | 2 GB | 19.5 | 277 | 5.64 | yes |
| M5 Pro | GRCh38 no ALT | 1 GB | 21.0 | 300 | 4.39 | yes |
| M5 Pro | T2T-CHM13 | 4 GB | 24.1 | 359 | 8.38 | yes |
| M5 Pro | T2T-CHM13 | 2 GB | 24.8 | 362 | 6.03 | yes |
| M5 Pro | T2T-CHM13 | 1 GB | 25.8 | 381 | 4.89 | yes |
| M5 Pro | hs37d5 | 4 GB | 18.8 | 266 | 7.97 | yes |
| M5 Pro | hs37d5 | 2 GB | 19.2 | 271 | 5.66 | yes |
| M5 Pro | hs37d5 | 1 GB | 20.1 | 289 | 4.39 | yes |
| M1 Pro | GRCh38 no ALT | 2 GB | 42.6 | 357 | 5.35 | yes |
| M1 Pro | GRCh38 no ALT | 1 GB | 44.0 | 382 | 4.20 | yes |

Against: samtools-rs' `minibwa index -l`, the M1 Pro, GRCh38 (GENCODE 43): 2,152 s, 8.59 GB; the C's `-l`, the M5 Pro, GRCh38: 33.5 min,
9.8 GB. No swap in any run. Not in these times: FASTA to `.l2b`, 8.6 s on the M5 with minibwa's `fa2bit`, one core.

Where a 2 GB block's 19.5 s go (GRCh38, M5): gathering 6.5, sorting 5.4, writing 4.5, the cover and counting about 3.
T2T's sorting takes 10.3 s: its satellites.

- **The gathering's scan** looks at the whole text once a block. Testing 32 places at once (NEON, the first 8 bases) cut it from 11.0 to
  6.5 s at 2 GB and from 14.5 to 7.6 s at 1 GB (single runs).

## Verdict
Go: about 100 times faster than the block builder on the M5, 50 times on the M1, in less memory, the same bytes. M2, M3, M4 and M6 were not
measured. A Mac with 8 GB was not measured either: a 1 GB block's 4.2 to 4.9 GB should fit.

## Do not retry because
- **The GPU for sorting:** all the sorting is 5.4 of 19.5 s, so even a sort that took no time would give 1.4x, and the radix part is only a
  piece of it. Not written, by this arithmetic.
- **A bigger block:** 8 GB took 29 s against 23 s at 4 GB (before the NEON scan): new memory costs more than the scans it saves.

## Next
Read the FASTA itself on every core; write bwa-mem4's index from the same sort (its text differs only in the letters put for N).
