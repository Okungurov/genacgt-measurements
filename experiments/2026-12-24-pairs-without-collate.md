# Pairs for the aligner without collate and FASTQ files (24 December 2026)

**Status:** Go: 11% off a whole build on the M5; on the M1 only once the pairing took a tenth of its memory

**Tools:** `genacgt-bins` (ours, C) in place of `samtools collate | samtools fastq`; samtools-rs 0.2.3; our minibwa

## Goal
A lab's CRAM is sorted by position, the aligner wants pairs. How little can the way between them cost, with the same pairs in the same
order?

## Hypothesis
`collate` and `fastq` pass a part's reads on one core each and write text the aligner has to read again. Reads packed once by the hash of
their name, and mates joined in memory, take less time and less disk. No-go when the records differ or a whole build is not faster.

## Setup
- `samtools view -u | genacgt-bins parts --files N`: the source read once, each part's reads (name, 2-bit bases, qualities) in N files by the
  hash `collate` uses. `genacgt-bins pairs --files N`: the files read back, mates joined, interleaved FASTQ to minibwa's pipe.
- The same N and hash give the same order of pairs, so the same batches and the same records.
- M5 Pro (18 cores, 24 GB), M1 Pro (10 cores, 16 GB), macOS 27.3. Same output = MD5 before any time is read.

## Numbers

Chromosome 1 of a Nebula 35x CRAM, all six parts, no aligner, M5 Pro; every row the same FASTQ:

| Way | threads: decode + pack | source read, s | all, s | pairs, MB/s |
|---|---|---|---|---|
| `collate`, `fastq` | 6 + 6 | 27.6 | 74.3 | 440-450 |
| `parts`, `pairs` | 6 + 6 | | 12.7 | |
| | 10 + 8 | 6.6 | **11.2** | 4,700 |
| | 14 + 8 | | 11.4 | |
| | 18 + 12 | 8.8 | 13.4 | |

Whole builds from a lab's CRAM to a sorted, marked CRAM, the same records:

| Mac | kit | collate, min | pairs, min | source read, min | Temp at most, GB |
|---|---|---|---|---|---|
| M5 Pro | Nebula 35x | 23.38 | 21.02 | 4:05 to 1:42 | 131 to 117 |
| M5 Pro, lean `pairs` | Nebula 35x | 23.38 | **20.8** (-11%) | | |
| M1 Pro | WeGene 25.8x | 51.1 | 53.9 (+5%) | 8:49 to 4:04 | |
| M1 Pro, lean `pairs` | WeGene 25.8x | 51.1 | **43.8** (-14%) | | |

The M1's 51.1 min ran without the band for mate pairs of our minibwa, the other two with it, so a part of the 14% is the band's.

The first `pairs` loaded whole store files, two at a time, with buffers for every thread: up to 1.4 GB on the M1 Pro. macOS compressed the
aligner's memory for it, and the four aligner runs took 2,432 s. The lean one reads a sixteenth of a file at a time from a list of
blocks at the file's end. Chr1 in files as big as a whole genome's (155 MB), the same pairs:

| `pairs` | threads | memory at most, MB | FASTQ, MB/s |
|---|---|---|---|
| whole files | 6 | 1,014 | 4,100 |
| a sheaf at a time | 2 | 148 | 980 |
| | 1 | 89 | 500 |

A second lab, both of the day's changes together (before: minibwa 0.2.3 of samtools-rs and `collate`):

| Mac | kit | before, min | after, min | source read, min |
|---|---|---|---|---|
| M5 Pro | tellmeGen 38.6x | 41.4 and 42.3 | **25.08** (-39%) | 2:06 |

A first run of the same took 23.77 min: other processes held 1 to 3 cores through five of its six parts (minibwa's CPU seconds were the
same, its cores fewer). In the clean one minibwa's six parts took 142 to 152 s each, at 13.6 cores beside the pairing and the packing.

## Verdict
Go, on every Mac.

## Do not retry because
Loading store files whole is faster alone (4,100 MB/s) and slower in a build on 16 GB: the aligner takes some 300 MB/s and wants the memory.

## Next
The release's build (26.5) repeats it: Nebula 20.93 min, the same records. Reads without a mate: `2026-12-25-single-end-without-collate.md`.
