# DeepVariant on the Mac's GPU against bcftools, HG002 chr20

**Status:** Go for the health report's genes · open: GRCh38, a whole genome, X, Y and MT

**Date:** 23 Dec 2026 · **Macs:** M5 Pro, 18 cores, 24 GB; M1 Pro, 10 cores, 16 GB
**Tools:** wgse-deepvariant 0.4.1 (DeepVariant 1.10.0 built for Metal, release `macos-deepvariant-5` of WGSExtract/wgsextract-cli) · bcftools 1.25

## Goal
Fewer wrong variants for the person, above all insertions and deletions, where bcftools is weakest.

## Setup
GIAB HG002, chromosome 20 at 28.8x (Illumina, 2x148 bp, hs37d5), truth v4.2.1 inside its confident regions (56,634,719 bases).
The same BAM, normalization (`bcftools norm -m -both`) and comparison (position, alleles, zygosity) for both callers.
bcftools as GenACGT calls: `mpileup -q 20 -Q 20 -d 500 | call -mv`. DeepVariant: model WGS, one thread a core, PASS only.
Script: `tools/validate/deepvariant_chr20.sh` in GenACGT.

## Numbers

| | truth | right | wrong zygosity | false | missed | precision | recall |
|---|---|---|---|---|---|---|---|
| SNV, bcftools | 70,904 | 70,376 | 56 | 344 | 472 | 99.43% | 99.26% |
| SNV, DeepVariant | 70,904 | 70,563 | 19 | 60 | 322 | **99.89%** | **99.52%** |
| indel, bcftools | 11,934 | 11,190 | 383 | 132 | 361 | 95.60% | 93.77% |
| indel, DeepVariant | 11,934 | 11,783 | 23 | 43 | 128 | **99.44%** | **98.73%** |

Wrong zygosity + false + missed: SNV 872 to 401 (-54%), indel 876 to 194 (-78%).

| Mac | bcftools, s | DeepVariant, s | difference | peak footprint with the GPU's buffers, GiB | work folder, MB |
|---|---|---|---|---|---|
| M5 Pro, 18 threads | 108, 108 | 51, 50 | -53% / -54% | 4.4, 5.1 | 323, 322 |
| M1 Pro, 10 threads | 170 | 121 | -29% | 5.2 | 317 |

- All three runs give the same counts for each caller. Two runs on the M5, one on the M1.
- bcftools ran as GenACGT's script runs it, one region with `--threads 4`; the app calls a genome in pieces side by side, so the times say
  nothing about a whole export.
- The comparison is by position and alleles, not by haplotype (hap.py, vcfeval): an indel written another way counts as false and missed.

## Verdict
Go for the health report's genes: less than half the wrong SNVs and under a quarter of the wrong indels, faster on both Macs, and it fits in 16 GB.

## Traps
- **A CRAM can give an empty VCF without an error** (WGSExtract/wgsextract-cli issue 1061: the standalone tool does not use `--ref` to decode
  a CRAM). Give it a BAM: from a CRAM, a small temporary one of the regions.
- It also writes the places it turned down (`RefCall`): take PASS.
- Licences: the port and DeepVariant are BSD-3-Clause by the port's README; the archive also carries the repository's GPL-3.0 and the
  licences of what is built in. The weights are Google's, BSD-3-Clause. GenACGT is GPL-3.0, so both can ship with their texts.

## Not shown
- Only chromosome 20, one person, GRCh37, one kind of reads. HG002 is one of DeepVariant's training samples; chr20-22 are left out of its training (their
  docs/deepvariant-details-training-data.md).
- A whole genome was not run here. The port's README gives 2 h 13 min for HG002 at 35x with a gVCF on an M1 Pro with 32 GB
  (13.3 GB peak RSS, 29.5 GB of temporary files); no whole genome of this version on 16 GB is reported there.

## Next
GRCh38 with our own aligned reads, and the health report's regions only: time, and the changed findings one by one.
