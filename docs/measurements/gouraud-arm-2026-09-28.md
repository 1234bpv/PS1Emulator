# Measurements and validation of Gouraud ARM (+&r) and the rejected 8bpp span

**Date:** 2026-09-28  
**Phones:** Nokia N95 8GB (OMAP 2420, 330.24 MHz), Nokia E90 (OMAP 2420, 330.24 MHz), Nokia C5-00.2 (ARM11, COM5 SPP).  
**Accepted core commit:** `cb47fc6cc5acabab56f4c88ebeb10167439170c8` in `pcsx_rearmed/` (`perf(gpu): avoid stack spill in gpuLightingTXTGouraudARM`).
**Release binary:** `ps1stage1.exe` (1 345 764 bytes, SHA256: `39e20e8e380742787c0e03cd215e1cc981483c6d57492c436837f86d22b860ad`).

---

## 1. Summary of the optimisation study

Two independent optimisation paths of the rasteriser `gpu_unai` were investigated:
1. **Accepted (+&r):** The `+&r` constraint in the inline assembly of `gpuLightingTXTGouraudARM` (`plugins/gpu_unai/gpu_inner_light_arm.h`). It removes the register spill to the stack (stack spill) on every pixel, saving 1 instruction and 2 memory accesses per opaque texel.
2. **Rejected (CF0c1 8bpp Span ASM):** The assembly span `poly_8bp_lgd0m0std_asm` (`CF=0x0c1`). Fully correct, but on the physical N95 it showed a median slowdown of +0.22% (30 255 ms vs 30 190 ms). Under the zero-gain rule the code base was not made more complex, and the trial was archived.

---

## 2. Standalone verification (Unicorn ARM1136)

- **Gouraud `+&r`:** 2 715 600 checks (GCCE 4.6.3 + Unicorn ARM1136 at optimisation levels `-O2`, `-O3`, `-Os`) against the base code `7287742`.
  - Full coverage of the register ABI, preservation of the 15th bit of the mask, RGB colour saturation and boundary values.
  - Discrepancies: **0 / 2 715 600**.
  - Test bench: `tests/gouraud_arm_equivalence/run.py`.
- **CF0c1 8bpp Span ASM:** 281 cases (71 663 pixels) in Unicorn against the compiled C++ `gpuPolySpanFn<0xc1>`.
  - Preservation of the 43 existing assembly functions: the first 11 772 bytes of the `.text` section in `gpu_arm.o` are 100% byte-identical to `before.o`.
  - Discrepancies: **0 / 281**.

---

## 3. Hardware equivalence of VRAM (Nokia N95 8GB)

On the Nokia N95, 5 control VRAM dumps (`ps1_vram*.bin`) were taken at exact guest cycle counts:

| Control snapshot / Game | Frame range | Base (A0) MD5 | Candidate (+&r) MD5 | Span (8bpp) MD5 | Guest cycles | Match |
|---|---|---|---|---|---|---|
| **Gran Turismo** (frame 8000) | 7700..8300 (600f) | `d91f60986b801d13d5182c39aced7429` | `d91f60986b801d13d5182c39aced7429` | `d91f60986b801d13d5182c39aced7429` | 394 683 185 | **Golden (100%)** |
| **Crash Bandicoot** (frame 4800) | 4700..5300 (600f) | `82afbcc143642aa49cd2bc9a6a76e3d8` | `82afbcc143642aa49cd2bc9a6a76e3d8` | `82afbcc143642aa49cd2bc9a6a76e3d8` | 2 996 210 503 | **Identical** |
| **Crash Bandicoot** (frame 5000) | 4700..5300 (600f) | `768284da5cc40a96d30ea5f8d04c0eb0` | `768284da5cc40a96d30ea5f8d04c0eb0` | `768284da5cc40a96d30ea5f8d04c0eb0` | 2 996 210 503 | **Identical** |
| **Crash Bandicoot** (frame 5200) | 4700..5300 (600f) | `1a0310e49fc6522e93809876bbf11c61` | `1a0310e49fc6522e93809876bbf11c61` | `1a0310e49fc6522e93809876bbf11c61` | 2 996 210 503 | **Identical** |
| **WipEout** (frame 8500) | 8200..8800 (600f) | `51abc0da058028d34359c5ee29dcc867` | `51abc0da058028d34359c5ee29dcc867` | `51abc0da058028d34359c5ee29dcc867` | 676 923 192 | **Identical** |

All runs ended with `EXIT 0 Kill`, with no memory anomalies or rendering failures.

---

## 4. Physical speed measurements (Nokia N95 8GB)

### 4.1. Gouraud `+&r` Candidate vs Base (Crash Bandicoot, 600 frames, no dumps)

Six consecutive runs with alternating binaries (Base: 1 345 924 B vs Candidate: 1 345 764 B), the same guest cycle count 2 996 210 503, stable DSA (`active=1 fbOk=1 rowCopy=0 tries=10`):

