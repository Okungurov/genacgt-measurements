# minibwa's index in blocks without GPL code (24 December 2026)

**Status:** Go: samtools-rs' port builds every minibwa index; the C minibwa is built with `gpl=0`

**Tools:** samtools-rs 0.2.3 (`minibwa index -l`, MIT), minibwa 0.7-r429 as the app had it and with `make gpl=0`

## Goal
minibwa builds a large index in little memory (`index -l`) with bwtgen, the one GPL file in it. Can it be left out without
losing the small-memory index or changing an alignment?

## Setup
chr20 of GRCh38 with four builders; then the whole GRCh38 (GENCODE 43) with the port on the M1 Pro (10 cores, 16 GB, internal disk). Same output =
sha256 of `.l2b` and `.mbw`. Mapping: a sample of three kits (tellmeGen, Nebula, Dante; 2 million SAM lines each) with both builds of the C minibwa.

## Numbers

| chr20, M1 Pro | time, s | peak memory | files |
|---|---|---|---|
| C minibwa, default | 5.1 | not recorded | the same sha256 |
| port, default | 4.24 | not recorded | the same |
| C minibwa `-l` (bwtgen) | 30.2 | 253 MB | the same |
| port `-l` | 22.3 | 301 MB | the same |

| whole GRCh38, M1 Pro | wall, s | CPU, s | peak memory | files |
|---|---|---|---|---|
| port `-l` | **2,152** | 2,194 | 7.33 GB resident, 8.59 GB footprint | the same byte for byte as the downloaded index |

- **Mapping with `gpl=0`:** the SAM is the same on all three (2,023,990, 2,015,173 and 2,004,170 lines; `@PG` aside).

## Verdict
Go. bwtgen leaves; an own FASTA still gets its index on a 16 GB Mac, in 36 minutes on an M1 Pro, one core.

## Do not retry because
Nothing was closed here.

## Next
The ready indexes of GRCh38, GRCh37 and T2T are downloaded, so this runs only for a person's own FASTA.
