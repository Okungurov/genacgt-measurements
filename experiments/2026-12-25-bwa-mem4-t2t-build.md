# A whole T2T build with bwa-mem4 instead of bwa mem (25 December 2026)

**Status:** Go: in GenACGT 26.5 bwa-mem4 is the aligner for T2T, and bwa mem is out of the app

**Tools:** bwa-mem4 4.5.0 with GenACGT's changes (`scripts/patches/bwa-mem4-4.5.0.patch` in GenACGT), bwa 0.7.19, samtools-rs 0.2.3; T2T-CHM13v2.0

## Goal
T2T needs bwa mem's records, and bwa mem takes hours. Does bwa-mem4 give the same ones for a whole genome, and in what time?

## Setup
A Sequencing.com 36x kit's T2T CRAM, aligned again to T2T: from the CRAM to a sorted, marked CRAM through the app's own way, all cores, no GPU.
M5 Pro (18 cores, 24 GB), M1 Pro (10 cores, 16 GB). Compared: the MD5 of all the decoded CRAM's records. One run each.

## Numbers

| Mac | aligner | parts | whole, min | aligning, min | tools' memory at most, GB | records |
|---|---|---|---|---|---|---|
| M5 Pro | bwa mem 0.7.19 | the app's own number | 212.26 | 205.8 | 12.2 | 9d4df22d |
| M5 Pro | bwa-mem4 | the app's own number | **26.03** (8.2 times faster) | 19.4 | 12.3 | **9d4df22d** |
| M5 Pro | bwa-mem4 | 4 | 25.43 | 19.4 | 12.1 | 24bd3044 |
| M1 Pro | bwa-mem4 | 4 | **64.92** | 50.9 | 8.4 | **24bd3044** |

- A first run gave the same reads, flags, places, CIGARs and mates, but another sum: bwa mem writes the tag `MQ` for an unmapped mate too,
  bwa-mem4 did not. With that changed the whole genome's records are bwa mem's.
- Another number of parts gives other records: compare builds only with the same number. With four on both, the two Macs agree.

## Verdict
Go.

## Do not retry because
bwa mem need not be run on this whole genome again: its records and bwa-mem4's are the same.

## Next
bwa-mem4's index of a whole genome takes 52 GB of memory to build, too much for either Mac here; it is downloaded.
*The same day:* not any more. `genacgt-index` builds T2T's in 27 s on the M5 and 57 s on the M1, about 6 GB at most ([page](2026-12-25-index-in-blocks-every-core.md)).
