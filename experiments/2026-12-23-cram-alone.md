# A build that writes its CRAM straight away, no BAM in between

**Status:** Open · same records, 6% faster, 13 GB less disk on one kit; the second Mac and the GPU follow

**Date:** 23 Dec 2026 · **Mac:** M5 Pro, 18 cores, 24 GB, internal disk · **Tools:** samtools-rs 0.2.3 (every samtools/bcftools call and `minibwa map`, CPU) · GRCh38, streamed parts
**Goal:** whether a build can leave the BAM out: the sorted, marked bins go into a CRAM, and that is the result.
**Same output =** the MD5 of the records decoded from the CRAM, with the read group under one fixed name.

| tellmeGen 38.6x CRAM | build, min | aligning | sort + mark duplicates + CRAM | disk at the peak, GB | CRAM records MD5 |
|---|---|---|---|---|---|
| 22 Dec, BAM and its CRAM (0.2.2) | 45.0 | 35.9 | 6.2 | 154 | not repeated here |
| 23 Dec, CRAM alone (0.2.3) | **42.3** | 35.7 | 6.5 | **141** | 9aa13e20 |

- 9aa13e20 is also the MD5 of the CRAMs of 22 Dec made beside a BAM (0.2.0, streamed and by parts): the same records.
- The CRAM is 60.4 GB; the source CRAM is 56 GB.
- Tools' memory at the peak 11.1 GB, no growth of swap (it stood at 0.7 GB before the run).
- One run; its first two minutes overlapped another light job on the same Mac.
