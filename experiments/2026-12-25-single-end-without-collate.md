# Single-end reads straight into the aligner (25 December 2026)

**Status:** Go: in GenACGT 26.5

**Tools:** minibwa (GRCh38), bwa-mem4 4.5.0 with GenACGT's changes (T2T), samtools 1.25 (C)

## Goal
MyHeritage's genomes (Ultima, single-end) have no mates to bring together, yet they went through `samtools collate` like pairs. Can they go
without it, with no read lost?

## Setup
A whole MyHeritage kit: 1.9x, a CRAM of 1.8 GB on hs37d5, 27,159,785 reads. M5 Pro (18 cores, 24 GB), internal disk. One run each.

## Numbers

| Way | reference | time, s | what the time holds | temporary files at most, GB |
|---|---|---|---|---|
| with `collate` | GRCh38 | 181 | aligning into bins only | 12.0 for `collate`, 4.8 for the bins |
| | T2T | 131 | aligning into bins only | 7.1 for `collate`, 4.8 for the bins |
| without | GRCh38 | **178** | the whole build, to a CRAM | **4.4** in all |
| | T2T | **150** | the whole build, to a CRAM | **4.3** in all |

27,159,785 reads in and out in all four. The times of the two ways hold different work, so they give no percentage: without `collate` a whole
build takes about what the aligning alone took with it.

## Verdict
Go: less disk, no read lost.

## Do not retry because
Nothing was closed here.

## Next
The records of the two ways were not compared by MD5: the order of the reads differs, and with it the aligner's batches.
