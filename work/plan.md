# Release work plan

Drafted on 2026-09-15 and restructured under the methodology on
2026-09-19. The state of each item does not live here but in
`work/features.json`; this file holds the goal, the verification method,
the split of executors and the grounds for each item.

## Goal and stop condition

Goal: assemble a release build of the emulator that has no measurement
tooling, in which the sound is at the correct pitch, the controls come with
ready-made layouts, and each of the four phones has a recorded verification
result.

Stop condition: all features in `work/features.json` have the state `done`
or `closed`, `pwsh -NoProfile -File work/check-state.ps1` exits with zero,
and the working tree is clean in both repositories.

The limit is three rounds per feature. After three failed rounds the
executor stops under the difficulty protocol and records what exactly it
tried and the exact error messages.

## Verification method

The end-to-end check of the project has been the same since the start of
the optimisation work: a bench run must produce a byte-identical frame
(`ps1_vram8000.bin`, md5 `d91f60986b801d13d5182c39aced7429`) and the same
guest cycle counter (`cycle=394683185`; the old value 394683187 was replaced
after cross-checking on the N95 and C5). Any change that does not produce
this has changed behaviour, not only speed, and it is accepted only with an
explicit explanation.

    ps1stage1.exe gui play nosnd frames8300 light blend dsa loadstate7700 dumpat8000 imggt.pbp

This is 600 frames of a real race, about 23 seconds. Timing measurements and
dump measurements are taken in separate runs: a dump distorts the time.

The second rule of the instrument, found on 2026-09-19: a run is valid only
if the log contains no `dsa` event with `abort`. An interrupted drawing area
cancels the direct write to the screen buffer until the end of the run, and
frame presentation becomes three times as expensive: 2388 ms instead of 800
for 600 frames. The emulation itself does not change, so runs with an
interruption are suitable for comparing emulation, but not presentation.

For the ARM1136 counters the current rule of the instrument: a run is valid
only if `cyc64 * 64 / total_ms` equals the core frequency. About every third
run fails this and is discarded.

## Who leads which feature

Level 2, atomic self-contained briefs, is run by `agy`. Levels 3-4, where a
stable name and retained context are needed, are run by named Claude Code
subagents on Sonnet: `programmer`, `tester`, `reviewer`, `researcher`. The
orchestrator plans, writes the subsystem boundaries and the non-trivial
places, accepts the result and commits.

The level of each feature is recorded in the field `level` of
`work/features.json`. The orchestrator kept one item for itself, F1, the
measurement of memory dependence, because an error there costs a phone:
lifting the bus divider from a lowered state killed the device four times
out of four.

The tester does not read the programmer's report and writes checks from the
description of the feature. The reviewer has no right to edit code.

## Session protocol

At the start: read `work/state.md` and the latest commits, bring up the
environment with the script from F0, run the end-to-end check, repair what
is broken before taking up anything new, and take one of the
highest-priority unfinished features.

At the end: the checks pass, the working tree is clean, `work/state.md` is
updated, `work/check-state.ps1` exits with zero, and the list of features
matches reality.

## Rationale for the items

### F0. One command to bring up the environment

`deploy.cmd` is broken, and the build is still done by hand in four steps:
the core through `abld`, then `gpuasm-regen`, `gpu463-regen` and `stage1`.
Each session starts by working out this order, and one forgotten link gives
the worst possible error: not a failure, but an old executable that looks
new. Measurements were already wasted twice for exactly this reason.

### F1. Dependence of speed on memory

In `SymbianOverclock` the bus divider is controlled from the PC by the
daemon, without opening the application on the phone:

    tools\deploy_net.ps1 -Host 192.168.3.22 -Run "E:\sys\bin\ocprobe.exe patcher clocks mult=111 l3=4 sec=300"

It was measured that lowering `l3div` from 4 to 8 removes 44.9% of the memory
bandwidth on the N95 with the core unchanged. This gives a clean lever: vary
the bus with the core fixed, then the core with the bus fixed, and from the
slope of the two curves name the share of the frame that is limited by memory.

