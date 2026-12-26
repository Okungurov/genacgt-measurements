# samtools-rs 0.1.8 and minibwa with fixmate inside it (2026-12-20)

> **Correction, 26 December 2026.** In `labs-reads-1M-pairs` Nebula is not a sample of the genome but one piece of it,
> **chromosome 20, 30 to 45 Mb**, with the hard reads beside the centromere. Same output stays proven; its seconds describe that piece of the genome only. The whole build is not touched by this.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** Go — in GenACGT's main (844190e, 7bca278)

## Setup
M5 Pro (18 cores, 24 GB). Release archive `samtools-rs-0.1.8-macos-arm64.tar.gz`, SHA-256 checked, minimum macOS 26.0.
`samtools_rs_all.zsh` (every command the app runs, against the C tools); `minibwa map -t 16 -Y -K 50m` on 1M pairs
(Sequencing.com, Nebula), 0.1.7 against 0.1.8, and `map | samtools fixmate -m -u - -` against
`map --rs-fixmate --rs-output-fmt bam,level=0`; a whole build in the app (test copy, Sequencing.com 27.5x FASTQ → GRCh38).

## Numbers
- Commands: **39 of 39 the same**; CRAM flagstat 6.9 s (0.1.7 8.1, samtools 6.9), the rest as 0.1.7.
- minibwa map 0.1.8: the same SAM as 0.1.7, the same speed (Sequencing.com 51.1 s CPU against 51.3; Nebula 93.4 / 92.2).
- `--rs-fixmate`: the same records as the chain; wall 4.09 / 4.15 s and 6.77 / 6.83 s (about −1%), CPU the same.
- Whole build, 0.1.8 + fused fixmate + markdup per bin: **36.4 min** (aligning 29.8, sort and markdup 6.7), the tools'
  memory peak 11.3 GB, swap +0.00, **records 54979d4c (the same)**.

| whole build, M5 Pro | min |
|---|---:|
| stock tools (17 Dec) | 49.7 |
| samtools-rs 0.1.7, markdup stock (19 Dec) | 37.8 |
| 0.1.7 everywhere + markdup per bin (20 Dec) | 36.9 |
| 0.1.8 + fused fixmate + markdup per bin (20 Dec) | **36.4** |

## Verdict
Go. isAppBuild learnt the fused minibwa's @PG (and samtools-rs' fixmate path, which it had not known since the port ran
every command).
