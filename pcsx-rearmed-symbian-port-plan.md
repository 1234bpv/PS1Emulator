# Porting the PlayStation emulator to Symbian: research and implementation plan

**Revision 2.** Status: project proposal, subject to verification on physical hardware.

---

## 0. Explanation of basic concepts

Because the subject area combines a hardware architecture (familiar) with emulation methods and the specifics of the Symbian platform (less familiar), it is advisable to first fix the terminology that is used below without further explanation.

**Processor emulation.** A PlayStation game consists of machine instructions for the MIPS R3000A processor. The phone has an ARM processor. Therefore a mechanism is needed to translate one instruction set into another. There are two approaches:

- *Interpretation* — the program reads the next MIPS instruction, determines its type and performs an equivalent action with ARM means. This is simple and reliable but slow: the overhead for each instruction amounts to tens of cycles.
- *Dynamic recompilation* (dynarec, JIT compilation) — the program analyses an entire block of MIPS instructions, translates it once into its own generated ARM machine code, stores the result in memory and from then on executes this native code directly. Speed grows by an order of magnitude, but a fundamental requirement appears: **the program must, during operation, write data into memory and then execute it as code**.

Precisely this requirement is the central technical problem of the entire project, because operating systems traditionally forbid such a combination of rights for security reasons.

**Symbian specifics.** Symbian has a mechanism called *platform security*, introduced from version 9.1, which governs what an application is allowed to do. For our task two system concepts are essential:

- `RChunk` — the Symbian system object "memory chunk", an analogue of a region obtained through `mmap` in POSIX systems. It is through it that memory with execute permission is requested.
- `User::IMB_Range()` — a Symbian system call that performs an *Instruction Memory Barrier*. In hardware, ARM11 processors have separate instruction (I-cache) and data (D-cache) caches, which are not automatically coherent with each other. If a program has just written the bytes of new code, those bytes sit in the D-cache, whereas the instruction fetch reads from the I-cache and may obtain stale contents. `IMB_Range()` flushes the D-cache and invalidates the corresponding range of the I-cache, making the newly generated code correctly executable. In Linux the same role is played by `__clear_cache`.

**Emulators as a development tool.** The project involves two Symbian emulators with different purposes, which should not be equated:

- *The emulator from the Symbian SDK kit* (WINS/WINSCW build target) — compiles application code into native x86 and runs it as an ordinary Windows program. It does not emulate the ARM processor at all.
- *EKA2L1* — a system-level emulator that runs real ARM guest code on the host.

---

## 1. Rationale for the choice of codebase

### 1.1 The existing state of PlayStation emulation on Symbian

The claim "there was no PlayStation emulator under Symbian" is inaccurate and needs clarification. There are at least two existing attempts:

- **EQ pcsx** — a port of the `psx4all` project to S60v3, made by the developer Summeli around 2009–2010. Methodologically, the author took a ready-made ARM-code emitter and the SDL wrapper from the author's own port of gpSP (a Game Boy Advance emulator) and combined them with the psx4all codebase. Result: no sound, low compatibility, requirements — S60v3 (Symbian 9.2), more than 30 MB of free memory, a clock frequency above 220 MHz and **the presence of a three-dimensional accelerator**: the list of compatible devices includes precisely the N82, N95 8GB, E90/E90i and other Nokia models with a 3D accelerator. It was also noted separately that on fully touch-screen S60v5/Symbian^3 devices the emulator did not work, owing to the absence of on-screen controls. The consequences of this requirement are discussed in section 3.5.
- **EmiPSX** — an emulator for Symbian^3/Belle with a Qt interface, an alpha release of March 2013 (author André, project aletitbe). Speed was acceptable for 2D games, but the implementation remained unfinished: an incomplete set of controls, frequent freezes and crashes. According to user reports, three-dimensional games ran very slowly (of the order of 5 frames/s on the Nokia 701). The author publicly noted that further work requires knowledge of ARM assembler, and **did not publish the source code**; direct requests (among them from xsacha, the author of the PPSSPP port) went unanswered.

**Conclusion:** the niche is not empty, but neither is it occupied. Both attempts stopped at a stage where a high-quality dynarec was lacking, and the second of them is additionally unavailable for continuation because its code is closed. This eliminates the option of "finishing EmiPSX" and leaves two: writing from scratch or porting a mature codebase.

### 1.2 Why PCSX-ReARMed

Arguments in favour of a port rather than writing from scratch:

