# minibwa's accuracy against bwa-mem4: HG002 and reads with a known place (26 December 2026)

**Status:** Go for minibwa in front of variant calling; No-Go as bwa-mem4's equal inside repeats

## Goal
Know whether minibwa's speed costs the person anything: worse variant calls, or reads put in the wrong place.

## Hypothesis
A2 in [HYPOTHESES.md](../HYPOTHESES.md), its rules written on 25 December, before the runs. *Calls:* minibwa's F1 not worse than bwa-mem4's by more than 0.0005 (SNP) and 0.001
(indel), with bcftools and with DeepVariant. *Known places:* at MAPQ 20+ at most 0.1 points fewer reads right and at most 0.01 points more wrong.

## Setup
M5 Pro, 18 cores, 24 GB, macOS 27.3, nothing else running. minibwa 0.7-r429 (samtools-rs 0.2.3, as in GenACGT 26.5) and bwa-mem4 4.5.0, samtools and bcftools 1.25, DeepVariant 1.10 WGS.

*Calls:* HG002, NovaSeq PCR-free 30x, 355,791,257 pairs, on GRCh38 without ALT, sorted, duplicates marked. bcftools as GenACGT calls (`-q 20 -Q 20 -d 500`), DeepVariant's PASS calls. Scored
against GIAB v4.2.1 inside its confident regions of chromosomes 1 to 22 (2.54 billion bases) by position, alleles and zygosity after `bcftools norm`; a right allele with the wrong zygosity counts
against both precision and recall. This is our own comparison, not hap.py: the numbers are for one aligner against the other, not against published tables.
Script: GenACGT `tools/validate/aligners_hg002_grch38.zsh`.

*Known places:* 10 million pairs drawn evenly from T2T-CHM13v2.0 with a SNP every 1,000 and an indel every 5,000 bases, lengths and qualities from the same HG002 run, misread as often as the
quality says. Right = the true chromosome and strand, within 20 bases. Two seeds. Script: `tools/validate/known_places.zsh`.

## Numbers

Calls (precision, recall, F1):

| Where | Caller | Kind | minibwa | bwa-mem4 | F1, minibwa less bwa-mem4 | may lose |
|---|---|---|---|---|---:|---:|
| chr1-22 | bcftools | SNP | 99.121%, 99.001%, 0.99061 | 98.880%, 99.139%, 0.99009 | +0.00052 | 0.0005 |
| chr1-22 | bcftools | indel | 95.268%, 93.497%, 0.94375 | 95.163%, 93.278%, 0.94211 | +0.00163 | 0.001 |
| chr1-22 | DeepVariant | SNP | 99.854%, 99.320%, 0.99586 | 99.841%, 99.368%, 0.99604 | **-0.00018** | 0.0005 |
| chr1-22 | DeepVariant | indel | 99.532%, 98.977%, 0.99254 | 99.528%, 98.948%, 0.99237 | +0.00016 | 0.001 |
| chr20-22 | bcftools | SNP | 99.099%, 99.081%, 0.99090 | 98.781%, 99.187%, 0.98984 | +0.00106 | 0.0005 |
| chr20-22 | bcftools | indel | 94.781%, 92.917%, 0.93840 | 94.690%, 92.684%, 0.93676 | +0.00164 | 0.001 |
| chr20-22 | DeepVariant | SNP | 99.818%, 99.332%, 0.99574 | 99.810%, 99.354%, 0.99581 | **-0.00007** | 0.0005 |
| chr20-22 | DeepVariant | indel | 99.500%, 98.831%, 0.99164 | 99.477%, 98.750%, 0.99112 | +0.00052 | 0.001 |

In calls, chromosomes 1 to 22 (truth: 3,367,450 SNPs, 558,926 indels):

| Caller | Kind | False, minibwa | bwa-mem4 | Missed, minibwa | bwa-mem4 | Wrong zygosity, minibwa | bwa-mem4 |
|---|---|---:|---:|---:|---:|---:|---:|
| bcftools | SNP | 26,053 | 33,766 | 30,129 | 24,946 | 3,509 | 4,047 |
| bcftools | indel | 5,402 | 5,444 | 15,793 | 16,516 | 20,552 | 21,053 |
| DeepVariant | SNP | 3,383 | 3,808 | 21,405 | 19,765 | 1,507 | 1,508 |
| DeepVariant | indel | 1,915 | 1,922 | 5,028 | 5,177 | 688 | 701 |

