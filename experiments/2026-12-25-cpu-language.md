# Which language for a Smith-Waterman kernel on ARM (25 December 2026)

**Status:** No-Go for a change of language or for SME2; NEON stays

## Goal
Get the most out of the Mac's CPU before the GPU is compared with it, and choose the language of a tool of our own.

## Hypothesis
Languages that hand NEON intrinsics to LLVM come out equal. SME2's 512-bit vectors might beat NEON's 128 bits.

## Setup
M5 Pro (6 fast and 12 performance cores, 24 GB), 25 December. One inner loop, dual-affine gaps along anti-diagonals (2 / -8,
min(12 + 2k, 23 + k)), 16 pairs side by side (64 with SME), 8-bit differences, 16-bit scores and the place of the best one;
101 cells a row, everything in the first-level cache. Apple clang 21, rustc 1.100.1, swiftc of the same Xcode. 17 rounds, the
first dropped, the order turned every round, median. Code: `applegpu-bio-bench`, `experiments/cpu-language`.

## Numbers

| version | 1 thread, GCUPS | 18 threads, GCUPS |
|---|---|---|
| C++, NEON intrinsics | 8.8 | 118 |
| Rust, NEON intrinsics | 8.8 | 119 |
| C++, SME2 (streaming vectors, 512 bits) | 7.4 | 26 |
| Swift, `SIMD16` types | 0.8 | 10.6 |

All four gave the same answers (checksum over scores and places, 3,000 rows). A second run: 118, 114, 26 and 10.5.

## Verdict
C++ and Rust are equal. SME2 loses: a cluster of cores shares one unit, so more threads hardly help, and the M1 has none.
Swift's portable SIMD types have no saturating subtraction and lose by eleven times. The inner loop runs near the limit of the
core's vector units: about 30 vector operations for 16 cells in about 8 cycles. What is left to gain is fewer operations a cell,
not another language. The bench stays C++ (ksw2 and bwa-mem3 are C and C++); a tool of our own can be Rust like samtools-rs at
no cost in speed.

## Do not retry because
- Plain SVE does not exist on Apple silicon, only inside streaming mode: `-march=armv9-a` builds a program that dies with an
  illegal instruction. `-march=armv8.7-a+sme2` works.
- SME2 for 8-bit minimum, maximum and saturating arithmetic: 26 against 118 GCUPS.

## Next
SME2's instructions on groups of four registers were not tried: they have no saturating subtraction either. A chip with an SME
unit per core would change the verdict.
