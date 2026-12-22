# samtools-rs 0.2.2 (2026-12-22)

**Status:** Go — in GenACGT's main (b847d67)

## Goal
Take the release that cuts a contig out of a CRAM without decoding it (`cat -r`), and use it in the night's runs.

## Setup
M5 Pro (18 cores, 24 GB). Release archive, commit 2bcb329. `samtools_rs_all.zsh`: every command the app runs, the port
against samtools and bcftools 1.25, on the same small input.

## Numbers
- Commands: **45 of 45 the same**.
- New in the check: `cat -r` on a CRAM for chrY, chrM and a range: **the same bytes** as samtools 1.25. `cat -r`, `-p` and
  `-q` no longer need the stock samtools.

## Verdict
Go. Whole builds with it run tonight on the M5 and the M1; their times are not in this page yet.

## Next
Haplogroups read from a chrY and chrM cut out of the CRAM this way, without a BAM.
