# Aligning cost per lab (B6, desk, 21 Dec 2026) — from data/matrix.csv, best "done" run per Mac+lab+kind, align minutes per 1x coverage

M5 Pro, minibwa (C or port):
| lab | kind | cov | align min | min/x |
|---|---|---|---|---|
| Biocampus | fastq | 74.0 | 55.1 | 0.74 |
| Sequencing (Nov) | fastq | 48.0 | 38.3 | 0.80 |
| Dante | fastq | 34.8 | 30.0 | 0.86 |
| WeGene | cram | 25.8 | 23.3 | 0.90 |
| Nebula | fastq / cram | 35.1 / 35.4 | 31.7 / 32.0 | 0.90 |
| tellmeGen | cram | 38.6 | 37.3 | 0.97 |
| Sequencing.com | fastq | 27.5 | 29.5 | 1.07 |
| Dante / Sequencing / tellmeGen | old-path cram/bam (Nov–Dec 10) | ~30–38 | 34–50 | 1.15–1.34 |

M1 Pro: Sequencing.com 27.5x 88.2 min = 3.21 min/x (3.0x the M5).

Reading: on the current path every lab aligns at 0.74–1.07 min per x on the M5 — the lab hardly matters; coverage does. Lab BAM/CRAM sources on the old path cost 1.15–1.34 (unpack), the parts/bins path brought them to 0.90–0.97. Sequencing.com is the dearest per x (1.07): worth one look at its reads (length/duplicates) when B2's streamed path is measured. Estimate for a new kit: align ≈ 0.9 min × coverage on the M5, ≈ 3.2 min × coverage on the M1. Excluded: tellmeGen 2026-11-17 bwaMem 0.21 (partial), 1–2.5x kits (fixed costs dominate).

## Correction (21 Dec 2026, evening): per gigabase, not per x

Minutes per x mislead where a kit's reads give less coverage per gigabase. The Sequencing.com 27.5x kit is 154.3 Gbp
(R1+R2 72 GB gz; the speed book's rows of 6 Dec give 154.3 Gbp with 27.5x and 28.9x): 27.5x × 3.1 Gb ≈ 85 Gbp useful,
so about 45% of its bases do not add coverage (duplicates, unmapped, overlap). Per gigabase it is not the dearest:

M5 Pro, best done run per lab+kind, align min per Gbp (rows with gigabases; ≥ 20 Gbp):
| lab | kind | Gbp | align min | min/Gbp | generation |
|---|---|---|---|---|---|
| Sequencing.com | fastq | 154.3 | 29.5 | 0.19 | port 0.1.7 + bins (19 Dec, test run; Gbp from the speed book) |
| Biocampus | fastq | 229.3 | 55.1 | 0.24 | C + sort (16 Nov) |
| Dante | fastq | 124.0 | 30.0 | 0.24 | C + bins |
| Sequencing.com | fastq | 154.3 | 38.3 | 0.25 | C + sort (6 Dec) |
| WeGene | fastq | 93.0 | 24.3 | 0.26 | C + sort |
| tellmeGen | fastq | 126.6 | 35.0 | 0.28 | C + sort |
| Nebula | fastq | 110.9 | 31.7 | 0.29 | C + sort |
| Dante | cram / bam | 103.5 / 103.8 | 34.0 / 37.0 | 0.33 / 0.36 | old path (Nov) |
| tellmeGen | bam | 138.3 | 50.5 | 0.37 | old path (11 Dec) |
| Sequencing.com | cram | 113.8 | 47.3 | 0.42 | old path (10 Dec) |

M1 Pro: 0.58 min/Gbp (30 Gbp kit, port + bins).

Reading: the aligning costs 0.19–0.29 min per Gbp of reads on the M5 whatever the lab; the old BAM/CRAM path cost
0.33–0.42 (unpack). Coverage alone is the wrong predictor for the build time: a kit with many duplicates (Sequencing.com)
takes longer than its x says. The app's estimate already goes by gigabases (`SpeedBook`, `SpeedRun.Facts`), so nothing to
change there. Gap: the test runs since 17 Dec record coverage but not gigabases in the matrix: full_runs_testapp.zsh should
write the kit's Gbp (from the source's counted reads) so per-Gbp rows exist for Nebula/WeGene/tellmeGen CRAM on the new path.

New path since 17 Dec (matrix with gigabases from the speed book, unpack + align per Gbp, M5): Sequencing.com FASTQ 0.19;
Nebula CRAM 0.32 (A5b, port GPU, parts) to 0.39 (cmb). A lab CRAM still costs 1.7–2× a FASTQ per gigabase: that gap is
what B2 (parts streamed, no FASTQ on disk) works on. WeGene and tellmeGen test runs have no speed-book twin, so no Gbp yet.
