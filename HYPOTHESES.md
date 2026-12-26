# Hypotheses: what we want to know, and what would prove us wrong

Agreed on 23 December 2026.

Each hypothesis is written here **before** it is measured, with the number that confirms it and the number that refutes it.
The commit's date shows which came first. The result is published either way, with the raw numbers and the script.

## Rules

1. **Written first.** Claim, data, tools and thresholds stand here before the first counted run. A later change is a dated line
   under the hypothesis, never a silent edit. Trial runs that only check a script are marked as such and never counted.
2. **Three answers.** *Confirmed*, *refuted*, or *not settled*, when the result lies between the two numbers or within the noise.
   "Not settled" is a result and is published too.
3. **Noise is measured, not guessed.** The same tool runs against itself (A/A) in the same session. A difference no larger than
   the A/A spread is not a difference.
4. **Correct first, fast second.** Kernels: the same result as the reference, bit for bit or within a tolerance written
   beforehand. Whole tools: accuracy against a public truth set. A time without this check is not published.
5. **Public data decides.** The verdict comes from data anyone can download (GIAB HG002, CHM13, 1000 Genomes) or generate from a
   fixed seed. Our labs' kits may stand beside it as a second look, named by lab and coverage, and never decide.
6. **Each tool at its best.** Its newest release, its own binary or build flags, the settings its authors recommend for this
   case. The full command line and the binary's SHA-256 are in the page.
7. **The authors see it first.** When a result goes against somebody's tool, its authors get the commands and the numbers a week
   before the page, and their answer is linked from it.
8. **A fair run.** An idle Mac on mains power, warm file cache, tools in alternating order. Whole tools: at least 3 rounds.
   Kernels: at least 10. Median and spread are given. A run that swaps does not count as a time, only as a memory result.
9. **Two Macs.** M5 Pro for the main numbers, M1 Pro as the control. The verdict is per Mac.
10. **One command repeats it.** `reproduce/<ID>.sh` fetches the data by SHA-256, runs, checks and writes a JSON file. A small
    version (chromosome 20) fits a 16 GB Mac. Results from other people's Macs are listed on the page under their names.
11. **Mistakes stay visible.** A wrong number is corrected with a date and the reason, and the old one stays readable.

**Our interest, stated:** GenACGT uses minibwa and samtools-rs, so we gain when they win. Rules 5, 6, 7 and 10 are there for that.

## G. Which work is worth moving to a Mac's GPU

Code: `applegpu-bio-bench` (MIT), to be opened together with the results of G2 to G4; its `PLAN.md` and `METHOD.md` hold the
full method. "CPU" is always the fastest CPU version we have.

| ID | Claim | Confirmed when | Refuted when | State |
|---|---|---|---|---|
| G1 | The GPU has more memory bandwidth to offer than the CPU | GPU triad at least 1.2x the CPU's | 1.0x or less | M5 Pro: 216 against 248 GB/s (0.87x), **refuted**; measured before this list existed. M1 Pro: 160 against 143 GB/s (1.12x), between the two |
| G2 | Smith-Waterman, scores only, 150 bp: the GPU wins | at least 1.2x end to end from some batch size on, memory at most 2x | under 1.2x at every batch size | M1 Pro: **confirmed**, 1.22x at 1.8 times the memory. M5 Pro: 1.41x but 3.1 times the memory, neither ([26 Dec](experiments/2026-12-26-gpu-smith-waterman.md)) |
| G3 | The same with band, Z-drop and CIGAR, 150 bp to 10 kbp | as G2, for each length on its own | as G2 | 150 bp: **confirmed** on the M1 Pro (1.25x), on the M5 Pro 1.78x but 2.4 times the memory. 500 to 1,000 bp: **refuted** on the M1 Pro (0.75x at best), on the M5 Pro 1.68x but 2.5 times the memory. From 1 kbp on: **refuted** on both, 0.6x at best (the same page) |
| G4 | Hard regions (satellites, duplications, chrY) take the GPU's lead away | lead on T2T-Hard at most 0.8 of the lead on Standard | 0.95 or more | **Refuted** without Z-drop (0.99 to 1.02) and on long reads; short pairs with Z-drop are between, 0.84 to 0.87 (the same page) |
| G5 | A CPU + GPU pipeline beats either alone for a k-mer filter | at least 1.2x the better of the two | under 1.2x | to do |
| G6 | Relationship matrix and PCA: the GPU beats Accelerate | at least 1.2x, PC1 to PC10 as in FP64 | under 1.2x, or the components differ | to do |
| G7 | The M5 GPU's matrix blocks really work in our networks | per GPU core, the M5 gains over the M1 at least 2x more in a matrix product than in a plain shader | under 1.2x more | to do |

## A. Aligners on Apple silicon

