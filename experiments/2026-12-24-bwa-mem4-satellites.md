# bwa-mem4 on T2T-CHM13: narrow bands for the satellite windows of the mate rescue

**Goal.** bwa mem's records on T2T sooner. On T2T 30% of the mate-rescue windows (29,744 of 98,401, NovaSeq) share over 1000 5-mers with the mate;
bwa-mem4's filter gives up on them and runs the window whole: 93% of the band kernel's cells, 21% of the CPU time.

**Idea.** Most of these mates match one diagonal nearly end to end. The score F of the best diagonal is a floor; V(d) = the best sum over disjoint
segments of diagonal d of (score - 6), at least 0. An alignment on diagonals x..y scores at most 6 + sum V - (y - x), and y - x <= n - F - 6. The
diagonals of the intervals that reach F hold every alignment scoring F or more: score, te and qe come out exact. Blocks of ten bases matched whole,
counted for 128 diagonals at once, tell which diagonals need V at all.

**Setup.** M5 Pro, 18 threads, 4M pairs a lab, bwa-mem4 4.5.0 with GenACGT's changes, before against after, turn and turn about, two rounds.

| reads | reference | wall before, s | wall after, s | instructions |
|---|---|---|---|---|
| NovaSeq (HG002) | T2T | 34.17, 32.85 | 31.04, 30.54 | -8.3% |
| Sequencing.com | T2T | 23.89, 24.21 | 22.67, 22.60 | -8.2% |
| NovaSeq (HG002) | GRCh38 | 29.11, 28.35 | 28.66 | +0.8% |
| Sequencing.com | GRCh38 | 21.33, 21.49 | 21.25 | -0.1% |

**Output.** The SAM is the same byte for byte on all four; score, te and qe equal ksw_align2's on 181,520 dumped jobs and 12,000 made ones.

**Verdict: Go.**

**Do not retry because:** a floor under two thirds of the mate's length saves 6 to 12% of the cells left, under 1% of the CPU, for more work per window;
raising the 5-mer gate only adds instructions (0.393 -> 0.448 T at a gate of 60,000); a denser suffix-array sample is slower (4) or no faster (8).

**Next.** The whole T2T build is measured: `2026-12-25-bwa-mem4-t2t-build.md`. The windows under two thirds are 60% of the cells left.