1. **A ready Ari64 dynarec** — a mature MIPS→ARM translator that was developed and debugged over years. Writing one's own dynarec is the most labour-intensive part of any emulator; it is precisely at this point that both earlier attempts stopped.
2. **The availability of the software rasteriser `gpu_unai` without NEON.** This is critical: NEON is the vector extension of the ARMv7 architecture (Cortex-A cores). All the devices considered are built on ARM11 cores (ARMv6 architecture), where NEON is absent by design. Therefore any code optimised for NEON is unavailable to us.
3. **Project activity** — more than 2000 commits; support continues.
4. **GPL-2.0 licence** — forking and publishing our own changes is entirely legitimate, provided openness is preserved.

Writing from scratch remains attractive as a learning exercise (the PlayStation architecture is documented exhaustively — the nocash psx-spx specification, the readable reference implementation DuckStation), but at frequencies of 330–600 MHz an interpreter will not provide acceptable speed, so a dynarec would have to be written in any case.

### 1.3 Target devices

| Device | Platform | SoC / core | Clock | Graphics | RAM |
|---|---|---|---|---|---|
| **Nokia N95 8GB** *(reference)* | S60v3 FP1, Symbian 9.2 | TI OMAP 2420, ARM1136 | 332 MHz | PowerVR MBX | 128 MB |
| Nokia E90 | S60v3 FP1, Symbian 9.2 | TI OMAP 2420, ARM1136 | 330 MHz | PowerVR MBX | ~80 MB free |
| Nokia C5-00.2 | S60v3 FP2 | ARMv6 | ~600 MHz | — | — |
| Nokia 701 | Symbian Belle | Broadcom BCM2763 | 1000 MHz | VideoCore IV (OpenGL ES 2.0) | 512 MB |

**On the role of the N95 8GB.** This phone was chosen for a dual reason. Firstly, it is among the models best tested by the EKA2L1 community, so in case of a failure one can confidently distinguish an error in one's own code from the quirks of a particular firmware. Secondly — and this is more important — it is the actual hardware twin of the Nokia E90: the same OMAP 2420 system-on-chip, the same ARM1136 core at practically identical frequency, the same PowerVR MBX graphics. Therefore all speed measurements obtained on the N95 8GB carry over to the E90 almost without correction.

> **Note on the OMAP 2420 signal processor.** The system-on-chip contains a second computing unit — a TMS320C55x running at 220 MHz. It is the computing core of the IVA (Imaging and Video Accelerator) subsystem and is intended for video encoding and decoding, image processing from the camera, and audio codecs. Earlier in this document it was mistakenly claimed that it was occupied with baseband tasks; this is not so — the cellular modem in Nokia phones is implemented as a separate chip, and the same OMAP 2420 is used in the Nokia N800 internet tablet, which has no modem at all.
>
> Nevertheless, it is impossible to enlist it as an emulation accelerator, and there are two reasons. The first is lack of access: Symbian has no public interface for loading one's own code onto the signal processor (the loading and synchronisation mechanism is closed off in the kernel-level driver), so it can be used only indirectly, through the platform subsystems DevSound, MMF, ICL and the camera server. The second is an architectural mismatch: the C55x is a sixteen-bit fixed-point processor with small internal memory and addressing designed for regular signal-processing loops. Emulation of the central processor (abundant in conditional branches, thirty-two-bit) and rasterisation (random access to a megabyte of video memory) are contraindicated for it. The only load from our set that would conceptually fit is the PlayStation sound processor (ADPCM decoding, interpolation, envelopes, reverberation), but that is at the same time the cheapest part of the computation, so even if it were accessible the gain would be negligible. An additional factor: the signal processor shares the external memory bus with the ARM core.

---

## 2. Structure of the PCSX-ReARMed codebase

By language: roughly 85 % C, 10 % assembler, 3.6 % C++. The portable part predominates; practically all the risk is concentrated in the assembler's ten per cent.

| Directory | Purpose | Decision |
|---|---|---|
| `libpcsxcore/` | Emulator core: R3000A interpreter, memory subsystem, CDROM drive, high-level BIOS emulation | Port with almost no changes |
| `libpcsxcore/new_dynarec/` | Ari64 dynarec (`new_dynarec.c`, `assem_arm*`, `linkage_arm.S`, `pcsxmem.c`) | **Main bulk of the work** |
| `plugins/gpu_unai/` | Software rasteriser, C++, no NEON | Use |
| `plugins/gpu_neon/` | Rasteriser for NEON/SSE | Remove (architecturally unavailable) |
| `plugins/dfsound/` | Sound processor based on a reworked P.E.Op.S. | Use the portable branch |
| `plugins/dfinput`, `cdrcimg` | Input, disc images | Use |
| `frontend/` | Shell: `main.c`, `menu.c`, `plat_*.c`, `libretro.c` | Do not port in full |
| `libpicofe` (submodule) | Menu of the standalone build; relies on fbdev/evdev/SDL | **Do not port** |
| `maemo/`, `blackberry_qnx/`, `miyoo/`, `jni/` | Examples of minimal ports to other platforms | Use as a model |
| `deps/` | External dependencies (zlib, CHD) | zlib is already included in PIPS |

