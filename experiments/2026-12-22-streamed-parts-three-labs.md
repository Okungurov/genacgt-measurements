# Streamed parts (one aligner) against the parts path, three labs

**Status:** Open · same reads, 0–9% faster, up to twice the Temp

**Date:** 22 Dec 2026 · **Mac:** M5 Pro, 18 cores, 24 GB, internal disk · **Tools:** samtools-rs 0.2.0 (every samtools/bcftools call and `minibwa map`, CPU) · GRCh38, BAM and CRAM written together
**Goal:** whether streaming a CRAM's parts into one aligner can be the default.
**Same output =** the MD5 of the records decoded from the CRAM (a CRAM decode puts the tags in one order) and `flagstat`.

| kit | streamed, min | parts, min | difference | CRAM records MD5 | flagstat |
|---|---|---|---|---|---|
| Nebula 35.4x CRAM | 37.90 | 41.77 | −9.3% | not repeated here | same |
| Wegen 25.8x CRAM | 31.58 | 31.51 | +0.2% | 3e4e97e3, same | same |
| tellmeGen 38.6x CRAM | 45.99 | 48.31 | −4.8% | 9aa13e20, same | same |

| kit | path | Temp work, peak GB | drop in free space during the build, GB |
|---|---|---|---|
| Wegen | streamed | 183 | 207 |
| | parts | 91 | 81 |
| tellmeGen | streamed | 250 | 226 |
| | parts | 154 | 252 |

- The BAM's own record MD5 differs between the two paths: the tags' order. The decoded CRAM is the same.
- **Temp:** streamed peaks at 2.0x (Wegen) and 1.6x (tellmeGen) of the parts path. Sampled every 15 s.
- The drop in free space also holds the outputs and whatever macOS freed meanwhile, so it is weaker evidence than Temp; for tellmeGen it does not show the same order.
- One run of each: a difference of a few per cent is near the noise of a single run.