Two cautions. The stock clock configuration can be restored only by a reboot.
And since 2026-09-15 the phones have been running overclocked all the time, so
the reference numbers of the optimisation plan, taken at 331 MHz, must be
re-measured in the state in which the phone runs every day.

### F2. Pitch of the sound

The dropouts were eliminated on 2026-08-11: `Feed` recalculates the block to
the actual emulation pace, four buffers are in flight, and `under=1` over a
169-second run. But the sound plays at the speed of the game, that is, roughly
an octave lower in a race. The next step, recorded at the same time, is still
not done: overclocking plus `frameskip 1`, one run, watch `step` and `under`.
If the pace reaches real time, the pitch becomes correct by construction; if
not, WSOLA with the naive estimate of 47% CPU remains.

### F3. Control presets

Remapping, secondary assignments, hold mode and tilt already exist, but there
are no ready-made layouts. Three to four presets for game types, plus separate
base layouts for the N95 and C5 keyboards. The rest is subjective and is left
to the user.

### F4. Remove the measurement tooling

The research instrumentation costs part of the performance. The on-screen frame
counter stays; what is meant is not that counter but the whole of
`src/symbian/pmu_symbian.cpp`, the thirty-two `User::FastCounter` calls in
`vout_symbian.cpp`, the bench command-line arguments together with their
branches in `stage1.cpp`, the per-cycle JSONL, and in the fork
`NDRC_LOAD_NOP_PROBE` in `new_dynarec.c` and the probe counters added by the
commits `ad9d2f2`, `ad94e53`, `19ef5de`.

Do not destroy the tooling outright: hide it behind a build flag, because the
bench is still needed for F1 and F2.

### F5. Measurement on the C5-00.2

The games and both signed packages have been on the memory card since
2026-08-30; there was no measurement. This is the only phone with no 3D and a
different core, so exactly the software output path is verified here. The
performance counters do not work there, so timing will have to be done by
wall-clock time.

### F6. Compatibility matrix

The `compat/` folder is empty, and all measurement discipline rests on one
game. A dozen different games, at least as far as gameplay, with notes on
crashes, sound and save states.

### F7. Release packaging

The `.sis` is built by hand and self-signed, and `ps1emu_1_2_full.sis` appeared
only after a `USER 23` panic on a phone that had never seen the deployment
daemon. Bring this into one reproducible step and add to the README what to
install on a broken and on an unbroken phone.

### F8. Side and extra keys

The shell parses only ordinary scan codes; there is no `CaptureKey` or RemCon
in `src/symbian/`, so the volume, the camera and the side block of the N95
player simply get lost in a game. Passing them to the emulator means
comfortable two-handed control. There are at least two mechanisms here: volume
and camera arrive as ordinary key events and are intercepted through
`RWindowGroup::CaptureKey`, while the player keys are most likely caught only
through RemCon, with different rights and no guarantee of delivery to a
full-screen application. So the first step is a probe that writes to the log
everything it manages to intercept.

## After the release: touch phones

The Nokia 701 is already broken, so the question of access is closed; what
remains is the work on touch control itself, and it goes separately after the
release. It includes on-screen control, the accelerometer, the GL renderer and
the rest of the Belle specifics.

Touch phones fall into two different cases. Most phones on Symbian 9.4 have a
resistive screen without multitouch: there it is impossible to hold the
throttle and steer at the same time, so the layout is built around this limit -
holding keys, zones with priority, reliance on tilt. The N8, E7 and 701 have
full capacitive multitouch, and for them an ordinary on-screen panel with
several simultaneous touches is built. These are two different jobs, not one
job with a switch.

