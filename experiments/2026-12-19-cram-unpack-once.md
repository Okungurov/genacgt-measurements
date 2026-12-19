# Read a lab's CRAM once when realigning it in parts (19 December 2026)

**Status:** Go — the same FASTQ, half the CPU; in GenACGT's main since 19 December 2026. Wall time is the next step.

## Goal
A build from a lab's BAM or CRAM is slower than one from FASTQ by the time it takes to get the reads out. Know what that
costs, then cut it, with the same reads in the same order (records, flagstat and duplicates must not change).

## Hypothesis
GenACGT unpacks a paired BAM/CRAM in 6 parts side by side (`samtools view -e '<pair key>' | collate | fastq` each), because
one pipe straight into the aligner left it waiting two thirds of the time. But every part decodes the **whole** CRAM and
throws 5/6 away after the filter: six full decodes. Decoding once and handing each record to its part should save most of
the CPU.

## Setup
- M5 Pro (18 cores, 24 GB). samtools 1.25 (htslib with libdeflate), GenACGT's own C tool `genacgt-bins` with a new
  subcommand `parts`: reads uncompressed BAM on stdin, writes each record to the part its pair key falls in (the same key the
  filters used: `((pos < mpos) * pos + (pos >= mpos) * mpos) % 100`), each part a whole BAM into a FIFO read by its
  `collate | fastq`.
- Old: `samtools view -u -@2 -e '<part filter>' -T REF in.cram | samtools collate -u -O -@2 -n 79 - tmp | samtools fastq -n -F 0x900 -@2 -c 1 ...` ×6 side by side.
- New: `samtools view -u -@6 -T REF in.cram | genacgt-bins parts --edges 0,17,34,50,67,84,100 --level 0 f1..f6`, and the
  same `collate | fastq` on each FIFO.

## Numbers

### Where a build's time goes (whole builds in the app, M5 Pro, minibwa, GRCh38)

| kit | unpack step | aligning | cores while aligning | whole build |
|---|---|---|---|---|
| Sequencing.com 27.5x FASTQ | — (reads go straight in) | 32 m 04 s | 16.0 | 40.8 min |
| Nebula 35.4x CRAM | **9 m 57 s (20%)** | 32 m 02 s | 14.2 | 48.7 min |
| tellmeGen 38.6x CRAM | **12 m 35 s (22%)** | 37 m 16 s | 14.5 | 57.5 min |

Aligning from the unpacked parts is not slower per coverage than from the lab's FASTQ (0.97 min per 1x against 1.17): the
whole price of a CRAM is the unpack step.

### chr20 of a 28.9x CRAM (22.8 M records)

| way | wall | CPU | cores | output |
|---|---|---|---|---|
| decode only (`view -u -@2`) | 4.7 s | 10.4 s | 2.2 | |
| decode + one part's filter | 6.0 s | 14.2 s | 2.4 | the filter alone costs +37% |
| one pipe, view \| collate \| fastq | 25.4 s | 84.3 s | 3.3 | |
| **app: 6 filtered parts** | 17.1 s | **221.8 s** | 13.0 | reference |
| decode once, `tee` to 6 filters | 33.7 s | 210.1 s | 6.2 | same; slower (every filter still parses everything, tee is a bottleneck) |
| **decode once, `genacgt-bins parts`** | 14.5 s | **102.8 s** | 7.1 | **FASTQ byte for byte the same** (all 6 parts, R1, R2, singles) |
| same, `collate -f` (fast mode) | 12.8 s | 62.7 s | 4.9 | same reads, other order |

### Whole tellmeGen 38.6x CRAM (60 GB, read from an external SSD)

| way | wall | CPU | cores |
|---|---|---|---|
| app: 6 filtered parts | 11.8 min | 11,113 s | 15.7 |
| `genacgt-bins parts` | 10.5 min | 5,385 s (−52%) | 8.5 |

Record routing checked against the filters on 49.7 M records of the hard places (unplaced pairs, chrM, decoy and other
unlocalised contigs, chr1's start): identical in every part. Part 2 of the whole CRAM: 138,116,459 records both ways.
Part 2 of the whole CRAM, made both ways and compared in constant memory: R1 and R2 (67,309,949 records each) and the
singles are the same gzip bytes, the same text and the same set of reads. (A first whole-genome check said "different" for
every part: the comparison script compared an MD5 with the column holding the part's name. Check the checker.)

## Verdict
Go for the CPU. The unpack's CPU halves with the same output. Wall time only −11%: once CPU is no longer the limit, each part's `collate` (writing
and merging its temporary files) is. A build still waits for the unpack before aligning, so the freed cores help only if
the unpack can run beside the aligning.

## Do not retry because
- One pipe `view | collate | fastq | aligner`: the aligner waits two thirds of the time (a 30x CRAM: 5.9 of 17 cores).
- `tee` of one decode into 6 filters: 210 s CPU against 222, and twice the wall (every filter parses the whole stream).
- Comparing whole-genome FASTQ with `sort`: it held the data in memory and pushed a 24 GB Mac to 14 GB of swap. Use a
  constant-memory, order-free hash of each record.

## Next
- The wall time: more parts, `collate -f` (needs records-same check after the aligner), or feeding minibwa without the
  FASTQ hop.
