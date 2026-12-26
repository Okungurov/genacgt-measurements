# Where minibwa's Smith-Waterman time goes, and cheap ways to cut it (2026-12-19)

> **Correction, 26 December 2026.** In `labs-reads-1M-pairs` tellmeGen and Nebula are not a sample of the genome but one piece of it,
> **chromosome 20, 30 to 45 Mb**, with the hard reads beside the centromere. Their shares (43% and 53%) are too high for those labs: over the whole genome Smith-Waterman is 40% and 44%.
> Sequencing.com's set is spread over the genome, but a fifth of it does not map at all (0.5% in the kit used since), so its 39% is too low: 45%.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** No-Go for the cheap ways (compiler flags, the NEON layer); what is left is a project of its own

## Goal
The T2T fast-path No-Go (same day) showed the aligning time is in the hard reads' Smith-Waterman. Find out which kernel,
and whether it can be made faster with the BAM record for record the same.

## Setup
M5 Pro (18 cores, 24 GB). minibwa r429 (commit 18bd00a, the app's), built as `scripts/bundle_binaries.sh` builds it
(`make omp=0`, `-O3`, deployment target 26.0). GRCh38 no-alt. Data home `labs-reads-1M-pairs`: 1M pairs each of
Sequencing.com, tellmeGen and Nebula. `minibwa map -t 16 -Y -K 50m`; CPU by function with macOS `sample` (2 s, busy samples).

## Numbers
Where the CPU goes (share of busy samples; threads waiting 18–19% of all, mostly the index loading at the start):

| lab | Smith-Waterman | `ksw_extd2_sse` | `ksw_ll_u8` | FM-index (sa, rank, smem) |
|---|---:|---:|---:|---:|
| Sequencing.com | 39% | 20% | 15% | 36% |
| tellmeGen | 43% | 34% | 8% | 35% |
| Nebula | 53% | 45% | 6% | 27% |

Compiler flags (Sequencing.com 1M pairs, two rounds each; records compared by MD5 of the SAM body):

| build | wall | CPU | records |
|---|---:|---:|---|
| the app's (`-O3`) | 5.06–5.37 s | 67.7–68.0 s | f24eec80 |
| `-O3 -mcpu=apple-m4` | 5.05–5.25 s | 67.7–67.8 s | the same |
| `-O3 -flto` | 5.06–5.22 s | 67.7–67.8 s | the same |

The SSE kernels reach NEON through minibwa's own `s2n-lite.h`, 59 lines: every operation the inner loop uses (and, or,
andnot, cmpgt, max, sub, blendv as a shift and a bit-select) is one or two NEON instructions; there is no movemask or other
costly emulation in `ksw_extd2`.

## Verdict
No-Go for the cheap ways: the compiler flags change nothing (under 1%), and the NEON layer is already as good as native
code at the same 128-bit width. Smith-Waterman is 39–53% of the aligner's CPU, `ksw_extd2` alone 20–45%, so a real gain
needs more lanes or another machine for it.

## Do not retry because
- `-mcpu=apple-m4`, `-flto`: 67.7 s CPU against 67.7–68.0.
- A hand NEON rewrite of `ksw_extd2` at 128 bits: the SSE layer already maps one to one.

## Next
Each is a project, to weigh against what it brings (a 1.3x faster `ksw_extd2` is about 7–14% of the aligning):
- a Metal (GPU) batch of the extensions (many reads at once), with the same scores, so the same records;
- SME's streaming SVE on M4/M5 (512-bit, 64 lanes of int8): the M1 has no SME, so the app would keep two paths;
- reading lh3's newer ksw2 variants (if minibwa's upstream moves to them).
