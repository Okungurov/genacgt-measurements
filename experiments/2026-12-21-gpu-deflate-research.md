# GPU for the per-bin sort/markdup (BGZF deflate on Metal?) — desk research (2026-12-21)

**Status:** No-Go (no measurement: nothing to run)

## Goal
After the GPU seed extension (−3.5% of a whole build), see whether the sort/markdup step per bin could use the GPU.

## Findings
- Per bin the CPU goes to BGZF inflate/deflate (libdeflate, already in samtools-rs and genacgt-bins) and to record
  parsing; the sort itself is in memory and short.
- No DEFLATE/BGZF *compressor* exists for Metal. GPU LZ-style compression is limited by its sequential match search
  (GPU LZSS papers: low throughput). NVIDIA's GDeflate is a different stream format (32 interleaved sub-streams) aimed at
  decompression; its output is not BGZF and samtools/htslib cannot read it. Apple's Metal compression is for textures.
- A GPU path would need a new BGZF-compatible deflate kernel written from scratch, for a step that is ~6.6 of 36 min.

## Verdict
No-Go: no library, a big kernel project, small share of the build.

## Do not retry because
No Metal deflate/BGZF encoder exists (checked 21 Dec 2026); GDeflate output is not BGZF.

## Sources
- NVIDIA nvCOMP GDeflate: https://docs.nvidia.com/cuda/nvcomp/gdeflate.html
- crush-gpu (GDeflate-like, Metal backend, own format): https://docs.rs/crate/crush-gpu/0.1.0
- GPU LZSS throughput: https://par.nsf.gov//servlets/purl/10408698
- Massively-parallel lossless decompression: https://ar5iv.arxiv.org/html/1606.00519
