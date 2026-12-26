# Smith-Waterman's share after the 24 December changes (2026-12-25)

> **Correction, 26 December 2026.** In `labs-reads-1M-pairs` tellmeGen and Nebula are not a sample of the genome but one piece of it,
> **chromosome 20, 30 to 45 Mb**, with the hard reads beside the centromere. The shares 48% and 66%, and the kernels 1.53x and 1.34x, are wrong for those labs: over the whole genome
> it is 40% and 44%, and a kernel 1.73x and 1.62x faster. "Hard reads (Nebula)" were a hard piece of chromosome 20, not a hard lab.
> Sequencing.com's 40% came from a set where a fifth of the reads do not map: 45%, 1.59x.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** Done; A5's threshold stands on these numbers from now on

## Goal
A5 (an aligner of our own) rests on Smith-Waterman's share of minibwa's CPU, measured on 19 December. Since then the
kernels, the index search and the mate rescue were all made faster (`2026-12-24-minibwa-every-core.md`). What is the share now?

## Setup
M5 Pro, nothing else heavy running. The source of the minibwa in GenACGT 26.5 (samtools-rs 0.2.3 with GenACGT's patch
10ecc429ec23), built the same way plus line tables. GRCh38 no-alt, `labs-reads-1M-pairs`, each set given twice (2M pairs), no
GPU: `map --rs-fixmate --rs-output-fmt bam,level=0 -t 18 -Y -K 50m`. macOS `sample` at 1 ms for 3 s, from 2.5 s after the
start (the index is in by then); busy samples only, inlined functions counted where they are written.

## Numbers

| lab | Smith-Waterman | extension | mate rescue | FM-index | on 19 December | kernel needed for 1.2x of the step |
|---|---:|---:|---:|---:|---:|---:|
| Sequencing.com | 40.2% | 30.2% | 10.0% | 24.7% | 39% | 1.71x |
| tellmeGen | 48.2% | 43.6% | 4.6% | 20.3% | 43% | 1.53x |
| Nebula | 65.8% | 57.9% | 7.9% | 12.4% | 53% | 1.34x |

Extension = `ksw2.rs` and the 16-diagonal band with its proof (`narrow_band`); rescue = `ll_neon.rs`. Kernel needed =
1 / (1 - 0.1667 / share), the rest of the aligner unchanged.

One run a lab, so a share is good to a few points. The method differs from 19 December's in threads (18 against 16), output
(BAM against SAM) and the window; the direction is safe, a difference of one point is not.

## Verdict
The kernels got faster, their share did not fall: the index search got faster still. Hard reads (Nebula) now spend two thirds
of the CPU in Smith-Waterman, so there a kernel 1.34x faster is enough for 1.2x of the whole step.

## Next
G2 to G4 on the GPU bench, then A5.
