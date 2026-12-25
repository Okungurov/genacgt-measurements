# bwa-mem4 on a Mac with 16 GB, without swap (25 December 2026)

**Status:** Go: A3 is confirmed

**Tools:** bwa-mem4 4.5.0 with GenACGT's changes (`scripts/patches/bwa-mem4-4.5.0.patch`: among them a suffix array with every 16th entry kept, "sa16",
instead of every 8th), genacgt-index, samtools 1.24, samtools-rs 0.2.3

## Goal
Can a person with a 16 GB Mac use bwa-mem4, from the index to the finished file, without the Mac going into swap?

## Hypothesis
A3 of [HYPOTHESES.md](../HYPOTHESES.md): the index is built or fetched, and it aligns without swap. The index's 10.1 GB file is read through the
file cache, so what counts is the memory beside it: the suffix array and the batch of reads.

## Setup
M1 Pro, 10 cores, 16 GB, macOS 27.3.1, on AC power, the person's apps open. T2T-CHM13v2.0, a Sequencing.com 36x kit, 2x150.
- **Batches:** the kit's first 6 million pairs into `fixmate` and `sort`, all ten cores; swap and compressor from `vm_stat` before and after.
- **Whole kit:** once on 24 December (sa8, batches of 80 million bases, sort beside it), once on 25 December with the app as shipped
  (sa16, 100 million bases), sampled every 2.6 seconds.

T2T and not GRCh38, as A3 names: the genomes and their indexes are the same size within 1%, and T2T is what GenACGT runs bwa-mem4 on.

## Numbers

**The index.** `genacgt-index bwa-mem4` builds T2T's from the FASTA on this Mac in 57 s, 5.9 GB at most, no swap
([page](2026-12-25-index-in-blocks-every-core.md)); it can be downloaded too.

**Batches, 6 million pairs** (single runs, some twice):

| suffix array | batch, million bases | aligner, s | cores | peak, GiB | swap in / out, MB | decompressed, GB |
|---|---:|---|---|---:|---:|---|
| every 8th | 20 | 53.1; 53.9 | 7.8; 7.7 | 7.0 | 0 | 17; 20 |
| every 8th | 40 | 70.2 | 6.7 | 7.5 | 6 / 4 | 88 |
| every 8th | 80 | 63.6; **114.2** | 7.0; 5.5 | 8.4; 8.2 | 0; **768 / 744** | 70; 281 |
| every 16th | 20 | 52.1; 52.5 | 8.2; 8.1 | 5.6 | 0 | 1; 1 |
| every 16th | 40 | 52.2; 52.7 | 8.1; 8.0 | 6.0 | 0 | 1; 2 |
| every 16th | 80 | 52.0; 54.7 | 8.2; 7.9 | 6.9 | 0; 2 / 0 | 4; 14 |

**The whole kit:**

| Build | whole, min | aligning, min | tools at most, GB | swap before, MB | swap at most, MB |
|---|---:|---:|---:|---:|---:|
| 24 December, sa8, sort beside it | 73.3 (to the sorted file) | 65.6 | 8.0 (the aligner alone) | 568 | 1,255 |
| 25 December, as shipped, sa16 | **64.9** (to the marked CRAM) | 50.9 | 8.6 (all together) | 408 | **408** |

- With every 16th entry the aligner takes 5% more CPU time and is still as fast or faster: nothing has to be decompressed.
- Swap stood at 407.88 MB in all 1,533 samples of the shipped build. Those 408 MB were there before it began.
- Its records are the M5's: the same MD5 ([page](2026-12-25-bwa-mem4-t2t-build.md)).

## Verdict
Go. The index is built in 57 s or fetched, and a whole genome is aligned in 51 minutes without one more megabyte of swap. A Mac with 8 GB was not
measured: 5.6 GiB beside the system leaves no room for the index in the file cache.

## Do not retry because
Every 8th entry with big batches is what went into swap here (114 s in place of 52); it saves 5% of CPU time and loses more.

## Next
Nothing for 16 GB. An 8 GB Mac would need a run of its own.
