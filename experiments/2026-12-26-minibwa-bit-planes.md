# The GPU bench's kernel inside minibwa, on reads of the whole genome (2026-12-26)

**Status:** GRCh38 is done on both Macs, and why the M1 Pro loses is proven: the memory compressor takes our index. T2T is being measured apart, and a version that holds less memory. A5's verdict waits for both.

## Goal
A5 asks whether an aligner of our own is worth writing: is there a part we can make faster, enough for 1.2x of the whole aligning
step? Its arithmetic said how much faster the kernel must be. This is the measurement in its place: the bit-plane kernel of
[G3](2026-12-26-gpu-smith-waterman.md) put into minibwa's own GPU scheme (the seed extension, `gpu-extd2`), the same records out, timed.

## The read sets were wrong
Our `labs-reads-1M-pairs` of Nebula, tellmeGen and WeGene are one piece of the genome each, the same one: **chromosome 20, 30 to 45 Mb, and nothing
else** (MyHeritage: nearly all chromosome 1). Its first third lies beside the centromere and is the dear part: of Nebula's reads there 12.3% carry an
indel and 11.3% are clipped, in the rest 2.2 to 2.9% and 2.0 to 2.3%. The first two carried the shares of 19 and 25 December. 1M pairs each, minibwa, reads:

| lab | set | top chromosome | clipped | with an indel | MAPQ 0 | unmapped |
|---|---|---|---:|---:|---:|---:|
| Nebula | old | chr20, 100% | 5.5% | 6.1% | 1.2% | 0.0% |
| | new | chr1, 8% | 3.0% | 3.6% | 5.1% | 0.7% |
| tellmeGen | old | chr20, 100% | 5.1% | 3.3% | 1.5% | 0.0% |
| | new | chr1, 8% | 7.3% | 2.9% | 10.8% | 5.8% |
| WeGene | old | chr20, 100% | 4.7% | 4.6% | 2.1% | 0.0% |
| | new | chr1, 8% | 2.5% | 2.3% | 19.3% | 15.3% |
| Sequencing.com | old | unmapped, 21% | 1.4% | 2.8% | 24.6% | 21.2% |
| | new | chr1, 9% | 1.6% | 3.6% | 4.9% | 0.5% |