| ID | Claim | Confirmed when | Refuted when | Data |
|---|---|---|---|---|
| A1 | bwa-mem4 is the fastest short-read aligner on Apple silicon | at least 10% less wall time than the fastest minibwa, in every round | minibwa as fast or faster | HG002, Illumina 2x150, whole GRCh38 without ALT |
| A2 | minibwa's speed costs no accuracy | F1 against GIAB within 0.0005 (SNP) and 0.001 (indel) of bwa-mem4's, same caller | worse by more than that | HG002 calls, and simulated CHM13 reads whose true place is known. **Calls: confirmed** with both callers; **known places: refuted**, 0.43 points fewer confident reads, nearly all in repeats ([26 Dec](experiments/2026-12-26-minibwa-accuracy-hg002.md)) |
| A3 | bwa-mem4 is usable on a 16 GB Mac, index included | the index is built or fetched, and it aligns without swap | either is impossible | the same. **Confirmed** on T2T: index in 57 s, a whole kit without swap ([25 Dec](experiments/2026-12-25-bwa-mem4-16gb-no-swap.md)) |
| A4 | Long reads: minimap2 gains from the GPU | at least 1.2x, the same records | under 1.2x, or records differ | HG002, HiFi and ONT |
| A5 | An aligner of our own is worth writing | A1 to A4 and G2 to G4 show a part we can make faster, enough for 1.2x of the whole aligning step | no such part | no run of its own, only the arithmetic below |

**A5's arithmetic.** Smith-Waterman is 39 to 53% of minibwa's CPU time
([measured 19 December](experiments/2026-12-19-sw-profile.md)). With the rest unchanged, 1.2x of the whole step needs a kernel
1.75x faster at 39% and 1.46x at 53%. Below that, an own aligner is not worth its upkeep, whatever its kernel does alone.

*25 December 2026:* measured again after minibwa's own speed-ups, the share is 40 to 66%
([page](experiments/2026-12-25-sw-profile-again.md)). The threshold, 1.2x of the whole step, is the same; the kernel it needs
is now 1.71x at 40% (Sequencing.com), 1.53x at 48% (tellmeGen) and 1.34x at 66% (Nebula).

**A2, how it is decided** (written 25 December 2026, before the runs). *Calls:* HG002, NovaSeq PCR-free 30x, on GenACGT's GRCh38 (no ALT), both
aligners as the app ships them, chromosomes 1 to 22 inside GIAB v4.2.1's confident regions, compared by position, alleles and zygosity. Two callers,
bcftools as GenACGT calls and DeepVariant 1.10: confirmed only if SNP and indel hold with both, refuted for a caller by its name otherwise. DeepVariant
was trained on HG002 (chr20 to 22 left out) and on bwa mem's alignments, so chr20 to 22 get a line of their own. *Reads with a known place:* 10 million
pairs drawn from CHM13 with variants and with a real run's qualities; it holds if minibwa places at MAPQ 20+ at most 0.1 percentage points fewer reads
rightly than bwa-mem4 and at most 0.01 points more wrongly. *Known already:* on hs37d5 with a HiSeq kit (14 November, an older minibwa, bcftools)
minibwa's F1 was 0.0001 lower for SNPs and **0.0020 lower for indels**, a miss.

*26 December 2026:* both parts have run ([page](experiments/2026-12-26-minibwa-accuracy-hg002.md)). F1, minibwa less bwa-mem4: bcftools +0.0005 (SNP) and
+0.0016 (indel), DeepVariant -0.0002 and +0.0002; the miss of 14 November did not come back. Reads with a known place at MAPQ 20+: 91.97% right against
92.40%, 0.0035% wrong against 0.0043%. So minibwa costs nothing where GIAB can see, and is less sure of its reads inside repeats, where GIAB does not look.

## T. The complete genome (T2T-CHM13) in place of GRCh38

| ID | Claim | Confirmed when | Refuted when | Data |
|---|---|---|---|---|
| T1 | chrY and chrM cut from a CRAM by whole containers (`cat -r`) replace a decoded cut | the same reads, at least 2x less wall time | reads differ, or under 1.2x | HG002 on CHM13 |
| T2 | CHM13 places a man on the Y tree at least as deep as GRCh38 | no sample shallower, at least one deeper | any sample shallower for a reason that is not a tree error | public 1000 Genomes men of different haplogroups |
| T3 | Small variants on CHM13 are at least as accurate as on GRCh38 | F1 no lower, SNP and indel apart | lower in either | HG002 with the T2T-Q100 truth on both references |

## Settled already

Measured before this list existed, without thresholds written beforehand.

| Claim | Answer | Page |
|---|---|---|
| A map of unique places lets easy pairs skip the aligner | refuted: 1.08x at most | [19 Dec](experiments/2026-12-19-t2t-fastpath-nogo.md) |
| Compiler flags or a better NEON layer speed Smith-Waterman up | refuted: under 1% | [19 Dec](experiments/2026-12-19-sw-profile.md) |
| Another language or SME2 beats C++ with NEON for Smith-Waterman | refuted: Rust equal, SME2 26 against 118 GCUPS | [25 Dec](experiments/2026-12-25-cpu-language.md) |
| The GPU can compress a sorted BAM's blocks for us | rejected on paper, not measured | [21 Dec](experiments/2026-12-21-gpu-deflate-research.md) |
| BAQ belongs on the GPU | refuted: its share is too small | [22 Dec](experiments/2026-12-22-baq-share.md) |
| CPU and GPU sharing minibwa's extension calls beat either alone | yes: 1.8 to 2.0x the better one, 2.5 to 2.8x minibwa as shipped, that step alone; seen in G3's runs, not claimed beforehand | [26 Dec](experiments/2026-12-26-gpu-smith-waterman.md) |
| minibwa's seed extension gains from the GPU | M5 Pro: yes while memory is free; M1 Pro: no | [21 Dec](experiments/2026-12-21-minibwa-gpu.md), [22 Dec](experiments/2026-12-22-gpu-or-memory.md) |

## Order

G2 to G7, then A1 to A4, then A5, which needs both. T1 to T3 depend on neither.
