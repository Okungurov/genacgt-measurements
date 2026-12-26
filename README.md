# GenACGT measurements

Every measurement made while building [GenACGT](https://github.com/Okungurov/GenACGT), experiments included, with what we
tried to achieve and what came out. The point is the record: before trying an idea, look here first, so the same dead end
is not walked twice and a decision starts from numbers already measured.

## How to read it

- `HYPOTHESES.md` — **what we want to know next**, and the numbers, written before measuring, that would confirm or refute it.
- `experiments/` — one page per experiment, newest first by date in the file name. Each says the **goal**, the
  **hypothesis**, the **setup** (Mac, data, tool versions, commands), the **numbers**, the **verdict** (Go, No-Go, Open) and
  **what not to retry, and why**.
- `data/matrix.csv` — **the measurement matrix**: one row per whole build, with everything needed to compare it with
  another: Mac, GenACGT build, tools' **generation**, test copy or not, kit (lab, kind, coverage), date, time per stage
  (unpack, align, sort + mark duplicates), CPU, the tools' peak memory, swap at start and its growth, and the records' MD5
  (same MD5 = the same BAM). Compare only rows of the same generation.
  `cpu_avg_cores` is the cores in use over the whole build by the kernel's own count of the tools' processor time
  (`cores_from` = log). Till 24 December 2026 the column held a sampled figure, 0.1 to 2.4 cores too low: the sampler saw
  only the first 60 processes; rows of runs that never ended still carry it and say so.
- `data/runs.csv` — every timed run in one table (what, on which Mac, how long, notes), experiments included.
- `data/aligner-modes.csv` — every run of minibwa's modes (CPU, GPU, our kernel) on 8M pairs of five kits, both Macs, GRCh38 (T2T to come).
- `TEMPLATE.md` — the form a new experiment page follows.

## Macs

| name | chip | cores | memory |
|---|---|---|---|
| M5 Pro | Apple M5 Pro | 18 | 24 GB |
| M1 Pro | Apple M1 Pro | 10 | 16 GB |

## Generations

What a build ran with, as one word: `minibwa` or `minibwa-rs` (samtools-rs' port), `samtools` or `samtools-rs`, `sort` (one
sort) or `bins` (GenACGT's sort in bins, from 14 December 2026). Rows from before 19 December 2026 had no generation
recorded; it is filled from the date (bins from 14 Dec, the port from 17 Dec) or from the test log, and the `evidence`
column says which. "unknown" means it could not be told. From 19 December GenACGT records it itself with every build.

## Data and privacy

Kits are the people's own genomes. Here they are named only by lab, file kind and coverage ("tellmeGen 38.6x CRAM",
"Sequencing.com 28.9x FASTQ"); no kit ID, name, path or address is published. Public data (GIAB HG002, CHM13) is named as
it is. `tools/check-private.sh` runs before every push.

## Status words

- **Go** — measured better and the same output; adopted or to be adopted.
- **No-Go** — measured and rejected; the page says why, so it is not tried again without a new reason.
- **Open** — measured in part; the page says what is missing.
