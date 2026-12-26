# Night of 22-23 Dec: streamed parts, the GPU, and the M1

> **Note, 26 December 2026.** Which Nebula reads these are. *M1 Pro, 8M pairs* (117 s on the CPU): the 1M pairs of `labs-reads-1M-pairs` eight times over, that is chromosome 20,
> 30 to 45 Mb, a dear piece; 8M pairs drawn from the whole kit take 53 s. *M5 Pro, 20 Gbp:* two of fifty pieces of the sorted CRAM (about chr1:0-58 Mb and chr19:30 Mb to
> chr20:29 Mb), not the whole genome. The seconds and the ratios there describe those pieces. The whole builds are not touched by this.
> [New sets and new numbers](2026-12-26-minibwa-bit-planes.md).

**Status:** Go for `gpu-rescue` on the M1 Pro and `gpu-extd2` on the M5 Pro when enough memory is unused · open: one whole M5 build with 0.2.3

**Date:** 22-23 Dec 2026 · **Macs:** M5 Pro, 18 cores, 24 GB; M1 Pro, 10 cores, 16 GB · **Build:** 202612222322 · **Tools:** samtools-rs 0.2.2 (every samtools/bcftools call and `minibwa map`) · GRCh38
**Same output =** the MD5 of the records decoded from the CRAM (M5), of the BAM's records (M1), and `flagstat`. One run of each.

## M5 Pro: streamed, FASTQ straight into the pipe

| kit | mode | build, min | parts path, min (0.2.0) | difference | Temp peak, GB | CRAM records |
|---|---|---|---|---|---|---|
| tellmeGen 38.6x | CPU | 44.98 | 48.31 | -6.9% | 142 (parts 154, streamed before the pipe 250) | 9aa13e20, same |
| Nebula 35.4x | CPU | 37.27 | 41.77 | -10.8% | 118 | 4a3ee8b9, same |
| Nebula 35.4x | `gpu-extd2` | 45.57 | | +22% against the CPU run above | 118 | 4a3ee8b9, same |
| Nebula 35.4x | CPU, 4 parts (not streamed) | 41.87 | | | 160 | BAM records 69802e98, the same as the M1's |
| Sequencing.com 27.5x FASTQ + CRAM | CPU | 36.95 | | | 96 | 087f83a1, no baseline |

The parts path ran a day earlier with 0.2.0, so the difference also holds the tools' version.

Sequencing.com's BAM records hash to b2d52afc, where the builds of 17-21 Dec gave 54979d4c. Since 22 Dec the test script hashes with the
read group renamed to one fixed name, so the two cannot be compared; `flagstat` is the same (1,039,208,520 records). The output was
removed before it could be hashed the old way, so that this is the only difference is not shown.

## Why the GPU lost

All of the difference is in the alignment step: 39.2 min against 30.7. The later steps take the same time.

| part | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| CPU, s per 50 Mbp batch | 0.67 | 0.68 | 0.70 | 0.68 | 0.68 | 0.69 |
| `gpu-extd2`, s per batch | 1.27 | 1.00 | 0.97 | 0.81 | 0.76 | 0.67 |

- The Mac's CPU load was 700-1200% with the GPU and about 1570% without: the CPU threads probably waited for the GPU.
- minibwa peaked at 9.9 GB against 6.5. Compressed memory was 10.2 GB at the start and 4.3 GB at the end, falling as the speed rose. Memory pressure is the likely cause, not a proven one: the GPU's clock and other users of the GPU were not logged.
- The best part was 4% faster than the CPU's (252 s against 262), about 3% of a whole build if every part ran so.

## M1 Pro: Nebula 35.4x

| mode | build, min | BAM records |
|---|---|---|
| CPU | 101.23 (100.52 the day before) | 69802e98, same |
| `gpu-rescue` | 96.46 (-4.7%) | 69802e98, same |
| `gpu-rescue --inflight 2 --mem=0` | 115.71 (+14.3%) | 69802e98, same |

| mode | minibwa peak RSS, MB | pageouts |
|---|---|---|
| CPU | 6763 | 239,727 |
| `gpu-rescue` | 7331 | 279,151 |
| `gpu-rescue --inflight 2 --mem=0` | 6340 | 177,019 |

The lean settings save memory and cost time: not used.

During these three runs macOS's file sharing server (`smbd`) held one core at 100% with almost no traffic, so the times may be a little high.

## Is it memory? Yes (M5 Pro, the same reads, RAM pinned away)

20 Gbp of Nebula reads (400 batches of 50 Mbp for 0.2.3; 15 minutes a run for 0.2.2) from one interleaved FASTQ against the
whole GRCh38, 5 s between runs. A small program pins 0, 3 or 6 GB (`mlock`). Seconds per batch:

| pinned | CPU 0.2.2 | `gpu-extd2` 0.2.2 | CPU 0.2.3 | `gpu-extd2` 0.2.3 | `gpu-rescue` 0.2.3 | `gpu` 0.2.3 |
|---|---|---|---|---|---|---|
| 0 GB | 0.591 | 0.572 (-3%) | 0.588 / 0.594 | 0.474 / 0.467 (-19% / -21%) | 0.540 (-8%) | 0.593 |
| 3 GB | 0.593 | 0.693 (+17%) | - | 0.524 / 0.548 (-11% / -8%) | - | 0.613 |
| 6 GB | 0.596, 0.597 | 1.517, 1.772 | 0.589 | 1.238, 1.464 | 0.544 (-8%) | 1.214 |