The E7 (in Pavlo's possession since 2026-10-31) stands apart among them: it has
a slide-out QWERTY keyboard with arrow keys, so a game is possible even without
an on-screen panel. For this reason it is the shortest path to the first check
of the emulator on Symbian^3/Belle: first find out whether the package installs
and runs at all, and do the touch control afterwards. The WiFi profile is not
kept on it, and the daemon is not yet there (see `../CLAUDE.md`, the section on
the E7).

Reliable GL operation in all screen orientations with auto-switching is a
separate question, and it is needed first of all by the Hexen 2 project, not by
this project.

## Order of the F1 runs (ready to start as soon as the daemon responds)

The table of configurations is taken from
`plans/reports/answer-mpu-divider-2026-08-15.md`, where each of them was
verified on the phone. The multiplier 43 is unreachable: two attempts to
descend to it were two deaths of the phone, so configuration B drops out, and
the pair of levers is built on A, D and C.

| # | ocprobe keys | core | bus | what it gives |
|---|---|---|---|---|
| A | `mult=86 mpu=2 l3=4 dss=6` | 330.24 | 165.12 | stock, the reference point |
| D | `mult=86 mpu=4 l3=4 dss=6` | 165.12 | 165.12 | core twice as slow at the same bus |
| C | `mult=86 mpu=2 l3=8 dss=6` | 330.24 | 82.56 | same core frequency with a bus twice as slow |

The A-D pair gives the slope along the core, the A-C pair along the bus, and
both are taken with the same unchanged second term. This is exactly the clean
lever for which the item was opened.

The order is strict. First A three times, then D three times: both are safe
and recover by themselves. Configuration C goes last, one run per boot:
changing the divider from 4 to 8 goes through cleanly, while the reverse change
killed the phone twice out of two, and it is precisely that reverse change
which ocprobe performs at the end, returning the stock state. So after each run
of C the phone will have to be rebooted by hand, and the log is collected only
after the reboot: the emulator writes it to the card as it goes, so the death
of the phone after the hold window does not destroy the number.

The run line, the same as on C5:

    ocprobe.exe patcher clocks <keys> sec=300 child=ps1 args:gui play nosnd frames8300 light blend dsa loadstate7700 imggt.pbp

Each row of the results table holds the frequencies read back from the
registers, not those set by the keys: it was the MISMATCH line in the ocprobe
log that once revealed that a write had not been applied.

Clarification of 2026-09-20. Run C costs the phone until its reboot, and only
the user can reboot the N95. So C goes last not only among the F1 runs but last
among all the work on the N95 in a session: first all the other phone checks
awaited by F0, F2, F5, F6, F8 and F9 must be taken, and only then is the
lowered bus set.

## Cycle 2026-10-01: code review, menu, acceleration plan and DSP

Goals set by the user (2026-10-01): (1) review the project's code, carry out
a refactoring and fix the defects found; (2) propose a simplified menu with
hidden subsections and a built-in instruction that opens at the first launch
and is accessible from the menu; (3) look over the code for ARM acceleration
paths and for moving work to the DSP C55x, and prepare a plan (input:
`docs/dsp-integration-guide.md`).

Check: fixes are accepted only with a clean RELEASE and BENCH build and, for
changes in the behaviour of the core or of the output, with an end-to-end check
on the N95 (VRAM MD5 `d91f6098...`, `cycle=394683185`). A refactoring without a
phone run is not merged into `main`. The menu: first a proposal for the user's
approval, then the implementation.

Executor assignment for this cycle. The code review for defects is done by two
Claude reviewers on Sonnet (shell: app/stage1/snd; output and archives: vout,
glrender, imgconv, arc*, plus our changes in the fork). The analysis of ARM and
DSP acceleration is done by a Claude researcher on Sonnet. The menu inventory
is done by a Gemini 3.8 Flash researcher through `agy`. Reports are in
`plans/reports/`. The code fixes are made by programmers on Sonnet in the branch
`fix/review-2026-10-01` (the core has a branch with the same name in the fork).
The orchestrator consolidates the reports, selects the defects, accepts and
commits.

### Menu: the user's decision of 2026-10-01

The user answered the four questions of the proposal
(`plans/reports/menu-proposal-2026-10-01.md`): an accordion within one list;
the split into «основні / додатково» (main / additional) from the proposal is
accepted; the texts of the help and of the hints are files on the card
(`E:\PS1\help\<language code>.txt`, UTF-8, fallback language English); a hint
for the selected item in the status line is required.

A correction from the user: with a hint line on the N95 in landscape, 9 menu
lines fit, not 11. Therefore the top level is laid out in 9 lines both before
the start and in the game: Продовжити (Continue; before the start: Почати
(Start)), ▸ Гра (Game), ▸ Відео (Video), ▸ Швидкість (Speed), ▸ Звук (Sound),
▸ Керування (Controls), ▸ Система (System), Довідка (Help), Вихід (Exit). The
section «Гра» (Game) contains the choice of game, slot, Зберегти стан (Save
state), Завантажити стан (Load state) and Додати ігри (Add games); Save/Load is
visible only in a running game, as before.

The user's second requirement: a warning before the start, at least when no
game is selected and when the BIOS file is not found (the game will then run on
the HLE replacement). This also closes part of finding R-4.

Goal (verifiable): the collapsed top level on the N95 in landscape, with the
hint, fits on one screen without scrolling; each item has a hint in the status
line, in the interface language or in English; at the first launch (no
`intro=1`) the first-setup page opens with live checks; the help opens from the
menu and has word wrapping and scrolling; a start without a game or without
BIOS gives a warning; old settings files are read unchanged; the GT bench gives
the same VRAM MD5 and `cycle`. Executors: a programmer (Claude on Sonnet) for
the code `app_symbian.cpp`, `i18n.cpp` and the help texts, a tester working
from this specification, and the check on the N95 and C5 by the orchestrator.

### Continuation of 2026-10-01: acceleration, DSP and allocation of phones

The user confirmed that «Зберігати тон» (keep pitch) is needed (stage 2 of the
acceleration plan is carried out) and allowed the stages to start. Stages 0–1
and stage 2 are led by two Claude programmers on Sonnet in the same working
tree, with the files split between them; the hardware A/B measurements on the
N95 are done by the orchestrator. The DSP work (D0–D2), on the user's
instruction, is led by a separate Codex agent on GPT 6.1 Sol in the folder
`TMS320C55x test`. The phones are divided: the N95 (192.168.3.22) is for the
emulator only, the E90 (192.168.3.21) is for the DSP only. Physical actions on
the phones are requested from the user by whoever owns the phone; Codex writes
its requests to `TMS320C55x test/work/HELP_NEEDED.md`.

## Release alpha 1.3, 2026-10-04

The cycle 2026-10-01—02 (code review, menu, acceleration stages 0–5, the core
on GCCE 4.6.3, the icon) has no items in `work/features.json`: that list
describes F0–F10 and is closed. A green `check-state.ps1` therefore does not
mean that the cycle is ready. The cycle is accepted differently: the GT bench
gives VRAM MD5 `d91f6098…` and a `cycle` within the usual spread, and the user
confirms the interactive scenarios on the N95.

The package version is raised from 1.2 to 1.3 (both `.pkg`). The release was
built and packaged on 2026-10-04: EXE 1 431 280 bytes (core GCCE 4.6.3), with
only `SwEvent` in the image, `ps1emu_min.sis` 710 840 bytes, `ps1emu_full.sis`
711 016 bytes.

What remains before the release, in turn:

1. The user goes through four fix scenarios on the N95: a pause in the menu for
   more than 20 min, Save/Load after choosing another game, loss of focus, a
   missing disc.
2. Merging `feat/menu-accordion` into `main` and `fix/review-2026-10-01` into
   `symbian` (both by fast-forward), tag `v1.3` in both repositories.
3. GitHub Release `v1.3` in `1234bpv/PS1Emulator` with both SIS files - only
   with the user's consent: this is the first release on GitHub at all.

Status 2026-10-04: items 2 and 3 were done by the user's decision, item 1 was
done after the merge: all four scenarios were passed on the N95 (`work/state.md`,
section "Hardware acceptance 1.3 on N95"). Release:
https://github.com/1234bpv/PS1Emulator/releases/tag/v1.3 (`ps1emu_min.sis`
SHA-256 41704a56…, `ps1emu_full.sis` 8651b0c0…).