---

## 3. Project decisions

### 3.1 Build configuration
- Dynarec: **ari64** (an alternative `lightrec` is not needed).
- Graphics: **unai**, built in; `gpu_neon` is disabled.
- The `configure` script already distinguishes `have_armv5 / have_armv6 / have_armv7`, that is, a mechanism for degradation to weaker architectures is foreseen. Corresponding branches exist in the code: for example, reverberation and interpolation in the sound block are switched off by the directive `#ifndef __ARM_ARCH_7A__`.

### 3.2 Adapting the dynarec to Symbian (the key task)
Two replacements of platform-dependent mechanisms:

| Function | Implementation in Linux | Implementation in Symbian |
|---|---|---|
| Allocation of memory for the translation cache | `mmap` with the flags `PROT_EXEC \| PROT_WRITE` | `RChunk` with execute permission |
| Cache synchronisation after code generation | `__clear_cache` / `cacheflush` | `User::IMB_Range()` |

The most economical path is to reproduce the mechanism of the platform memory allocator from the Symbian port of PPSSPP: that PSP emulator applies dynamic recompilation consistently and works successfully under Belle, so its implementation has already passed through all the platform security restrictions.

### 3.3 Tooling
- Assembly files (`.S`) are written in GAS syntax, so they require the **GCCE** compiler (`arm-none-symbianelf-gcc` from the GCC4Symbian set). The proprietary RVCT/armasm tools use a different syntax and are not suitable.
- The build description is a `.mmp` file that combines the core, `gpu_unai`, `dfsound` and the assembly modules.

### 3.4 Application shell
Instead of adapting the existing menu, it is advisable to write our own minimal shell, which accesses `libpcsxcore` directly. A sample of such minimal binding is in the file `maemo/main.c`, where in fact only `Config.Gpu = "gpu_unai.so"` is set and the frame loop is started.

The shell logic:

```
initialise the core
load the disc image (.bin/.cue)
loop: compute a frame
    → output the frame buffer to the screen
    → read the state of the keys/sensor
    → pass the sound block for playback
```

Output of the image: on the Nokia 701 the standard windowing mechanism is sufficient (`CFbsBitmap` / `CWsScreenDevice`); on the N95 8GB and E90 direct access to the screen (Direct Screen Access) is more expedient, for the sake of speed. Sound: our own module based on `CMdaAudioOutputStream`.

### 3.5 Role of the graphics accelerator

The question arises naturally, all the more so since EQ pcsx required a three-dimensional accelerator (section 1.1). The answer is differentiated: **the accelerator is not used for rasterisation, but may be used for presenting the finished frame.**

**Why not for rasterisation.** PowerVR MBX belongs to the generation of accelerators with a fixed pipeline (OpenGL ES 1.1 class); there are no programmable shaders (the VGP geometry co-processor is present in our full MBX, unlike the MBX Lite variant). The PlayStation graphics subsystem has features which cannot be reproduced without a programmable pipeline, or are unprofitable to reproduce: palette textures (4 and 8 bit) with a CLUT table in the same video RAM, which requires dependent texture reads; a fifteen-bit frame buffer; non-standard semi-transparency modes (B+F, B−F, B+F/4), which are absent from the fixed blending modes; affine, not perspective-correct texturing; the absence of a depth buffer (the order is set by the game itself through an ordering table).

The deeper problem is architectural. MBX is a tile-based renderer with deferred shading: the geometry of a frame is distributed over tiles and rasterised in an internal buffer, which is flushed once. The efficiency of this scheme rests on the processor not intervening in the frame buffer while the frame is being formed. PlayStation emulation violates this condition systematically: the game reads and rewrites video RAM in the middle of a frame, using it at once as texture memory and as a rendering target. Each such access would force a premature end of the tile pass. An additional factor is the external memory bandwidth shared with the ARM core.

**Where it is appropriate.** The final output operation: the finished frame is uploaded as a texture and displayed as a full-screen rectangle, which gives hardware scaling and filtering. Probably, it is precisely this that explains EQ pcsx's requirement of an accelerator. The cost estimate is ambiguous — a 320×240 frame at 16 bits is about 150 KB, that is 8–9 MB/s of texture upload at 60 frames/s plus driver overhead — so direct copying into the screen buffer may turn out to be cheaper.