The new sets: 8M pairs a lab, drawn over the whole genome from the finished CRAM, unmapped pairs too, in the order GenACGT hands them
to the aligner (the hash of the read's name): `tools/validate/lab_reads.zsh` in GenACGT. WeGene's 15% unmapped is the kit's own
(15.8% over all its 634 million reads). Sequencing.com: the first 8M pairs of a FASTQ, which has no order. NovaSeq: the public HG002 PCR-free run.
A Nebula pair of the old set costs 1.9 times the CPU of a pair of the new one (M5 Pro: 77.6 against 39.9 CPU s a million pairs).
The old sets still serve for what does not depend on the place: equal outputs.

## Setup
minibwa of samtools-rs 0.2.3 as GenACGT 26.5 ships it; ours is the same source with the bit-plane kernel (branch `planes`, a7d1e99,
binary SHA-256 4c32c7dbb478…). GenACGT's own pipe: `map --rs-fixmate --rs-output-fmt bam,level=0 -Y -K 50m` into `genacgt-bins split`,
**GRCh38 no-alt only**, three rounds, the modes in turning order, 8 s between runs, the index read beforehand. M5 Pro `-t 18`, M1 Pro `-t 10`.
Modes: *CPU*; *rescue*, the mate rescue on the GPU (what GenACGT uses on the M1 Pro); *extension*, the seed extension on the GPU with
minibwa's kernel (what it uses on the M5 Pro with memory free) and with the bit planes.

**Same output:** eight labs' 1M pairs on GRCh38, two of them on T2T too, SAM against the C minibwa and BAM against the shipped port, modes CPU,
rescue and extension: M5 Pro 60 of 60 the same, M1 Pro 48 of 48 (modes CPU, rescue and extension).

A trap on the way: the first round wrote SAM into `samtools view`, which parses it on one thread and held the fast modes back by 3 to 5 s.
Times of a fast aligner need the pipe it will really have.

## M5 Pro, 8M pairs, seconds (three rounds, the spread is at most 2%)

| lab | CPU | extension, minibwa's kernel (shipped) | extension, bit planes | against the shipped | against the CPU |
|---|---:|---:|---:|---:|---:|
| Nebula | 20.76 | 18.77 | **17.02** | 1.10x | 1.22x |
| tellmeGen | 19.65 | 18.37 | **17.22** | 1.07x | 1.14x |
| WeGene | 16.64 | 14.90 | **14.56** | 1.02x | 1.14x |
| Sequencing.com | 17.65 | 15.45 | **15.14** | 1.02x | 1.17x |
| HG002 NovaSeq | 23.87 | 21.22 | **19.19** | 1.11x | 1.24x |

- The GPU's own time on the same work fell 3.9 to 4.4 times (Nebula 16.8 to 4.3 s, NovaSeq 19.2 to 4.7), and the threads no longer
  wait for it at all (0.2 to 0.8 s before). It idles three quarters of the run: **a still faster extension kernel would bring nothing more here.**
- Peak memory +0.1 to +0.3 GiB (8.5 to 9.2 GiB).

**Insert sizes on all threads** (branch `planes`, 4f2f9d0; three rounds, same records, 60 of 60). minibwa collects the insert sizes of a batch on one
thread while the others wait: 0.44 to 0.48 s of a run. In blocks of 2048 pairs over all threads: 0.17 to 0.19 s.

| lab | bit planes | and insert sizes on all threads | |
|---|---:|---:|---:|
| Nebula | 17.16 | **17.03** | -0.8% |
| Sequencing.com | 15.36 | **14.87** | -3.2% |
| HG002 NovaSeq | 19.41 | **19.20** | -1.1% |

## M1 Pro, 16 GB, 8M pairs, seconds (three rounds, median)

| lab | CPU | rescue (shipped there) | extension, minibwa's kernel | extension, bit planes | bit planes against the fastest of minibwa |
|---|---:|---:|---:|---:|---:|
| Nebula | **52.66** | 56.21 | 71.20 | 86.36 | 0.61x |
| tellmeGen | 50.45 | **48.12** | 66.69 | 79.80 | 0.60x |
| WeGene | 42.74 | **40.19** | 49.52 | 50.74 | 0.79x |
| Sequencing.com | 44.70 | **40.65** | 50.38 | 43.82 | 0.93x |
| HG002 NovaSeq | 61.30 | **53.96** | 69.64 | 73.16 | 0.74x |

tellmeGen's bit planes: rounds 2 and 3, another program ran beside the first. Nebula spreads widest: rescue 52.2 to 59.3, minibwa's kernel 69.1 to 77.6; the rest stay within 9%.
Every run of both Macs: [`data/aligner-modes.csv`](../data/aligner-modes.csv).

**The kernel is not what loses.** With the bit planes the Mac executes the fewest instructions of the four and spends the most time in macOS itself:

| lab | instructions, T: rescue / bit planes | system time, s: rescue / minibwa's kernel / bit planes | page reclaims, millions: the same three |
|---|---:|---:|---:|
| Nebula | 4.43 / 3.12 | 28 / 74 / 177 | 2.7 / 7.7 / 17.2 |
| tellmeGen | 3.93 / 3.18 | 12 / 67 / 150 | 1.0 / 6.7 / 14.9 |
| WeGene | 3.33 / 2.60 | 10 / 26 / 66 | 0.9 / 2.6 / 6.6 |
| Sequencing.com | 3.59 / 2.75 | 9 / 20 / 35 | 0.9 / 2.1 / 3.5 |
| HG002 NovaSeq | 4.86 / 3.66 | 13 / 33 / 103 | 1.5 / 3.4 / 10.0 |

On the M5 Pro with 24 GB the same program on the same NovaSeq reads has 6 s of system time and 0.9 million reclaims. The mode holds 8.4 to 9.3 GiB, the
rescue 7.1 to 7.5. The bit planes look dearer here than minibwa's kernel only because minibwa's own guard gave the GPU 12 of the 48 batches and ours all 48: for each batch
really sent, the system time above the CPU mode is lower with the bit planes in all five labs (Nebula 3.55 against 5.57 s, NovaSeq 1.94 against 2.12).

### It is the memory compressor: proven with a locked index
The GPU mode keeps the state of every read of two batches between its two passes, about 3 GB more than the CPU mode. On 16 GB macOS makes room by compressing pages of
**the index**, which every read needs again at once. The test: the same program with the index locked in memory (`mlock`), so the compressor may not touch it, and the Mac's
count of compressed pages beside each run (`vm_stat`; 16 KiB a page). The bit planes with the insert sizes on all threads (4f2f9d0). Three rounds, medians:

| lab | way | seconds | system time, s | pages compressed, millions |
|---|---|---:|---:|---:|
| Nebula | rescue (shipped there) | 51.99 | 16.8 | 0.7 |
| | rescue, index locked | 49.76 | 6.5 | 0.1 |
| | bit planes | 81.12 | 159.1 | 13.4 |
| | **bit planes, index locked** | **41.82** | 12.8 | 0.6 |
| HG002 NovaSeq | rescue (shipped there) | 53.01 | 11.4 | 0.4 |
| | rescue, index locked | 53.03 | 8.6 | 0.1 |
| | bit planes | 68.48 | 88.4 | 7.1 |
| | **bit planes, index locked** | **49.12** | 13.5 | 0.5 |

So on the M1 Pro too the kernel wins once the index stays in memory: 1.24x and 1.08x over the shipped mode, 1.19x and 1.08x over the shipped mode with its index locked as
well. Nothing was swapped to disk in any run. Every run: [`data/m1-locked-index.csv`](../data/m1-locked-index.csv).

**The M5 Pro has the same flaw, hidden by its 24 GB.** Same reads, output thrown away, three rounds: 0.13 to 0.17 million pages compressed a run, none in the CPU mode. Locking
the index removes them and 2 s of system time, and changes the run by less than 1%. The cure is to hold less between the passes; it is being measured.

## Smith-Waterman's share, measured again
As on 25 December (macOS `sample`, 3 s, busy samples, by source file; the shipped minibwa on the CPU, M5 Pro), on the new sets:

| lab | Smith-Waterman | extension | mate rescue | kernel needed for 1.2x over the CPU | 25 December, wrong sets |
|---|---:|---:|---:|---:|---:|
| Sequencing.com | 44.8% | 35.0% | 9.8% | 1.59x | 40.2% |
| tellmeGen | 39.6% | 32.9% | 6.7% | 1.73x | 48.2% |
| Nebula | 43.7% | 38.9% | 4.8% | 1.62x | 65.8% |
| WeGene | 39.4% | 32.8% | 6.6% | 1.73x | - |
| HG002 NovaSeq | 51.7% | 38.1% | 13.6% | 1.48x | - |

What is left on the CPU with the extension on the GPU (Nebula, the thread pool's phases, 16.2 s in all): finding seeds and chains 9.3 s, pairing with
the mate rescue 3.0, taking the GPU's answers into records 2.2, formatting 0.9, insert sizes 0.5 (on one thread while seventeen wait).

## What it says so far
On GRCh38 the bit planes give 1.02 to 1.11x over the fastest minibwa on the M5 Pro, less than the 1.2x A5 asks for. On the M1 Pro they lose as they are and give 1.08x on the public set (1.24x on
Nebula) with the index locked in memory. This says
nothing about T2T, where the repeats make other work: an earlier change to bwa-mem4's rescue took 8% of its instructions off on T2T and none on GRCh38. A5's verdict
is written when T2T and the version that holds less are measured.
