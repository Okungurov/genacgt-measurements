# Ancient DNA from a capture kit: minibwa or bwa-mem4 (25 December 2026)

**Status:** Settled: minibwa for every build, the T2T for YFull too; no adapter trimming

**Tools:** minibwa (C and samtools-rs' port), bwa-mem4 4.5.0 with GenACGT's changes, default settings of each; a pair trimmer written for this test

## Goal
Which aligner should GenACGT take for an ancient-DNA capture kit, whose fragments are shorter than its reads? Does trimming the adapters help?

## Setup
A DNK-Nasledie capture kit, 26.5 million pairs of 150 bp, M5 Pro. The first 2,000,000 pairs for the comparison, the whole kit for chrY.
1,452,105 of the 2,000,000 pairs hold adapter (mean length 150 to 110 bp after the cut); 1,905,386 pairs overlap and can be merged into one read.
The control: the same reads written backwards (not complemented), which are no organism's DNA, so whatever is placed is placed by chance.
Counted: one read a fragment, primary records.

## Numbers
GRCh38, 2,000,000 pairs:

| reads | aligner | mapped | MAPQ 20+ | chrY, MAPQ 20+ | chrM, MAPQ 20+ | mean aligned at MAPQ 20+, bp |
|---|---|---|---|---|---|---|
| as they came | minibwa | 215,123 | 183,716 | 4,691 | 1,351 | 119 |
| trimmed | minibwa | 197,256 | 181,898 | 4,692 | 1,349 | 120 |
| merged only | minibwa | 186,614 | 166,226 | 4,007 | 1,073 | 132 |
| merged and the pairs left | minibwa | 197,613 | 176,288 | 4,294 | 1,130 | 133 |
| as they came | bwa-mem4 | 764,501 | 520,979 | 5,601 | 1,364 | 55 |
| trimmed | bwa-mem4 | 745,197 | 524,772 | 5,468 | 1,365 | 54 |
| merged only | bwa-mem4 | 186,774 | 166,204 | 4,009 | 1,070 | 132 |
| merged and the pairs left | bwa-mem4 | 197,953 | 176,470 | 4,305 | 1,129 | 133 |
| **backwards**, pairs | minibwa | 7,505 | 2,022 | | | |
| **backwards**, pairs | bwa-mem4 | 742,240 | 422,032 | | | 20 |
| **backwards**, merged | minibwa | 7,126 | 871 | | | |
| **backwards**, merged | bwa-mem4 | 8,017 | 768 | | | |

chrY at MAPQ 20+, the whole kit as it came:

| reference | aligner | reads | aligned over less than 30 bp |
|---|---|---|---|
| GRCh38 | minibwa | 123,324 | 0 |
| GRCh38 | bwa-mem4 | 147,532 | 24,204 |
| T2T | minibwa | 117,491 | 0 |
| T2T | bwa-mem4 | 142,868 | 24,649 (17%) |

- Trimmed, bwa-mem4 has 343,903 reads at MAPQ 20+ that minibwa has not; 339,594 of them are aligned over 19 to 24 bp.
- minibwa with and without trimming: 181,664 reads at MAPQ 20+ shared, 181,642 of them at the same place, 234 only when trimmed.
- On the positions of the kit's own Y path the short reads always show the reference's letter (58 observations). The longer reads of the two
  aligners agree: where the reference is ancestral, 318 derived in both, 53 and 51 ancestral.
- minibwa with shorter seeds (-k 15 -s 25 -m 20) on merged reads: 166,988 against 166,226 at MAPQ 20+, but 2,778 against 871 backwards.
- A T2T made with the original bwa mem 0.7.17 in November holds the same: 24,650 short reads on chrY at MAPQ 20+ beside 118,214 longer ones.
- Time for the whole kit, aligning alone on 18 threads: minibwa 36 s, bwa-mem4 78 to 80 s.

## Verdict
bwa mem's extra reads are chance hits. In a pair whose mates overlap, both mates match the same 19 or so letters by chance, and the pair's
bonus lifts them to MAPQ 20 and more. Merged into single reads the two aligners give the same. minibwa places the same human reads and none
of the short ones, whether the adapters are cut or not, so GenACGT takes minibwa for a capture kit's every build and cuts nothing.

## Do not retry because
Trimming changes nothing for minibwa; merging loses about 4 to 10% of its reads at MAPQ 20+; shorter seeds bring in more chance hits than reads.
One kit was measured. A kit with damage at the reads' ends well above this one's (C to T at the first base about 0.8%) may differ.

## Next
Nothing for this kit. Measure again on a kit with strong damage, if one comes.