**Project decision.** The output layer should be abstracted and implemented by two interchangeable mechanisms:

1. *Basic* — direct screen access (Direct Screen Access) or `CFbsBitmap`, with no requirements on hardware whatsoever.
2. *Optional* — OpenGL ES 1.1, for hardware scaling where an accelerator is present.

The basic mechanism is mandatory precisely because some target devices have no accelerator, in particular the C5-00.2. Rigid binding to the accelerator was an error of EQ pcsx, which cut off whole classes of devices. The choice of mechanism must be made at run time, on the basis of checking whether support is present.

For the Nokia 701 the picture is different: VideoCore IV supports OpenGL ES 2.0 with programmable shaders, so there a hardware rasteriser for PlayStation becomes conceptually feasible. This, however, is a separate large project, suitable for the end of the roadmap.

---

## 4. Verification environments

| Environment | Suitable for | Fundamental limitations |
|---|---|---|
| Symbian SDK emulator (WINS/WINSCW) | Shell logic, file handling, network; a fast iteration cycle | Compiles to native x86; does not emulate ARM. The dynarec does not build under it and must be switched off for this build target |
| **EKA2L1** | Correctness check at the ARM level: module loading, file I/O, high-level BIOS, output of the image | Emulates the kernel but **re-implements** most system servers and libraries. Hence the behaviour of `RChunk` and `User::IMB_Range()` here is not identical to the hardware's |
| Physical device | The only reliable check of the dynarec and of real speed | — |

**Consequence for the methodology.** Since EKA2L1 implements system services in its own way, it cannot serve as an arbiter of whether the dynarec works: neither the success nor the failure of a check in the emulator carries over to the physical device. Therefore the check of executable memory is moved from the emulator to real hardware (see section 5).

At the same time, guest dynamic recompilation in EKA2L1 is generally functional: the list of emulator changes records the addition of a relaxed instruction encoding in Dynarmic precisely because these instructions were generated by the JIT compiler of the system SVG renderer. The practical conclusion: if the Ari64 dynarec begins to fail inside EKA2L1, the most likely cause will be not a porting error but an unimplemented instruction encoding in Dynarmic — a case suitable for filing as a bug report.

---

## 5. Sequence of work

The order is built on the principle "the riskiest first".

**Stage 0. Check of executable memory (on a physical device).**
A separate minimal program: allocate an `RChunk` with execute permission → write several ARM instructions into it → call `User::IMB_Range()` → transfer control to that address. The goal is not so much to establish the bare possibility (which is confirmed by the work of PPSSPP under Belle) as to record the exact sequence of system calls and the necessary permissions (capabilities).

**Stage 1. The core with the interpreter, dynarec disabled.**
Building `libpcsxcore` and a check of computing one frame without output to the screen, in EKA2L1. It verifies the correctness of the core port, of file operations and of high-level BIOS emulation.

**Stage 2. Image output.**
Connecting `gpu_unai` and outputting the frame buffer. The result is a slow but observable picture.

**Stage 3. Enabling the Ari64 dynarec** with the memory and cache-synchronisation mechanisms replaced. A jump in speed is expected.

**Stage 4. Sound, input, validation.**

---

## 6. Projected speed

### 6.1 Empirical basis

The forecast rests first of all on direct observations, not on theoretical estimates. The following data are available:

| Source | Device | Result |
|---|---|---|
| EQ pcsx (own observations) | E90, 330 MHz | *RC Helicopter* — about 10 frames/s |
| EQ pcsx (own observations) | Nokia 701, 1000 MHz | *RC Helicopter* and a fighter-simulator game from the Star Trek universe — full speed |
| PPSSPP (own observations) | Nokia 701 | Many PSP games — full speed with minor frame skipping |
| EmiPSX (user reports) | Nokia 701 | *Crash Bandicoot 3* — about 5 frames/s |
| PPSSPP (community publications) | Nokia N8, 680 MHz | Some three-dimensional games — full speed |

The most significant of these indicators is the running of PSP games at full speed on the Nokia 701. Emulation of the PlayStation Portable is substantially heavier than emulation of the PlayStation: there the processor is of the MIPS R4000 class at 222–333 MHz, the graphics pipeline is considerably more complex, and the data volumes are an order of magnitude larger. If the device withstands this load, it will withstand the PlayStation load with a large margin.

The second important reference point is 10 frames/s in a three-dimensional game on the E90. It should be stressed under what conditions it was obtained: a primitive recompiler borrowed from a Game Boy Advance emulator, and sound entirely disabled. This is the lower bound of what is possible, not the upper one.

### 6.2 Revised forecast

