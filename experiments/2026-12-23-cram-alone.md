# A build that writes its CRAM straight away, no BAM in between

**Status:** Taken · same records, 6% faster, 13 GB less disk; with the GPU 41.4 min (M5), a 25.8x CRAM in 68.5 min on the M1; streaming stays off there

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

## The night of 23 December: both Macs, with the GPU

Test copies of build 202612231952, samtools-rs 0.2.3, GRCh38, one run each. The GPU mode is taken by itself: `gpu-extd2` for a
part that starts with 16 GB of memory not in use, else `gpu-rescue` (8 GB), else the CPU.

| Mac | kit | minibwa | build, min | aligning | sort + mark duplicates + CRAM | disk at the peak, GB | tools' memory, GB | CRAM records MD5 |
|---|---|---|---|---|---|---|---|---|
| M5 Pro | Sequencing.com 27.5x FASTQ, one lane | gpu-extd2 | **31.24** | 25.5 | 5.6 | 94 | 12.5 | 087f83a1 |
| M5 Pro | tellmeGen 38.6x CRAM, 6 streamed parts | gpu-rescue 68% of the time, gpu-extd2 31% | **41.44** | 34.8 | 6.5 | 141 | 13.1 | 9aa13e20 |
| M1 Pro, 10 cores, 16 GB | WeGene 25.8x CRAM, unpacked in 4 parts (the default there) | gpu-rescue | **68.51** | 43.4, after 10.9 of unpacking | 12.1 | 85 | 7.3 | b662ced9 |
| M1 Pro, 10 cores, 16 GB | WeGene 25.8x CRAM, 4 streamed parts | gpu-rescue | 78.45 | 66.3, unpacking inside it | 12.0 | 95 | 9.8, swap up to 1.9 | b662ced9 |

- Sequencing.com's earlier build (23 Dec, 0.2.2, CPU, a BAM and its CRAM) took 36.95 min with the same records: the gain is
  the GPU's and the missing BAM's together. A 28 GB copy to the other Mac ran beside the first minutes of the 31.24.
- tellmeGen: the GPU took 2% off the build (42.3 on the CPU). Too little memory was free for gpu-extd2 in two thirds of it.
- **Streaming on the M1: refused.** 10 minutes slower, more memory, 1.9 GB of swap.
- **A build killed on purpose** (`kill -9`, Sequencing.com, three times while the bins were packed), asked for again, went
  on each time from its finished pieces and ended with the same records, `samtools checksum` and flagstat as the whole build.
- **The same for a CRAM in 6 streamed parts** (tellmeGen, killed with 1, 4 and 6 parts done): each part kept was used again, the last
  leg (packing alone) took 12.07 min, and the records are the whole build's (9aa13e20).
- **A CRAM's size is not a sum:** two builds with the same records differ by 2.0 MB of 60.4 GB (tellmeGen, CPU and GPU) and by 2.9 MB of
  16.2 GB (Sequencing.com, whole and cut). Compare records, not sizes.