| 0.2.3, pinned | footprint, GB | pages compressed | system time, s |
|---|---|---|---|
| CPU, 6 GB | 6.5 | 0.3M | 27 |
| `gpu-rescue`, 6 GB | 7.3 | 0.9M | 35 |
| `gpu-extd2`, 0 GB | 10.1 | 0.8M | 57 |
| `gpu-extd2`, 3 GB | 10.1 | 13.6M / 17.7M | 248 / 305 |
| `gpu-extd2`, 6 GB | 10.1, 9.9 | 146M, 179M | 1842, 2202 |

- 0.2.3's fallback to the CPU looks at the GPU's speed and does not see this: "0 batches without the GPU" at 6 GB.
- `kern.memorystatus_vm_pressure_level` does not tell it either: 1 (normal) in 48 of 71 readings over 150 s with 6 GB pinned, 2 in the rest, while 315,000 pages a second went into the compressor (10,000 with memory free).
- So GenACGT asks for the free memory before each part: `gpu-extd2` with 16 GB unused, `gpu-rescue` with 8, else the CPU.

## Does the GPU gain from more memory? No

M5 Pro, 0.2.3, chr1 of the Nebula kit against the whole GRCh38, `-t 18`, 2 rounds, seconds per 50 Mbp batch:

| `gpu-extd2` with | memory free | 3 GB pinned | footprint, GB |
|---|---|---|---|
| the defaults (`-K 50m`, chunks of 200 ms) | 0.621, 0.629 | 0.903, 0.912 | 11.2 |
| chunks of 1600 ms | 0.630, 0.626 | 0.910, 0.921 | 11.2 |
| `--mem=3` | 0.636, 0.626 | - | 11.2 |
| batches twice as big (`-K 100m`, one run) | 1.193 | - | 16.2 |
| `--inflight 2` | 1.004, 1.003 | 1.002, 1.005 | 8.5 |
| CPU, for comparison | 0.768, 0.750 | - | 6.6 |

- The GPU is busy 98% of the time and holds 1.6 GB at most; the Mac would let it hold 17.8 GB. It is short of time, not of memory.
- Bigger batches take the memory from the CPU's side: with `-K 100m` 53M pages went into the compressor and the run took twice as long; `-K 200m` was stopped.
- With `--inflight 2` the fallback turned the GPU off for 165 of 185 batches: slower than the CPU mode.
- These rounds ran warmer and with other apps open, so compare them only with one another.

## M1 Pro with 0.2.3 (8M pairs, two rounds, after a restart: no `smbd`)

| reads | CPU 0.2.2 | CPU 0.2.3 | `gpu-rescue` 0.2.2 | `gpu-rescue` 0.2.3 | `gpu-extd2` 0.2.3 | `gpu` 0.2.3 |
|---|---|---|---|---|---|---|
| Nebula, s | 117.50, 116.76 | 117.25, 116.61 | 105.89, 105.80 | 105.33, 105.28 (-10%) | 124.43, 124.30 (+6%) | 180.09, 176.15 |
| Sequencing.com, s | - | 66.50, 66.12 | - | 54.31, 54.00 (-18%) | 69.63, 69.16 (+5%) | 73.25, 72.75 |

The SAM of 1M pairs has the same MD5 in every mode. 0.2.3 against C: 45 of 45 commands the same.

Whole builds, Nebula 35.4x CRAM, samtools-rs 0.2.3, one run of each (23 Dec, after a restart: no `smbd` at work):

| mode | unpack, min | align, min | sort and duplicates, min | build, min | BAM records |
|---|---|---|---|---|---|
| CPU | 13.9 | 66.4 | 13.2 | 93.64 | 69802e98, same |
| `gpu-rescue` | 13.7 | 60.6 (-8.7%) | 12.8 | **87.16 (-6.9%)** | 69802e98, same |

| mode | minibwa peak RSS, MB | memory compressor, most, MB | pageouts |
|---|---|---|---|
| CPU | 6753 | 3610 | 165,880 |
| `gpu-rescue` | 7336 | 4576 | 339,540 |

The third pair on this Mac, and `gpu-rescue` was faster each time: -2.9% with 0.2.0, -4.7% with 0.2.2, -6.9% with 0.2.3.
During the CPU build another program was compiled on this Mac for 25 s: at most 0.4 of the 6.5 min.

## Power

M5 Pro, samtools-rs 0.2.3, memory free, 40 Gbp of Nebula reads a run (800 batches), two runs of each. The whole Mac's draw (`SystemLoad` of AppleSmartBattery), the first 60 s of each run left out. On mains; not measured on the battery.

| mode | time, s | the Mac, W | energy, Wh |
|---|---|---|---|
| idle | - | 16 | - |
| CPU | 475.0 | 124.5 | 16.42 |
| `gpu-extd2` | 381.7 (-19.6%) | 126.9 | 13.46 (**-18.1%**) |
| `gpu-rescue` | 436.9 (-8.0%) | 127.2 | 15.44 (**-6.0%**) |

The GPU does not lower the draw; it saves energy because the work ends sooner. Under memory pressure, where it is slower, it costs more energy.

## Do not retry because

- `gpu-extd2` on a Mac with 16 GB, or with under 16 GB unused: slower than the CPU, up to 2.5 times.
- `gpu` (both): never the fastest on either Mac.
- `--inflight 2 --mem=0`: +20% time for 1 GB.