Backlog, deliberately not in this release:

- R-3 (S-19): profile and slot names are truncated to 32 characters, and games
  with the same beginning of the name share a profile and saves
  (`app_symbian.cpp`, `ProfilePath`/`StatePath`). The fix changes the paths of
  existing saves, so it needs a migration.
- R-4 (S-10): the result of `CheckCdrom` is not checked; a missing BIOS is now
  warned about in the menu before the start; the rest remains open.
- V-11: the behaviour of the GL texture cache; a measurement in GT is needed.
- C-2, C-7: records of decisions on changing GPU behaviour and on the research
  command-line parameters in the release (`gpuspeed`, `nostalls`, `spanoff`,
  `blitc`, `noupdate`, `blkload`).
- C-3: inverting `PS1_NO_DIAG` into an explicit `PS1_DIAG`; plan in
  `plans/reports/fix-2026-10-01-video-core.md`.
- B1: CDDA in the game, mute/skip and save/load during XA.

DSP: according to the result of D0–D2 (`docs/dsp-integration-guide.md`,
section 0), WSOLA, MDEC and the SPU mix remain on the ARM; the release has no
DSP code.

## Controls on the N95, E90 and C5, 2026-10-24

Goal (verifiable): on each of the three phones there is a layout `Keyboard` in
which each of the 14 PS1 buttons is pressed from a key of this layout, and this
is confirmed in the game by the journal on the phone itself. The N95 media keys
work as PS1 buttons. Without this there will be no release (Pavlo's
requirement, 2026-10-23).