The pattern is one: minibwa calls fewer false SNPs and misses more true ones.

Known places, 20 million reads (seed 1; seed 2 in brackets where it says something):

| Kind of sequence | Reads | Right at 20+: minibwa | bwa-mem4 | points | Wrong at 20+: minibwa | bwa-mem4 |
|---|---:|---:|---:|---:|---:|---:|
| **all** | 20,000,000 | 91.970% | 92.401% | **-0.432** (-0.436) | 0.0035% | 0.0043% |
| ordinary | 16,402,278 | 99.726% | 99.794% | -0.067 (-0.071) | 0.0003% | 0.0009% |
| satellites | 1,283,223 | 23.557% | 26.510% | -2.953 (-2.974) | 0.0325% | 0.0312% |
| segmental duplications | 1,006,134 | 73.823% | 76.304% | -2.481 (-2.473) | 0.0115% | 0.0180% |
| centromere edges, PAR, XTR, chrM | 898,551 | 99.735% | 99.801% | -0.066 (-0.068) | 0.0004% | 0.0004% |
| Y's repeats | 306,737 | 14.634% | 15.932% | -1.298 (-1.377) | 0.0342% | 0.0284% |
| acrocentric short arms | 103,077 | 48.924% | 56.560% | -7.636 (-7.648) | 0.0155% | 0.0378% |

Whatever the quality, 94.483% of minibwa's reads are right and 94.650% of bwa-mem4's. At MAPQ 1+ minibwa has 0.157% wrong and bwa-mem4 0.060%; from 20+ on they are level.

Time, M5 Pro, swap unchanged throughout:

| Step | minibwa | bwa-mem4 |
|---|---:|---:|
| HG002, aligner in the pipe, wall | 1,237 s | 1,558 s |
| CPU time (cores used) | 17,716 s (14.3) | 22,089 s (14.2) |
| peak memory | 7.24 GB | 8.38 GB |
| align, sort, mark, wall | 1,599 s | 1,927 s |
| DeepVariant, wall | 2,829 s | 2,907 s |
| CHM13, 10 million pairs, wall (two seeds) | 21.8, 21.6 s | 36.4, 35.5 s |

minibwa ran on the CPU alone (corrected 26 December: this line said its GPU modes were on; `SAMTOOLS_RS_ACCEL=all`, which the run had, does not turn them on). They change no record, only the time. Mapped reads: 99.42% against 99.70%; properly paired: 97.54% against 97.76%. The records of the two aligners are of course not the same.

## Verdict
**The calls: confirmed, with both callers.** Nowhere is minibwa worse by more than the threshold; its only losses are DeepVariant's SNPs, a third of what was allowed. With bcftools it is *better* by more
than the same margin. The claim asked only whether it is worse, so this is no proof that it is the better aligner: bcftools without base quality recalibration rewards whoever keeps doubtful reads out.
The miss of 14 November (indels 0.0020 lower on hs37d5, a HiSeq kit, an older minibwa) did not come back; which of the three changed it was not looked into.

**The known places: refuted.** minibwa places 0.43 points fewer reads with confidence, four times what was allowed. It does not place them more wrongly; it is less sure. 86% of the loss is in repeats
(satellites, segmental duplications, the acrocentric arms, Y), and in ordinary sequence it is 0.07 points, inside the threshold.

The two agree with each other: GIAB's confident regions leave most of those repeats out, so the first test hardly sees what the second one finds.

## Do not retry because
- Looking for a caller that minibwa spoils: two very different ones agree.
- Judging an aligner by F1 in GIAB's regions alone: the repeats it loses in are not there.

## Next
- What to use where: minibwa for calling variants in ordinary sequence. Where segmental duplications, satellites or Y's repeats are the question, bwa-mem4 has 1.3 to 7.6 points more confident reads.
- DeepVariant learned from bwa's alignments and from HG002 itself (chr20 to 22 left out). Another person with a truth set (HG001, HG005) would settle whether that matters; the lines for chr20 to 22
  give no sign that it does.
- A tool that takes every read from MAPQ 1 on gets 2.6 times as many wrong ones from minibwa as from bwa-mem4 (0.157% against 0.060%); from 20 on there is no difference.
