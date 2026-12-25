# Ancient DNA from a capture kit: minibwa or bwa-mem4 (25 December 2026)

**Status:** Open: bwa-mem4 places 3.6 times more reads, but most of the extra ones may not be human

**Tools:** minibwa (C and samtools-rs' port), bwa-mem4 4.5.0 with GenACGT's changes, default settings of each

## Goal
Which aligner should GenACGT take for an ancient-DNA capture kit, whose fragments are shorter than its reads?

## Setup
The first 500,000 pairs (1,000,000 reads) of a DNK-Nasledie capture kit, adapters not trimmed. 66.7% of the first reads hold an adapter, at
about base 92 on average. M5 Pro. Primary records counted.

## Numbers

| reference | aligner | mapped | MAPQ 20 or more | chrY, MAPQ 20 or more | chrM | mean aligned, bp |
|---|---|---|---|---|---|---|
| GRCh38 | minibwa, both builds | 104,148 (10.4%) | 91,465 | 2,388 | 750 | 113 |
| GRCh38 | bwa-mem4 | 378,704 (37.9%) | 260,207 | 2,871 | 758 | 45 |
| T2T | minibwa's port | 103,519 (10.4%) | 90,729 | 2,279 | 788 | 114 |
| T2T | bwa-mem4 | 378,512 (37.9%) | 259,204 | 2,760 | 778 | 46 |

## Verdict
Open. With bwa-mem4 the reads at MAPQ 20 or more grow 2.8 times, those on chrY by 20%, on chrM by 1%. Human reads would be expected to grow
alike everywhere, so most of the extra ones are probably short chance hits of other DNA. This is not proved.

## Do not retry because
Nothing was closed here. A bare count of mapped reads does not choose the aligner for such a kit.

## Next
Trim the adapters first, then compare again; check the extra reads for ancient damage at their ends and for agreement with the kit's own Y branch.
