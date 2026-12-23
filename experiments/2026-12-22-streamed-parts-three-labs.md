# Streamed parts (one aligner) against the parts path, three labs

**Status:** Open · same reads, 0–9% faster, up to twice the Temp

**Date:** 22 Dec 2026 · **Mac:** M5 Pro, 18 cores, 24 GB, internal disk · **Tools:** samtools-rs 0.2.0 (every samtools/bcftools call and `minibwa map`, CPU) · GRCh38, BAM and CRAM written together
**Goal:** whether streaming a CRAM's parts into one aligner can be the default.
**Same output =** the MD5 of the records decoded from the CRAM (a CRAM decode puts the tags in one order) and `flagstat`.

| kit | streamed, min | parts, min | difference | CRAM records MD5 | flagstat |
|---|---|---|---|---|---|
| Nebula 35.4x CRAM | 37.90 | 41.77 | −9.3% | not repeated here | same |
| WeGene 25.8x CRAM | 31.58 | 31.51 | +0.2% | 3e4e97e3, same | same |
| tellmeGen 38.6x CRAM | 45.99 | 48.31 | −4.8% | 9aa13e20, same | same |

| kit | path | Temp work, peak GB | drop in free space during the build, GB |
|---|---|---|---|
| WeGene | streamed | 183 | 207 |
| | parts | 91 | 81 |
| tellmeGen | streamed | 250 | 226 |
| | parts | 154 | 252 |

- The BAM's own record MD5 differs between the two paths: the tags' order. The decoded CRAM is the same.
- **Temp:** streamed peaks at 2.0x (WeGene) and 1.6x (tellmeGen) of the parts path. Sampled every 15 s.
- The drop in free space also holds the outputs and whatever macOS freed meanwhile, so it is weaker evidence than Temp; for tellmeGen it does not show the same order.
- One run of each: a difference of a few per cent is near the noise of a single run.

## The same evening: FASTQ straight into the pipe

The streamed path used to write each part's uncompressed FASTQ to Temp before the aligner read it. Now it goes straight into the pipe.

| WeGene 25.8x CRAM | build, min | Temp work, peak GB |
|---|---|---|
| streamed, FASTQ straight into the pipe | 32.02 | 94 |
| streamed, as above | 31.58 | 183 |
| parts, as above | 31.51 | 91 |

- **Temp:** the streamed path's extra Temp is gone (183 to 94 GB), at the parts path's level. The time is the same within the noise of one run.
- `flagstat` is identical to both earlier runs (637,033,045 records, 3,049,263 supplementary, 3,455,066 duplicates).
- **The records' MD5 differs** (fc2e46a8 against 3e4e97e3) and is not explained by proof yet. Between the runs the app began to name the read group by the kit's own ID instead of the folder's name, and every record carries that name, so the MD5 had to change. Whether that is the only difference is not shown: the output was removed before it could be hashed under the old name. The test script now hashes with one fixed name; the next streamed runs (tellmeGen, Nebula) will tell. On the M1 the same change of name was the only difference (a Nebula build, hashed under both names).
- One run.
