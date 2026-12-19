# Cut the wall time of a CRAM's unpack in parts (2026-12-19)

**Status:** No-Go for the knobs tried; the order of the reads cannot change without changing the BAM

## Goal
A build from a lab's CRAM waits for the unpack (10.5 min on a 38.6x CRAM since it is read once, `genacgt-bins parts`).
Cut that wall time with the same FASTQ, so the BAM stays record for record the same.

## Hypothesis
`collate` is the limit (after the decode ends it still merges its temporary files): more threads, uncompressed temporary
files, more `fastq` threads, or fewer temporary files would end it sooner.

## Setup
M5 Pro (18 cores, 24 GB). App build 202612191825, C samtools 1.25 and genacgt-bins from the app, GRCh38 no-alt.
Data: chr20 of the Sequencing.com 28.9x GRCh38 CRAM (data home `seqcom-cram-subsets`, 22.8 M records).
`samtools view -u -@6 -T REF | genacgt-bins parts --edges 0,17,34,50,67,84,100 --level 0` into 6 FIFOs, each
`collate -u -O -@2 -n 64 | fastq -n -F 0x900 -@2 -c 1` (the app's step), one knob changed per variant; per process
`/usr/bin/time -l`; FASTQ compared by the MD5 of all parts' decompressed text.

## Numbers
| variant | wall | decode+parts end | collate CPU (6) | fastq CPU (6) | FASTQ |
|---|---:|---:|---:|---:|---|
| the app's (`-n 64`) | 14.1–14.3 s | 9.6 s | 47.2 s | 38.1 s | reference 71a04e0a |
| collate `-@4` | 14.2 s | 9.6 s | 47.9 s | 38.2 s | same |
| collate `-l 0` | 14.1 s | 9.5 s | 47.2 s | 37.9 s | same |
| fastq `-@4` | 14.1 s | 9.6 s | 47.5 s | 38.6 s | same |
| plain FASTQ (no gzip) | 15.9 s | 9.6 s | 46.5 s | 28.3 s | same text; 4.1x the disk |
| collate `-n 32` | **13.3 s (−7%)** | 9.1 s | 46.7 s | 38.1 s | **other order** |
| collate `-n 192` | 17.2 s | 11.4 s | 48.8 s | 37.6 s | other order |

Does the order matter? Part 3 of both orders aligned with minibwa (`map -t 16 -Y -K 50m`, GRCh38), sorted:
- the same input twice: the same records (MD5 2879f3e4) — minibwa is deterministic;
- `-n 64` against `-n 32`: **1,633 of 3,602,962 records differ (0.045%)**, one record fewer; they are reads with MAPQ 0–1 placed
  on one of several equal places, which minibwa picks by the reads' order.

## Verdict
No-Go. The knobs that keep the FASTQ the same change nothing; the one that helps (`-n 32`, −7% of the unpack, about 45 s of
a 38.6x CRAM's 10.5 min) changes the reads' order and with it 0.045% of the BAM's records. Not worth giving up "the same
records" for.

## Do not retry because
- More collate or fastq threads, uncompressed collate temp files: 14.1–14.2 s against 14.1–14.3 (nothing).
- Plain FASTQ: slower (15.9 s) and 4 times the Temp.
- Any change of the reads' order (collate -n, collate -f, more parts): minibwa places multi-mapping reads by order, so the
  BAM is no longer record for record the same (0.045% here).

## Next
Only a different shape would help: aligning a part while the next ones unpack (the note of 19 Dec: unpack beside an
alignment slowed it, but that was with six full decodes; with one decode the unpack takes 8.5 cores, not 15.7). Measure
that on a whole CRAM before touching the app.
