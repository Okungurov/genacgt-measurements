# minibwa on the Mac's GPU (Metal), George's experiment, on the M5 Pro (2026-12-21)

**Status:** Open — the SAM is the same; CPU drops a lot, wall time on 1M pairs barely moves. Needs a long run before any switch.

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

## Verdict
Open. On the M5 Pro, unlike George's M4 Pro on GRCh38, **the seed extension wins** (CPU −18 to −40%, wall −10%), and
Nebula's reads (the ones that cost the most CPU, task #31) gain most. Doing both at once loses wall time on both kits
(+2–4%), and rescue alone gains least on Nebula. 1M pairs is only 4–7 s of mapping, so wall here is within the start
and tail of each run; CPU is the reliable number.

## Do not retry because
—

## Next
A whole build's aligning (or 10M+ pairs) with `extd2` and `rescue` against CPU on the M5, watching wall and memory with
the app's other steps; then one control on the M1 (16 GB), where the +1–3 GB may cost more than it saves.
In the app this needs samtools-rs#10 in a release (`SAMTOOLS_RS_ACCEL=gpu-extd2`, `gpu-rescue`).