Decision of Pavlo, 2026-10-24: N95 - variant N-A, C5 - variant C-A, E90 - the
left group of letters for the D-pad and the left shoulder buttons, and the
navigation key on the right for the PS1 buttons (the arrows are four buttons,
the centre is R1); for R2 one more key is needed next to it. Proposals:
`plans/reports/controls-proposal-2026-10-23.md`.

Steps:

1. RemCon target in the emulator (`CRemConInterfaceSelector` +
   `CRemConCoreApiTarget`): each command is written to the journal (operation,
   action) and turned into a press of a pseudo-key that can be assigned in
   `Controls...`. A click without holding gives a press of short duration.
   Executor: Codex (programmer), without a phone.
2. C5, C-A: volume +/- as a second key of L1/R1 in the C5 base. The same
   executor.
3. Probe on the N95 (orchestrator + Pavlo): whether presses and releases of the
   media keys arrive separately, whether the player takes them away, and which
   scan codes the camera and the other side keys give. Probe on the E90: scan
   codes of the letters of the internal keyboard, of the navigation key and of
   the key for R2. Probe on the C5: which volume key is on the left in the
   horizontal grip.
4. Bases `N95 media` (N-A) and `E90` from the probe data; menu lines, the help
   in 33 languages. Executor: Codex; translation of the help - agy.
5. Acceptance on each phone: each button from each key of the base, in the game,
   by the `keyprobe` journal. Final review - final-reviewer.

Status: steps 1-2 started on 2026-10-24.

E90 probe of 2026-10-24 (`plans/runs/2026-10-24_controls/e90-keyprobe.jsonl`,
release 1.4, internal keyboard): navigation key up 0x10, down 0x11, left 0x0e,
right 0x0f, centre 0xa7; the letters give their own ASCII codes (Q 0x51 ... L
0x4c, P 0x50); key 0 - 0x30; the Russian letter Ж (Zhe) - 0x7d
(EStdKeySemiColon). Capture of the side keys (0xa2, 0xa3, 0xa9, 0xac, 0xe2, 0xe6,
0xaa, 0xab) on the E90 is allowed.

E90 layout per Pavlo, 2026-10-24: the D-pad W/A/S/D, L1 Q, L2 E; the PS1 buttons
are shifted one key to the right of the proposal: O triangle, L cross, K square,
Ж (Zhe) circle; R1 I, R2 P (on either side of O, as U/O used to be on either side
of I), 0 - the second key of R2; Select G, Start H; the navigation key is the
second D-pad, the centre is the second cross.

