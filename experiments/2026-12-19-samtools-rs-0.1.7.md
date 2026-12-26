# samtools-rs 0.1.7 against 0.1.6 (2026-12-19)

> **Correction, 26 December 2026.** In `labs-reads-1M-pairs` Nebula and tellmeGen are not a sample of the genome but one piece of it,
> **chromosome 20, 30 to 45 Mb**, with the hard reads beside the centromere. Same output stays proven; their seconds describe that piece of the genome only. The whole builds are not touched by this.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** Go — in GenACGT's main since 19 December 2026 (5f3a818); M1 control not run yet (the person's word: not now)

## Goal
Take George's 0.1.7 only if every command GenACGT runs still gives the C tools' output, and see what it changes in time.

## Setup
M5 Pro (18 cores, 24 GB). Release archive `samtools-rs-0.1.7-macos-arm64.tar.gz` (SHA-256 checked, minimum macOS 26.0).
- `tools/validate/samtools_rs_all.zsh` on data home `seqcom-cram-subsets` (every samtools/bcftools command the app runs).
- `tools/validate/gvcf_piece_rs.zsh` chr20:1-20 Mb of the 28.9x CRAM, 3 runs alternating, for 0.1.6 and 0.1.7.
- `minibwa map -t 16 -Y -K 50m`, GRCh38, 1M pairs each of Sequencing.com, tellmeGen, Nebula (`labs-reads-1M-pairs`), 0.1.6 and
  0.1.7 alternating, two rounds; SAM body compared by MD5.
- A whole build in the app (test copy, `full_runs_testapp.zsh seqcom`): Sequencing.com 27.5x FASTQ → GRCh38,
  generation minibwa-rs+samtools-rs+bins, app build 202612191920, compared with the same build on 0.1.6 (202612191634, 17:02).

## Numbers
Commands: **39 of 39 the same** as the C tools; times as 0.1.6 (one 52.6 s gVCF piece in the all-commands run was noise:
the alternating runs give 33.5 s wall / 34.1 s CPU for both versions; C bcftools 54.4 s).

minibwa map (same SAM as 0.1.6 and as the C minibwa in every run):

| lab | CPU 0.1.6 | CPU 0.1.7 | wall 0.1.6 → 0.1.7 | peak |
|---|---:|---:|---|---|
| Sequencing.com | 54.8–55.0 s | 51.3–51.4 s (−6.5%) | 4.45–4.64 → 4.21–4.47 s | 6.8 GB |
| tellmeGen | 58.6–58.8 s | 54.8 s (−6.6%) | 4.73–4.75 → 4.47–4.49 s | 6.8 GB |
| Nebula | 100.0–100.1 s | 92.6–92.8 s (−7.3%) | 7.35 → 6.86–6.87 s | 6.9 GB |

Whole build, M5 Pro:

| | 0.1.6 | 0.1.7 |
|---|---:|---:|
| aligning | 32.5 min | **29.5 min (−9%)**, 16.7 cores |
| sort + mark duplicates | 8.2 min | 8.3 min |
| whole | 40.7 min | **37.8 min (−7%)** |
| tools' memory peak | 12.7 GB | 12.8 GB |
| swap growth | −0.02 GB | −0.01 GB |
| records MD5 | 54979d4c | **54979d4c (the same)** |

## Verdict
Go: the same output everywhere, the aligning 9% shorter on a whole build (George's "about 9% less CPU work").

## Do not retry because
Nothing ruled out.

## Next
One control on the M1 Pro when the person asks. 0.1.7's markdup CRAM output with `--rs-also-output` (BAM and its CRAM in one
pass) is task 16; `--rs-fixmate` (PR #6) task 15.
