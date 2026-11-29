# CLAUDE.md — main project rules for PS1Emulator

Every agent reads this file **first**. It is self-contained: a new agent without access to earlier conversations must be able to continue the work by reading `CLAUDE.md` → `plans/progress.md`. The source of truth is the files, not the AI's memory.

> Methodology: installed globally (`1234bpv/ai-development-methodology`); the principles apply in every session from `~/.claude/rules/`, and the full text is the `methodology` skill. Follow it.
> The full plan and rationale: `pcsx-rearmed-symbian-port-plan.md` (Revision 2). It is the technical source of truth for architectural decisions.

---

## 1. What this project is

A port of the PlayStation emulator (**PCSX-ReARMed**, a fork of notaz/pcsx_rearmed) to **Symbian S60v3 / Belle** for Nokia devices with ARM11 cores (ARMv6). The goal is playable speed through dynamic recompilation of MIPS R3000A to ARM.

**Central technical problem:** the dynarec must write the machine code it generates into memory and execute it. Symbian platform security (from 9.1) restricts this. The solution is two platform-dependent replacements:

| Mechanism | Linux (as in upstream) | Symbian (our replacement) |
|---|---|---|
| Memory for the translation cache (write+execute) | `mmap(PROT_EXEC\|PROT_WRITE)` | `RChunk` with execute permission |
| Synchronisation of the I-cache / D-cache after code generation | `__clear_cache` / `cacheflush` | `User::IMB_Range()` |

The reference implementation of the platform memory allocator is the **Symbian port of PPSSPP** (the same class of task, which has already passed platform security under Belle).

## 2. Target devices

| Device | Platform | SoC / core | Clock | Graphics |
|---|---|---|---|---|
| **Nokia N95 8GB** *(reference)* | S60v3 FP1, Symbian 9.2 | OMAP 2420, ARM1136 | 332 MHz | PowerVR MBX |
| Nokia E90 | S60v3 FP1, Symbian 9.2 | OMAP 2420, ARM1136 | 330 MHz | PowerVR MBX |
| Nokia C5-00.2 | S60v3 FP2 | ARMv6 | ~600 MHz | — (no 3D) |
| Nokia 701 | Symbian Belle | BCM2763, VideoCore IV | 1000 MHz | OpenGL ES 2.0 |
| Nokia E7-00 | Symbian^3 / Anna / Belle (which one is not established) | ARM11, BCM2727 | 680 MHz | OpenGL ES 2.0 |

The E7 arrived on 2026-10-31; the figures in its row are from the datasheet and are not measured. It has a touch screen, like the 701, but also a slide-out QWERTY keyboard with arrow keys, so the current key controls are at least possible on it. The state of the phone and of the first installation attempt is in `work/state.md`.

The N95 8GB is the hardware twin of the E90 (the same OMAP 2420/ARM1136), so measurements taken on it carry over to the E90. The basic output path (Direct Screen Access / CFbsBitmap) is **mandatory**, because some devices (the C5-00.2) have no 3D accelerator. OpenGL ES is only an optional scaling layer.

## 3. Stack and toolchain (Windows-native)