N95 probe of 2026-10-24 (`plans/runs/2026-10-24_controls/n95-keyprobe*.jsonl`,
build with the RemCon target): `remcon open err=0` without new capabilities, but
not a single RemCon command in five runs. Playback each time opened the music
player. Capture of the scan codes 0xb6..0xb9 and of the codes 0xf854..0xf857 with
priority KMaxTInt is allowed, yet stop, forward and back gave no event, either
with or without sound (run 5: in 14 s only the right soft key arrived).
Conclusion: with the open means, an ordinary program does not receive the media
keys of the N95. This agrees with https://summeli.com/15/ (2008: the Forum Nokia
example received only the volume; only Magic Keys with the ALL -TCB capabilities
worked).

Magic Keys was analysed on 2026-10-24
(`plans/runs/2026-10-24_controls/magickeys/magickeys-report.md`): the anim DLL
with the capabilities of the window server (0x134) finds, by searching the heap
of wserv, the list `CArrayPtrFlat<MEventHandler>` and inserts its own handler
first. The decision on an own anim DLL for the N95 rests with Pavlo. C5: the C5
base is applied, volume in the game does not change, «гучність +» (volume +) on
the left = L1 (confirmed by Pavlo).

### Multimedia keys of the double sliders, Pavlo's decision of 2026-10-24

Goal: a separate control base `Keyboard: Slider` (N-A) switches on the
multimedia keys through its own anim DLL; without this base the emulator behaves
as before. Support the other double sliders too (N95, N95 8GB, N96, N85, N86,
N81); it can be checked only on the N95 8GB.

Module boundaries (decided by the orchestrator):

- `src/symbian/slidekeys/` - the anim DLL `ps1slide.dll`, TARGETTYPE ani, UID2
  0x10003B22, UID3 0xE0001020, CAPABILITY PowerMgmt ReadDeviceData
  WriteDeviceData ProtServ (exactly the capabilities of EwSrv in ROM 31.0.015).
  A separate optional SIS: the main package must install also on unbroken
  phones.
- RAnim::CommandReply commands: Attach (find the list
  `CArrayPtrFlat<MEventHandler>` of the window server and insert its own handler
  first, with a check of each pointer), Detach, SetMap (pairs of scan code ->
  scan code), GetLast (the last raw scan code of a press and a counter). The
  destructor of the anim always removes the handler from the list.
- The handler only replaces the scan code in the raw event (as KeyMap does); it
  does not swallow the event.
- Emulator: the anim is opened only in the Slider base; an Attach error or a
  missing DLL -> an entry in the journal and a message in the menu; the rest of
  the controls keep working.

Stages: 1) probe - the anim + `keyprobe` writes the raw scan codes of the N95
media keys; 2) Slider base with a table from the probe, menu lines; 3) help in
33 languages (agy); 4) acceptance on the N95, final review. Risk: an error in
the anim brings down the window server, the phone restarts; after that, on the
N95, Pavlo sets m111 by hand.

State 2026-10-24, evening (orchestrator). The implementation by Gemini (a DLL
with a hard-coded table, swallowing and `PostRawEvent`, unconditional start of
the anim, a forced Slider base on the N95 at every start, saving of `base=`) was
replaced by what is set out above, with the following refinements:

- The anim is loaded not by the name of the base but when any binding contains a
  media key (`SyncSlideKeys`, alongside the capture of side keys), and for the
  whole time of the key-assignment page. Without media keys in the layout the
  emulator behaves as before this work, and Pavlo's Magic Keys (media keys ->
  digits) keeps working.
- Substitution: raw 0xb6..0xb9 -> F21..F24 (nobody sends or takes them); vout
  reduces F21..F24 and 0xb6..0xb9 to pseudo-codes of RemCon, so there is one
  binding however the key arrived. The assignment page keeps the already reduced
  code.
- The substitution is in effect only while the emulator window has focus; the
  release of a key pressed in focus is always substituted.
