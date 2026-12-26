# Can a 30-second test on made-up reads say whether minibwa's GPU modes pay on a Mac?

> **Correction, 26 December 2026.** In `labs-reads-1M-pairs` Nebula is not a sample of the genome but one piece of it,
> **chromosome 20, 30 to 45 Mb**, with the hard reads beside the centromere. The line on real reads leans on it at its worst ends (+17%, 3x). The test on made-up reads is not touched by this.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** yes for the direction, once the reads are as hard as real ones · memory is not seen, it needs its own rule

**Date:** 22 Dec 2026 · **Macs:** M5 Pro (18 cores, 24 GB, `-t 18`), M1 Pro (10 cores, 16 GB, `-t 10`) · **Tools:** the app's `minibwa map` (samtools-rs 0.2.0), `-Y`, SAM to /dev/null
**Input:** a made-up 32 Mb genome with repeats, 150 bp pairs. Three rounds; they differed by under 3%.
**Scripts:** `tools/quiet-gpu-modes.zsh`, `tools/quiet-gpu-hard-reads.py`

| Mac | reads | CPU, s | gpu-rescue | gpu-extd2 |
|---|---|---|---|---|
| M5 Pro | easy (0.5% errors), 2M pairs | 1.48 | 1.44 (−3%) | 1.92 (+29%) |
| M5 Pro | mild, 1M | 1.20 | 1.14 (−5%) | 1.44 (+20%) |
| M5 Pro | **hard, 1M** | 1.94 | 1.81 (**−6%**) | 2.49 (+29%) |
| M1 Pro | mild, 1M | 3.30 | 2.90 (−12%) | 7.60 (2.3x) |
| M1 Pro | **hard, 1M** | 5.61 | 4.79 (**−15%**) | 16.55 (2.9x) |

Real reads, 1M pairs, GRCh38 (2026-12-22-gpu-or-memory.md): gpu-rescue −6 to −10% on the M5 Pro and −7 to −14% on the M1 Pro; gpu-extd2 0 to +17% on the M5 Pro, 1.8x to 3x slower on the M1 Pro.

- Hard reads: 30% end in a bad tail, 15% carry an insertion or deletion of 1–12 bases, 8% are bad throughout. Mild: 10, 5, 2%.
- On easy reads the test says nothing: there is no work to hand to the GPU.
- gpu-extd2 looks worse here on the M5 Pro than on real reads, so the test errs towards the CPU.
- Written as a BAM with fixmate inside, as a build writes it, gpu-rescue's gain on the M5 Pro falls to about 3%. Piped into `samtools view`, one run even showed a loss. The test in the app has minibwa write the SAM itself.
- In the app (600,000 pairs, best of two rounds), three runs on the M5 Pro gave gpu-rescue −5.2, −5.5, −5.4%, and the whole speed test took 27 s.

## For the app

A Mac measured with whole builds takes its setting from a table (both our Macs: the CPU, until the night's builds are read). Any other: gpu-rescue if it is at least 5% faster in this test and the Mac has 24 GB; gpu-extd2 if at least 10% faster and 32 GB; else the CPU. The memory limits are a judgement, not a measurement. A mode whose SAM differs from the CPU's is never used.
