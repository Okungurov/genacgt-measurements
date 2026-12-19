# T2T Fast-Path: skip the aligner for easy read pairs (19 December 2026)

**Status:** No-Go

## Goal
Make whole-genome aligning faster without changing where reads land.

## Hypothesis
Most read pairs of a human genome fall in unique sequence and match it with few mismatches. A CHM13 k=100 uniqueness map,
a syncmer table and an ungapped XOR check could place those pairs directly and send only the rest to minibwa.

## Setup
M5 Pro. GIAB HG002 (public) and one MGI kit (Sequencing.com 28.9x). CHM13 v2.0. minibwa r429 and samtools-rs's port.
Prototype and the uniqueness map in the GenACGT repository under `tools/experiments/t2t-fastpath/`.

## Numbers

| | HG002 | Sequencing.com 28.9x |
|---|---|---|
| pairs the fast path can place | 58% | 47% |
| share of minibwa's CPU those pairs cost | ~12% | ~13% |
| best possible speed-up of aligning | ~1.08x (2–3 min on 30x) | about the same |

Where minibwa's CPU goes (macOS `sample`, 2 M pairs of HG002): Smith-Waterman 33% (ksw_extd2_sse 16.8, ksw_ll_u8 13.8,
extz2 2.6), FM-index seeding 27%, idle 15–18%. Hard reads alone: SW 39%, FM 21%. Easy reads: FM 63%, SW 2%.
minibwa alone on HG002 30x is about 33 min; the 80 min of a whole build also hold reading the reads in, sort and markdup.

## Verdict
No-Go. The easy pairs are many but cheap: minibwa already has its own ungapped path (qlen = tlen, ≤ 3 mismatches, no SW)
and skips mate rescue for them. The time is in the hard reads.

## Do not retry because
Any seeding bypass for easy reads is capped near 1.08x: they are ~12% of the aligner's CPU.

## Next
Speed goes to Smith-Waterman on hard reads (band widths, extensions per read; NEON tuning of ksw or a Metal batch), and to
getting reads into the aligner (see `2026-12-19-cram-unpack-once.md`).
