# Marking duplicates in each bin side by side (2026-12-20)

**Status:** Go — in GenACGT's main (37a7be9, 0cde9c6, 7926f0d), on by default (`build.markdupPerBin`)

## Goal
The sort step after aligning (8.5 of a 38.5 min build) — make it shorter with the same records.

## What limited it
Per-process CPU sampled every 2 s through the step (M5 Pro, Sequencing.com 27.5x FASTQ → GRCh38, samtools-rs 0.1.7 on
every command): one `samtools markdup` read every sorted bin in order, 1.76 cores (its one thread full) all through the
step; the sorted bins waited for it (3.6 at once), and **no bin sort was working 62% of the time**.

## What was done
1. `genacgt-bins split --halo 1000`: a record within 1 kb of a bin's edge is also written to the neighbour's context file
   (duplicates share an unclipped 5' end; a soft-clipped copy across a cut was the one record of 694 M that differed when
   this was tried on 15 December).
2. Each bin's chain: `cat bin + context | sort | markdup -u | genacgt-bins keep` (only the bin's own records on).
3. First the bins were packed by one `view` (its one thread then the limit), then each `keep --level 1` packed its own
   bin and `cat --raw` joined the blocks, then each bin wrote its piece to a file and ended (`keep --out`), the pieces
   joined in order as they appeared (`cat --raw --wait --remove`); `samtools index -@` after.

## Numbers (whole builds, M5 Pro, test copy, records MD5 of every record)
| version | sort step | whole build | records |
|---|---:|---:|---|
| one markdup (A, 20 Dec 04:28) | 8.5 min | 38.5 min | 54979d4c |
| per bin, one `view` packing | 9.5 min | 40.0 min | 54979d4c |
| per bin, each bin packs, joined raw | 7.25 min | 37.4 min | 54979d4c |
| **per bin, pieces in files, joined as they come** | **6.6 min (−23%)** | **36.9 min** | **54979d4c** |

chr20 of the 28.9x kit (2049 bins, ~40 on chr20): one markdup 9.6–10.6 s, per bin 4.5 s, the same records and the same
725,765 duplicates, with the halo and without it.

## Verdict
Go: the same records on the whole genome, the sort step 23% shorter.

## Do not retry because
- One packer (`view`, or markdup) over all bins: its single thread is the step's limit (9.5 / 8.5 min).
- Sorted bins held until the reader takes them in order: they keep the other sorts from starting (4 at once only 41%).

## Next
4 sorts at once is the step's cap now (`SortBins.Layout.mostAtOnce`, from 15 December when markdup was the limit): try
6–8 on the 24 GB M5 (the tools' memory peak is 11.1 GB).