- Search for the list of handlers: GetRawEvents(ETrue) adds the anim to the
  list, then the list is recognised by the fields CArrayFixBase and CBufFlat
  without any virtual call on unchecked data; insertion at position 0 before the
  old entry is removed.
- Raw codes 0xb6..0xb9 on the N95 are not confirmed. If a media key does not
  work, its real code is visible in the journal: `slidekeys raw scan=0x..` is
  written while the key-assignment page is open; the table KSlideMap is in
  `app_symbian.cpp`.
- L2 in the Slider base: codes 0xe2/0xe6 (side keys of the N95 8GB from the probe
  of 2026-09-22); whether these are two stages of the camera key is not verified.
  0xab, which Gemini had set, is not sent by the N95 8GB.
- `ps1slide.dll` was moved out of the main packages into a separate
  `ps1slide.sis` (`pack.ps1`).
- Added the item CONTROLS -> «Скинути керування» (Reset controls) (two presses
  of OK): keys, holds, the key that zeroes the tilt and the tilt setting; the
  rest of the settings remain.

Checked: the build of the DLL and of the release EXE without errors; the EXE, the
DLL and the en/uk help were uploaded to the N95. Not checked: not a single press
of a media key with the new anim (the phone was in Pavlo's hands). Help: en, uk -
orchestrator; the other 31 languages - agy.

Status 2026-10-24, after acceptance on the N95 (orchestrator).

- Probe keyprobe without the anim (N95 base): the injected 0xb6/0xb7 did not
  reach the application, only the control 0x31 arrived
  (`plans/runs/2026-10-24_controls/t-probe-noanim.jsonl`). The firmware does
  indeed swallow the media keys.
- The same probe with the anim (Slider base saved):
  `slidekeys start attach err=0`, then `arrived scan=0x74/0x75/0x76/0x77` for
  the injected 0xb6..0xb9 and
  0x31. Repeated twice (`t-probe-anim.jsonl`, `t-probe-anim2.jsonl`); focus
  stayed on the emulator, wserv did not fall, `stop` worked. The reviewer's doubt
  P2-4 (that the wrong array had been found) is resolved: the renaming does act
  on the event that the firmware would otherwise swallow.
- Limit of the evidence: the event was injected through SimulateRawEvent, so it
  goes through the same list of handlers, but this does not establish the
  physical codes of the N95 keys. A physical press is up to Pavlo: the Controls
  page, press each media key, the lines `slidekeys raw scan=`.
- Fixed after the final review:
  P2-1 - the marker `E:\PS1\cfg\slide.pending` is written before Attach and
  erased on Stop or on failure; found at start, it blocks the anim until an
  explicit action (applying the base or opening the key page). Checked on the
  N95: with the marker planted, the journal writes `blocked`, 0xb6 does not
  arrive; applying the base in the menu removes the marker.
  P2-2 - «Media keys unavailable» appears only when a media key is really bound,
  not at every opening of the key page.
  P2-3 - the anim remembers the last code only in the focus of the emulator.
  P3-1 - the bounds in FindHandlerList are written as `hi - n`, without overflow.
  P3-4 - the key-page journal does not spend its quota on the arrows, OK, soft
  keys and C.
  P3-8 - the comment about averaging is moved back to `iSmooth`.
- Not fixed, recorded as known: P3-2 (uniqueness of the list match), P3-3 (length
  of SetMap arguments from a foreign client), P3-5 (DLL without a freshness marker
  in pack/run), P3-7 (global reduction of 0xb6..0xb9), localisation of the names
  Cam/Call, repeated attempts of Load after a failure.
- «Скинути керування» (Reset controls) checked on the N95: the first OK shows
  «OK to confirm», the second returns the default keys (snapshot t19:
  Up/Down/Left/Right, OK/5, 0, 7, 9, 1, 3).
- The help in 31 languages from agy is inserted (`[hint.keybase]` and
  `[hint.resetkeys]`), uploaded to the N95.
- Pavlo's settings (`ps1_settings.txt`, `gt.txt`) are restored from
  `cfg-backup-1520`.
- Packages: `ps1emu_min.sis` 941524, `ps1emu_full.sis` 941700, `ps1slide.sis`
  5556 bytes (`plans/runs/2026-10-24_controls/pack3`). Not committed; 1.4.1 not
  released.

Status 2026-10-24, late evening (orchestrator, on Pavlo's instruction: «не
ускладнюй, один файл» (don't complicate, one file)).

- `ps1slide.dll` is again in the main `stage1.pkg`/`stage1_full.pkg`; the
  separate `ps1slide.pkg` is removed; `pack.ps1` refuses to run without the DLL.
  The main EXE has ProtServ/SwEvent anyway, so the requirement for a broken phone
  is not new. Packages `pack4`: min 944532, full 944712 bytes.
- The `slide.pending` marker is removed entirely: it stayed after the normal
  termination of the application by the system and would block the media keys at
  the next start.
- Physical codes from Pavlo's journal: Play 0xb6, Stop 0xb7, Next 0xb8, Prev 0xb9,
  pencil 0x12, green 0xc4, red 0xc5, volume 0xa2/0xa3, camera 0xe2 (0xe3 - not
  established), gallery 0xe6 (opens the gallery even in focus of the emulator),
  Menu 0xb4, the media-menu key 0xba (EStdKeyApplication6). In Magic Keys Pavlo
  reassigned 0xba -> 0xa7 (OK).
- Slider base: circle Next, triangle Prev (the order in which Pavlo assigned them
  himself), Select - pencil (second C), Start - green (second left soft key).
- Help in 33 languages: the mention of a separate package was removed.
- Not checked on the phone: the new Slider base. During the check Pavlo's
  emulator was open on the Controls page (old build, unsaved assignments), and
  the injected keys went into it; the saved file did not change (N95 base). Next -
  Pavlo: close the emulator, start it again, Keyboard -> Slider -> OK.

Profiles per Pavlo, 2026-10-24, night. Pavlo corrected the assignments on both
phones himself; the orchestrator added only what the interface does not let one
set, and recorded them in ps1_settings.txt and in all game profiles (the hold
settings are kept in every file; copies from before the change are in
plans/runs/2026-10-24_controls/profiles/{n95,e90}).

- N95 (Slider): arrows - the navigation key; cross Play 0x1002, circle Next
  0x1007, square Stop 0x1004, triangle Prev 0x1008; L1 volume+ 0xa2, L2 volume-
  0xa3 (per Pavlo's instruction, as on the C5, although pressing them on the N95
  is inconvenient); R1 camera 0xe2, R2 gallery key 0xe6 (Pavlo's clarification);
  Select pencil 0x12, Start green 0xc4. OK on this unit is the media-menu key 0xba
  via Magic Keys.
- E90: W/S/A/D, cross L, circle Ж (Zhe) 0x7d, square K, triangle O, L1 Q, R1 P,
  L2 E, R2 I, Select G, Start H; second keys: cross - down, circle - right, square -
  left, triangle - up, R1 - centre 0xa7, R2 - 0.
- Pavlo's observation: on the E90 the emulator is slower on the internal screen
  than on the external one.
- Next: transfer both profiles into the base tables Slider and E90 (after Pavlo's
  check).
- In progress: on the Controls page - second key, clearing of a row, a warning
  about an occupied key (executor programmer).
- Done (programmer, checked by reading and build): on the Controls page OK opens
  the choice Основна (Primary) / Друга клавіша (Second key) / Стерти (Erase); an
  occupied key asks for confirmation and is moved from another row. New rows -
  only en/uk; the other 31 languages are in English for now.
- Gallery key 0xe6: the anim renames it to F20, vout returns 0xe6. The injected
  0xe6 arrived as 0x73, the focus stayed on the emulator (t-probe-gallery.jsonl).
  The physical press is not checked. Packages pack5: min 945624, full 945800
  bytes; EXE 1553816 uploaded to the N95.
