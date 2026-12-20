# The sort step after aligning, all of 20 December 2026 in one place

Every whole build below: M5 Pro, Sequencing.com 27.5x FASTQ → GRCh38, test copy, the same records (MD5 54979d4c).

| # | change | sort step | whole | result |
|---|---|---:|---:|---|
| 1 | samtools-rs 0.1.7 on every command (A) | 8.5 | 38.5 | baseline of the day |
| 2 | profile: one markdup's single thread is the limit, no sort working 62% | | | finding |
| 3 | markdup per bin, one `view` packing all | 9.5 | 40.0 | **worse**: the packer became the limit |
| 4 | each bin packs itself, blocks joined raw | 7.25 | 37.4 | better |
| 5 | each bin writes its piece and ends, pieces joined as they come | 6.6 | 36.9 | better |
| 6 | samtools-rs 0.1.8 + minibwa `--rs-fixmate` | 6.7 | 36.4 | aligning shorter |
| 7 | 6 bins at once | 5.4 | 35.2 | better |
| 8 | 8 bins at once | 4.9 | 34.6 | better |
| 9 | memory by each bin's size, no fixed cap | 9.7 | 39.5 | **worse**: each sort held 1.9 GB, fewer at once, +0.17 GB swap |
| 10 | cores / 2 at once, even share, biggest first | **4.8** | **34.4** | **kept** |

From the stock tools' 49.7 min (17 December) to 34.4: −31%, the same records.
