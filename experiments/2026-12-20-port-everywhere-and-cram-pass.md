# The port on every command, the CRAM in the build's pass, and the port's accelerations (2026-12-20)

**Status:** Go (the same records, less memory, CRAM ~3 min cheaper); the sort step's wall is the structure's, not the tool's

## Setup
M5 Pro (18 cores, 24 GB), test copy, Sequencing.com 27.5x FASTQ → GRCh38, samtools-rs 0.1.7.
A: app build 202612200421, the port on every samtools/bcftools command (3891ffa). B: the same with Build BAM's "Also write the
CRAM archive" (markdup `--rs-also-output`). Compared with the 0.1.7 build whose sort and markdup were the stock samtools (19 Dec, 37.8 min).
Accelerations: chr20 of the 28.9x kit, port samtools with and without `SAMTOOLS_RS_ACCEL=all`, two rounds.

## Numbers
| build | aligning | sort + markdup | whole | tools' memory peak | records MD5 |
|---|---:|---:|---:|---:|---|
| 0.1.7, sort/markdup stock (19 Dec) | 29.5 min | 8.3 min (3.8 cores) | 37.8 min | 12.8 GB | 54979d4c |
| A: port everywhere | 30.0 min | 8.5 min (3.6 cores) | 38.5 min | **10.5 GB** | 54979d4c |
| B: A + CRAM in the pass | 30.1 min | 9.8 min (5.5 cores) | 39.9 min | 10.2 GB | 54979d4c |

The CRAM in the pass costs +1.3 min of the sort step; made afterwards (chr20: view → CRAM 2.8 s against +0.8 s in the pass)
it would be about 4 min, so about 3 min saved. (B's follow-up CRAM check did not start: the run's list of files was removed
before the follow-up ran; fixed in 47b2658.)

Accelerations on chr20 (CPU without → with, wall the same in every case, output the same):
markdup 21.9 → 19.8 s (−10%), sort -u -@2 26.4 → 25.7 s, sort -@8 43–48 → 42–43 s, view -c 5.3 → 3.8 s (−28%).
On every port command since 47b2658.

## Verdict
Go: the port on every command gives the same records with 2.3 GB less memory; time the same within noise. The sort step
runs on 3.6–5.5 cores: markdup reads the sorted stream in order on one thread, so a faster samtools does not shorten it.

## Do not retry because
Expecting the port's sort/markdup to shorten the step: the step's limit is its shape (one markdup over the whole stream).

## Next
markdup per bin side by side (tried 15 Dec, section 25b of PERFORMANCE.md: ~5% faster, 1 record of 694 M differed: a
soft-clipped duplicate falling in the next bin).