| Run | Variant | Execution time (`pass ms`) | Paired delta ($B_n - A_n$) |
|---|---|---|---|
| 1 (A1) | Base | **30 638** | — |
| 2 (B1) | Candidate | **30 164** | -474 ms (-1.55%) |
| 3 (A2) | Base | **30 428** | — |
| 4 (B2) | Candidate | **30 203** | -225 ms (-0.74%) |
| 5 (A3) | Base | **30 397** | — |
| 6 (B3) | Candidate | **30 155** | -242 ms (-0.80%) |

- **Base:** median **30 428.0 ms** (sample: 30 638, 30 428, 30 397 ms; spread 241 ms).
- **Candidate:** median **30 164.0 ms** (sample: 30 164, 30 203, 30 155 ms; spread 48 ms).
- **Median delta:** **-264.0 ms (-0.87%)** of run duration under this load (saving ~0.44 ms/frame).
- **Conclusion:** a stable gain in all 3 pairs on a scene where Gouraud predominates (Crash).

### 4.2. CF0c1 8bpp Span ASM vs Candidate (Crash Bandicoot, 600 frames, no dumps)

Six alternating runs of Candidate vs Span (1 345 728 B):

| Run | Variant | Execution time (`pass ms`) | Paired delta ($B_n - A_n$) |
|---|---|---|---|
| 1 (A1) | Candidate | **30 125** | — |
| 2 (B1) | Span | **30 255** | +130 ms (+0.43%) |
| 3 (A2) | Candidate | **30 201** | — |
| 4 (B2) | Span | **30 294** | +93 ms (+0.31%) |
| 5 (A3) | Candidate | **30 190** | — |
| 6 (B3) | Span | **30 213** | +23 ms (+0.08%) |

- **Candidate:** median **30 190.0 ms** (30 125, 30 201, 30 190 ms).
- **Span:** median **30 255.0 ms** (30 255, 30 294, 30 213 ms).
- **Median delta:** **+65.0 ms (+0.22%)** (span is slower than candidate; a formal noise limit was not established).
- **Archive of the rejected trial:** `plans/runs/2026-09-28_gemini/rejected-8bpp/` (source files `gpu_arm.S`, `gpu_arm.h`, `gpu_inner.h`, patch `rejected-8bpp.patch` and the full test bench `gpu8_span_equivalence`).

---

## 5. Results on the Nokia E90 and status of the Nokia C5-00.2

1. **Nokia E90 (Gran Turismo 600f DSA):**
   - The VRAM `ps1_vram8000.bin` of the Base and Candidate variants is byte-identical (1 048 647 B, SHA256 `e2003300...`, final cycle 394 683 195).
   - Speed (4 runs A/B/A/B): Base 34 573 / 34 115 ms (median 34 344 ms), Candidate 34 056 / 34 169 ms (median 34 112.5 ms, Δ -0.67%).
   - Because the second candidate run showed a regression of +54 ms and the spread lies within 0.3%, the speed result on the E90 is classified as **indeterminate (within hardware noise)**.
   - The original state of the phone was fully restored.
2. **Nokia C5-00.2:**
   - COM port `COM5` (SPP) detected; daemon active (`IDLE`, memory 180.7 MB).
   - Only read operations were performed (`INFO`, `STATUS`, `LS`, `STAT`, `GET` of a 20-byte hash).
   - An attempt to `GET` a large binary stalled at 160 KB because the deployment script has no client-side ReadTimeout. No writes to the phone were made, and the state of the original remote EXE remains unverified. Hardware speed tests were **not run (NOT RUN / BLOCKED)**.

---

## 6. Measurement limits (Measured Limitations)

- The measured gain of -0.87% applies only to the specific Crash Bandicoot scene (frames 4700→5300), where Gouraud rasterisation makes up a significant share of the load.
- No claims are made about the overall FPS gain for the whole PS1 game library, or about a proven global gain on games dominated by textured spans without Gouraud (for example, GT or WipEout).
- The N95 clock frequencies were recorded as point snapshots of the registers (330.24 / 165.12 MHz) before and after the tests, not by continuous monitoring.

---

## 7. Final release artifacts

| Artifact | Size (bytes) | SHA-256 |
|---|---|---|
| `ps1stage1.exe` | 1 345 764 | `39e20e8e380742787c0e03cd215e1cc981483c6d57492c436837f86d22b860ad` |
| `ps1emu_min.sis` | 601 680 | `99122a7e195516bf18b4ad940a80962e46010ab6636aab86f127ba84141a2708` |
| `ps1emu_full.sis` | 601 800 | `7ed7f39f326e1da96da07ecfb53f67475ef5d43e40b4bb9001fac2db85dc11a1` |

The release archive with hashes is kept in `plans/runs/2026-09-28_gemini/release-package/`.