| Device | Expected result |
|---|---|
| **Nokia 701** (1000 MHz) | Full speed for a wide range of games, including three-dimensional ones, with sound; frame skipping only for the heaviest titles |
| **Nokia C5-00.2** (600 MHz) | Full or near-full speed for a considerable part of the library; for heavier games — moderate frame skipping |
| **N95 8GB / E90** (332 MHz) | Confidently playable speed for two-dimensional and lighter three-dimensional games; frame skipping for heavier ones. A substantial increase relative to the 10 frames/s recorded on EQ pcsx |

Grounds for expecting a gain compared with the existing implementations:

- **Quality of the recompiler.** The Ari64 dynarec substantially outperforms the psx4all emitter in register allocation, block linking, constant propagation and the handling of memory accesses. This is the main source of the difference.
- **Maturity of the core.** `libpcsxcore` is more accurate and at the same time more optimal than the code of psx4all, which is a decade old.

Restraining factors that should be taken into account honestly:

- **Sound is not free.** EQ pcsx ran without sound at all; connecting `dfsound` will absorb part of the gain. That is precisely why it is advisable to provide disabling of sound as an option.
- **Accuracy has a cost.** `gpu_unai` reproduces the semantics of the graphics subsystem more fully than the extremely simplified rasteriser of psx4all, and in some scenes it may be slower.

General conclusion: the previous edition of the document understated the forecast. The realistic goal for the Nokia 701 is not "playable with frame skipping" but full speed, and for devices at 332 MHz — not only two-dimensional games.

---

## 7. Working environment for EKA2L1

**Project status.** The emulator is written in C++17, licence GPL-3.0, more than 5800 commits. Since 2022 development has been carried on part-time and may be inactive for months, because compatibility with most popular games has already been achieved. The latest tag of continuous builds is April 2024; for newer changes it is advisable to build from the `master` branch (instructions in `BUILDING.md`).

**Supported platforms:** S60v1 (including N-Gage), S60v2, S60v3, S60v5, Symbian^3 (Anna and Belle), S80. S^2, S90 and UIQ are not supported. Support for almost all N-Gage libraries and most game libraries from S60v1 to Belle is claimed; ordinary applications are supported to a limited extent.

**Method of installing a device.** Two methods are foreseen. The *ROM + RPKG* method is intended for S60v1/S60v2 and requires a prior dump from a physical device — without devices at hand it is not applicable. For S60v3 and newer the *Firmware (VPL)* method is available: a distributable firmware is used, to which a VPL file must necessarily be added. The procedure: `File → Install → Device` → method `Firmware (VPL)` → selection of the VPL file → selection of the firmware variant (it concerns the region and the colour of the case, and does not affect the emulator's operation) → `Install`. Switching the active model: `File → Settings → System → Current`.

Practical note: the path to the files must not contain Cyrillic characters or special characters.

**Organisation of the development cycle.** The most important capability for productivity is mounting a virtual memory card (MMC/SD) from a directory of the host's file system. This avoids repackaging and signing the `.sis` installation package on every iteration: the build system places fresh executable modules directly in the mounted directory, and the cycle reduces to "build → restart the application".

Additional tools: a documented scripting interface in Lua (intended for debugging, analysis and applying patches to specific applications), and a command-line interface (the list of commands is shown by the `--help` option), which makes it possible to organise automated runs without a graphical shell for Stage 1.

**On graphics:** hardware acceleration in EKA2L1 is implemented at the GLES1 level. For our task this is immaterial, since `gpu_unai` performs rasterisation in software and does not depend on the graphical interface.

**Recommended starter set:**
1. Build of EKA2L1 (continuous or from `master`).
2. Device No. 1 — **Nokia N95 8GB** (S60v3 FP1) as the reference; device No. 2 — Belle firmware for the Nokia 701 as the target platform.
3. A working directory without Cyrillic; a separate directory, mounted as a memory card, as the receiver of build results.
4. In parallel — the SDK emulator (WINS) for iterations on code not related to the dynarec.
5. Sources of support: the EKA2L1 Discord server, the Compatibility-List repository, the project's defect tracking system.

---

## 8. Next steps

- [ ] Analysis of the `new_dynarec/` directory: locate the places of memory allocation for the translation cache and the calls for cache synchronisation; identify the specific fragments subject to replacement with `RChunk` and `User::IMB_Range()`.
- [ ] Write the build description file `.mmp` for the core, `gpu_unai`, `dfsound` and the assembly modules under GCCE.
- [ ] Implement the check of executable memory (Stage 0).
- [ ] Deploy EKA2L1 with the N95 8GB and Nokia 701 firmware.
