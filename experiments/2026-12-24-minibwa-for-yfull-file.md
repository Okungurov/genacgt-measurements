# minibwa alone for YFull's file, without bwa mem (24 December 2026)

**Status:** Open: the branch is the same everywhere, but the rule set before measuring is missed by 2 markers of 2,215 on one kit

**Mac:** M5 Pro, 18 cores, 24 GB (the alignments) · M1 Pro (the reading of the path) · **Tools:** samtools-rs 0.2.3 with its minibwa port (r429, `gpu-extd2`),
bwa 0.7.19, samtools 1.25 (C) · T2T-CHM13v2.0 (the Y is HG002's own) · **Scripts:** GenACGT `tools/validate/candidates/`

## Goal
YFull's file (Y and MT on T2T) is made in two steps today: minibwa picks the reads, bwa mem aligns them again. If minibwa's own
placing were as good, the file would be cut from the whole T2T build in seconds, and bwa with its 5.5 GB index would leave.

## Hypothesis, and what passes
Written on 24 December before the runs: **the same branch on each kit, and no marker of the path lost.**

## Setup
Three files from the same reads: **a** cut from the whole genome's minibwa T2T build; **b** the picked pairs aligned again with minibwa;
**c** the same pairs with bwa mem (what the app does now). `fixmate`, `sort`, `markdup` for each. Read with no MAPQ cut and at MAPQ 20 or more.
HG002's truth: its reads as the whole bwa mem build has them.

## Numbers
Y reads lost against the truth (HG002) or the whole bwa mem build (MGI kit), and Y markers under 4 reads of about 400,000:

| kit | MAPQ | a, cut from minibwa's T2T | b, picked, minibwa | c, picked, bwa mem |
|---|---|---|---|---|
| HG002 30x, Illumina 2x150 | no cut | **0.019% · 15** | 0.060% · 19 | 0.089% · 24 |
| | 20 or more | 0.154% · 71 | 0.170% · 73 | **0.017% · 5** |
| Sequencing.com 27.5x, MGI | no cut | **0.132% · 33** | 0.165% · 36 | 0.197% · 35 |
| | 20 or more | 0.160% · 28 | 0.172% · 28 | **0.051% · 4** |

- **chrM:** the same variants in a, b and c, on both kits (13 lines each).
- **Time** (HG002): a 11 s, b 1.5 min, c 11.7 min.

The path from the root to the kit's branch in YFull's tree, marker by marker:

| kit | MAPQ | branch in a, b, c | markers of the path read otherwise |
|---|---|---|---|
| HG002 30x | no cut | the same | 0 in a, b and c |
| | 20 or more | the same | **2 in a and in b** (derived → under 4 reads), 0 in c |
| Sequencing.com 27.5x | no cut | the same | 0 in b; 2 in c against a |
| | 20 or more | the same | 0 in b and c |

The two are Y1508 and Y1509, 25 bases apart, two of CT's 327 markers, far above the kit's own branch.

## Verdict
Open. With no MAPQ cut minibwa keeps more of the Y than bwa mem's second pass, on both kits. At MAPQ 20 or more it has 28 to 73 thin
markers of 400,000 where bwa has 4 or 5, because it gives a read in a repeat a lower MAPQ. No branch moved and the mtDNA is the
same. But "no marker of the path lost" is missed on HG002 by two, and the rule is not changed after the fact: bwa mem stays until a
decision says that two of 327 markers of one old branch do not matter.

## Do not retry because
The thin markers do not come from the picking: b and a have the same ones. Aligning the picked reads again with minibwa (b) is worse than
the cut (a) in every row.

## Next
What YFull itself drops by MAPQ is not known: asking them settles whether the "20 or more" rows matter at all.