- **Compiler:** the core libraries (`libpcsxcore`) and the GPU (`gpu_unai`) are built with **GCCE 4.6.3** (`..\toolchain\gcce\arm-2012.03\`, scripts `tools-patches/core463-regen.cmd` and `gpu463-regen.cmd`); the `stage1` shell and the rest, through `.mmp`, are built with **CSL Arm Toolchain** (GCC 3.4.3), an SDK bundle at `..\toolchain\CSL_Arm_Toolchain\`. The core was moved to 4.6.3 on 2026-10-02 based on a measurement: a frame is 2-4 % shorter with the same VRAM on three test benches. The risk of C++ ABI incompatibility and of exception unwinding with the RVCT 2.2 runtime does not apply to the core (C), and the GPU's C++ library has been running on 4.6.3 for a long time. `run.ps1 -CoreCc csl343` stays for comparisons. The assembly `.S` files use **GAS** syntax, so only GCCE can build them; RVCT/armasm are NOT suitable.
- **SDK:** the S60 3rd Edition **FP1** SDK — a sibling directory `..\S60_3rd_FP1\` relative to the repository root (for example, on the current working machine `H:\VsCodeProjects\SymbianProjects\S60_3rd_FP1\`), the epoc32 tree, the WINSCW emulator, `bldmake`/`abld`. `EPOCROOT=\VsCodeProjects\SymbianProjects\S60_3rd_FP1\`; build from the drive that holds the matching SDK (for example, H:). After installation, apply the Vista patch (`cl_bpabi.pm`). Exact paths and environment: `..\toolchain\SETUP.md`.
- **Build:** the `.mmp` description file (core + `gpu_unai` + `dfsound` + asm modules) → `bldmake bldfiles` → `abld build gcce urel`. For the WINSCW target the dynarec must be **disabled** (ARM is not emulated; this is an x86 build).
- **zlib** — already included in PIPS/Open C; do not pull it in separately.

### Emulator configuration (project decisions, section 3.1 of the plan)
- Dynarec: **ari64** (not `lightrec`).
- Graphics: **`gpu_unai`** (C++, no NEON), built in. `gpu_neon` must be **removed** — NEON is fundamentally absent from ARMv6.
- Sound: `dfsound` (portable branch). Provide an option to turn sound off.
- `configure` already distinguishes `have_armv5/6/7`; a degraded mode for ARMv6 is provided for (for example, reverb is guarded by `#ifndef __ARM_ARCH_7A__`).

**DO NOT USE:** any code for NEON/SSE (`plugins/gpu_neon/`), all of `frontend/`, `libpicofe` (it relies on fbdev/evdev/SDL). We write our own minimal shell (the sample is `pcsx_rearmed/maemo/main.c`).

## 4. File layout

```
SymbianProjects/                         ← SHARED by all Symbian projects (not this repository)
├── eka2l1/                               EKA2L1 emulator (eka2l1_qt.exe)
├── S60_3rd_FP1/                          S60 3rd FP1 SDK (epoc32 tree) — EPOCROOT
├── toolchain/  CSL_Arm_Toolchain/ + gcce/ GCCE compilers (3.4.3 + 4.6.3) + SETUP.md
├── firmware/   n95-8gb/ + nokia-701/     VPL firmware (supplied by the user, legal dump)
├── SymbianDeployDaemon/                  WiFi deployment daemon + PC client
│                                         (deploy_net.ps1); shared by all projects
└── PS1Emulator/                          ← THIS project
    ├── CLAUDE.md  AGENTS.md               main rules
    ├── pcsx-rearmed-symbian-port-plan.md  plan (architecture source of truth)
    ├── pcsx_rearmed/                       fork of the source code (upstream notaz/pcsx_rearmed)
    ├── src/                                our Symbian shell + platform replacements
    ├── configs/                            .mmp and build configs (NOT committed)
    ├── tests/                              tests
    ├── docs/architecture|decisions|learnings/
    ├── plans/  progress.md optimisation-plan.md reports/ discussions/  journals and measurements, outside the repository
    └── work/   plan.md state.md features.json check-state.ps1        harness, committed
```

**Project-specific** items are in `PS1Emulator/`. **Shared infrastructure** (SDK, GCCE, EKA2L1, firmware) sits one level up, because it will be shared with other Symbian projects.

## 5. Sequence of work ("riskiest first")

- **Stage 0.** Check of executable memory on a **physical device**: `RChunk`(exec) → write a few ARM instructions → `User::IMB_Range()` → transfer control. The goal is to record the exact sequence of system calls and the required capabilities.
- **Stage 1.** `libpcsxcore` with the interpreter (dynarec disabled), computing 1 frame without output, in EKA2L1.
- **Stage 2.** `gpu_unai` + output of the frame buffer.
- **Stage 3.** Enabling the ari64 dynarec with `RChunk`/`IMB_Range` replaced.
- **Stage 4.** Sound, input, validation.

The current stage is described in `plans/progress.md`.

## 6. Verification environments and their limits

| Environment | Purpose | Limitations |
|---|---|---|
| SDK emulator (WINSCW) | Shell logic, files, network; fast iteration | x86, does not emulate ARM → the dynarec does NOT build here |
| **EKA2L1** | Correctness at the ARM level: module loading, files, BIOS, output | Re-implements the system servers → the behaviour of `RChunk`/`IMB_Range` is **NOT identical** to the hardware |
| Physical device | The only reliable check of the dynarec and of speed | — |

**CRITICAL:** EKA2L1 is not the arbiter of whether the dynarec works — neither success nor failure in it carries over to the hardware. If ari64 crashes inside EKA2L1, the most likely cause is not a porting error but an unimplemented instruction encoding in Dynarmic (a candidate for a bug report, not for a "port fix").

The EKA2L1 work cycle: mount a host directory as a memory card (MMC) → the build system puts fresh modules there → "build → restart". Paths WITHOUT Cyrillic and special characters. Reference — Nokia N95 8GB (S60v3 FP1); target — Belle for Nokia 701.

## 7. Logging

Structured **JSONL** (one JSON object per event) written to a file, not `print()`. At minimum each event carries: a unique id, the event type, the time spent, and an error type from a fixed taxonomy (e.g. `MEM_ALLOC_FAIL`, `IMB_FAIL`, `DYNAREC_BAILOUT`, `UNMAPPED_ACCESS`, `PANIC`). For debugging in EKA2L1, read the log from the mounted MMC.

## 8. Git discipline

**Two repositories** (both private, account `1234bpv`):

| Repository | Contents | Branch |
|---|---|---|
| `1234bpv/PS1Emulator` | shell, rules, `src/`, `tests/`, `tools-patches/` | `main` |
| `1234bpv/pcsx_rearmed-symbian` | fork of the core, our changes to the emulator | `symbian` |

The fork lives in `PS1Emulator/pcsx_rearmed/` and has two remotes: `origin` → our fork, `upstream` → `notaz/pcsx_rearmed` (for pulling in updates). Commit core changes **there**, not in the main repository.

- The main repository commits: `src/`, `tests/`, `tools-patches/`, `work/`, `README.md`, `CLAUDE.md`, `AGENTS.md`, the plan file. **NOT committed:** `docs/`, `plans/`, `configs/`, `pcsx_rearmed/` (a separate repository), binary artifacts, the contents of `toolchain/`, `eka2l1/`, `firmware/`.
- `work/` is committed because agent work is driven by it: a clean copy must show the state, the feature list and the plan. Work journals and measurements stay in `plans/` and `docs/`, outside the repository, as before.
- `tools-patches/` is the infrastructure for reproducing the build (SDK patches, env script, `.mmp`). Without it the build cannot be reproduced on another machine, so it is committed even though it is related to `configs/`.
- Git authentication: `gh` is set up as a credential helper (`gh auth setup-git`), so git takes the account from the **active** `gh` account. For these repositories the active account must be `1234bpv`.
- A branch per phase: `phase-N-<name>` / `feat/<name>`. Merge into `main` only after: all tests pass + no unresolved P1 items.
- Conventional commits: `feat: fix: test: docs: refactor:`.
- **NO AI authorship markers in commits. NO emoji** in commits, code or comments. A comment in code only where WHY is not obvious, in one line.
- The upstream licence is **GPL-2.0**: our changes in `pcsx_rearmed/` remain open.

## 9. Subagent roles (write zones)

| Role | Writes to | Note |
|---|---|---|
| Orchestrator (the user / main AI) | `CLAUDE.md`, `docs/`, `plans/`, `work/` | Does not write code. Coordinates and resolves blockers. |
| Programmer | `src/`, `configs/`, `pcsx_rearmed/` | Implements in a feature branch. |
| Tester | `tests/` | **Does NOT read the programmer's notes.** Independent check against `docs/architecture/data-spec.md`. |
| Reviewer | `plans/reports/`, `plans/discussions/` | Reads the code and the tests. |

**Execution levels (section 8 of the methodology).** Level 2, an atomic self-contained assignment, is handled by `agy`. Levels 3-4, where a stable name and a retained context are needed, are run by named Claude Code subagents (`programmer`, `tester`, `reviewer`, `researcher`) on Sonnet. The level of each feature is recorded in the field `level` of `work/features.json`.

## 10. Review protocol

The reviewer classifies findings as **P1** (blocks the merge) / **P2** (fix or document) / **P3** (backlog) and must answer 3 questions: (1) What was the hardest decision? (2) Which alternatives were rejected, and why? (3) Where is the least confidence? Plus a checklist of conformity with `data-spec.md`.

## 11. The "Stuck" protocol

At most **3 attempts** per problem. After 3 failures the subagent stops and writes a report (what it tried, the exact errors, expected vs actual). The orchestrator searches the web (BUILDING.md of EKA2L1, GitHub Issues, Symbian archives, the PPSSPP port) and passes what it finds in the next prompt. After that comes escalation to the user. Never keep cycling on the same failure endlessly.

## 12. AI tools (cost management)

| Task | Executor | How to invoke |
|---|---|---|
| Atomic assignment without shared context | `agy` (Gemini Flash, Opus as fallback) | `agy-agent "..."`, `WRITE=1` to allow edits |
| Work spanning several steps that must remember the project | named Claude Code subagent on Sonnet | `programmer`, `tester`, `reviewer`, `researcher` |
| Subsystem boundaries, non-trivial invariants, irreversible actions | the orchestrator itself | — |

Run `agy-check` once at the start of a session. Never run the reviewer with `WRITE=1`. Do not invoke an expensive level where the orchestrator can solve the task itself.

## 13. Progress tracking

**Recovery point — `work/state.md`.** Update it after every completed unit of work, not at the end of the session. Alongside it: `work/plan.md` (goal, stop condition, verification method, grounds for the items), `work/features.json` (list of features with their states; items are not removed) and `work/check-state.ps1`, which checks the list against the state and fails on any divergence.

Session protocol: at the start, read `work/state.md` and the latest commits, bring up the environment, run the end-to-end check, repair what is broken, and take one feature. At the end: the checks pass, the tree is clean, the state is updated, and `pwsh -NoProfile -File work/check-state.ps1` returns zero.

`plans/progress.md` remains the journal of work and of measurement history; new state is not written there.

## 14. Absolute prohibitions (NEVER)

- Do NOT enable or leave in NEON or SSE code (`gpu_neon`, the NEON branches of dfsound) — ARMv6 does not have them.
- Do NOT treat EKA2L1 as evidence that the dynarec works — only a physical device counts.
- Do NOT port `libpicofe`/`frontend/` in full, and do NOT pull in fbdev/evdev/SDL dependencies.
- Nokia firmware: the user physically owns the target devices (N95 8GB, E90, C5-00.2, 701, E7). Nokia distributed its firmware free of charge and publicly through Nokia Software Updater from open servers (this is where NaviFirm/Phoenix/JAF obtained it), so public archives (Internet Archive) are an acceptable source for devices one owns. Game images (PS1 BIOS, discs) are a separate question, which the user provides.
- Do NOT commit `docs/`, `plans/`, `configs/`, `toolchain/`, firmware, binary artifacts. `work/`, by contrast, IS committed (section 8).
- Do NOT remove or rewrite items in `work/features.json`; the state changes only after the check in the field `check` has passed.
- Do NOT add AI markers or emoji to commits or code.
- Do NOT introduce new abstractions or files beyond what is needed (see anti-over-engineering below).

## 15. Anti-over-engineering (highest priority)

Do only what was asked. Edit existing files; do not multiply new ones. The smallest change that solves the task. Follow the existing PCSX-ReARMed conventions before introducing your own abstractions. Correctness matters more than cleverness. If a plan involves more than 5 new files, rethink it.
