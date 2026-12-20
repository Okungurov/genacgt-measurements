# How many bins sort at once, and how they are let in (2026-12-20)

**Status:** Go — an even small share each, as many at once as the cores take two threads each, biggest first (bd4c5e7).
One attempt failed (memory by each bin's size) and is kept here with its numbers.

## Setup
M5 Pro (18 cores, 24 GB), test copy, Sequencing.com 27.5x FASTQ → GRCh38, samtools-rs 0.1.8 everywhere, minibwa
`--rs-fixmate`, markdup per bin (pieces joined as they come). Per-process CPU and memory sampled every 2 s. The number at
once set with `GENACGT_SORTS_AT_ONCE` for the first three rows.

## Numbers (records MD5 54979d4c in every row)
| rule | sort step | whole build | tools' memory peak | swap | sorts working at once |
|---|---:|---:|---:|---:|---|
| 4 at once (as shipped until today) | 6.7 min | 36.4 min | 11.3 GB | 0 | 4 at the cap 54% of the time |
| 6 at once | 5.4 min | 35.2 min | 10.5 GB | 0 | 6 at the cap 34% |
| 8 at once | 4.9 min | 34.6 min | 9.3 GB | 0 | 8 at the cap 22% |
| **failed: memory by each bin's size** (3.5 × its file, start when free memory holds it, cores as the only cap) | **9.7 min** | **39.5 min** | **16.2 GB** | **+0.17 GB** | mostly 1–3: each sort held 1.9 GB |
| **cores / 2 (9 on the M5), even share, biggest first** | **4.8 min** | **34.4 min** | **7.7 GB** | 0 | 9 at the cap 17% |

## Verdict
Go for "as many as the cores take two threads each, an even small share each": it scales with a bigger Mac (more cores,
more at once) and was the fastest here with the least memory. A 16 GB Mac keeps 2 at once (measured 15 December) until the
M1 control says otherwise.

## Do not retry because
- Memory by each bin's size: generous shares make fewer sorts fit; the sorts do not need 3.5 × their file (9.7 min, 16 GB).
- Biggest first alone did not remove the idle tail (no sort working 18% of the step): the tail is the join and the index,
  not the last bin.

## Next
The M1 control with the new cap; a CRAM written from the bins (task 30).
