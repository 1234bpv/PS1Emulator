# What was tried and measured

This document collects the hypotheses that were tested while porting PCSX-ReARMed to Symbian
phones, the optimisations that were tried, and the approaches that were dropped, each with the
measurement behind it. It covers the code of this release (the state of 8 November 2026) and
the research done up to that date. Later work is not described here.

Each entry gives the question, how it was checked, the result with its conditions, and a
verdict: *confirmed*, *refuted*, *rejected* (tried and not kept), *kept* (tried and kept) or
*open*. Values marked *computed* are derived from the measured ones by the formula given next to
them. "Source" names the working note or report where the measurement is recorded. These working
notes are kept in the author's private working repository; the game speed series of October
2026 is public in [`docs/measurements/`](measurements/).

## Conditions that apply throughout

- **Phones.** Nokia N95 8GB (TI OMAP 2420, ARM1136 at 330 MHz stock, PowerVR MBX), Nokia E90
  (the same chip, larger screen), Nokia C5-00.2 (ARM11 at about 600 MHz, no 3D chip). Most
  measurements were made on the N95.
- **Clock.** The N95 can be overclocked at run time (multiplier 111 gives 426 MHz). Most records
  here were taken at the stock clock: those of 15 August 2026, the counter runs of 29–30 August
  (whose cycle counts give 330–331 MHz) and the September records. Some were taken at 426 MHz (the
  A3 report of 2 October 2026), and the journal entries of 24–25 August say 426 MHz without a
  register reading. Every entry states the clock as its record gives it, and says so when the
  clock comes only from the journal's wording. The phone's own clock report (`HAL::ECPUSpeed`) is
  wrong on the N95; where the clock was checked, it was read from the processor registers or
  derived from the cycle counter.
- **Benchmark scenes.** Until 29 August 2026 most runs replayed a recorded input trace of 6099
  frames from power-on (the "standard trace"). What that replay showed changed between 25 and
  28 August: up to 25 August it reached a race (the screenshot of frame 6000 on 24 August shows
  lap 1/2), while from 28 August the same trace played the menus and the intro video (section
  14.1). From 29 August gameplay was measured from saved states: Gran Turismo from frame 7700
  (`loadstate7700`, 600 or 2000 frames of racing) and Crash Bandicoot from frame 4700. Numbers from
  different scenes are not comparable.
- **Repeat spread.** Two runs of one build differed by 0.13–0.30 % on 2 August 2026; on the
  standard trace of 29 August the spread of the total was about 0.9 %, almost all of it in
  emulation, while `blitFill` stayed within 0.07 %. In the October game series the largest spread
  was 3.2 %. Differences smaller than the spread are reported as such. The N95 sometimes enters a
  state in which the same run takes much longer on the same verified clock; such series were
  repeated (section 11.3).

## The main findings in short

- Symbian 9 lets a self-signed application with no capabilities write and run its own code in an
  `RChunk` (1.1); the recompiler needed fixes that only the phone revealed, the most important of them
  structural: the translation cache lies 1.9 GB from the program (2.1).
- In gameplay the software rasteriser is half of the run (5.1); its time goes on pixels, the row
  loop and the span call, not on cache misses from textures or frame buffer writes (5.3, 6.2).
- Most stalls are waits for cache misses; an instruction scheduler in the recompiler would gain
  0.06 % (3.3). Prefetching hurts in the hot loops (5.11).
- Drawing through the PowerVR MBX is not faster than the software rasteriser on this phone, and GL
  output costs five times the processor time of direct screen output (7.1, 7.6); the old Symbian
  port needed the 3D chip only to scale its output (7.7).
- The frame splits into 62 % core-bound, 19 % bus-bound and 19 % fixed work (11.1); the 426 MHz
  overclock speeds twelve games up by 27.7–31.6 % (11.2).
- A blocking offload to the C55x DSP lost all 360 comparisons in every job (10.1). Correct audio
  pitch (WSOLA) cost almost a quarter of the speed at first and about 6 % after the search was
  rewritten with `SMLAD`, but it leaves a 200 Hz seam, so it is off by default (9.4–9.6).
- Several early conclusions were wrong because of the measurement itself: a benchmark trace whose
  content changed without notice, a benchmark line on the wrong output path, a dimming screen, silent limits in
  the renderer, stale binaries (section 14).

## Contents

