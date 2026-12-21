# Aligning cost per lab (B6, desk, 21 Dec 2026) — from data/matrix.csv, best "done" run per Mac+lab+kind, align minutes per 1x coverage

M5 Pro, minibwa (C or port):
| lab | kind | cov | align min | min/x |
|---|---|---|---|---|
| Biocampus | fastq | 74.0 | 55.1 | 0.74 |
| Sequencing (Nov) | fastq | 48.0 | 38.3 | 0.80 |
| Dante | fastq | 34.8 | 30.0 | 0.86 |
| Wegen | cram | 25.8 | 23.3 | 0.90 |
| Nebula | fastq / cram | 35.1 / 35.4 | 31.7 / 32.0 | 0.90 |
| tellmeGen | cram | 38.6 | 37.3 | 0.97 |
| Sequencing.com | fastq | 27.5 | 29.5 | 1.07 |
| Dante / Sequencing / tellmeGen | old-path cram/bam (Nov–Dec 10) | ~30–38 | 34–50 | 1.15–1.34 |

M1 Pro: Sequencing.com 27.5x 88.2 min = 3.21 min/x (3.0x the M5).

Reading: on the current path every lab aligns at 0.74–1.07 min per x on the M5 — the lab hardly matters; coverage does. Lab BAM/CRAM sources on the old path cost 1.15–1.34 (unpack), the parts/bins path brought them to 0.90–0.97. Sequencing.com is the dearest per x (1.07): worth one look at its reads (length/duplicates) when B2's streamed path is measured. Estimate for a new kit: align ≈ 0.9 min × coverage on the M5, ≈ 3.2 min × coverage on the M1. Excluded: tellmeGen 2026-11-17 bwaMem 0.21 (partial), 1–2.5x kits (fixed costs dominate).
