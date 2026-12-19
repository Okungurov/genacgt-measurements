# First build's time estimate by tool generation (2026-12-19)

**Status:** Go (M5); M1 control pending

## Goal
A first build should say at its start about how long it will really take. On 19 Dec a 40 min build said 73 min.

## Hypothesis
The speed book mixed generations: November's C-tools builds (0.6-0.8 min/Gbp) and today's samtools-rs + bins builds
(0.26 min/Gbp) were averaged. Recording each run's generation (`minibwa|minibwa-rs` + `samtools|samtools-rs` + `sort|bins`)
and estimating from the same generation first should bring the start estimate within 20%.

## Setup
M5 Pro (18 cores, 24 GB), app build 202612191634, test copy (GENACGT_DATABASE), generation minibwa-rs+samtools-rs+bins
(samtools-rs 0.1.6). Kit: Sequencing.com, FASTQ, 27.5x. `tools/validate/full_runs_testapp.zsh seqcom`.

## Numbers
| run | status | said in the first minute | real | align | sort+markdup | cores avg | tools RAM peak | swap growth | records md5 |
|---|---|---|---|---|---|---|---|---|---|
| 16:45 (before the fix's rerun was let finish) | interrupted after 6.8 min (bins) | ~40 min (seen by the person) | - | - | - | 15.8 | 7.4 GB | 0.0 | - |
| 17:02 | done | ~40 min (seen by the person) | **40.7 min** | 32.5 min | 8.2 min | 13.5 | 12.7 GB | -0.02 GB | 54979d4c (same as earlier builds of this generation) |
| earlier, mixed book | done | 73 min | ~40 min | | | | | | |

Compared with: the M5 rows of the same generation in data/matrix.csv (19 Dec, 40.8 min).

## Verdict
Go: estimating from runs of the same tool generation gives the right time at a build's start (~40 for 40.7).
The 16:45 run was stopped by hand; it is kept in the matrix as `interrupted` with no total, so it cannot pass for a speed.

## Do not retry because
A book that averages all generations together: it said 73 for 40 (+83%).

## Next
One control on the M1 Pro (16 GB): a whole build in the app on the build being checked.