1. [Running generated code under platform security](#1-running-generated-code-under-platform-security)
2. [Bringing up the dynamic recompiler](#2-bringing-up-the-dynamic-recompiler)
3. [Tuning the dynamic recompiler](#3-tuning-the-dynamic-recompiler)
4. [Compiler and build flags](#4-compiler-and-build-flags)
5. [The software rasteriser](#5-the-software-rasteriser)
6. [Memory and cache](#6-memory-and-cache)
7. [OpenGL ES and the PowerVR MBX](#7-opengl-es-and-the-powervr-mbx)
8. [Showing the frame](#8-showing-the-frame)
9. [Sound](#9-sound)
10. [The C55x DSP](#10-the-c55x-dsp)
11. [Clocks](#11-clocks)
12. [The phones compared](#12-the-phones-compared)
13. [Input](#13-input)
14. [Measurement method and its traps](#14-measurement-method-and-its-traps)

## 1. Running generated code under platform security

### 1.1 `RChunk::CreateLocalCode` gives memory that is writable and executable at once

**Question.** A dynamic recompiler writes ARM code and runs it. Symbian 9 platform security
restricts executable memory. Does a local code chunk allow writing and executing without
switching permissions, and does it need any capability?

**How.** A probe (`ps1stage0`, `CAPABILITY None`, self-signed) on the N95 with firmware
v20.0.016, repeated after flashing v35.0.001: write a few instructions into the chunk, call
`User::IMB_Range()`, jump to them.

**Result.** The code ran and returned the expected value (42); `err=0` with `CAPABILITY None`;
growing the chunk with `Adjust` worked and code in the grown part ran too; committing the full
16 MB translation cache succeeded. Firmware v35.0.001 gave the same answers.

**Verdict.** Confirmed. `NO_WRITE_EXEC` stays undefined, so the recompiler never switches page
permissions; no capability is needed. Source: development journal, 29–30 July 2026.

### 1.2 `IMB_Range` costs 63 µs per 4 KB, and its necessity was not proven by the probe

**How.** 1000 calls on a 4 KB range on the N95 at 332 MHz, on both firmware versions.

**Result.** 63 ms per 1000 calls, i.e. 63 µs per call (about 21 000 cycles, *computed*:
63 µs × 332 MHz). Rewriting 8 bytes of just-executed code *without* `IMB_Range` still returned
the new result, but the probe could not show that the instruction cache had been filled.

**Verdict.** The cost is measured. Whether the call is strictly necessary stays *open*; it is
kept, because correctness matters more than one ambiguous observation. Source: development
journal, 29 July 2026.

### 1.3 The PC emulator EKA2L1 is not evidence for the recompiler

**Result.** In EKA2L1 `IMB_Range` cost 1 ms per 1000 calls (a stub) and the memory query was not
implemented; the recompiler died there on `uadd8`, which the emulator's ARM backend does not
implement. None of the recompiler defects found on the phone (section 2.1) appeared in EKA2L1.

**Verdict.** Confirmed as a rule: only the phone decides whether the recompiler works.
Source: development journal, 29–30 July 2026.

## 2. Bringing up the dynamic recompiler

### 2.1 Defects that appeared only on the phone

**Result.** On the N95, 30 July 2026, the recompiler ran generated code after these fixes: (a) an
oversized `EPOCSTACKSIZE` made the loader refuse the process silently, (b) the same stack limit
applied to threads (`KErrTooBig`), (c) a 64 KB local `struct compile_state` overflowed the
stack in the prologue and was moved to file scope as upstream does with similar tables,
(d) `get_trampoline` looked for free slots by `== NULL` while an `RChunk` is not zero-filled, and
(e) the translation cache was placed 1.9 GB away from the program, out of reach of `B`/`BL`
(±32 MB); the fix falls back to a trampoline inside `genjmp`, the single place every branch
encoding goes through.

**Verdict.** Kept (fork commits of 30 July 2026, including `f0ece35`). The guess that 80 KB of
stack was simply too small was wrong: the cause was the one large local structure.

### 2.2 First speed: 1.59 times the interpreter, on an empty workload

**How.** 299 frames without a disc (the HLE BIOS loops in its own trap), N95 at 332 MHz,
firmware v20.0.016.

**Result.** Interpreter 10 392 ms, recompiler 6546 ms; ratio 1.59 (*computed*). The guest cycle
counters differed by 926 cycles in 169 million (0.0005 %), and the video memory after the run
matched the reference bit for bit. Interpreter runs of the same 299 frames varied between
10 392, 10 533 and 22 930 ms.

**Verdict.** Confirmed as a correctness check, not as a game speed figure. Source: development
journal, 30 July 2026.

### 2.3 The Gran Turismo crash was an upstream recompiler bug

**Question.** Under the recompiler (never under the interpreter) Gran Turismo crashed with
`KERN-EXEC` about two minutes into a race.

**How.** A frame-indexed input recorder and player reproduced the crash on the same frame
unattended; a watchdog thread kept a rolling copy of the main thread's stack to recover the
faulting address.

**Result.** `c2op_call_rgb_func()` in `assem_arm.c` reloaded `r0` with the GTE register pointer
only when flags or IR were needed, but always called `gteMACtoRGB` afterwards. When a GTE
operation needed neither, the helper got the previous C call's return value in `r0` and
faulted on its first load.

**Verdict.** Confirmed and fixed by reloading the pointer unconditionally (fork commit
`93c2b47`, 2 August 2026); a full race then played without a crash.

## 3. Tuning the dynamic recompiler

Entries 3.1–3.3 were measured on the N95 with hardware performance counters on the Gran Turismo
race scene (600 frames from frame 7700, sound off), at 330–331 MHz as checked by
`cycles × 64 / time`; runs whose cycle count did not match the clock were discarded. Entries 3.4
and 3.5 were timed on the standard trace without counters.

### 3.1 Turning off the Cortex-A8 branch prediction hack: kept, 0.6 %

**Result.** `CORTEX_A8_BRANCH_PREDICTION_HACK` pads code with `add rN,rN,#0` and writes the PC
instead of branching; neither helps the single-issue ARM1136. With the hack off: 22 999 and
22 972 ms; with it on: 23 131 and 23 113 ms. Cycles 7.584 against 7.629 billion, instruction
cache misses 29.03 against 29.39 million. The frame and the guest cycle counter were unchanged.

**Verdict.** Kept. A test of the same idea on 4 August 2026 had shown nothing, but it was timed
by wall clock only and with a different core library. Source: optimisation plan, 30 August 2026.

### 3.2 Turning off the self-modifying code check: refuted

**Result.** Without the recompiler's check for writes into translated code
(`NDHACK_NO_SMC_CHECK`) the BIOS does not boot at all (black screen).

**Verdict.** Refuted as a whole. A cache hint was used instead: the `invalid_code` byte that the
check reads is now requested with `pld` at the start of `store_assemble`, before the store is
emitted. Three runs against two: 22 954 ms and 7.570 billion cycles against 23 019 ms and 7.593
billion, i.e. −0.28 % of time (*computed*: (22 954 − 23 019) / 23 019). The frame is identical;
the guest cycle counter moved from 394683187 to 394683190 reproducibly, because the extra
instruction moves block boundaries. Kept (fork commit `9aed513`). Source: optimisation plan,
30 August 2026.

### 3.3 An instruction scheduler in the recompiler would gain almost nothing

**Question.** Performance counter event 0x02 (stall waiting for data) counted 1.369 billion of
7.594 billion cycles, 18 % of the run. Would a scheduling pass that separates loads from their
use recover a large part of it?

**How.** A probe build (`NDRC_LOAD_NOP_PROBE`) inserts one `mov sp,sp` after every guest load. If
that cycle was idle anyway, the run does not slow down and the stall counter falls by the same
amount.

**Result.** The stall counter fell by 4 301 312 cycles, 0.0569 % of the run. An earlier reading of
the same runs gave 43 million cycles (0.57 %); that was an arithmetic error, corrected on
28 September 2026 from the raw logs.

**Verdict.** Refuted: the stalls are almost entirely waits for cache misses, not badly ordered
instructions. No scheduler was written. Source: optimisation plan, 30 August 2026, with the
correction of 28 September 2026.

### 3.4 Grouping the cycle checks at block boundaries: at most 2.5 %, not done

**How.** The fast path at a block boundary is two instructions (`adds r10` and a not-taken `bpl`).
Eight `mov r0,r0` were inserted exactly there and the 6099-frame standard trace timed (29 August
2026; menus and video, see 14.1).

**Result.** 181 809 ms with the padding against 165 231 ms in the base run, 16.6 s, about 2.1 s per
instruction (*computed*: 16.6 / 8). The base run was taken in the early morning and the padded one
in the afternoon; against the nearest base run of the afternoon (166 234 ms) the difference is
15.6 s. Either way the ceiling is about 2.5 % (*computed*: 2 × 2.1 / 165), and only if the check
could be removed entirely, which it cannot (`adds` must stay to count cycles). The extra
instructions also enlarge the generated code, so the real price per instruction is lower.

**Verdict.** Rejected: fractions of a percent against the risk of hangs and audio desync. The
clock is not recorded with these runs; the counter runs of the same days show 331 MHz. Source:
development journal, 29 August 2026.

### 3.5 Asynchronous CD reading gave nothing

**How.** A reader thread (`USE_ASYNC_CDROM`, 16 buffers) on the 6099-frame standard trace, one
run per variant (clock as in 3.4).

**Result.** `cdRead` 7.42 s without it, 7.65 s with it, 7.71 s with a normal-priority thread.
One read costs about 0.67 ms (*computed*: 7.7 s / 11 431 reads), and that is zlib decompression
inside the PBP image, not waiting for the card. On a single core there is nothing to overlap.

**Verdict.** Refuted; the code was removed. Source: development journal, 29 August 2026.

## 4. Compiler and build flags

### 4.1 GCCE 4.6.3 for the core: 2–4 % faster than CSL GCC 3.4.3

**How.** The same tree built with each compiler, N95 at 426 MHz, three alternating runs each on
three scenes (Crash from frame 4700, Gran Turismo from frame 7700, the Gran Turismo intro
video); medians. The output dumps matched the reference in all 18 runs.

**Result.**

| Scene | `total`, CSL 3.4.3 → GCCE 4.6.3 | `emu` |
|---|---|---|
| Crash | 28 821 → 28 239 ms (−2.0 %) | 25 589 → 24 982 ms (−2.4 %) |
| Gran Turismo | 24 732 → 23 800 ms (−3.8 %) | 22 938 → 22 008 ms (−4.1 %) |
| Intro video | 7449 → 7103 ms (−4.6 %) | 6604 → 6265 ms (−5.1 %) |

The rasteriser time did not change, because the GPU library is built with GCCE 4.6.3 in both
cases. On the video scene the spread of the base build (7207–7727 ms) covers the difference.
A control with `DISABLE_MEM_LUTS=1` added to the 3.4.3 build (one of the two differences
between the build scripts; the other is `-fno-unit-at-a-time`, which the SDK passes to 3.4.3)
did not explain the gain. The executable grows by 64 KB (4.5 %).

**Verdict.** Kept: the core has been built with GCCE 4.6.3 since 2 October 2026. Source: report
on the A3 optimisation round, 2 October 2026, section 13. An earlier comparison of 20 September
2026, which advised keeping CSL 3.4.3, is superseded by this one.

### 4.2 `-mtune=arm1136j-s -fomit-frame-pointer` for the 3.4.3 core build: no effect

**Result.** The core library built with and without these flags differed only in 8 header bytes
(checksum and timestamp), so no phone measurement was needed.

**Verdict.** Refuted for CSL 3.4.3. Source: A3 report, 2 October 2026, section 12.1.

### 4.3 A smaller rasteriser (`-Os`) is slower

**Result.** Building the rasteriser with `-Os` halved its code (437 to 212 KB) and made its time on
the gameplay scene longer: `gpuRaster` 38 834 against 36 413 ms (Gran Turismo from frame 7700,
2000 frames; the base is the instrumented build of the same day; the whole `-Os` run took
75 738 ms). One run each; the clock is not recorded with these runs, the counter runs of the same
day show 331 MHz.

**Verdict.** Refuted that the instruction cache limits the rasteriser; the template expansion of
`gpu_unai` costs code size but pays for itself in time. Source: development journal,
29 August 2026. The instruction cache is not innocent for the whole program, though: section 6.1.

### 4.4 Letting the compiler see register pressure: kept, 3.4 % fewer memory accesses

**How.** `-fsched-pressure` (scheduling aware of register pressure) and `-fno-caller-saves` for the
rasteriser, three runs per build, Gran Turismo race scene, 330 MHz, performance counters.

**Result.**

| Build | Time | Cycles | Data accesses | Rasteriser |
|---|---|---|---|---|
| base | 22 954 ms | 7.570 billion | 1045.1 million | 10 452 ms |
| `-fsched-pressure` | 22 891 ms | 7.549 billion | 1025.5 million | 10 340 ms |
| and `-fno-caller-saves` | 22 862 ms | 7.536 billion | 1009.9 million | 10 329 ms |

35.2 million fewer accesses (3.4 %), the rasteriser 1.2 % faster, cache misses unchanged at
95.92 million: the removed accesses were stack spills, which hit the cache. Frame and guest
cycle counter identical. `-fno-gcse`, `-fno-tree-pre`, `-fira-algorithm=priority` and
`-fira-region=one` were rejected by counting stack accesses in the four `gpuDrawPoly*`
functions before going to the phone.

**Verdict.** Kept. Source: optimisation plan, 30 August 2026.

## 5. The software rasteriser

Unless stated otherwise, entries here use the Gran Turismo race scene from frame 7700 on the N95,
29–30 August 2026. The clock is not recorded with every one of these runs; the counter runs of
the same days show 330–331 MHz.

### 5.1 In gameplay the rasteriser is half of the run

**Result.** 2000 frames of the race scene, one run: total 72 103 ms, emulation 66 038 ms (91.6 %, *computed*),
`gpu_unai` rasterisation 35 144 ms (49 % of the total), frame output 6043 ms (8 %), MDEC 0.
1001 of the 2000 frames were shown. The same scene drew 666 polygons per frame, 8.9 spans per
polygon and 11.5 pixels per span; 37 % of the row iterations drew nothing.

**Verdict.** Confirmed; it reversed the priorities derived from the standard trace, where frame
conversion looked like the largest item (section 14.1). Source: development journal,
29 August 2026.

### 5.2 Semi-transparent blending costs nothing in gameplay

**Result.** Without blending the rasteriser took 35 287 ms against 35 144 ms with it, within the
spread. On the standard trace the same switch had given −13 % (17 704 against 15 390 ms), because
the menus and video blend much more.

**Verdict.** Confirmed for gameplay. Source: development journal, 29 August 2026.

### 5.3 Where the rasteriser's time goes

**How.** Cut-down builds: `spanoff2` skips polygon drawing, `spanoff3` prepares polygons without
the row loop, `swoff` runs the row loop without calling the span driver, `spanoff1` calls a span
driver that returns at once.

**Result.**

| Variant | `gpuRaster`, ms | Added by this step |
|---|---|---|
| `spanoff2` | 4190 | parsing the GP0 command list |
| `spanoff3` | 4252 | polygon set-up, +62 |
| `swoff` | 13 633 | the row loop, +9381 |
| `spanoff1` | 18 328 | calling the span driver, +4695 |
| full | 36 351 | drawing the pixels, +18 023 |

Half of the rasteriser is the pixels themselves, a quarter the row loop, and 13 % the indirect
call of the span driver. At 331 MHz the pixel step is about 40 cycles per pixel (*computed*:
18.023 s × 331 MHz / 149.4 million polygon and sprite pixels). The journal entry gives 51 cycles
per pixel because it assumed 426 MHz. The 62 ms of set-up is not trustworthy: the compiler may
have moved the divisions below the cut.

**Verdict.** Confirmed as a breakdown. Source: development journal, 29 August 2026.

### 5.4 Lighting (texture modulation) costs 12 % of the rasteriser

**Result.** Without `light` (texture and palette still read): 31 881 ms against 36 212 ms, so
modulation costs 4331 ms, 12 % of the rasteriser. Per lit pixel that is about 14 cycles at
331 MHz (*computed*: 4.331 s × 331 MHz / 100.4 million lit pixels); the journal's 18 cycles assumed
426 MHz. A direct measurement with the performance counters on the 600-frame race scene gave 21.9
cycles per lit pixel; the difference between the two figures was not explained.

**Verdict.** Confirmed that modulation is a moderate share; the per-pixel figure is uncertain
between 14 and 22 cycles. Source: development journal, 29 August 2026.

### 5.5 Moving the row loop into its own function: rejected

**Result.** 23 904 ms against 23 479 ms and 26 million more instructions on the 600-frame race
scene: nineteen parameters moved from stack spills into stack arguments, plus packing them.

**Verdict.** Rejected. Source: optimisation plan, 29 August 2026.

### 5.6 Checking interlacing once per polygon instead of per row: kept, small

**Result.** Both per-row checks are dead unless interlacing is on, so they were hidden behind one
loop-invariant `if (ilace)`. Data accesses fell from 1049.2 to 1043.4 million (−0.55 %); time and
cycles did not change beyond the spread; the code shrank by 1.5 KB.

**Verdict.** Kept. Source: optimisation plan, 30 August 2026.

### 5.7 Keeping the Gouraud edge colour packed in `gcol_t`: rejected

**Result.** The edge colour in the row loop is 8.10 fixed point (18 significant bits); `gcol_t`
holds 16-bit lanes. Accumulating packed loses two fraction bits vertically, so the frame would no
longer match byte for byte.

**Verdict.** Rejected by analysis. Source: optimisation plan, 30 August 2026.

### 5.8 Removing a register spill in `gpuLightingTXTGouraudARM`: kept, −0.87 % on Crash

**How.** An inline assembly constraint (`+&r`) removes one instruction and two memory accesses per
opaque texel. Verified on the PC against the old code in an ARM1136 emulator (Unicorn) with
2 715 600 checks at `-O2`, `-O3` and `-Os`, all identical; on the phone, five video memory dumps
(Gran Turismo, Crash Bandicoot, WipEout) identical to the base.

**Result.** Crash Bandicoot, 600 frames, N95 at 330.24 MHz, three alternating pairs: median
30 428 ms (base) against 30 164 ms, −0.87 %, better in all three pairs. On the E90 (Gran Turismo,
two alternating pairs) the medians differ by −0.67 %, but one candidate run was slower than
its base, and the record classes the E90 result as undetermined.

**Verdict.** Kept (fork commit `cb47fc6`). Source:
[`gouraud-arm-2026-09-28.md`](measurements/gouraud-arm-2026-09-28.md).

### 5.9 An assembly span for 8-bit textures: rejected

**Result.** `poly_8bp_lgd0m0std_asm` passed 281 correctness cases on the PC, but on the N95
(Crash, three alternating pairs, 330.24 MHz) it was slower: median 30 255 against 30 190 ms,
+0.22 %.

**Verdict.** Rejected; archived. Source: the same record.

### 5.10 A texture cache in the C++ rasteriser: refuted

**Result.** A decoded texture cache (`GPU_UNAI_TEXCACHE`): 16.64 s against 16.67 s of
rasterisation on the standard trace. The ten hottest 4-bit span and sprite configurations run
through hand-written assembly in `gpu_arm.S`, which reads the texture straight from video memory,
so a cache in C++ never reaches them.

**Verdict.** Refuted; removed from the fork. Source: development journal, 29 August 2026.

### 5.11 Prefetching (`pld`) in hot loops: slower every time

**Result.** `pld` in the output conversion loop `blitRow8888`: `blitFill` rose from 1120 to
1150 ms (optimisation plan, 29 August 2026). `pld` of the destination at the start of two 4-bit
spans: Crash, N95 at 426 MHz, three alternating pairs, `gpuRaster` 18 009 against 18 321 ms
(+1.7 %), ranges not overlapping (A3 report, 2 October 2026, section 12.2).

**Verdict.** Rejected in both places; why `pld` hurts in these loops was not established. The one
place where a prefetch helps is the recompiler's store path (section 3.2).

### 5.12 The remaining lever is the number of pixels

**Result.** 44.84 million pixels in 600 frames at about 40 cycles each is about 1.79 billion
cycles, almost a quarter of the 7.6 billion cycles of the run (*computed* in the optimisation
plan, 30 August 2026). The stack traffic left in the row loop (seven edge increments per
iteration) comes from more live values than registers, and all three ways to change that were
closed above.

**Verdict.** The conclusion of the August rasteriser study: drawing fewer pixels, not drawing
them faster, is what is left. Source: optimisation plan, 30 August 2026.

## 6. Memory and cache

### 6.1 Hardware counters for one race scene

**How.** ARM1136 performance counters read from the emulator on the N95, Gran Turismo race scene,
600 frames, about 331 MHz; a run counts only if `cycles × 64 / time` equals the phone's clock
(roughly one run in three loses part of the count and is discarded).

**Result.** 7.78 billion cycles, 4.07 billion instructions (IPC 0.52), 1077 million data cache
accesses, 94.2 million data cache misses, 30.1 million instruction cache misses, 36.2 million
micro-TLB misses of which 5.7 million reach the main TLB. About one instruction in four accesses
memory and 8.7 % of those accesses miss. At a penalty of about 25 cycles the instruction cache
misses are close to a tenth of the run (*estimate* of the journal); the TLB walks about 3 %.

**Verdict.** Confirmed as the reference profile of August 2026. The split "rasteriser 3.12
billion cycles and 60.5 million misses (64 %)" given in the plan summary could not be traced to a
run log and is not used here. Source: development journal and optimisation plan, 29 August 2026.

### 6.2 Texture reads and frame buffer writes are not where the misses come from

**How.** Probe builds `texflat` (texture fetch from one fixed address) and `dstflat` (writes to
one fixed address).

**Result.** The probes removed 1.8 million and 6.4 million misses, 9 % of all together.

**Verdict.** Refuted that the texel fetch or the destination writes cause most misses;
repacking textures and reshaping writes were closed. Caveat added on 28 September 2026: the
probes also change pixel values, transparency and branching, so the deltas are sensitivities
under a changed workload, not exact shares. Source: optimisation plan, 29 August and
28 September 2026.

### 6.3 The L1 cache is 32 KB, not 16 KB

**Result.** Several August analyses assumed 16 KB instruction and data caches and concluded that
working sets such as the recompiler's `invalid_code` table "cannot fit". The TI product bulletin
for the OMAP 2420 (SWPT010A) gives 32 KB + 32 KB, 4-way, 32-byte lines; the active part of
`invalid_code` for 2 MB of guest RAM is about 6 KB (*computed*: 512 pages of 4 KB, mirrors in
three segments).

**Verdict.** The "cannot fit" conclusions based on 16 KB were withdrawn on 28 September 2026.
No measurement of cache-set conflicts was made. Source: optimisation plan, corrections M1–M2.

### 6.4 Memory bandwidth, and the frame buffer is cached

**How.** A `membench` probe on the N95.

**Result.** Writes 300 MB/s to the frame buffer and 298 MB/s to the heap; reads 154 and
153 MB/s; copy 151 MB/s.

**Verdict.** Refuted that the screen buffer is uncached: it is as fast as the heap. Reads are
half as fast as writes, so any pass over a frame is limited by its reads. Source: development
journal, 29 August 2026 (the clock is not recorded with this run).

### 6.5 Frame conversion is limited by reading video memory

**Result.** Gran Turismo's menus run in 640×480 and go through a 2×2 box filter that reads all
614 400 bytes of the source per frame. Without vertical smoothing (`nosmooth`), the standard
trace took 145 329 ms against 152 296 ms, −6.97 s (−4.6 %). A hand-written assembly version of
the same conversion, 39 % faster in isolation (5573 → 3396 µs per frame), did not change
`blitFill` in the full run (21 932 against 21 909 ms).

**Verdict.** Confirmed: the arithmetic of that branch hides behind its reads. The menu option
*Smooth* therefore costs 4.6 % on such scenes. Source: development journal, 29 August 2026.

## 7. OpenGL ES and the PowerVR MBX

The N95 and E90 have a PowerVR MBX with OpenGL ES 1.1. The port has an optional GL rasteriser
(`glrender`) that draws the PlayStation polygons through GL, and an optional GL output path that
scales the finished frame. The default is the software rasteriser and direct screen output.

### 7.1 Drawing the polygons on the MBX is not faster

**How.** The 6099-frame standard trace (on these dates it still reached a race, see 14.1), N95,
24 August 2026, after two silent limits in the GL renderer had been found and fixed (7.2). The
journal gives 426 MHz for these runs without a register reading; the rasteriser times of these
runs (54–57 s) are close to those of the stock-clock run of 15 August (52.9 s), so the clock may
well have been stock. The software runs used the window path, not direct screen output.

**Result.**

| Path | ms per frame | rasteriser, s | presentation, s |
|---|---|---|---|
| software only | 29.05 | 57.5 | 38.0 |
| GL beside the software rasteriser | 37.4 | 88.7 | 46.5 |
| GL only (`swoff`) | 29.2 | 49.9 | 45.4 |

On 25 August 2026, on a scene loaded from a state saved at frame 3500 of the trace (2000 frames;
the game draws 320×240 and the screen is 320×240), the software path was faster: 67.89 s and
68.32 s against 81.62 s through GL; the difference was in output (`blit` 8.3 against 22.7 s), not
in rasterisation (28.7 against 28.4 s). On the full trace, with menus in 640×480, GL was faster:
168.6 against 179.6 s, both runs ending on the same guest cycle and showing 2346 frames. Per shown
frame (*computed* in the journal): GL 11.3 ms at 320×240 and 17.6 ms at 640×480; software 4.2 and
15.6 ms. Because the software runs went through the window server, their output column is for a
path that games started from the menu do not use (8.6).

**Verdict.** Refuted that the MBX makes rasterisation faster; GL only pays off where there is a
larger image to scale. The software path with direct output became the default again on
29 August 2026. Source: development journal, 24–29 August 2026.

### 7.2 An earlier "9 ms gain" came from a broken picture

**Result.** The GL renderer's texture cache had 24 entries and its batch table 256. Gran Turismo
needs over thirty texture and palette pairs per frame; with the cache full, `texFor` returned −1
and primitives were drawn untextured (151 refusals per frame, almost half of them); past the batch
limit vertices were appended to the last batch. The reported gain of 9 ms per frame was measured
on that broken picture.

**Verdict.** The gain is void. Both limits now count what they drop and were raised (later to
128 textures and 6000 primitives, commit `9826b5d` of 28 August 2026). Source: development
journal, 24 August 2026.

### 7.3 Draw calls and texture binds are cheap; texture work per vertex and texel is not

**How.** Probes on the scene of 7.1 (state saved at frame 3500, 2000 frames, 816 drawn frames, the
same guest cycle in every run), N95, 25 August 2026; 426 MHz according to the journal, not
verified.

**Result.**

| Probe | `draw`, ms | `swap`, ms | run, s |
|---|---|---|---|
| normal | 16 627 | 5884 | 80.77 |
| geometry clipped to one pixel | 16 354 | 4184 | 77.72 |
| nothing drawn | 0 | 3290 | 60.57 |
| no textures (`glrskip64`) | 9983 | 3908 | 70.87 |
| no colour array (`glrskip32`) | 15 878 | | |

Filling pixels costs little (clipping all geometry to one pixel removed 1.6 % of `draw`); an empty
swap costs about 4 ms per frame regardless of the scene; texturing takes 6644 ms, 40 % of drawing.
A direct probe that adds one extra bind of an empty texture per batch added 1437 ms, i.e. 5.8 µs
per bind (*computed*: 1437 ms / (303 batches × 816 frames)), and the price did not depend on the
size of the bound texture (256, 512 and 1024 texels a side: 18 064, 18 056, 18 151 ms of `draw`).

**Verdict.** Refuted that binds or draw calls are the cost: all binds together are about 1.4 s
of 16.6 s of drawing. The 40 % is texture coordinate processing per vertex and texel fetch,
which only fewer vertices or fewer textured pixels can reduce. Two earlier estimates of the bind
price (14 and 27 µs) were wrong because each was derived by subtracting runs in which more than
one thing changed. Source: development journal, 25 August 2026.

### 7.4 A texture atlas: rejected

**Result.** A 2048×2048 atlas of 64 pages (the driver's `GL_MAX_TEXTURE_SIZE`) cut batches from
321 to 88 per frame without changing the picture, but drawing time did not fall and the
6100-frame run grew from 178 to 313 s. Writing into a large texture that the frame draws from is
penalised in proportion to the whole object, and an 8 MB object is no longer kept resident. With
binds at 5.8 µs, even a perfect atlas would remove about 1.7 % of the run. Cropping texture pages
to the window or to the sampled rectangle was measured too: Gran Turismo always uses the full
window, and the sampled rectangle rounded to power-of-two blocks is still 71 % of the page.

**Verdict.** Rejected; the direction "cheaper texture submission" is exhausted. Source:
development journal, 24, 25 and 28 August 2026.

### 7.5 Remembering the last texture lookup: kept, −1.0 %

**Result.** `texFor` scanned the page table linearly for every primitive. Checking the last hit
first: 80.77 s against 81.62 s, `gpuRaster` 28.4 → 27.6 s, all cache counters and the final guest
cycle identical; the repeat spread on this scene was 0.3–0.4 %.

**Verdict.** Kept. Source: development journal, 25 August 2026.

### 7.6 GL output costs five times the processor time of direct screen output

**How.** Hardware counters, Gran Turismo race scene, 600 frames, 331 MHz, 29 August 2026.

**Result.** Output took 9548 ms through GL against 1780 ms through direct screen access.
`eglSwapBuffers` took 2393 ms for 300 calls, about 8 ms each, and this was processor work inside
the driver, not waiting: the cycle counter, which stops while the core idles, gave exactly the
clock frequency over both whole runs (7.78 billion cycles in 23.5 s, 9.81 billion in 29.6 s).

**Verdict.** Confirmed. Since the processor never idles on either output path, a separate display
thread has nothing to overlap with and was not built. Source: optimisation plan, 29 August 2026.

### 7.7 Why the old Symbian PS1 port ("EQ pcsx") required a 3D chip

**Result.** From the public sources: the Symbian build of psx4all by Summeli compiled the
software rasteriser (`gpuAPI/newGPU/raster_*.cpp`), not its `glgpu` directory, and showed frames
through `MDirectScreenAccess`; the `glgpu` code uses desktop immediate-mode OpenGL
(`glBegin`/`glVertex2f`), which OpenGL ES 1.1 does not have. Summeli's post of 23 September 2010
says the later author "added OpenGL ES 1.1 support" on an N95.

**Verdict.** The requirement was for output scaling through a texture, not for rasterisation,
and it bought scaling, not speed (compare 7.6). Source: optimisation plan, 29 August 2026.

### 7.8 The old "GL presentation is too slow" verdict was an artefact of our own code

**Result.** On 15 August 2026 the GL direction had been closed on 22.3 ms per `eglSwapBuffers`.
The cause was our output code: it kept one 1024×256 texture and uploaded into it the same frame
that was being drawn. A neighbouring project on the same phone measured that the upload penalty
applies once per frame and only to a texture in use by the current scene.

**Verdict.** The veto was withdrawn; the output now sizes its texture to the source. The figure
from the neighbouring project was not re-measured in this one. Source: development journal,
15 and 29 August 2026.

## 8. Showing the frame

### 8.1 The player sees fewer pictures than the emulator produces

**Result.** On the standard trace of 15 August 2026 (stock clock; on that date the trace still
reached a race) the game sent a new picture (`gpulibUpd`) on 2346 of 6000 frames, 39.1 %
(*computed*); the full 6099-frame trace of 25 August showed 2346 frames too. In the 2000-frame
race scene of 29 August, 1001 of 2000 frames were shown. The game itself decides when to flip its
picture, counting emulated time.

**Verdict.** Confirmed. A faster emulator does not raise the shown rate in proportion. Source:
development journal, 15, 25 and 29 August 2026.

### 8.2 Fixed frameskip loses pictures; only the adaptive mode is worth using

**Result.** The standard trace at the stock clock with `gpuskip1` (skip every second frame),
15 August 2026: frame time 27.228 → 19.787 ms, emulation rate 36.7 → 50.5 frames per second, but
new pictures fell from 2346 to 1066 of 6000, i.e. from 14.4 to 9.0 per second (*computed*:
2346 / (6000 / 36.7) and 1066 / (6000 / 50.5)). On 25 August 2026 an adaptive mode was connected
(the shell tells `gpulib` when emulation lags, decided at the moment the game flips). Three runs
of 6099 frames with the same final guest cycle: without skipping 2346 shown frames, adaptive 1365,
fixed every-second 1066. Both skip modes did the same rasterisation (`texHit` 840 769 against
832 749, within 1 %), but the adaptive one showed 28 % more frames (*computed*: 1365 / 1066).

**Verdict.** Confirmed; the menu offers `auto`, and the fixed values remain only as a fallback.
These three runs used the GL path (`glrender swoff`, per their logs); the journal gives their
wall-clock times (`pass`) as 187.8, 148.8 and 150.7 s, and the profiler's `total` of the first run
is 175 389 ms. The verdict rests on the counts of shown frames and on `texHit`. Source: development journal, 15 and
25 August 2026.

### 8.3 A hand-written conversion loop: −5.5 % in gameplay, nothing in the menus

**Result.** The same binary with a switch back to the portable loop, Gran Turismo race scene,
2000 frames: total 72 103 against 76 305 ms, `blitFill` 3737 against 7703 ms; the screen and video
memory dumps at frame 9600 identical. On the standard trace the same change gave nothing, because
that branch (1:1 rows) never ran there.

**Verdict.** Kept. Source: development journal, 29 August 2026.

### 8.4 Converting two pixels per read: kept, −1.6 % on the standard trace

**Result.** The conversion reads two pixels in one 32-bit load and writes four words in a block;
`blitFill` 28.75 → 26.42 s, total 168.1 → 165.5 s on the 6099-frame trace (one run each).
24-bit frames (video) were allowed on the direct path at the same time; colours checked on two
screenshots of the intro video.

**Verdict.** Kept. Source: development journal, 29 August 2026.

### 8.5 A dimming screen inflated early frame rates

**Result.** When the display dims during a long run, the window server has nothing to compose,
and `blitPresent` fell from 66 011 to 1678 ms over 9000 frames. Since commit `ac9bda0` a watchdog
calls `User::ResetInactivityTime()` every 10 s.

**Verdict.** Frame rates from runs before that commit are too high; the component times
(emulation, rasteriser, `blitFill`) from those runs stay valid. Source: rendering report,
2 August 2026.

### 8.6 Direct screen output (`dsa`) against the window path

**Result.** On the standard trace, with `dsa` 152 296 ms against 170 246 ms without it (−10.5 %);
`blitPresent` 20 729 → 6147 ms. A game started from the menu uses direct output by default.

**Verdict.** Confirmed. Every output measurement taken without `dsa` before 29 August 2026
measured a path that users do not run (section 14.2). Source: development journal,
29 August 2026.

## 9. Sound

### 9.1 What the SPU mixer costs

**How.** N95 at the stock clock (330.24 MHz, multiplier 86, read from the registers before and
after), Gran Turismo from frame 7700, 600 frames, four runs alternating sound on and `nosnd`,
28 September 2026.

**Result.** `doSamples` took 961, 959, 957 and 954 ms in the four runs (609 calls, 446 816 samples
in each), about 3.7 % of the run; the SPU core does the same work with and without audio output.
The whole audio path (`asyncInclusive`) took 1400 and 1412 ms with output against 1005 and 1001 ms
without, so output adds about 0.4 s per 600 frames (*computed*). On the E90 under the same
conditions `doSamples` took 841–851 ms.

**Verdict.** Confirmed. Source: audio baseline records of 28 September 2026 for the N95 and E90.

### 9.2 Inside the mixer, ADPCM decoding dominates

**How.** A stage profiler with deterministic sampling of one active voice in sixteen (451 of
7212 calls), calibrated against an empty timer pair; same scene and clock as 9.1.

**Result.** `dec_adpcm` (ADPCM decoding with Gaussian interpolation) 644.4 ± 2.2 ms, 66 % of
`doSamples`; `mix_plain` 227.9 ± 2.5 ms, 23 %; ADSR envelope 18.8 ± 1.7 ms, 2 %; about 83 ms
remain unattributed. Reverb was not called at all in this scene.

**Verdict.** Confirmed for this scene; the stage shares are sampled estimates. Fusing the ADPCM
and ADSR passes was *deferred*: ADSR costs about 20 ms, the gain from removing the intermediate
buffer is unquantified, and the change risks FMOD modulation, the capture of channels 1 and 3 in
SPU RAM and register spills. Criteria to reopen it are recorded (a scene with 20–24 active voices
and `doSamples` above 15 % of the frame, counter evidence of buffer traffic, a byte-exact PCM
test). Source: SPU stage profile and fusion decision, 28 September 2026.

### 9.3 A reworked ADPCM decoding loop: −9 %

**Result.** Checked against the old code on 1 802 784 cases on the PC and in an ARM1136 emulator,
no differences. On the phone (Gran Turismo with sound, stage-profile builds, three alternating
runs each, 1 October 2026): `dec_adpcm` 641, 774, 648 ms before and 591, 588, 588 ms after,
median 648 → 588 ms.

**Verdict.** Kept as correct and slightly faster; the target of 450 ms was not reached. The clock
of these runs is not recorded with them. Source: work state, 1 October 2026.

### 9.4 Correct pitch (WSOLA) first cost almost a quarter of the speed

**Question.** When emulation runs slower than real time, the resampler stretches the sound and
lowers its pitch in proportion; this is the same property that keeps the sound continuous. Time
stretching that keeps the pitch (WSOLA) fixes it, at what price?

**How.** The same build with and without the `wsola` argument, Gran Turismo from frame 7700 with
sound, N95 at the stock clock, three runs each; C5-00.2 four runs each, 21 September 2026. This is
the first WSOLA implementation; the search was rewritten on 1 October (9.6).

**Result.** N95: 23 240, 23 177, 23 267 ms without and 28 619, 28 707, 28 521 ms with WSOLA,
means 23 228 and 28 616 ms, +23.2 %; spread within each triple 0.4 and 0.6 %. That is 532 ms of
processor time per second of sound (*computed*: 5388 ms / 10.13 s of sound in the window).
C5: medians 16 429 and 19 167 ms, +16.7 %, 270 ms per second of sound; the spread on the C5 was
about 7 %. The ratio of the two costs, 1.97, is close to the ratio of the two cores' speed. An
isolated probe of the search alone had shown 205 ms per second of sound, 2.6 times too little,
because its working set stayed in the cache.

**Verdict.** Confirmed for the first implementation; superseded for the current code by 9.6. The
probe figure is useful only to compare algorithms. Source: decision record F2,
21 September 2026.

### 9.5 WSOLA leaves an audible seam at 200 Hz, so it is off by default

**How.** The PCM that goes to the speaker was dumped on the C5 (two runs of 600 frames from frame
7700) and analysed on the PC with a Goertzel filter.

**Result.** With WSOLA there is a strong line at 200.45 Hz (44 100 / 220, the synthesis step):
normalised energy 3.99 against 0.22 without WSOLA, while neighbouring frequencies rise only about
1.5 times. The search window (`KWsolaRange`, 441 samples, 10 ms) is shorter than the period of
the engine sound (40–60 Hz), so no well-matching offset exists in it. A search long enough for
bass would cost about four times more; a full search was measured at 4964–5006 ms per second of
sound.

**Verdict.** Confirmed by spectrum, not by ear. Default: linear stretch with lowered pitch; the
menu switch *Preserve pitch* remains for those who prefer the pitch to the hum. Both modes keep
the output at 44 100 frames per second with no underruns after the start. Source: decision record
F2, 22 September 2026.

### 9.6 The WSOLA search with `SMLAD`: about 6 % of a run

**Result.** The offset search rewritten with the ARMv6 `SMLAD` instruction chose the same offsets
as the old code on 6437 cases in an ARM1136 emulator. On the phone (N95, stock clock read from the
registers, 1 October 2026) one search took 388 µs against 1044 µs in a microbenchmark; the DSP
comparison of 4 October 2026 measured 337.6 µs (median, section 10). In a game run (Crash
Bandicoot from frame 4700, 600 frames, sound on, three runs each, spread under 0.3 %): build A
(old code) without WSOLA 33.95 s, A with WSOLA 41.77 s (+23.0 %, as before), build B (`SMLAD`
search) with WSOLA 32.74 s. In emulation time: 26.72, 34.48 and 28.65 s, so WSOLA costs about
1.9 s instead of 7.8 s, about 6 % of the run (*computed*: (28.65 − 26.72) / 32.74).

**Verdict.** Kept; the in-app help gives the cost as about 6 %. Caveat: build B also contains a
change of the output box filter, and a run of B without WSOLA is missing, so the comparison is
made on emulation time, which the output change does not affect. Source: work state and WSOLA
report, 1 October 2026.

### 9.7 XA audio and CD audio play on the N95

**Result.** Release build, N95, 28 September 2026: Gran Turismo's intro video with XA audio,
3600 frames, `feeds=3608`, one underrun at the start; WipEout with eight CD audio tracks, 1800
frames, one underrun at the start, music heard without breaks; pausing and resuming the game
from the menu paused and resumed the sound (that interactive run logged five underruns, not
attributed to a cause). The user reported that the sound is not clean, as if at a lower
sample rate.

**Verdict.** XA and CD audio work; the quality remark is *open*. Source: XA and CDDA records of
28 September 2026.

## 10. The C55x DSP

### 10.1 A blocking DSP offload loses every time

**How.** A separate project (`TMS320C55x`) measured, on the N95 at the stock clock (ARM
330.24 MHz, DSP 220.16 MHz; the guide gives the bus as 110.08 MHz, while the other N95 records
give a stock bus of 165.12 MHz, so that figure is probably a slip), each job on the DSP against the current ARM code of
this emulator, 360 paired comparisons per job; the ARM references match the emulator's sources by
SHA-256.

**Result.**

| Job | ARM, median | DSP path, median |
|---|---|---|
| WSOLA, one search (current `SMLAD` code) | 337.6 µs | 1098.6 µs |
| MDEC, 1 / 2 / 4 macroblocks | 78.2 / 110.6 / 295.6 µs | 2655.0 / 4272.5 / 7690.4 µs |
| SPU mix, 1 / 8 / 24 voices × 64 samples | 3.6 / 27.2 / 40.5 µs | 1617.4 / 3295.9 / 3540.0 µs |

The DSP path won 0 of 360 comparisons in every row, before counting the start and end of a
session, which cost another 840–865 ms. The exchange ring holds 7200 useful bytes in each direction, too little
for the full SPU state.

**Verdict.** Refuted for blocking offload: WSOLA, MDEC and SPU mixing stay on the ARM. An
asynchronous or resident DSP is not refuted; the conditions under which it could pay off are
written down in the integration guide, and the independent work it would need does not exist in
the current schedule. Source: DSP integration guide, section 0, 4 October 2026.

## 11. Clocks

The N95 can be overclocked at run time by the separate project `SymbianOverclock`; nothing is
written to flash and a reboot restores the stock clock. These entries are about what the clock
does to the emulator.

### 11.1 The frame splits into a core part, a bus part and a fixed part

**How.** Gran Turismo from frame 7700, 600 frames, sound off, without direct screen output, three
runs per configuration, spread under 0.2 %, 22 September 2026. The clock was read from the
registers; for the 499 MHz point the "before and after" check rested on a single reading because
of the `EXEC` trap (14.4). The stock column is the mean of three runs of 21 September on a build
of 1 385 036 bytes against 1 387 384 bytes here; the difference lies outside the hot path, but
formally they are different instruments. Three points: stock 330.24 MHz core / 165.12 MHz bus; 499.20 / 166.40 MHz
(multiplier 130, bus divider raised to keep the bus stock); 426.24 / 213.12 MHz (multiplier 111).

**Result.**

| ms | 330.24 / 165.12 | 499.20 / 166.40 | 426.24 / 213.12 |
|---|---|---|---|
| whole run (wall clock) | 22 764 | 19 657 | 20 319 |
| run without waiting for the screen | 22 754 | 18 006 | 18 600 |
| emulation | 21 925 | 17 395 | 18 006 |
| rasteriser | 10 496 | 7808 | 8323 |
| sound mixer | 820 | 577 | 648 |
| frame fill (`blitFill`) | 826 | 595 | 579 |
| waiting for the screen (`blitPresent`) | 10 | 1651 | 1719 |

A core 1.51 times faster returned 1.26 times on useful work. Solving the two points for three
shares of the stock work gives 62 % that follows the core clock, 19 % that follows the bus clock
and 19 % that follows neither. Both points were used to build the model, so it is a fit, not an
independent check. The configuration with the faster bus and slower core was 3.3 % slower than the
one with the faster core and stock bus.

**Verdict.** Confirmed as a two-point model. Of the 3107 ms of work saved at 499 MHz, 1641 ms went
straight into waiting for the window server (`blitPresent`); with direct screen output the same
wait fell to 539 ms, so the wait comes from the window server path, for a reason not
established. CD reads became 32 % slower at the higher core clock with the same number of reads,
also not explained. Source:
core-versus-memory record, 22 September 2026.

### 11.2 Overclocking from 330 to 426 MHz: 27.7–31.6 % faster in twelve games

**Result.** The game speed series of October 2026, N95 stock (multiplier 86) against multiplier 111
(core and bus 29.07 % faster), each game three runs of 1200 frames from a saved gameplay state:
27.7–31.6 % gain on all twelve games, Gran Turismo 30.3 % (median 45 674 against 35 048 ms). The
largest repeat spread was 3.2 % (Rayman).

**Verdict.** Confirmed: the gain is close to the clock raise. The stock column was taken again
on 6 October 2026, because the first one (5 October) was measured in a slow state of the phone
(11.3); the gains above are against the repeat. Source: stock retest of 6 October 2026 and
[`f11-game-speed-2026-10-05.md`](measurements/f11-game-speed-2026-10-05.md).

### 11.3 The N95 sometimes runs much slower on the same verified clock

**Result.** In the first stock series (5 October 2026) Gran Turismo took 65 242 ms; the repeat on
6 October with the same binary, state, settings and register-verified clock took 45 674 ms, with
the same guest cycle count (733 371 181) and the same 601 shown frames. All twelve games of the
first series were 21–80 % slower than in the repeat. In the repeat one run of Wing Commander took
53 186 ms against 25 406 and 25 059 ms, slow evenly from the start; it was discarded and the
triple repeated.

**Verdict.** Confirmed as a phenomenon; the cause is *open*. Rule adopted: a triple whose runs
disagree by more than a few percent is repeated. Source: stock retest, 6 October 2026.

### 11.4 The phone's clock report is wrong, and "Symbian rewrites the divider" was a bug of ours

**Result.** `HAL::ECPUSpeed` on the N95 reports 206 438 kHz both at the stock 330 MHz and when
overclocked (SymbianOverclock findings). On 15 August 2026 an attempt to raise the core
multiplier while compensating the bus dividers seemed to be undone by the system within seconds; the overclocking project found that the
divider value chosen was not valid for the register, and an invalid value discards the whole
write. The clock layout holds without any resident patch.

**Verdict.** Clocks are read from the registers (`ocprobe ... engine`, read only) or from the cycle
counter, never from the HAL. The "rewriting" explanation is refuted. Source: answer to the MPU
divider task, 15 August 2026.

## 12. The phones compared

### 12.1 C5-00.2 against N95: faster core, much dearer frame output

**How.** The same build (1 385 036 bytes), Gran Turismo from frame 7700, 600 frames, without
direct screen output, three runs each, spread under 0.2 %; N95 at the stock clock (multiplier 86,
read from the registers), 21 September 2026.

**Result.**

| ms | C5-00.2 | N95 | C5 faster by |
|---|---|---|---|
| whole run | 16 380 / 16 413 / 16 383 | 22 776 / 22 739 / 22 777 | 1.39 |
| emulation | 13 378 / 13 403 / 13 376 | 21 935 / 21 904 / 21 937 | 1.64 |
| rasteriser | 5632 / 5596 / 5641 | 10 497 / 10 483 / 10 507 | 1.87 |
| sound mixer | 464 / 469 / 464 | 824 / 819 / 818 | 1.76 |
| frame output | 2998 / 2999 / 3001 | 834 / 830 / 833 | 0.28 |

(Ratios of the means, *computed*.) Core work scales roughly with the clock ratio (600/330 =
1.82), but frame output costs 3.6 times more on the C5 and takes 18 % of its run against 3 % on
the N95.

**Verdict.** Confirmed. On the C5, the output path is where further work pays off. That the
missing 3D chip is the reason is a guess, not measured. Source: C5 against N95 record,
21 September 2026.

### 12.2 E90: same chip, dearer output for the larger screen

**Result.** Gran Turismo, 600 frames, both phones at 330.24 MHz, 28 September 2026: the E90's
inner screen is 800×352; `blitFill` took 6471 ms on the E90 against 1121 ms on the N95 (means of
four runs) and `blitPresent` 2528–2574 against 650–654 ms, while emulation differed by about 9 %.

**Verdict.** Confirmed that output dominates the difference; the share due to screen size alone
was not separated. Source: audio baseline records of 28 September 2026 for the E90 and N95.

## 13. Input

### 13.1 The N95's side keys send codes nobody guessed

**Result.** The key table had `EStdKeyDevice6/7` and `EStdKeyApplication2..5` for the side keys.
A `keyprobe` run with the keys pressed by hand on 22 September 2026 received 0xa9 (`EStdKeyDevice5`),
0xac (`EStdKeyDevice8`), 0xe2 (`EStdKeyApplication19`) and 0xe6 (`EStdKeyApplication1D`), none of
them in the table. The keys arrived even without being captured: capture is needed to take a key
away from the system, not to receive it. After the table was fixed, the release build (only
`SwEvent` capability) captured the right codes, the side keys reached the emulator, focus stayed
with it (so, by inference, the music player did not take the keys), and all eight captures were
released on exit. Keys sent from the PC
through the daemon did not reach the application in this test.

**Verdict.** Confirmed; the release build has had working side keys since 22 September 2026. The
E90 and C5 codes were not measured. Source: side keys record, 22 September 2026.

### 13.2 The accelerometer is reachable without the SDK

**Result.** The sensor API has no header and no import library in the S60 3rd Edition FP1 SDK, but
`RRSensorApi.dll` is in the N95 ROM. It is loaded by name; ordinal 1 is `FindSensorsL`, ordinal 2
is `NewL`, the rest goes through the object's virtual table. On the N95 at rest, face up, the
readings were about x = −10, y = −15, z = −300, i.e. roughly 300 units per g (not calibrated).

**Verdict.** Confirmed on the N95 (25 August 2026); other phones were not checked. Source:
sensor API research and the run log of 25 August 2026.

## 14. Measurement method and its traps

### 14.1 The standard trace changed what it showed

**Result.** The input trace `tests/gt_input.rec` has 23 events, the last on frame 3274. On
29 August 2026 branch counters over the first 3400 frames showed 145 200 rows of 640×480 menu
output, 209 760 rows of video and no gameplay output, and from then on the trace was treated as
"menus and video". The run logs show that this holds only from 28 August: in the runs of 15–25
August MDEC processed 5.4 million words (1.8 s) and the rasteriser took 53–57 s, while from
28 August the same trace gave 102.5 million MDEC words (28–29 s) and about 17 s of rasterisation;
the screenshot of frame 6000 on 24 August shows a race (lap 1/2), the same frame on 29 August a
video. Why the replay changed was not established.

**Verdict.** Measurements on the standard trace from 28–29 August describe menus and video;
earlier ones include a race, and the two groups are not comparable. Gameplay is measured from
saved states since 29 August (section 5.1). Source: development journal, 29 August 2026, and the
run logs of 15–29 August 2026.

### 14.2 Measuring the path users run

**Result.** The standard benchmark line lacked `dsa`, so it measured the window path that a game
started from the menu does not use (section 8.6); and a probe of the GL output path once compared
two stale `ps1_gl*.bin` files left by earlier runs, because the software path writes
`ps1_scr*.bin`.

**Verdict.** Benchmark lines are checked against the user's configuration, and each output branch
now counts the rows it handled (`rows=box/plain/other`), because a condition that never matches
looks exactly like an optimisation that gained nothing. Source: development journal,
29 August 2026.

### 14.3 Limit runs by frames, not by time; compare pictures only within one run

**Result.** With a time limit, a faster build reaches further into the game and draws other
scenes; component times jumped by 10 % between runs of the same code. With a frame limit, two runs
of one build differed by 0.13 % in total time and 0.30 % in the rasteriser. Pictures of the same
frame number from two runs showed different places on the track, because input replay is tied to
the emulator's frame counter while the game reads input on its own schedule.

**Verdict.** Runs are limited by frames; screenshots and video memory dumps for comparison are
taken in the same run. Source: rendering report, 2 August 2026; development journal,
24 August 2026.

### 14.4 Build traps that silently measure the old code

**Result.** `abld` does not relink `ps1stage1.exe` when only `pcsxcore.lib` changed; two runs of an
old binary once gave "identical" numbers that almost read as "no gain". `signsis` without `-s`
returns zero and writes an unsigned file. The daemon command `EXEC` returns success without
starting the clock probe, so an old probe log can be read as fresh; a check of the registers
"before and after" once rested on a single reading because of this.

**Verdict.** Before measuring a core-only change the executable is deleted or its time compared
with the library's; probes are started with `START` and their log's modification time is checked.
Source: development journal, 30 July and 29 August 2026; core-versus-memory record,
22 September 2026.

### 14.5 Surviving an interruption of direct screen access

**Result.** `EXIT -1059 WSERV` after an interruption of direct screen access was not the first
event: the process stopped serving the window server right after `dsa restart`, and the window
server then killed it; before the fix every interrupted run died. After the fix (21 September
2026, N95 at the stock clock, three runs in which the app sends itself the menu key to force a
real interruption), direct access was interrupted twice per run and came back by itself each
time; the 600-frame run finished with output costing 755 ms in total.

**Verdict.** Confirmed and fixed. Returning to the app through the task switcher was not tested as
such. Source: DSA restart record, 21 September 2026.
