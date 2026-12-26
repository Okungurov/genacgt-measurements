# minibwa on the Mac's GPU (Metal), George's experiment, on the M5 Pro (2026-12-21)

> **Correction, 26 December 2026.** In `labs-reads-1M-pairs` Nebula is not a sample of the genome but one piece of it,
> **chromosome 20, 30 to 45 Mb**, with the hard reads beside the centromere. Same output stays proven; its seconds in the 1M-pair tables describe that piece of the genome only (about 1.9 times
> the CPU of a pair drawn from the whole kit). The 100M-pair run and the whole build are not touched by this.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** No-Go for now (whole build −3.5% for +5 GB; one run each) — the SAM is the same everywhere. M5 Pro: the seed extension on the GPU is −23% wall on 100M pairs. M1 Pro: it loses (up to 2.5× slower); mate rescue alone is neutral there.

## Goal
George (gecube) put minibwa's mate rescue (`ksw_ll_u8`) and seed extension (`ksw_extd2`) on the GPU
(Okungurov/GenACGT#31, gecube/samtools-rs#10) and asked how an M5 Pro does, since its GPU-to-CPU ratio differs from his M4 Pro.

## Setup
M5 Pro (Mac17,8, 18 cores, 24 GB), macOS 27.3. C minibwa, gecube/minibwa branch `apple-gpu` at 3fd0ce2, built with `make`
(0.7-r429). The same binary in every mode, so CPU is the baseline (`MB_GPU` unset); `rescue` = `MB_GPU=1`,
`extd2` = `MB_GPU_EXTD2=1`, `both` = the two. `minibwa map -t 16 -Y -K 50m`, GRCh38.d1.vd1 index, 1M real pairs
(Sequencing.com 27.5x FASTQ; Nebula 35.4x CRAM reads), index and reads copied to the internal disk, a warm-up run first,
the modes in turn, two rounds. Nothing else heavy running; swap 0.9 GB before and after (no growth).
`/usr/bin/time -l`; md5 of the SAM without @PG.

## Numbers
Wall s / CPU s / peak RSS GB, rounds 1 and 2:

| mode | Sequencing.com | Nebula |
|---|---|---|
| CPU | 5.39, 4.21 / 55.6, 52.6 / 7.6 | 6.60, 6.60 / 89.9, 89.9 / 7.6 |
| rescue | 4.66, 3.93 / 48.2, 46.8 / 8.1 | 6.34, 6.37 / 84.6, 84.7 / 8.0 |
| extd2 | 4.87, 3.78 / 45.8, 43.0 / 8.8 | 5.81, 6.03 / 52.9, 54.6 / 10.4–10.7 |
| both | 4.41, 4.29 / 37.4, 36.4 / 9.2 | 6.88, 6.86 / 47.7, 47.2 / 10.5–10.6 |

- **Output:** the same SAM in all modes (Sequencing.com 707c9d4a, Nebula ebc1c6b4).
- **CPU against CPU mode:** Sequencing.com rescue −12%, extd2 −18%, both −33%; Nebula rescue −6%, extd2 −40%, both −47%.
- **Wall (Nebula, steady):** rescue −4%, extd2 −10%, both +4%. Sequencing.com's wall varied by a second between rounds
  (round 1 still warming), so only round 2 counts: rescue −7%, extd2 −10%, both +2%.
- **Memory:** rescue +0.5 GB, extd2 +1.2 GB (Sequencing.com) to +3 GB (Nebula), both +1.5–3 GB.
- The app's minibwa (samtools-rs 0.1.8, 20 Dec) on the same pairs: 51.1 s CPU (Sequencing.com), 93.4 s (Nebula), so the
  fork's CPU mode is a fair stand-in.

## Long run, M5 Pro (100M pairs)
Sequencing.com 100M pairs (a third of the 27.5x kit), same binary and index, `-t 16`, one run per mode in the order below,
reads on the internal disk, no swap growth (0.90 GB all through). SAM md5 196bcffd in every mode.

| mode | wall s | CPU s | peak GB |
|---|---:|---:|---:|
| CPU | 335 | 5302 | 7.7 |
| extd2 | **257 (−23%)** | 4175 (−21%) | 9.2 |
| rescue | 286 (−15%) | 4625 (−13%) | 8.5 |
| both | 306 (−9%) | 3427 (−35%) | 9.7 |

## Short run, M1 Pro (16 GB)
MacBookPro18,1, 10 cores, `-t 8`, same binary (built there), same index and 1M pairs, same order, two rounds; round 2:

| mode | Sequencing.com wall / CPU | Nebula wall / CPU | peak GB |
|---|---|---|---:|
| CPU | 15.1 / 94 | 19.8 / 138 | 7.5 |
| rescue | 15.1 / 85 | 19.3 / 131 | 7.9 |
| extd2 | **21.0** / 87 | **49.8** / 173 | 8.4–9.1 |
| both | 20.4 / 86 | 36.7 / 179 | 9.0 |

The same SAMs as on the M5. Swap rose from 0 to 0.3 GB in round 1's Nebula extd2 run. A long run on the M1 was started
and stopped on the person's word (short test only).

## Whole build, M5 Pro (the app, test copy)
Sequencing.com 27.5x FASTQ → GRCh38, C minibwa `apple-gpu` as the app's minibwa (GENACGT_BIN_DIR copy), samtools-rs 0.1.8
for every other command, markdup per bin; builds 202612210741 (gpu) and 202612211040 (no GPU; only the LA changed).

| | whole build | minibwa running | tools' peak | avg CPU |
|---|---:|---:|---:|---:|
| `MB_GPU_EXTD2=1` | **35.9 min** | 31.1 min | 13.4 GB | 1169% |
| no GPU | 37.2 min | 32.2 min | 8.3 GB | 1389% |

Records 54979d4c in both. Nebula 35.4x CRAM with the GPU: 49.3 min (its baseline not run). In the build the extension
saves ~3.5% wall and ~16% CPU for +5 GB: minibwa shares the cores with fixmate, the bins and FASTQ decompression.

## Whole build, Nebula 35.4x CRAM (realigned in parts on disk), M5 Pro
| | whole build | minibwa running | tools' peak | avg CPU |
|---|---:|---:|---:|---:|
| `MB_GPU_EXTD2=1` | 49.3 min | 38.7 min | 12.7 GB | 853% |
| no GPU | **46.7 min** | 36.1 min | 10.9 GB | 1111% |

Records 8823c6ad in both. The GPU **loses** 2.6 min (+5.6%) on the kit whose reads gain most in isolation (Nebula: 45% of
minibwa's CPU in the seed extension). With GPU + `-t 22` on Sequencing.com: 36.4 min (vs 35.9 at -t 18, 37.2 no GPU): the
idle cores are not a thread-count limit. Next: the B5 path (parts streamed into one aligner, unpackers beside it) ± GPU.

## Verdict
Open. On the M5 Pro, unlike George's M4 Pro on GRCh38, **the seed extension wins**: −23% wall on 100M pairs, and on
1M pairs Nebula's reads (the ones that cost the most CPU, task #31) gain most CPU. Both at once saves most CPU but less
wall than either alone. On the M1 Pro (16 GB) the extension loses badly and rescue is about neutral. So a
switch would have to be per Mac (by GPU, not memory alone), and the M5's numbers are from one run per mode.

## Do not retry because
—

## Next
A whole build in the app with `gpu-extd2` on the M5 once samtools-rs#10 is released (wall, memory, records the same).
In the app this needs samtools-rs#10 in a release (`SAMTOOLS_RS_ACCEL=gpu-extd2`, `gpu-rescue`).

## A4, 21 Dec 2026 14:40 — Nebula 35.4x CRAM, M5 Pro, build 202612211423 (8c2194c), test copy
- nebula:cmb (C minibwa apple-gpu 3fd0ce2, GPU off; samtools-rs 0.1.8 all): **46.83 min**, records MD5 8823c6ad = baseline ✔; tools peak 11.2 GB, swap max 0.9 GB.
- Asked for: B5 streamed parts (`-build.streamParts YES`) + CRAM in the build (`-build.alsoCRAM YES`). **Neither ran** — two app bugs: (1) the argument arrives as the string "YES", `object(forKey:) as? Bool` read it as unset → old 6-parts-on-disk path; (2) 0.1.8's `--version` says `Extensions: markdup sort --rs-also-output`, the app looked for `markdup --rs-also-output` → "can't write CRAM". Both fixed in build 202612211548. So 46.83 is the old path again (46.7 before): reproducible.
- nebula:gpu stopped by choice (same old path, repeat of 49.3). The new path + CRAM are measured in A5.

## A5a, 21 Dec 2026 16:05 — Nebula 35.4x CRAM, M5 Pro, build 202612211548, samtools-rs 0.1.9 (port minibwa, CPU), B5 streamed parts + CRAM in the build
- Build GRCh38: **37.68 min** (old parts path 46.83 → **−19.5%**). CRAM written in the build ✔ (B1 now runs).
- Records MD5 37d69804 ≠ 8823c6ad. flagstat: primary 740,007,234 = same (no read lost); supplementary 3,788,824 vs 3,869,469 (−80,645), properly paired 95.95% vs 95.99%, mate on another chr 15,596,728 vs 15,763,702, duplicates 11,253,529 vs 11,273,549. Reading: the streamed path feeds minibwa the parts interleaved (fqmerge), so its batches and per-batch insert-size estimate (mb_pestat) differ → slightly different pairing; not the same output as the parts path. Decision pending (the person).
- The follow-up "Check CRAM against BAM" failed at once: samtools-rs 0.1.9 flagstat refuses `--input-fmt-option` → fixed in build 202612211724 (view -T | flagstat -). CRAM size not collected (script looked for a CRAM newer than the monitor file; fixed).
- nebula:portgpu not run (stopped by choice, next session).

## A5b, 21 Dec 2026 18:13 — Nebula 35.4x CRAM, M5 Pro (24 GB), build 202612211737, samtools-rs 0.1.9 minibwa `gpu-extd2`, old parts path + CRAM in the build
- Build GRCh38: **39.4 min**. Correction, 22 Dec 2026: the 46.7 min this was first set against (−15.6%) was the C minibwa with its GPU off (samtools-rs 0.1.8, no CRAM written), not the port on the CPU. Against the port on the CPU, same parts path and CRAM (A5d, 0.2.0: 41.77 min), the GPU is about **−6%**: another samtools-rs version, one run each, so still to be confirmed (streamed parts with and without the GPU, same version, night of 23 Dec). Records MD5 **8823c6ad = baseline ✔** (the GPU does not change the output).
- flagstat: 743,876,703 total, 740,007,234 primary, 3,869,469 supplementary (= baseline). BAM 90,381,123,168 B, CRAM 53,922,139,879 B.
- Peak: tools 13.1 GB (minibwa 10.5 GB RSS, sort 7.2 GB), swap max 1.06 GB, CPU max 1687%.
- CRAM-vs-BAM check (the app's follow-up): succeeded (4.34 min, flagstat counts equal). The script's whole-record pass (paused 19:36 for noise, resumed 22 Dec 03:00): `samtools view -T` of the CRAM → MD5 **4a3ee8b9 ≠ BAM's 8823c6ad**. Counts match, so likely the record text (MD/NM regenerated by CRAM decode, aux tag order), not lost reads; not proven — the CRAM was removed by the test cleanup. To check on the next CRAM run: diff a few records of BAM vs CRAM before cleanup.
- First try 17:35 failed before the build: the person's real GenACGT was opened during staging, the test copy made no store. Rule: the real app stays closed during a test run.
- Contrast: with 0.1.8 C minibwa `MB_GPU_EXTD2=1` the GPU lost (+5.6%); with 0.1.9's port + `gpu-extd2` it wins on the M5. The M1 control run is still to do.

## B2 side check, 21 Dec 2026 17:54 — minibwa per part side by side (chr20:1-18M of the same CRAM, 4.47M reads)
- Two gz files, -t 18: 6.3 s, RSS 6.76 GB; one interleaved stream, --mmap: 5.5 s, RSS 6.73 GB; **same SAM** (b5188f24).
- 4 × minibwa --mmap -t 4 at once: swap to 10 GB, still running after 18 min → killed. **Do not retry because**: on 24 GB, minibwa's ~6.7 GB each does not share under --mmap; aligners per part run one after another.

## A5c, 22 Dec 2026 03:02 — Nebula 35.4x CRAM, M5 Pro, build 202612212247, samtools-rs 0.1.9 (RS_PORT) CPU, parts streamed one after another (B2 v2) + CRAM
- Staging the 50 GB CRAM from the external disk: 03:02–04:06 (64 min). Build started 04:07, **failed 04:44 (37.27 min)** at the CRAM's last step: `samtools cat: CRAM input is not supported by this port`.
- Why: the app now bundles samtools-rs 0.2.0, whose `cat` joins CRAM, and sends `cat` to the port (`SamtoolsRS.runnable`); the test put 0.1.9's binaries in place, and 0.1.9 has no CRAM cat. Not a B2 fault: the BAM (90.56 GB) was written; its records were not collected (removed with the failed run).
- **Do not retry because**: RS_PORT older than the app's port breaks any step that relies on the newer port (here CRAM cat). Test the app's own port, or the newer one.
- Next: A5c2 (0.2.0, streamed parts) then A5d (0.2.0, parts path = baseline for 0.2.0), records must be equal.

## A5c2, 22 Dec 2026 05:52 — Nebula 35.4x CRAM, M5 Pro (24 GB), build 202612212247, samtools-rs 0.2.0 (the app's own) CPU, parts streamed one after another (B2 v2) + CRAM
- Staging the CRAM: 04:48–05:51 (63 min, external disk). Build GRCh38 **37.90 min** (incl. writing the CRAM); then "Check CRAM against BAM" ✔ 4.37 min.
- flagstat **identical** to the baseline (A5b / 8823c6ad run): 743,876,703 total, 3,869,469 supplementary, 95.99% properly paired.
- Records MD5 **28f388d7 ≠ 8823c6ad** — but the baseline is 0.1.9 on the parts path. Not comparable yet: A5d (0.2.0, parts path) tells whether 0.2.0 itself changes records. Time vs 46.7 (0.1.9 parts path) also waits for A5d.
- CRAM vs BAM records explained (chr1:1,000,000–1,001,000, 163 reads): columns 1–11 identical; CRAM decode adds an `MD` tag and reorders tags (BAM `RG NM AS md MQ MC ms` → CRAM `AS md MQ MC ms MD NM RG`). So A5b's whole-record CRAM MD5 4a3ee8b9 ≠ BAM is tag text, not data. A CRAM check by records must compare columns 1–11 + sorted tags without MD (or `--no-PG`-style normalisation), not raw `view | md5`.
- Paused at the person's word (noise) before A5d.

## A5d, 22 Dec 2026 07:43 — Nebula 35.4x CRAM, M5 Pro, build 202612212247, samtools-rs 0.2.0 CPU, parts path (baseline for 0.2.0) + CRAM
- Build GRCh38 **41.77 min** (incl. CRAM). Records MD5 **8823c6ad = the 0.1.9 baseline** → 0.2.0 does not change the records. flagstat identical.
- So **A5c2 (streamed parts, B2 v2) vs A5d (parts path), same tools: 37.90 vs 41.77 min = −9.3%**.
- A5c2's BAM records 28f388d7 ≠ 8823c6ad, but its CRAM's records (4a3ee8b9) equal A5b's CRAM made from an 8823c6ad BAM → the reads, positions, flags, CIGAR, sequence and qualities are the same; the BAMs differ only in tag text that CRAM rewrites (tag order or a tag CRAM regenerates: MD/NM). Which tag: to check on a small region before B2 v2 becomes the default.
- Lesson: `view | tee >(cut -f1-11 | md5) | md5` made the BAM's pass 97 min instead of ~20 (cut single-threaded on 744M lines) — reverted.
