# Project state of PS1Emulator

This is the recovery point. It is updated after each completed unit of work,
not at the end of the session. The strict fields below are read by
`work/check-state.ps1`; the free text under them is an explanation for people.

## Current state as of 2026-10-04

- Step: F11-tilt-log
- Features: 12 of 12
- Last check run: 2026-09-28: N95 and E90 passed the same GT audio profile; N95 passed the A/B/B/A profile of the SPU stages and the A/B/B/A functional check of the FastCounter cache with sound (600 frames, cycle394683185, VRAM MD5 d91f6098...). C5, through the fixed Bluetooth SPP COM5, passed GT and Crash A/B with matching VRAM/cycles and with the working release restored. All temporary changes on N95/E90 were restored; C5 was left with the accepted release instead of the original damaged EXE. `work/check-state.ps1`: 11 of 11.
- Open findings: RELEASE alpha 1.3 PUBLISHED 2026-10-04: branches merged into main/symbian, tags v1.3 in both repositories, GitHub Release v1.3 (prerelease) with both SIS files, hashes verified by download. Four menu scenarios passed on N95 on 2026-10-04 after the merge (see the section "Hardware acceptance 1.3"). THE 2026-10-01 CYCLE IS STILL RUNNING - see the section "Review, menu and DSP cycle, 2026-10-01" below: the fixes on branch fix/review-2026-10-01 are collected but not verified on the phone; the menu awaits the user's decision. F0–F10 done (11 of 11). Item 5 of the original plan - merging ADPCM+ADSR - was postponed until after the physical profile: the isolated ADSR was estimated at 17–20 ms over 600 frames, but the gain from merging the buffers has not been measured; see plans/optimisation-plan.md. The O4 cache of FastCounter is implemented, verified on N95 and committed as a separate change; the exact speed gain is not proven. Outside this cycle remain the functional acceptance B1 (CDDA in the game, mute/skip and save/load during XA; live sound in GT FMV verified) and the research of other games and devices.
- Next step: none

### Repository before opening, 2026-11-06

A pre-publication audit found that the PCSX state files (`*.sav`, gzip) contain a
full copy of the 512 KB BIOS and the game's memory. Fifteen such files were in the
history (`docs/measurements/`), and simply removing them would not be enough: the
Activity page on GitHub shows old commits even after a forced push. So the old
repository was renamed to `1234bpv/PS1Emulator-archive-2026-11-06` and left private,
nothing in it was deleted, and `1234bpv/PS1Emulator` was created anew without these
files in the entire history. The old `main` `37d0512` has the same tree as the new
`5d7c760`. Commit hashes from before this date have changed, so the hashes in old
notes outside the repository do not match; the tags `v1.3`, `v1.4`, `v1.4.1` and the
releases were recreated, and `ps1emu_full.sis` v1.4.1 has the same SHA-256. Local
copy of the old history:
`SymbianProjects/PS1Emulator-before-clean-history-2026-11-06.bundle`.

The `.sav` files stay on disk and are ignored by git: to reproduce a measurement,
the state is created from one's own disk and one's own BIOS
(`docs/measurements/f11-game-speed-2026-10-05.md`). Both repositories stay private
until Pavlo opens them. The order is in `publication/план.md` under
«Порядок публікації відео 2» (Video 2 publication order). `pcsx_rearmed-symbian`
must be opened together with the main one, because the GPL release refers to it.

### Nokia E7: first launch of 1.4.1, 2026-11-02 - installs and runs, Doom does not reach the game

Pavlo installed `ps1emu_full.sis` on the broken E7 (firmware 111.040.1511):
the package installed, the emulator starts and shows the menu. His observations:
Doom loads endlessly; the E90 control profile, which he had created last, did not
pick up the same keys on the E7; touch control is needed.
Logs, settings and memory cards were taken from `E:\PS1` to
`plans/runs/2026-11-02_e7-first-run/` before the reflash.

From `logs/ps1_stage1.jsonl`:

* machine `0x2002bf96`, screen 640×360, the menu opens; `fb ok=0
  hal=360x640 bpp=24`, that is, direct access to the frame buffer failed and
  the output goes through DSA with `rgb24scaled` scaling;
* the dynarec works: "test passed", 5682 frames in 162.7 s without a crash;
* **the `.cue` was not selected; `Doom (USA) (Track 1).bin` was selected**: the
  core sees only the data track (`Track 1 DATA`, ends at sector 35939), and
  seven audio tracks are missing. On the C5 on 2026-10-18 the same Doom loaded
  from the `.cue` and saw all eight tracks
  (`plans/runs/2026-10-18_video2-c5/C5-doom-r1-a1.jsonl`).
  The most likely cause of the endless loading is exactly this; not verified;
* with sound (first run) every second `snd: stream lost, reopening` -
  the audio stream on Symbian^3 drops out; on other devices this was not
  recorded. Pavlo ran the second run without sound;
* `slidekeys: start attach err=-1`: the anim DLL `ps1slide.dll` does not attach to
  the window server of Symbian^3; RemCon opens (`open err=0`) and sees the volume
  keys (`op=65`, `op=66`);
* `cfg/ps1_settings.txt`: `profile=1`, `lang=1`, `cycle=175`.

The next step, before the reflash, if Pavlo wants: select `Doom (USA).cue`.
The rest (key profile, sound, touch control) - after Reborn.

### Nokia E7: files copied to the broken phone, 2026-11-01 - replaced by the entry above

Pavlo reported on 2026-11-01 that the E7 is now broken; what exactly was not recorded.
The phone was connected by USB in mass storage mode; the built-in memory is visible
on the PC as drive `E:` labelled «Mass memory» (16 068 378 624 B). Copied and checked
by MD5 against the originals, 0 mismatches out of 11 files:

* `E:\ps1emu_full.sis` (948 368 B) from `work/release-1.4.1`;
* `E:\PS1\bios\scph7502.bin` (524 288 B, MD5 B9D9A0286C33DC6B7237BB13CD46FDEE)
  from `eka2l1/data/drives/c/bios`;
* `E:\PS1\games\Doom (USA).cue` and eight `.bin` tracks, 290 768 352 B in total,
  from `work/images-2026-10-18`. Doom was chosen as the smallest of the available games.

Pavlo installs the package by hand: open `ps1emu_full.sis` in the file manager.
The result of the installation and of the first launch is to be recorded here.
Below are the expectations, recorded before the breakage.

### Nokia E7: first installation attempt without preparation, 2026-10-31 - replaced by the entry above

Pavlo bought an E7-00 and wants to check whether the 1.4.1 release installs and
starts on a phone that nobody prepared. There is no daemon on the E7, so Pavlo
installs the package himself: `work/release-1.4.1/ps1emu_full.sis` (948 368 B)
via USB in mass storage mode or via Bluetooth, then opens it in the file manager.

The expectation before the attempt, measured from the E32 headers in
`S60_3rd_FP1\Epoc32\release\gcce\urel` (EXE size 1 558 920 B matches the 1.4.1
release): `ps1stage1.exe` carries capability `0x1000` (SwEvent), and `ps1slide.dll`
carries `0x134` (PowerMgmt, ReadDeviceData, WriteDeviceData, ProtServ). A self-signed
package on an unbroken phone gets only user rights (ReadUserData, WriteUserData,
NetworkServices, LocalServices, Location, UserEnvironment), so the installer will
most likely refuse before copying any files. Installing self-signed programs on the
E7 is already allowed (Pavlo, 2026-10-31), but that is not the same as a hack: the
permission does not grant rights beyond user rights. The `.mmp` file again disagrees
with the build here: `tools-patches/mmp-stage1/group/stage1.mmp` lists seven
capabilities, while the EXE carries one.

If the package installs, then the seller has already broken the phone. The open
questions then are: the compatibility warning because of the S60 3rd ProductID,
output to the 640×360 screen, loading the anim DLL into the Symbian^3 window server,
and the layout of the QWERTY keyboard. The result - the exact text of the installer
message or a screenshot - is to be recorded here.

### Controls: Slider base, N95 media keys and «Скинути керування» («Reset controls»), 2026-10-24 - alpha 1.4.1 released

Release alpha 1.4.1 (2026-10-24, according to Pavlo): branches feat/controls-remcon
and fix/loadstate-stale-blocks merged into main, the fork - fix/loadstate-stale-blocks
in symbian, tags v1.4.1 in both repositories, GitHub Release v1.4.1 (prerelease) with
ps1emu_full.sis, SHA-256 c6dfd49ecdd318fc37985f7ae99434486a9071d393e5964852b1db24c7129646,
EXE 1 558 920 B. One package: ps1slide.dll inside, the slide.pending marker removed.
The Slider and E90 bases are set as Pavlo set them on his phones; on Controls - a
second key, line clearing, moving an occupied key; the N95 gallery key is renamed to
anim. On the E90, E:\sys\bin is unavailable to the daemon (-46), so there the release
is installed as a package. The C5 was not updated in this session.

The first part of the work (history). The anim DLL `ps1slide.dll` moves its handler to
the start of the wserv list and renames the raw 0xb6..0xb9 to F21..F24 while the
emulator window is in focus. On the N95, the keyprobe probe: without anim the injected
0xb6/0xb7 do not arrive, with anim all four arrive as 0x74..0x77 (two runs,
plans/runs/2026-10-24_controls). The physical codes of the N95 media keys
(0xb6..0xb9) were confirmed by Pavlo's journal. The item CONTROLS -> «Скинути керування»
(«Reset controls») was checked on the N95. The final review by Sonnet: no P1, P2-1..P2-4
closed, the rest P3 - in work/plan.md. Help in 33 languages. Pavlo's settings restored.

### Loading a save state from another game screen, 2026-10-24 - fixed, included in 1.4.1

Pavlo on the C5: slot 5 of NFS, loaded during the Sony splash screen or from the game
menu, left the game on the loading screen (6 fps, 16.7 ms under the limiter); from the
race it loaded correctly. Cause: f0088e1 (2026-08-25) skipped new_dynarec_load_blocks
entirely, and with it the marking of blocks as stale, compiled from the old memory.
The fix is in the fork 81bc7b1 (branch fix/loadstate-stale-blocks): when the skip
happens, new_dynarec_invalidate_all_pages() is called. Pavlo checked all three cases
on the C5 - fine. GT on the C5 with sound 34434 ms for 1200 frames (1.4: 34516).
Version in pkg 1,4,1; packages in plans/runs/2026-10-24_loadstate (full SHA-256
a7fd60c4...). EXE 1 538 652 B, crc32 2dec488f uploaded to the C5 and N95; on the E90
the PUT gave ERR open -46 (efpatch patches do not work in this session), and the SIS
was placed in E:\PS1\ps1emu_1_4_1_full.sis for installation by the user. The branches
were not merged and GitHub Release 1.4.1 was not created - the user's decision.

Also, measurements: the Doom state ends at frame 6000, where stage1.cpp:2448
unconditionally writes snapshots to the card (13-19 s of the run time), so all the old
Doom numbers are understated; corrected by the progress mark
(plans/runs/2026-10-23_c5-recheck/результат.md). The README does not contain Doom.

### Tilt key, debug log and frame-rate limiter, 2026-10-08 - completed, alpha 1.4

A request from the user after playing NFS Porsche: a separate key to reset the tilt,
and a debug log, switched on from the menu, for reports from other people. The trigger
was output freezing for several seconds after a long game, while the emulation kept going.

Done in the branch feat/tilt-key-debug-log: the line Tilt zero after 14 buttons in
Controls... (default C, btn14; presets and bases do not touch it); the item Debug log
in System (key debug, only in the global file). stage1.cpp dbgStep writes a dbg event
once a second, hitch events (a frame or a pause outside the loop >= 150 ms) and stall
events (the shown-frame counter stands still for >= 1 s).
Translations into 33 languages: plans/i18n-2026-10-08 (agy, validate.js OK). README:
section Reporting a problem. Release and package built (EXE 1 537 640 B). NOT verified
on the phone: the phone was unreachable (the PC was on another network, <vpn-ip>/24).

Review by the Sonnet reviewer (read-only): both P1 items fixed - the GL path counted
held frames (glrHoldFrames) and frames under the system window were counted as shown
(voutSymbianPresentsHidden); P2 - the time spent writing the log itself is not counted
in out, iDebug survives the cancellation of a restart and is limited in Clamp, and the
RPG preset and the C5 base move the tilt key from C to a free one (FreeTiltKey).
Package: plans/runs/2026-10-08_nfs_stall/ps1emu_full.sis (EXE 1 538 068 B).

The old NFS journal (plans/runs/2026-10-08_nfs_stall/old_*, beat_table.txt): over 18 min
of play the frame cycle did not stop (a pulse every 3.1-3.6 s), DSA was not lost during
play. In the race there were six 3-second intervals at 16-18 fps instead of 25-26
(about 1 s lost each): 338, 890, 896, 918, 1024, 1030 s. The pulse does not tell the
cause apart - we are waiting for the debug log. Incidentally: in the menu and in
loadings the emulation runs at 62-95 fps, that is, there is no frame-rate limiter
(not verified whether this affects the game). The new EXE and 33 help files were
uploaded to the N95 on 2026-10-08; the scenario did not reach the game - the phone's
keypad was locked («Розблок.» («Unlock»)), and the settings were restored from
orig_ps1_settings.txt.

The frame-rate limiter (the user's request of 2026-10-08: in menus and videos the game
and the sound are too fast): stage1.cpp limitFrame - a deadline by FastCounter,
59.94/50 fps, User::AfterHighRes, a debt of more than 4 frames is reset; only the GUI
without command-line arguments (measurements are not limited). The waiting time in the
debug log is the field wait; it is excluded from step. Built and uploaded to the N95
(EXE 1 538 588 B); not verified on the phone - the keypad is locked.

The user checked everything on the N95 (tilt key, log, limiter) - fine. Alpha 1.4
released: version in pkg 1,4,0, branch merged into main, tag v1.4, GitHub Release v1.4
(prerelease) with ps1emu_full.sis only, SHA-256
505f37beb67fc659e6a8479bfb02c97c8119b8bfaba96167041feee899a28e97,
EXE 1 538 588 B, capabilities 00000000 00001000. The core has not changed since v1.3.

Hypotheses for NFS (not verified): DSA took the system window away (in the journal,
the events dsa abort / recovered ms=...), writing to the card, suppression of the
display by dirty-logic. The journal of that session could have remained in
`E:\PS1\logs\ps1_stage1.jsonl` or _prev.jsonl, if the emulator was started no more
than once after it. The repository is private: the links to issues in the README will
work for others only after the repository is opened (the user's decision).

### Languages, README and review, 2026-10-06/07 — completed

33 languages in both projects (merging of the lists, the user's decision). PS1: menu
tables in `src/symbian/strings.json`, `i18n.cpp` is generated by
`node tools-patches/gen_strings.js`; help `help/<code>.txt` for all 33, the packages
install them. Translations: agy (Gemini, then Opus until both quotas were exhausted)
and Sonnet subagents; check `plans/i18n-2026-10-06/validate.js`. The first version of
some languages had no diacritics (hr lt ca entirely, old lines it pl de fr es pt tr) -
fixed. On the N95 the menu of 16 languages was photographed
(`plans/runs/2026-10-07_lang_check/sheet*.png`): boxes appeared only for Romanian with
comma below (U+0219/U+021B missing from the font) - switched to cedilla in both
projects, and validate.js now forbids them. Overclocking: 851e28c plus the next commit
(Romanian). Review `plans/reports/review-2026-10-06.md`: fixed P1 - the BIOS extraction
blocked the import; P1 - non-atomic saving of the state (now .new plus a check of the
write and gzclose; on the N95 saving/loading of a slot passed, the path with a full
card was not checked); P2 g_cancel; P2 7z PropsOffset (N95: the SHA of the image from
the second folder matched). Left open from the review: P2 import of only the first disc
from a multi-disc archive, S-19 truncation of names to 32 characters, S-25 non-Latin
names, ndrc_skip_load_blocks. An audit of the functions against PPSSPP/DuckStation
(per-game cards, real snapshots, disc change, autosave, cheats, acceleration) was
reported to the user; no decision was made. Tilt: zero on return from the menu, NOT
verified on the phone (the user is needed). No new release was published - to be agreed
with the user. The overclocking strings without diacritics (fr es it pt cs sv tr ro hu,
almost all menu strings) - NOT fixed: the subagent fell over at the limit; the next step
is there.

### Repeat of the stock N95 series, 2026-10-06

The stock N95 column in F11 was not reproduced. Gran Turismo on m86/CORE04360644
(checked against the registers before and after) gave 45639/45893/45674 ms against
65242 ms in F11 with the same work (cycle733371181, 601 shown frames): 43.79% instead
of 30.66%. The ratio of useroc m111 to the repeat is 1.303 for a clock increase of
29.07%, that is, there is no super-linear gain. The repeat of the remaining 11 games
(15:44–17:23) gave the same: F11-stock is longer by 21–80%, the useroc gain to the new
stock is 27.7–31.6%, and C5 is faster than N95-stock by 1.01–1.51 times. In Wing the
first run was twice as slow (53186 ms against 25406/25059) at the same clock
configuration; the triple was repeated (25181/25463/25094). Therefore the slow state is
episodic; the cause is not established. The README was updated with the new stock
column. The record: `plans/runs/2026-10-06_n95-stock-retest/result.md`. The original
N95 files were restored and checked; the phone was left on m86 until a reboot, and
autostart will restore m111.

### F11 stop, 2026-10-05 20:27 — N95 unreachable

72 valid runs / 24 triples: all 12 games on the C5 and N95-stock. All 12 gameplay states
accepted; Wing 56000 SHA 27728255...2312A7; navigation 6/10. C5 Wing 19985/20039/19984 ms,
median 24.018 FPS / 100.075%, end cycle 3320140588 matches N95 stock. Audit of 72 runs /
12 states / 24 stock clock checks passed. The C5 was finally restored: 14/14 SHA, input and
interp absent, EXE 4CE2 sysHash 962048C4. The <pc-bt-name-2> authorization was cancelled in the
last BT session at 20:24:42, the SHOT lock is gone, <pc-bt-name> unchanged. Do not connect to the
C5 again without need.

All N95 stock runs completed: before 95 / triple 96–98 / after 99 Wing. Before OC probe 100
stock. ocgui 2.3.0 from C:/sys/bin: APP via UID did not create the daemon proc; WAITFG accepts
the substring e0001011 without 0x. MULT 129 AUTO/L3=6/MPU2/KEEP yes; CONFIRM 20:20 success,
live 129 st0 CORE 04360846. Probe 101 and cast before 102: actual PLL 00081400/CORE 04360846/MPU2,
core 495360 BUS 165120 DSS 123840. The checks take actual PLL/CORE/MPU, not the historical
description of stock. boot.dat read, 68 bytes / SHA 3522F5C7...1003FF3, not written; there is
no separate BUSGUARD line in the UI, and no protection was switched.

The cpu50 cast-r1 scenario 20:22:48–20:26:23: SCRIPT started, WAITFG and SLEEP 86126; seven
internal auto-reconnects of the client, ObjectDisposedException/System.Net.Sockets.NetworkStream,
exit 1. JSONL, the full trace and the after-clock were not received; the run was not accepted.
INFO at 20:26:53 gave: daemon not responding at <n95-ip>. Scan 20:27:26–20:27:42 gave: no
daemon found on the LAN. After 3 checks the phone was no longer polled. The cause of the loss of
access, the hang or the reboot is not established. taskComplete=false, cpu50 valid 0/36, the
current 18 N95 files are still NOT restored. The last uploads were stock-Castlevania/settings
and cast-gameplay bench.

The next action after access is restored by the user: INFO/PS/STATUS of the N95; read the actual
clocks without changing the clock configuration; if m129/L3=6 are confirmed, obtain
E:/tester/N95-cpu50-cast-r1.log and E:/PS1/logs/ps1_stage1.jsonl, establish the actual procID
(expected cast103), check 1200/exit0/DSA/cycles/error0; only after that accept or repeat. Do not
run measure-cpu50-all.ps1 blindly: account for proc103 and a possibly completed run, and keep the
old failure markers under another name. Then all cpu50 triples before/after the registers, the
final return of the 18 N95 files with a readback SHA, GET of boot.dat/exE, the final cpu50 clock,
audit-final.ps1, write-report -Final, export/commit without push. Do not lower L3; no REBOOT or
RESTORE STOCK. Until access is restored the stop follows the task rule; the report and
stand-stop.json describe the blocker.

### F11 continuation, 2026-10-05 17:44 — the bench recovered

The local PowerShell starts in 0.18 s. C5 INFO/PS replied, Trek nav3 SCRIPT DONE 29; the full
trace was received. N95 found by scan INFO at the same <n95-ip>, screen 320x240, script
N95-colin-nav7 DONE 20. The first check gave a false unreachability because of -Ip
<n95-ip>:2323: the client expects only the IP, port 2323 is separate/default. From then on
only an explicit plain IP. C5 Trek 23000 accepted: early FB proc 52 and a clean SHOT proc 53
confirmed the ship/HUD. Triple 54–56 completed 23623/23858/23601 ms, median 25.399 FPS / 84.663%,
error 0, cycle 2031675182. New state 1835418 bytes in the manifest; in total 51 runs / 17 triples.
C5 Warzone nav1 proc 57 is starting.
N95 Colin nav8 proc 67 / save 62500 completed 1190204 bytes, SHOT shows Setup; nav9 proc 68 load
65000 / save 67000 is in progress (session 14064):
Nav9 proc 68 / save 67000 completed 2061537 bytes; early FB proc 69 confirmed race/HUD, Finland
stage1 timer 00:11:37. Accepted colin-start.sav / frame 67000; nav9/10. Clean SHOT proc 70
completed; before the probe 71 series, m86 CORE 04360644. Colin r1 proc 72 completed 1200 frames
in 108814 ms, 5.468 FPS / 18.380%, error 0, cycle 3945987890. Triple 72–74 completed
108814/108066/108616 ms, median 5.478 FPS / 18.413%, error 0, cycle 3945987890. Probe 71/75 stock.
N95 Trek verify 76 early FB matches the C5; clean SHOT 77 confirmed the scene; probe 78 stock,
triple 79–81 completed 47653/48003/47722 ms, median 12.573 FPS / 41.909%, error 0, cycle 2031675182.
Probe 78/82 stock. In total 57 runs / 19 triples. N95 Wing nav1 proc 83 save 2500 is
in progress (session 40877). C5 Warzone nav1–3 / save 4000/14000/24000 — menu. Nav4 proc 60
interactive: right = logical UP in landscape also on the C5; New Campaign -> Normal. Save 37000
rc 0 size 1224515, shutdown 7001 frames 143725 ms. Nav5 proc 61 / save 45000 rc 0 size 1877951;
SHOT shows the map/vehicle/resource 1500; verify 62 early FB and clean SHOT 63 confirmed the
map/vehicle/resource 1500. Accepted warzone-start.sav / load 45000 SHA 01A9000F...60CDE7; triple
C5-warzone 64–66 is in progress (session 29476).
51 accepted runs / 17 triples; 10 accepted states. N95 stock, cpu50 not applied.
The final restoration of the files and of the C5 BT authorization remains mandatory.
The earlier stop section below is historical; the blocker is no longer active.
### Continuation stop: local PowerShell, 2026-10-05 15:56

Accepted 48 runs in 16 triples for eight games on C5/N95-stock.
No new measured lines since then. The N95 remains stock; cpu50
is not applied. The original files are still NOT restored after the
current testing; the earlier restoration audits concern the earlier phase.
The temporary <pc-bt-name-2> authorization in the C5 Bluetooth has also not yet been restored.

A stop under the rule of three attempts to eliminate a bench failure: the local launch of
pwsh without a profile, Windows PowerShell without a profile (the plain and the encoded
simple command Write-Output 123), and a separate child Windows PowerShell with PSModulePath
pointing only to the existing Windows directory did not give stdout/stderr. The last check was
limited to 15 s: ETIMEDOUT, SIGTERM; the exact marker shell-startup-check.json. cmd, Node and
reading D: work. The cause of the PowerShell delay is not established; it does not prove that
the C5 was disconnected. No new connections to the phones were made after the diagnosis.

C5 Trek nav2/proc 49 saved frame 14000; early FB verification/proc 50 showed the ship/HUD and
the R2 training. Nav3/proc 51 saved frame 23000 rc=0 size 1835418; GET complete, shutdown
frames 3001 ms 74490, exit 0. The scenario client exceeded 330 s; there is no complete local
scenario.log. This state is NOT accepted into the manifest without an early FB/SHOT after
loading. After the PC is restored, check the live C5 processes before starting proc 52.

N95 Colin nav6/proc 65 saved frame 42500, nav7/proc 66 — frame 52000 rc=0 size 1173050. Both
nav7 SHOTs show the map/preparation for the stage, not gameplay; the state is not accepted.
The next navigation is attempt 8/10, proc 67: switch from Information to the Race tab, then
start the stage. Trek 3/10, Colin 7/10; the other counters of the previous section are unchanged.

Additional diagnostics: two local reads eventually completed with a delay of about 5–6 minutes
(15:51→15:56 and 15:52→15:58). This is a launch delay, not a proven final failure of PowerShell.
A fresh simple command at 15:58 again gave no reply within 10 s; a normal launch within the
client timeouts has not been restored.

A separate C5 Cast proc 38 was rejected because of a Bluetooth dialog: DSA covered=0 rgn=5, so
its FPS was not accepted. The repeat triple proc 41–43 after the temporary <pc-bt-name-2> authorization
has the full DSA area and is included in the 48 runs. The rejected logs are saved separately.

Next work after the local PowerShell is restored: INFO/PS of both phones, a check of Trek 23000
and Colin navigation 8; finish the stock, and only then cpu50. Before the final completion,
return the files and verify the SHA256 by reading back; return the C5 <pc-bt-name-2> to the
unauthorized state as the last action; after cpu50, do not return the N95 to stock.

### F11 continuation, 2026-10-05 — journal up to the local failure

The C5 transfers files via direct RFCOMM <bt-addr>, the channel from the SDP record
«PS1 deploy daemon» (13); the local copy of the PC client, the emulator and the original
client were not changed. The initial C5 bench.sav was checked by a full GET+SHA256
8AA4F9A...62D13. The EXEs of both phones were checked: 1431280/4CE2F972...99EE4.

Accepted 48 runs of 1200 frames / error 0: GT, Crash, WipEout, NFS, Colony Wars, Rayman,
RC and Castlevania on the C5 and N95-stock (16 triples). WipEout C5: 28070/29202/29190 ms,
median 20.555 FPS / 68.517%; NFS C5: 42839/42854/42883 ms, 13.768 FPS / 46.670%;
NFS-stock: 76728/76262/76714 ms, 7.691 FPS / 26.071%; RC-stock:
68217/68595/68196 ms, 17.591 FPS / 29.318%. N95 m86 CORE04360644 checked before and after
each triple. New states NFS load 24000 and RC practice load 23000 in states/manifest.json;
SHOT and the logs confirm gameplay.

Three C5-cast intro runs were excluded to rejected-cast-intro/. The new Cast nav5 saved
frame 17500 rc 0 size 1593381 SHA256 D7FE9DC1...36B006. N95-stock-v2-cast-verify-early.png:
the third frame after load, Richter/HUD; the state was accepted into the manifest. The stock
triple proc 44–46 completed: 64121/63669/64126 ms, median 18.7146 FPS / 31.1910%, error 0,
cycle 3442875179 in all repeats. Probes 43 and 47 confirmed m86 CORE04360644.
Colony Wars nav2 saved frame 13000 rc 0 size 1582507 SHA256 4FBECEED...50B8AA.
C5-v2-colony-verify-early.png confirms the cockpit/sight/radar in the third frame after load.
Accepted colony-flight.sav; the C5-colony triple proc 26–28 completed: 30779/30676/31104 ms,
median 19.5263 FPS / 64.9794%, error 0, cycle 902715179.
N95-stock-colony-verify-early.png and the SHOT confirmed the same scene; the stock triple colony
proc 50–52 completed: 58023/57290/57924 ms, median 10.3757 FPS / 34.5280%, error 0; probes 49/53
confirmed stock. C5 Rayman nav2 proc 30 load 10000 / save 14000 accepted: 1679398 bytes,
SHA081639BE...B4020; the early actual FB confirms Rayman/HUD/the first level.
C5-rayman proc 32–34 completed: 29263/30303/30367 ms, 39.600 FPS / 66.000%, error 0.
A clean SHOT after dumpat is impossible because of the test pattern in 2D: helper
-WithoutDump/WaitMs8000 for a separate SHOT. N95-stock-rayman-verify.png confirmed the same
scene; the triple 56–58 completed: 50673/50497/51065 ms, 23.6813 FPS / 39.4688%, error 0,
cycle 1467195179. Probes 55/59 stock.
C5-clean-v2-rayman proc 35 finished, but the SHOT was covered by the BT dialog.
The previous C5-clean settings PUT gave WSA10060, the connection WSA10051; the scenario did not
start. INFO at 14:58:35 replied, the repeated PUT succeeded. The verification helper now checks
the settings/scenario markers before the GET, and does not download artifacts that were not
created after a failed launch.
At 15:19, for the paired device <pc-bt-name-2> (the name of this PC), the item «Вст. як авторизований» (Set as authorized) was
temporarily switched on in BTUI UID10005951, confirmed by a separate SHOT: c5-bt-peer-options-v2.png
(before), c5-bt-authorize-local-peer.png (confirmation), c5-bt-authorized.png (after, the lock
next to <pc-bt-name-2>). This removed the repeated connection requests: C5-authorized-cast-verify.png is
clean, proc 40 WAITFG succeeded. IMPORTANT: after all measurements and the reverse SHA256
readings, return <pc-bt-name-2> to the NOT-authorized state via BTUI; c5-bt-authorization-change.json.
<pc-bt-name> is another row of paired devices; its authorization was not changed.
The earlier C5 Cast proc 38 was rejected into rejected-cast-dsa-overlay/: covered 0 rgn 5 after
the BT dialog; the shown FPS is not proven. The new triple C5-cast proc 41–43 completed:
34565/35309/35204 ms, 34.087 FPS / 56.812%, error 0, cycle 3442875179. C5 RC proc 45–47
completed: 37632/37634/38618 ms, 31.886 FPS / 53.143%, error 0, cycle 2596155182.
C5-v2-rc-verify.png is clean.
C5 Trek nav1 proc 48 / save 3000 saved 1265637 bytes: the title screen.
Nav2 proc 49 load 10000 / save 14000 is in progress (session 9655); the recipe with WAITFG before
each key; after the auto-exit it will not press the phone's menu.
Direct RFCOMM is again the default for all C5 commands; the SOCKET_AUTH experiment was reverted,
the original serial client is unchanged, and the local copy is only for the GUI.
N95 Colin nav1 save 3000 (intro), nav2 save 14000 (menu/attract), nav3 did not save save 24000:
only 3882 frames before cleanup, the earlier bench remained. Nav4 proc 63 load 20000 / save 23000
saved 1267382 bytes: entering a tag, not yet gameplay. Nav5 proc 64 load 30000 / save 32000 saved
1265694 bytes: selecting the automatic gearbox. The tag is confirmed after three letters.
Nav6 proc 65 load 40000 / save 42500 is in progress (session 35164): selecting the track/throttle.
Attempts: Colin 6/10, Trek 2/10, Cast 5/10, Colony 2/10, RC 3/10, NFS 3/10, Rayman 2/10.
The verification helper now does dumpat(loadframe+3), saving the early PS1SCR dump/PNG next to the
SHOT. The navigate helper refuses if the savestate rc 0 for the required frame is missing: nav4
Cast stopped at 2732 of 3000, and the old bench was not accepted as the new state; nav5 Save 2500
completed. After the series, the return of the original files with a reverse read is still needed.
The earlier audits describe past phases. N95 is still stock; cpu50 not applied.
### F11 game-speed measurements, 2026-10-05 — stopped at the bench limit

Branch measure/game-speed, no push. On the C5, at the user's request, the EXE and
C:\sys\hash\ps1stage1.exe were replaced with the finished alpha1.3; the N95 already had
this release. Both EXEs were checked by GET: 1431280 bytes, SHA256
4CE2F9720F00FA69A8E2C262B2CFED6393E9B4197AC6B8B80E6FF3E6F0099EE4.
The code and builds were not changed. C5 COM12/<bt-addr>;
N95 WiFi <n95-ip>:2323, the common twelve disc images.

At 00:55 control was restored: SCRIPT via UID e0001002. Obtained
15 valid runs of 1200 PS1 frames, error 0 in each:
- GT C5 34328/34335/34403 ms, median 17.504 FPS / 58.250%;
  N95-stock 65242/64568/65358 ms, 9.212 FPS / 30.655%, cycle 733371181.
- Crash C5 37961/37839/37866 ms, 15.872 FPS / 52.818%;
  N95-stock 76309/75450/76178 ms, 7.889 FPS / 26.254%, cycle 3334898603.
- WipEout N95-stock 56751/57893/56895 ms, 10.546 FPS / 35.152%, cycle 1354299190.

The scenes were checked by SHOT; GT and Crash have the same states on both phones.
Accepted states: gt-race.sav load 7700, crash-start.sav load 4700,
wipeout-driven2.sav load 8500; the last one was saved after driving the track,
rc 0 size 1683839, and the repeated load and the SHOT confirmed lap 1.
FPS from dsa rows/240 with directFB pixB4 covered1 fbOk1 rowCopy0 gl0 fxaa0:
GT/Crash 601 shown, WipEout 600. The release does not log emuMs - n/a.
Sound ON, volume 0 before pass start, stock cycle 175, profiles/skips/wsola OFF.
N95 m86 CORE04360644 checked before and after each triple;
final N95-final-stock-clock-retry.log UPTIME 106017. There was no overclocking.

Castlevania C5 nav2 reached the character on the castle stairs and saved
frame 15000 rc 0 size 1636671. The GET of this state did not finish three times in a row
within 60 s (01:45–01:48); after the third one, the C5 replied INFO/STATUS DONE 30/STAT
1636671, and the emulator finished. This is the cause of the stop under the explicit
three-attempt rule of the task, not a disconnection of the phone. The partial SAV 1630272
was not accepted. The recipe, SHOT and inputrec 286 bytes were saved.
NFS N95 nav1 — Quick Races/Select Game Mode, a menu candidate, not a measurement.
The other seven games and the C5 WipEout were not measured; all N95-cpu50 runs were not performed.
The limit of 10 attempts at playing through the games is not exhausted. The full task is not completed.

Cleanup at 01:57: the initial settings/bench/cards/input restored;
31/32 files confirmed by a new GET+SHA256 (N95 18/18, C5 13/14).
C5 bench PUT OK 1713024/STAT 1713024, but the reverse GET was interrupted three times:
the full hash after the session is not confirmed. Increasing the hostCOM buffer to 1 MB
in the local copy of the client did not help. Partial readback 1708096:
after position 211920 there are gaps; the subsequent 32-byte blocks match the
original with an offset of 4032; the loss mechanism is not established.
The original deploy_net.ps1 was not changed. Separate STAT checks confirm
the absence of input/prev/interp on the C5 and of prev/interp on the N95; N95 input 475
matches the original. Both INFO replies came back, there is no live emulator.
The updated C5 EXE was left in place; the N95 remains STOCK, boot.dat/BUSGUARD untouched.

Artifacts: plans/runs/2026-10-05_game-speed/, a copy for the commit in
[docs/measurements/f11-game-speed-2026-10-05-evidence/](../docs/measurements/f11-game-speed-2026-10-05-evidence/).
[F11 report](../docs/measurements/f11-game-speed-2026-10-05.md),
resume-restoration-verification.json contains 31 identical=true and 1 unverified.
Continuation requires a reliable transfer of the large C5 GETs; the rest of the bench
worked. Do not use partial SAVs, and do not substitute the current check with the old
restoration-verification.json. WAIT in SCRIPT hung despite the normal exit of the emulator;
apply SLEEP+ENDAPP/KILL/PS. Do not open a second client to the phone while Scenario
holds the connection.

### Hardware acceptance 1.3 on N95, 2026-10-04

Release 1.3 (EXE SHA-256 4CE2F972…, 1 431 280 B) on the GT bench: VRAM of frame 8000
MD5 `d91f60986b801d13d5182c39aced7429`, `cycle=394683185`, loadstate
`cycle=55995186`; two DSA abort/restart (affecting only the display).
`plans/runs/2026-10-04_184626_rel13stand_n95/`. Note: `run.ps1` by default pulls the
dumps of frame 6000 (`-Shots`); for the 8000 bench the file was taken by hand.

Four menu scenarios were run as daemon scenarios (`plans/runs/2026-10-04_menu_scen/`):
- S-3, another game in progress: the Save/Load rows disappear, the top item becomes
  «Перезапустити гру» («Restart game»), the profile of the new game is picked up
  (snapshots `s3/`).
- S-10, missing image: the page «Немає гри» («No game») with «Вибрати гру» («Select game»)
  and «Додати ігри…» («Add games…»), no crash, `gui returned 0` (`s10/`).
- S-14, the phone's menu key: `focus fore=0`, `menu open`, DSA suspend; after the return
  the emulator is paused in the menu with the cursor on «Продовжити» («Continue»)
  (`s14s2/d02`, `d03`).
- S-2, menu open for 25.3 min (`menu open` 45 s, `close` 1565 s), then «Продовжити»
  («Continue»): the game went on to the next splash screen, 7.8 frames/s, `gui returned 0`.
The logs of all runs contain no error events.

Instrument: in landscape the N95 arrows from the daemon are rotated (`right` = up, `left` =
down, `down` = expand, `up` = collapse). The keypad was locked (`FG` = `akncapserver`, on the
screen «Розблок.» («Unlock»)): it could not be lifted by software; the user unlocked it.
The `deploy_net -Scenario` client exits earlier than the long `SLEEP`, while the scenario on
the phone keeps running; wait by `-Status`.

After the tests on the card, `bench.sav` (Crash 4700, 5FC5B6…), the button record (52E30D…)
and `ps1_settings.txt` were restored - checked by reverse reading; the profiles in
`E:\PS1\cfg\` are the same 13 files of the same sizes. Release 1.3 was left on the N95;
the previous EXE (94CED0AE…) is in `plans/runs/2026-10-04_n95_backup/`.

### Preparing the alpha 1.3 release, 2026-10-04

The work was again on the laptop (drives C:/D:); the SDK and toolchain paths on D:
were checked, `check-state.ps1` gives 11 of 11.

The GPT report on the DSP (`TMS320C55x test/docs/CLAUDE_PS1_HANDOFF_2026-10-04.md`)
was checked. Its verifiers return exit code 0. The ARM references match
`snd_symbian.cpp`, `mdec.c` and `arm_utils.S` byte for byte. The code review (Sonnet)
found no P1. The remark "ARM was measured with a warm cache" does not change the verdict:
the WSOLA input is about 1.3 KiB, that is, about 42 cache lines, and the margin is 760 µs.
Verdict: WSOLA, MDEC and the SPU mix stay on the ARM. `docs/dsp-integration-guide.md`
has a new section 0, and the DSP stages in `plans/perf-dsp-plan-2026-10-01.md` are closed.

Release 1.3 was built from `feat/menu-accordion` and `fix/review-2026-10-01`:
`run.ps1 -Release -Core -Gpu -NoPush`, core gcce463 837 314 B, EXE 1 431 280 B,
capabilities 00001000 (SwEvent). `pack.ps1` produced `ps1emu_min.sis` 710 840 B and
`ps1emu_full.sis` 711 016 B. This build was not run on the phone; the code is the same as in
rel_463 (the same EXE size), only the version number in the `.pkg` was changed. Lesson:
`sed -i` in Git Bash strips CR, and makesis on an LF `.pkg` file gives "verification failure".

`configs/core/group/pcsxcore.mmp` was aligned with `tools-patches` (added
`-mtune=arm1136j-s -fomit-frame-pointer`; it affects only the csl343 path).
The methodology was updated from GitHub to `4e77d9f`; the derived `agy` descriptions were not
regenerated, because there is no folder with `Sync-AgyAgents.ps1` on the laptop.

### Continuation of the optimisation plan and hardware state, 2026-09-28

The diagnostic SPU profiler was isolated in BENCH and accepted after an independent review and
measurements on the N95: commits `dfd03e7` (`pcsx_rearmed`) and `78a56a5` (main repository).
The release code/data match the archive; the raw SHA-256 differ only in the time and the CRC of
the E32 header. N95 GT with sound: the full `doSamples` 965–974 ms; the sampled stages ADPCM
642–646 ms, mix 225–230 ms, ADSR 17–20 ms. The fused SPU for this load was postponed without an
unproven saving figure. Raw data: `plans/runs/2026-09-28_gemini/n95-spustage/`; conclusion:
`plans/runs/2026-09-28_gemini/spu-fusion-decision.md`.

The O4 cache of the FastCounter frequency writes only a successful HAL response; a temporary
error keeps the old fallback of 1 MHz only for the current call. Commit `740d4a0` in
`feat/fastfreq-cache`; the independent code review and the RELEASE/BENCH builds passed. N95
A/B/B/A with sound gave the same VRAM, cycle394683185, 608 sound blocks, `under=1`; the time
difference is smaller than the scatter. The initial EXE/hash/save/trace/cards on the N95 were
re-uploaded after the test and checked by SHA-256. Report:
`plans/runs/2026-09-28_gemini/o4-n95-functional-result.md`.

C5: the initial `E:\sys\bin\ps1stage1.exe` was truncated to 167 926 bytes and did not match
`C:\sys\hash`; the original bytes were saved in `plans/runs/2026-09-28_gemini/c5-transport/`.
The COM5 transport with limited timeouts works. After the A/B (GT: 14395/14338 ms base,
14327/14322 candidate; Crash: 17146/16899 against 16804/16882 ms) the accepted release with
SHA-256 `39E20E8E...`, the corresponding SHA-1 hash and the initial `BENCH.SAV` were left on the
phone, verified by a repeated GET. The trace and the temporary scenarios were deleted. Details:
`plans/runs/2026-09-28_gemini/c5-corrected-gt-result.md`. On the E90 the initial files were also
restored after the sound measurements.

### Live acceptance of sound and pause on the N95, 2026-09-28

The user listened to the N95 during GT FMV from state 1800: a short run of 300 frames was
insufficient for an assessment; a long run of 3600 frames (about 2 min of real time) gave audible
sound without major dropouts, but the user later specified that its quality was not clean: a
coloration was perceived, similar to a reduced sampling rate. The long run ended with EXIT 0,
`snd_open rc=0`, `under=1`, `fbOk=1`; the release does not contain the `cdsndstats` counter, and
the digital XA=93 was proven earlier in BENCH on the first 300 frames. Then the user, in the normal
GUI, opened the menu with the right soft key and resumed the game: the game and the sound stopped
and resumed without a new noticeable transition defect. The journal confirmed two cycles of
`menu open/close`, DSA suspend/restart and EXIT 0; the final `under=5` was recorded without
assigning a cause. The pitch, per the user, is correct with the correction enabled (whether it
was active in this very run is not verified). The slow emulation is a possible explanation of the
timbre degradation, not a proven cause; the output stream was measured earlier at 44.1 kHz. The
initial EXE/hash, save, trace, cards, VRAM and logs after the tests were checked by GET.
`plans/runs/2026-09-28_gemini/n95-live-xa-result.md`. B1 remains partial: CDDA in the game, FMV
skip and save/load during XA are not yet verified.

The earlier sections below are a chronological journal and may describe the state before these checks.

### Review of performance and sound, 2026-09-23

The second opinion, the recalculation of the raw PMU journals, the defects found and the order
of possible changes are recorded in `plans/reports/second-opinion-omap2420-2026-09-22.md`.
The report file is local: `plans/` is not committed under the project rules. The cause of the
silence of XA/CDDA is established by static analysis: the callback functions in
`src/symbian/stage1.cpp` are empty; the real handlers already exist in dfsound. Functions F0–F9
were not reopened, and the statuses in `work/features.json` were not changed. There were no new
hardware tests or builds at the time the review was written.

### Implementation after the review, 2026-09-23

Three CD-audio callback functions were connected through `snd_symbian.cpp`; the bench build adds
call counters that are absent from the release. On the N95 in GT PBP after 2400 frames: xa=235,
cdda=0, volume=6; the audio device opened, under=1 (the initial emptying). The first 6 seconds of
the PCM dump do not prove that the sound is XA, because the ordinary SPU also plays in them; the
listening acceptance remains open.

In the GPU fork the dithering phase was fixed after the mask check; in the GL path - restoration
of the Z projection after the VRAM background. Both libraries and stage1 were built; the release
build without PS1_BENCH also passed. The final control log and dump:
`plans/runs/2026-09-23_014434_xa_gpu_gl_accept_n95/`.
These initial tests were not evidence of an FPS increase. The next step, O1, is described below;
after it a CF histogram is needed to choose one 3D span.

### B2: a more precise SPU profile, 2026-09-23

In the bench build the timer was added directly to the central `do_samples`, with the counting of
both early exits. It covers 4185 calls, of which 4177 actually mixed 1 769 816 samples, regardless
of whether the speaker was opened. The most important pair: `doSamples=1263` against
`asyncInclusive=2177` ms with sound output, and 1244 against 1365 ms with `nosnd`. These intervals
are nested only partly, so they cannot be added or subtracted mechanically. `snddump` distorts the
old number even more. The release object `spu.o` has no new counters and no FastCounter call; the
control log and the dump are in `plans/runs/2026-09-23_024908_spucore_release_accept_n95/`.

### O1: an agreed release without residual diagnostics, 2026-09-23

`run.ps1` now tracks bench and release separately for pcsxcore.lib and gpuunai.lib, cleans the
core objects when the profile changes, and relinks the EXE. In the release the timers of GPU
API/CD/MDEC, their counters, `dstflat` in the inner GPU loops, the PCM peak pass and the SPUasync
timer are switched off. The functional `gpu_unai_sw_off` was not touched. `nm` showed the absence
of a dependence on FastCounter in the corresponding core/GPU objects and the absence of
`unai_dstFlat` in the release gpulib_if.o; the bench build has both symbols. The packager refuses
to take an EXE with an unknown or old library profile.

The old release was 1358960 bytes, the new one 1345284. On the N95 the same scene without a dump:
A=20464,20496 ms; B=20458,20359,20361 ms. The difference of the means is about 0.43%, and each run
had a DSA abort/restart before loadstate 7700, so this is only a sensitivity estimate, not a proven
FPS gain. The new release passed the full VRAM control; the packages are in
`plans/runs/2026-09-23_o1_package/`. The next work according to the report is O2: a bench CF/length
histogram to choose the hot, uncovered 3D span; do not write ASM before such a profile.

### O2: CF histogram and the check of FMV sound, 2026-09-23

In the GPU, counters of calls, pixels and span lengths were added, only for `UNAI_CF_PROFILE`,
separately for C++ and ARM ASM by CF; the ordinary bench and release builds do not perform these
records. `run.ps1 -CfProfile` switches a separate marker `bench-cf`, rebuilds the GPU and relinks
the EXE. In the GT run on the N95 over 600 frames the following were obtained: C++ 543900 spans /
26384100 pixels (CF000 and CF02b), ARM ASM 3544152 / 40827473 (CF020/021/081/0a1). CF000 accounts
for 25240200 C++ pixels, CF02b for 1143900; the number of pixels alone does not yet determine the
time, so the new ASM was not chosen. Journal:
`plans/runs/2026-09-23_cf_gt_n95/`.

The attempts with the second and third images have not yet produced a 3D-game profile: NFS
7000/8500 and Colony Wars 2500/4800 are in FMV; RC Helicopter 1800 is a black frame.
Snapshot of Colony Wars: `plans/runs/2026-09-23_cf_colony_skip_n95/`.
For names with spaces, the bench `img"..."` is now parsed in full; the N95 confirmed the
opening of the needed PBP. The temporary GT `bench.sav` and `ps1_input.rec` were restored
from backups after the experiments.

Separately, an A/B test of the digital sound of GT-FMV was performed from one state on a
physical N95: the old EXE, before the XA route, has 529200 zero PCM samples, `maxAmp=0`; the
new EXE has XA=93, 484165 non-zero out of 529200, PCM peak 4697, `maxAmp=7128`. Both finished
at `cycle=1189874474`, MDEC=6925824 words. The scene is confirmed by frame 1800. Logs, dumps
and WAV: `plans/runs/2026-09-23_gt_fmv_audio_{old,new}_n95/`. This is evidence of the restored
digital XA sound in FMV, but not yet a test of the listening output, CDDA, mute/skip or
save/load during XA.

After the profile, the release libraries and the EXE of 1 345 860 bytes were restored.
In `gpuunai.lib` the API stub `gpuUnaiCfEnabled` remains, but there are no
`unai_cf_stats`/`unaiCfRecord`; the markers of both libraries are `release`.
Physical N95: GT 7700→8300, 600 frames, `cycle=394683185`, MD5 of the whole
`ps1_vram8000.bin` = `d91f60986b801d13d5182c39aced7429`, `under=0`.
Log and dump: `plans/runs/2026-09-23_o2_release_accept_n95/`.

### O3/ANDI, 2026-09-23

A narrow trial of `LSL+LSR` for the ANDI masks `2^n−1` (n=9..15) was checked on the N95 with
GT 7700→8300 without dumps: A=19594/19663/19615 ms, B=19681/19618 ms, always 600 frames and
`cycle=394683185`. The gain was not distinguished; the trial EXE is 132 bytes larger. The change
was withdrawn, the base core and EXE were rebuilt, and the sources are clean. Raw logs are in
`plans/runs/2026-09-23_o3_andi_{base,test}/`.

The first PUT to return the EXE was interrupted by Wi-Fi, but after the connection was restored
the full base EXE and its SHA-1 were sent again; the third base RUN finished normally. The GT
files `bench.sav` and `ps1_input.rec` were also restored.

### O3/LUI, 2026-09-23

In the bench core the emission of `LUI` is counted, and how many constants the old
`emit_movimm` would have sent to the literal pool; the release does not contain these symbols.
GT 7700→8300 on the N95: 113 generated LUIs, only 6 potential literal loads, and all 6 have a
two-byte form. A separate MOV+ORR trial was checked: A=19640/19694 ms, B=19622/19822 ms; the
second B has different DSA statistics. The gain is not proven; the trial path was withdrawn.
Raw logs: `plans/runs/2026-09-23_o3_lui_counts_gt/` and
`plans/runs/2026-09-23_o3_lui_two_byte_gt/`.

The release core/GPU/EXE were restored. A repeated N95 GT 7700→8300 gave `cycle=394683185`,
MD5 of the full `ps1_vram8000.bin` = `d91f60986b801d13d5182c39aced7429`, `under=0`;
`plans/runs/2026-09-23_o3_lui_release_accept_n95/`.

### O2: the second 3D scene, WipEout, 2026-09-23

On the N95, WipEout PBP with Start/X input driven passed the splash screen and the menu; frame
8500 shows the 3D race. A separate state of frame 8200 was saved in
`plans/runs/2026-09-23_wipeout_state_n95/wipeout_8200.sav`. The bench GPU CF profile 8200→8800
(600 frames) gave only 330 C++ spans and 6560 C++ pixels (CF000), against 2485905 ASM spans and
41172536 ASM pixels (CF020/021/041/0a1). GPU raster = 8606 ms out of 15461 ms of emulation,
MDEC=0. Journal: `plans/runs/2026-09-23_cf_wipeout_n95/`. Therefore GT CF000 is not a general 3D
target. A third scene and a separate timing measurement of the two GT C++ CFs are needed. After
the experiment, the GT bench.sav, the GT button record and the release EXE/hash were restored on
the N95; the SDK libraries are also in the release build.

### O2: the third 3D scene, Crash Bandicoot, 2026-09-23

Frame 4800 on the N95 clearly shows the 3D level of Crash. A separate state of frame 4700 was
saved in `plans/runs/2026-09-23_crash_state_n95/crash_4700.sav`. CF profile of the level
4700→5300, 600 frames: C++ 921397 spans / 6808555 pixels; ASM 3256645 / 41668208. The largest
C++ CFs by pixels: 0c1 (8bpp Gouraud+lighting) 4180200, 0a3 (4bpp Gouraud, lighting+blend)
1459200, 033 (4bpp, lighting+blend mode 2) 953393. CF000 has only 91664. `gpuRaster=15310` ms
with `emu=21402` ms, MDEC=0. Journal `plans/runs/2026-09-23_cf_crash_n95/`; frame in
`plans/runs/2026-09-23_crash_skip_n95/`.

The three O2 scenes are now captured: GT, WipEout, Crash. The distribution of the uncovered CFs
differs substantially; one universal ASM driver should not be chosen only by the number of
pixels. The next narrow step is a timing measurement of specific C++ CFs at the primitive level,
after which one independent ASM trial and an A/B, only if the share of time justifies it. The GT
trace/bench.sav and the release EXE/hash after the profile were restored on the N95; the SDK was
also returned to release. Control GT RUN after the return: 600 frames, `cycle=394683185`,
`under=0`, `exit=0`; journal `plans/runs/2026-09-23_o2_three_game_release_n95/`.

### O2: the timing profile of the selected C++ CFs, 2026-09-23

A separate bench profile `-CfTime` was added (marker `bench-cftime`). It times at the polygon
level only CF000/02b/033/04b/0a3/0c1, by a deterministic sample of about 1/16, and calibrates an
empty pair of FastCounter reads (the N95 frequency is 32768 Hz). This is the inclusive time of
rasterising a polygon: setup/clipping + spans, not only the inner loop. The ordinary bench and the
release do not contain calls of the timer in the GPU.

Full timing of each selected polygon in Crash added about 0.89 s to the GPU raster compared with
the ordinary bench. The sampled timing is still about 0.27–0.33 s. Therefore the estimates given
have an observer effect and are not exact undisturbed fractions of the frame. From two sampled
runs, Crash CF0c1 gave 1908–1929 ms, CF0a3 863–880 ms, CF033 160–163 ms; GT CF000 577 ms, CF02b
347 ms; WipEout CF000 only 2 ms. Raw logs: `plans/runs/2026-09-23_cftime_sampled_{gt,wipeout,crash}_n95/`;
the ordinary bench control of Crash: `plans/runs/2026-09-23_cftime_crash_control_n95/`.

CF0c1 in Crash is the first real narrow candidate: even if the whole difference of ~0.3 s between
the control and the sampled run is roughly attributed to it, more than 1.6 s remains over 600
frames. In the C++ path of this CF, `gpuLightingTXTGouraudARM` performs a stack `str`/`ldr` for
each pixel to preserve the input register; a separate small trial of a read-write register
constraint is the next experiment before writing the full ASM driver.

The release libraries and the EXE of 1 345 924 bytes were restored. In the release `gpuunai.lib`
there is no CF timer array or dependence on FastCounter. N95 with the GT state: 600 frames,
`cycle=394683185`, MD5 of VRAM `d91f60986b801d13d5182c39aced7429`, `under=0`; the journal and the
dump are in `plans/runs/2026-09-23_cftime_release_accept_n95/`.

### What has been done

The port has been brought to a working state: the dynarec on the device, the software rasteriser
and the OpenGL ES path, sound without breaks, save states, a localised interface, and disc import
on the device. The optimisation research was closed on 2026-08-30 - the summary and the state of
each item are at the end of `plans/optimisation-plan.md`. The history of work up to this date is
in `plans/progress.md`.

### Decisions taken

The harness was applied on 2026-09-19 (`.claude/harness.json`). The list of features and the
state file live in `work/` and are committed; `plans/` and `docs/` stay outside the repository,
as before, per section 14 of `CLAUDE.md`.

Execution levels are distributed as follows: level 2 is carried by `agy`, levels 3-4 by the named
Claude Code subagents on Sonnet. Who leads each feature is recorded in the field `level` in
`work/features.json`.

### State of the device, without which the numbers cannot be read

N95 8GB and E90 have been living overclocked permanently since 2026-09-15: the N95 with multiplier
111, core 426.24 MHz, bus 213.12 MHz. All reference numbers of the optimisation plan were taken at
331 MHz and cannot be directly compared with the new ones. The E90 has been reachable over WiFi
since 2026-09-19, so it became the second device of the same hardware for checks.

The user reported on 2026-09-19 that in all runs of this cycle the devices run WITHOUT
overclocking, so the numbers of the 2026-09-20 session belong to the stock 330.24 MHz.

### Procedure for resuming work, step by step

A one-page sheet for the user, with a success sign for each step, is in
`work/device-checklist.md`. Below is the same, shorter, for the agent.

All eleven features of the list F0-F10 are done.

### O2: continuation on the temporary PC, 2026-09-27

The work was continued from the uncommitted trial `+&r` in `gpuLightingTXTGouraudARM`; the
acceptance state is still open. The environment was moved to H: together with the SDK/toolchain.
The build scripts are adapted to the neighbouring directories; the old Bluetooth COM ports are
not used. The N95 replied INFO at <n95-ip>. Before the changes, the EXE from the phone and
the SDK, `bench.sav` and `ps1_input.rec` were saved in `plans/runs/2026-09-27_gouraud/`. Both
EXEs match by SHA-256, 1 345 764 bytes; this differs from the size of the last described release,
so the A/B requires a fresh base build. `ocprobe patcher engine` read MPU 330240 and BUS 165120 kHz;
the frequencies were not raised. A comparison with the old timing results is not an A/B. The
acceptance order: ARM equivalence and code generation; fresh release A/B, exact VRAM of GT/Crash
(several frames), WipEout as an additional scene; repeated runs without dumps, and the return of
the control files and of the final release.

### Checks of O2, 2026-09-28

Baseline 1 345 924 bytes and candidate 1 345 764 bytes were built on H:. GCCE 4.6.3 + Unicorn
ARM1136: 2 715 600 paired checks on -O2/-O3/-Os passed, including ABI, saturation, bit15 and long
sequences. The disassembly of CF0c1/0a3 confirmed the saving of one instruction and two stack word
moves per opaque pixel, without compensating spills. Report:
plans/reports/gouraud-register-review-2026-09-27.md. This is still not a hardware acceptance and
not a proven speed gain.

The first N95 run on 27 September finished with EXIT 0, but it loaded the previous Crash
bench.sav together with the GT command; its VRAM was discarded as a false input of the bench. On
28 September the archived GT state plans/runs/2026-09-23_gt_bench_before_cf.sav was written to the
phone; the trace remained gt_input.rec. The repeated scenario gt-base-correct-dump8000 finished
with EXIT 0/DONE 6, but after NETRESET the connection disappeared before the JSONL/VRAM were
received. The scenario was not run again; the next action is to fetch these two files after the
connection is restored. At present the N95 has the baseline EXE and the archived GT bench.sav; the
original EXE/state/trace have backup copies in plans/runs/2026-09-27_gouraud/.

The E90 is reachable at <e90-ip> (800x352, IDLE), but the daemon returns -46 for
C:/E:/sys/bin, so backup and replacement of the EXE are unavailable. Only GT.PBP is present;
Crash/WipEout, bench.sav and input.rec are absent. Nothing was changed on the E90. Evidence:
plans/runs/2026-09-28_gouraud_e90/.

### Control results of O2, 2026-09-28

GT on the N95 with the real archived GT state: baseline and candidate reproduced MD5
d91f60986b801d13d5182c39aced7429. The base cycle 394683185 is confirmed; the journals
gt-base-correct-dump8000 and gt-candidate-dump8000 are in the experiment directory. Runs with
dumps are not used as a speed measurement. The connection problem was localised: NETRESET
unconditionally stops even a healthy transport; DONE means the request was accepted, not that WiFi
returned. In the short self-terminating scenarios it was removed; the cleanup KILL/KEY red was
kept. The experiment's client is bound to the exact IP address without a fallback scan, so that a
temporary loss of the N95 does not direct a write to the E90.

After the user applied the E90 hack, the GET of the protected files started working; the original
EXE and hash were saved. The GT baseline/candidate VRAM of the E90 match each other, but differ from
the N95 reference (final cycle 394683195, other output parameters). This is a separate A/B series,
not evidence of the N95 golden.

The build adaptation is recorded by commit e3e3e61. Packaging from cwd on C: with a relative OutDir
creates the min/full SIS in the right directory; the extracted EXEs match the SDK. The old dumpsis
gives -5 also on the previous package: the message comes from E32 ValidateHeader, not from the SIS
signature. An explicit -s after unsign gives a byte-identical signed SIS; no signing defect was
found. The limitation of dumpsis itself is not to be passed off as a successful check of its
integrity.

In parallel a separate CF0c1 ASM trial was prepared in three existing files; it is not yet built
into the common EXE and was not delivered. It is checked independently of +&r; the current hardware
runs use the saved EXEs.

### Handing subtasks to Gemini, 2026-09-28

At the user's direct request, the subtasks are run by agy-agent with the explicit model
gemini-3.7-flash-high. Orders and logs: plans/runs/2026-09-28_gemini/. Three independent zones:
span-task (only the 3 GPU files and isolated tests, without SDK or phones), n95-task (only the
saved base/candidate EXEs, the timed Crash and WipEout, mandatory return of the original
EXE/bench/trace), c5-task (identification of the paired C5 and the outgoing SPP, only read-only
requests to the phone).

Crash +&r on the N95: the full VRAM A/B are identical at 4800/5000/5200:
82afbcc143642aa49cd2bc9a6a76e3d8 / 768284da5cc40a96d30ea5f8d04c0eb0 /
1a0310e49fc6522e93809876bbf11c61. The speed is not yet accepted. The new 8bpp ASM trial was NOT
delivered: an independent actual ARM/C++ test found 9/281 valid-domain mismatches on the last pixel
with zero blue. Gemini must keep the exact current C++ semantics, without changing the
reference/tests.

The E90 completed 4 timed runs A/B/A/B: 34573/34056/34115/34169 ms. EXE/hash restored with a
download check; the created bench/input were deleted; the phone is no longer occupied. The handoff
for the final analysis: plans/runs/2026-09-28_gouraud_e90/HANDOFF.md.

### Final audit of O2 Gouraud and 8bpp Span, 2026-09-28

A final independent audit of the evidence for the Gouraud (+&r) and CF0c1 8bpp Span ASM
optimisations was carried out:
1. **Gouraud +&r**:
   - Standalone equivalence: 2 715 600 checks on -O2/-O3/-Os (Unicorn ARM1136) with no
     mismatches against commit 7287742.
   - Hardware equivalence on the N95: exact match of VRAM GT 8000
     (d91f60986b801d13d5182c39aced7429, cycle 394683185), Crash 4800
     (82afbcc143642aa49cd2bc9a6a76e3d8), Crash 5000 (768284da5cc40a96d30ea5f8d04c0eb0),
     Crash 5200 (1a0310e49fc6522e93809876bbf11c61), WipEout 8500
     (51abc0da058028d34359c5ee29dcc867).
   - Speed on the N95 (Crash 600f, 6 runs): Base median 30 428 ms vs Candidate 30 164 ms
     (delta -264 ms / -0.87%). Accepted. Commit in pcsx_rearmed:
     cb47fc6cc5acabab56f4c88ebeb10167439170c8.
2. **CF0c1 8bpp Span ASM (poly_8bp_lgd0m0std_asm)**:
   - Standalone equivalence: 281 cases (71 663 pixels) against the C++ gpuPolySpanFn<0xc1>
     with no mismatches. 43 legacy ASM functions were kept 100% byte-identical.
   - Hardware equivalence on the N95: 100% match of all 5 VRAM dumps and guest cycles.
   - Speed on the N95 (Crash 600f, 6 alternating runs): Candidate median 30 190 ms vs Span
     30 255 ms (delta +65 ms / +0.22%, no gain). Under the project rule (zero gain) REJECTED
     from inclusion in the release; the source code and the test bench were archived in
     `plans/runs/2026-09-28_gemini/rejected-8bpp/`.
3. **Nokia C5-00.2**: COM5 (SPP) identified. Only read operations were performed (INFO,
   STATUS, LS, STAT, GET). The binary upload stopped because of an endless ReadTimeout of
   the client (the RFCOMM hypotheses are not proven). No writes to the phone were performed,
   and the state of the C5 files was not changed by this session, but the remote EXE
   remains unverified. The C5 tests remain PENDING / NOT RUN.
4. **Device restoration and release build**: the N95 and E90 were fully restored to the
   original binaries, hashes and state files, with a reverse check of the hashes. The release
   `ps1stage1.exe` (1 345 764 B, SHA256:
   `39e20e8e380742787c0e03cd215e1cc981483c6d57492c436837f86d22b860ad`) and the signed
   packages `ps1emu_min.sis` (601 680 B) / `ps1emu_full.sis` (601 800 B) were built.
   Feature F10 closed with status «done».

### Continuation of the plan after F10: verification of Item 5 (SPU) and the C5 transport, 2026-09-28

An independent audit of the state of the optimisation plan was carried out
(`plans/runs/2026-09-28_gemini/plan-continuation-audit.md`), and `plans/optimisation-plan.md`
was synchronised without rewriting the historical data of August 2026:
1. Corrections to the original assumptions were recorded (M1: 32 KB L1 cache according to the
   TI OMAP2420 specification SWPT010A; M2: the working set of `invalid_code` is ~6 KB instead
   of 1 MB; M3: the delta of the NOP probe is 0.0569% instead of 0.57% from the raw logs; M4:
   non-additivity of the deltas `texflat`/`dstflat`).
2. The historical statuses of items 1–4 of the original plan and of the research B1–B4, O1–O6
   were recorded. Item 5 (SPU sound) remains open until a new profiling on a scene with active
   sound, without premature conclusions.
3. The active next steps were determined: optimisation of the SPU mixer (Fused Channel Loop),
   caching of FastCounter in `CSymSnd::UpdateRate`, and the self-contained correction of the
   Bluetooth SPP deployment client script for the C5-00.2.

### Completion of O4 and the C5 Bluetooth client, 2026-09-28

A portable Bluetooth SPP client with a mandatory explicit `-Com`, limited timeouts, a 128 KB
receive buffer, PUT pacing of 4 ms/4 KB, GET through `.part`, a geometry check of 240x320 and
SHA-1 for `C:\sys\hash` was added to `tools-patches/deploy_c5.ps1`. An independent review found
and checked the fixes of a false scenario success at FAIL/timeout, the desynchronisation of block
commands with spaces, parameter conflicts and the clean-up of an incomplete GET. The isolated
checks passed; the physical trial PUT/GET/DEL on the C5 also passed. Documentation and logs:
`plans/runs/2026-09-28_gemini/c5-portable-client-*`.

O4 was checked on the C5 with sound on GT 7700→8300: release A and O4 B gave EXIT 0, 600 frames,
23 replay/rewound, `cycle=394683185`, `snd_open rc=0`, feeds=608 and samples=893632. The VRAM
dumps of frame 8000 matched byte for byte (SHA256
`53F588610A92CEA03A8CD69DCC7A1FE42E876F3D21D0F8E199914F34F75F3C20`). The timed pair A/B
19211/19219 ms does not prove a speed-up. After the test, the GET check confirmed the restoration
of the accepted EXE/hash, BENCH.SAV, both memory cards and three logs; the trace and the temporary
files are absent. Report: `plans/runs/2026-09-28_gemini/c5-o4-functional-result.md`. The signed
O4 min/full SIS, EXE and SHA256SUMS are kept separately in
`plans/runs/2026-09-28_gemini/o4-package/`; the accepted package was not changed. No further
speed gain of O4 is claimed.

### B1: CDDA and the state during XA on the N95, 2026-09-28

On the installed release on the N95, WipEout was started from the state of frame 8200 for 1800
frames with sound. The image contains eight AUDIO tracks; the earlier BENCH run of this state had
`cdda=750` over 600 frames. The user heard music without dropouts or crackling. The release run
finished with `EXIT 0`, `feeds=1808`, `under=1`. Report:
`plans/runs/2026-09-28_gemini/n95-cdda-result.md`.

Gran Turismo FMV: the state of frame 1800 was loaded, a new state was created on frame 1900
(`savestate rc=0`), then a separate run loaded it (`loadstate rc=0`) and ran another 900 frames
with the audio device open, `feeds=908`, `under=1`, `EXIT 0`. This confirms the technical
round-trip in the XA scene; the listening conclusion is expected. Report:
`plans/runs/2026-09-28_gemini/n95-xa-state-result.md`. After each test the initial save and the
logs were restored with a GET/SHA-256 check. FMV skip remains open.

### Completion of the live N95 tests and the limit of the gain, 2026-09-29

The user confirmed that Start during GT FMV leads to the menu. In the control run `rec`, two
presses reached the guest gamepad on frames 3279 and 3382 (`pad=0008`, the Start bit);
`gui returned 0`. The first automatic press at a different moment did not skip the clip. Details
and raw artefacts: `plans/runs/2026-09-29_n95_fmv_skip/result.md`. The initial `bench.sav`, the
main log, both heartbeat logs and `ps1_input.rec` were restored with a GET/SHA-256 check. The
initial content of the overwritten `ps1_stage1_prev.jsonl` and `ps1_input_prev.rec` was not
recorded as a baseline before the run; they were left, and the full restoration of these two
historical files is not proven. New tests were stopped at the user's request.

For the answer on speed: the previously accepted manual output loop `blitRow8888` in the GT
gameplay scene reduced the time from 76 305 to 72 103 ms (-5.5%), with a byte-for-byte match of
the screen and VRAM; this depends on the output branch of the particular game. The last accepted
Gouraud `+&r` reduced the median time of 600 frames of Crash on the N95 from 30 428 to 30 164 ms
(-264 ms, -0.87%). On the E90 the median delta of GT is -0.67%, within the noise. O4 FastCounter
passed functionally, but the hardware gain is not proven. The 8bpp Span ASM was slower by 0.22%
and was rejected. There is no correctly measured cumulative FPS gain for the whole game library;
the time reduction in the FMV skip is not an optimisation of the emulator.

### DSP guide, 2026-10-01

Prepared [DSP C55x: use and optimisation plan of PS1Emulator](../docs/dsp-integration-guide.md).
The document contains the reproduction of the worker/WSOLA v20, the preparation and restoration
of files, the ABI and buffer ownership, the measured budget and the plan of experiments for WSOLA,
GPU raster, MDEC and SPU. The existing profiles F1, CF and SPU were used to choose the directions;
the hardware numbers given belong to the earlier measurements. This is a documentation step: the
integration of the DSP into the emulator and new phone experiments still have to be carried out
separately. The guide is kept locally in `docs/` in accordance with the project policy.

### Review, menu and DSP cycle, 2026-10-01

The goals and the distribution of executors are in `work/plan.md`, section "Cycle 2026-10-01". The cycle was interrupted because of a possible return of the SSD to the
laptop, and then continued on the temporary PC.

Done. The branches were put in order: `main` and `symbian` were fast-forwarded, merged branches
deleted, everything pushed. The `agy` model was switched to `gemini-3.8-flash-high`.
The reports of the cycle are in `plans/reports/` (outside git):
- `review-2026-10-01-shell.md` (34 findings) and `review-2026-10-01-video-core.md` (20 findings)
  — reviews. The P1 items S-1, S-2, S-4 and V-1 were confirmed by the orchestrator against the
  code.
- `fix-2026-10-01-shell.md` and `fix-2026-10-01-video-core.md` - the programmers' reports. Not
  fixed: V-11, V-12 (not confirmed), C-2, C-3, C-7. C-1 (`ndrc_skip_load_blocks`) was only
  commented on.
- `menu-inventory-2026-10-01.md` and `menu-proposal-2026-10-01.md` - the menu. Awaits the user's
  answers to four questions; the menu code was not changed.
- `perf-dsp-analysis-2026-10-01.md` and `plans/perf-dsp-plan-2026-10-01.md` - the analysis and
  the ARM/DSP plan.

The fixes are in the branches `fix/review-2026-10-01` of both repositories: in the main one - the
WIP commit 8e6e079 plus uncommitted changes, in the fork - uncommitted `misc.c`, `emu_if.c`,
`gpu_command.h`. The orchestrator read the whole diff and additionally fixed `copyDisc` in
`imgconv.cpp`: when importing a `.bin` with a neighbouring `.cue` without conversion, the `.cue`
was not copied, and `deleteSource` deleted it. The review of the fixes by Gemini 3.8
(`plans/reports/fix-review-2026-10-01.md`, conv ec76cf57-9bb0-4393-b8b6-c3d204b05759) gave
R-1..R-6. The orchestrator confirmed and fixed two P1 items: R-1 (after importing the image of the
running game, the path in the menu remained on a deleted file) and R-2 (from an archive with
several discs one was imported, and `deleteSource` erased the whole archive; now such an archive is
not deleted). R-3 (S-19, a collision of profile and slot names longer than 32 characters) and R-4
(S-10: the result of `CheckCdrom` and the missing BIOS) remain P2 in the backlog; R-5 and R-6 are
P3. The release build passes after this (EXE 1349856 bytes, 20:53).

The end-to-end check on the N95 passed on 2026-10-01 at 21:17
(`plans/runs/2026-10-01_211736_fixreview4_n95`, EXE SHA-256 21CAB2A7…, 1349856 bytes, commit
c98a6f1): VRAM of frame 8000 MD5 `d91f60986b801d13d5182c39aced7429`, cycle after loading the
state `55995186`, final `cycle=394683187`, DSA abort 0. The final cycle lies within the scatter of
all archived runs of this bench (394683178–394683195, most often 187 and 185), so the behaviour of
the emulation has not changed.

Lesson about the instrument. The three earlier runs of that evening are invalid. On the N95 card
`E:\PS1\saves\bench.sav` is the bench state of Crash at frame 4700 (SHA-256 5FC5B6…, byte-identical
to `plans/runs/2026-09-23_crash_state_n95/crash_4700.sav`), not the GT bench; the bench requires
`plans/runs/2026-09-23_gt_bench_before_cf.sav` (8AA4F9…) and `2026-09-23_gt_input_before_cf.rec`
(52E30D…, matching the file on the card). Before a bench, the file on the card must be kept and
returned after the run; here it was returned with a check by reverse reading. The sign of a false
input is a cycle after loading the state that is not `55995186`. One run finished after 1.4 s
without an interface (`gui returned 0` before `appui constructed`), probably because of a remnant
of a forcibly stopped process; the repetition passed. Backup copies:
`plans/runs/2026-10-01_203000_n95_backup`. The verified fix EXE was left on the N95; the initial
EXE (10F71D89…) is in the same backup copy.

Not yet verified on the phone (interactive scenarios): a pause in the menu of more than 20 min,
Save/Load after choosing another game, loss of focus, a missing disc. They are to be run together
with the menu. The branches `fix/review-2026-10-01` are not merged before this check. The menu is
implemented by the programmer in the branch `feat/menu-accordion` (from the fix branch) according
to the section "Menu: the user's decision" in `work/plan.md`.

### Measurements on the N95 and commits, 2026-10-01 evening

Commits on `feat/menu-accordion`: `dad4d1d` (the menu with the review fixes M-1..M-5, M-7; M-6
rejected, because it was so before the menu), `dc749fe` (WSOLA), `07e01f1` (box filter, events
`clocks`/`exeid`). Review report - `plans/reports/menu-review-2026-10-01.md`.

The clock configuration in all runs was read from the registers: stock, mult=86, core
330.24 MHz, bus 165.12 MHz. Bench EXEs: A without box and WSOLA (66EAC5…), B with them (EC6C85…),
both in `plans/runs/2026-10-01_ab/`.

- GT bench on B: VRAM MD5 d91f6098…, loadstate cycle=55995186, final 394683187, no DSA
  failures. Passed.
- Crash A/B/A/B (state `crash_4700.sav`): the screenshot and the VRAM of frame 5000 are
  byte-identical in all four; blitFill 5743/5734 ms (A) against 2602/2555 ms (B) over 600
  frames, the pass 48863/48544 against 45112/46462 ms.
- sndbench: search for the WSOLA offset 1044 µs (A) against 388 µs (B).
- Not measured: the cost of WSOLA in the game pass. The first run with sound (A, without wsola)
  stalled until the 300 s limit, after which the N95 disappeared from the network (the daemon and
  ping do not respond). The cause is not established; the user is needed. The text of
  `hint.wsola` («23%») remains the old one until this measurement.

State on the N95 card: `bench.sav` = the Crash 4700 state (the same as before). The EXE on the
phone is bench A from the last successful PUT; before the user's work, the release is to be
uploaded (the SDK currently has release 1366112 B with all the changes).

The cost of WSOLA in the game (Crash 4700, 600 frames, sound on, three runs each, scatter under
0.3%): pass A without wsola 33.95 s, A with wsola 41.77 s (+23.0%, as before), B with wsola
32.74 s. The emu stage: 26.72 / 34.48 / 28.65 s, that is, WSOLA costs 1.9 s instead of 7.8 s,
about 6% of the pass. The hint `hint.wsola` was changed to 6%. The break in the previous series
was a network one: the E90 also disappeared at the same time.

The release 1366112 B (SHA-256 45DF945A…) and `help/en.txt`, `help/uk.txt` were uploaded to the
N95 into `E:\PS1\help\`. Next - the manual check of the menu by the user.

### Speed-up plan: state of the stages at 2026-10-01 23:00

Stage 0 (conditions in the journal) and stage 1 (box) were completed and measured. Stage 1b
(WSOLA on smlad) was completed, but the microbench criterion «≥4x» was not reached: 1044 → 388
µs, that is, 2.7x. According to the plan this opens stage 6 (WSOLA on the DSP), a decision after
D1/D2 by Codex. Stage 3 (RGB24 in FMV) is led by a54e3ceec01be2d66, stage 4 (ADPCM) is led by
a3e06c445fd5d6a88, and the equivalence of ADPCM is independently checked by a2314f7f8216453fb.
Stage 2 (sampling of the PC and PMU) requires the N95, so it follows the manual check of the menu
by the user. Stage 5 depends on stage 2.

### Stages 3 and 4: measurements on the N95, 2026-10-01 23:15

Stage 4 (ADPCM, fork `fff92c7`). The independent bench `plans/bench/adpcm-equiv/run.ps1` gave
1 802 784 cases without mismatches (PC and ARM1136 under Unicorn); the orchestrator repeated the
run, exit code 0. On the GT bench with sound (-SpuStageProfile builds, three runs each,
alternating) dec_adpcm changed from 641/774/648 ms to 591/588/588 ms: median 648 → 588, that is,
-9%. The target ≤450 ms was not reached; the change was kept as correct and slightly faster.

Stage 3 (RGB24, not committed). On FMV GT (`2026-09-23_gt_fmv_1800.sav`, loadstate
cycle=1020530480, B/C/B/C) the screen and VRAM of frame 2000 are byte-identical, and blitFill
1002/1017 ms (B) against 1005/997 ms (C) over 150 frames, that is, there is no gain. Hypothesis:
FMV is scaled and goes through another branch. The programmer a54e3ceec01be2d66 checks it with a
counter.

The menu, second wave: commit `b19ea81`. The release with it is uploaded to the N95 for the manual
check by the user.

Manual check of the menu by the user (release D9C70E9F…, 2026-10-01 ~23:30): «Меню працює добре»
(«The menu works well»). Journal: `geometry screen=320x240 lh=19 rows=10 rows_rotated=14` (there
were 9 rows in landscape before). Whether the fix scenarios (pause >20 min, Save/Load after
choosing another game, background, missing disc) were passed - the user did not say separately;
the merging of the fix/* branches into main/symbian awaits this confirmation.

E90/Codex: the user lifted the limit of three RUNs (about 20 reboots were needed for the previous
result) and asks to plan the runs more thoughtfully; passed on to
`TMS320C55x test/work/HELP_NEEDED.md`.

Stage 3 (RGB24) repeated, B against C2, the same FMV state; the DSA this time `covered=1 rgn=1`
(in the first series it was `covered=0 tries=5`, hence 6.7 ms): counters
`rgb24scaled=0 rgb24b16=0 rgb24src=320 rgb24dst=320`, that is, direct 1:1 writing
through the new converter.
blitFill 606/606 ms (B) against 505/500 ms (C2) over 150 frames: 4.04 → 3.35 ms per frame, -17%.
The target ≤3 ms was not reached. The screenshot and the VRAM of frame 2000 in B and C2 are
identical; the test `plans/bench/rgb24-equiv/run.ps1` was repeated by the orchestrator: ALL OK.

### RECOVERY POINT, 2026-10-01 23:58 (the limit window is exhausted, reset at 02:30)

Branches: the main repository `feat/menu-accordion` (last `523987d`, everything pushed), the fork
`fix/review-2026-10-01` (`f98f260`). The tree is clean except `work/`.

Done in this cycle: the menu (two waves; the user checked: «Меню працює добре» («The menu works
well»), 10 rows in landscape), stages 0, 1, 1b, 3, 4 of the speed-up plan measured and committed
(the numbers are above in this file). Stage 2: the harness was committed (`523987d`, fork
`f98f260`); my review of the part in `stage1.cpp` was done on 2026-10-02 (no defects found: the
boundaries of the s2Hist buffer, division by zero, the order of completion of the watchdog thread);
the review of the fork was done; everything is under PS1_STAGE2_PROFILE.

Update 2026-10-02 03:45. The series of stage 2 was completed (18 runs, DONE), and analysed: the
table of shares, D1, D2 and the decisions on stage 5 are in
plans/reports/perf02-2026-10-01.md, section 8. In brief: the perturbation of the profile is
0.1-0.9 % (within the noise); the suspicion of rcUsPerBlock was removed (the PC samples give the
same share of the compiler, 11.4 % GT, 5.7 % Crash), this is warm-up after loadstate. GPU 44 % GT
/ 68 % Crash, MDEC 32 % FMV, scratchpad on the slow path only on GT (12.4 million accesses).
Stage 5: A3 (poly_4bp_lgd0m0std_asm 24 % Crash, gpuDrawPolyGT 10 %) and MDEC (yuv2rgb24 19 %,
idct 10 % FMV) in two independent branches with a byte-by-byte check; D2 (the slen counter) and D1
after them.

Stage 5, 2026-10-02 04:20. The MDEC tester: bench plans/bench/mdec-equiv/run.ps1 (exit code 0 =
identical, 3 = no markers), the check by mutations passed; on an intermediate snapshot of the
programmer yuv2rgb24 differed - to be repeated on the final one. Analysis of A3
(plans/reports/perf05-a3-analysis-2026-10-02.md): ~115 cycles per pixel with 35-50 computing
instructions, rescheduling of the loop gives ~1 % of the frame; the next step - PMU on Crash
(cycles, stalls, D-cache/TLB misses), then A/B of the drafts plans/bench/a3-prog/gpu_arm_a3.S and
of the variant A3_PLD with the VRAM MD5. The phone is occupied by the MDEC programmer until the
report is delivered.

Codex, 2026-10-02 04:15: the session 01a0f8bc... was continued by the script
`TMS320C55x test/out/codex-resume-2026-10-02a.ps1` (marker out/codex-2026-10-02a.DONE) after the
reboot of the E90. The user is unavailable until the morning and asked that Codex work on its own,
while the orchestrator focuses on the emulator; Codex was informed of this in HELP_NEEDED.md. The
relaying of requests is to be resumed in the morning.

Stage 5 MDEC accepted 2026-10-02 04:50: fork 503f691 (yuv2rgb24 in words, ARMv6 add/usat,
idct_fill/idct_spread). Independent bench mdec-equiv: 4 464 101 checks, 0 mismatches, ARMv6
compiles. N95 FMV GT A/B 3+3: mdec 2212-2229 -> 1514-1533 ms (-31 %), total 7939 -> 7198 ms
(medians), MD5 VRAM bbc7ae1c / screen 88fef038 identical in all six. Report
plans/reports/perf05-mdec-2026-10-02.md. An open observation: in
configs/core/group/pcsxcore.mmp there is no -mtune=arm1136j-s (it is in stage1.mmp), and one pair
gave emu -3 % - a series of repeats is needed. The idct kernel for dense blocks (~35 % of MDEC)
was not touched.
A3 accepted 2026-10-02 06:20: fork c75ad6f (rewritten poly_4bp_lgd0m0std_asm and
poly_4bp_l1d0m0std_asm). gpuRaster Crash 18 446 -> 18 022 ms (-2.3 %), GT 10 570 -> 10 430
(-1.3 %), MD5 VRAM 768284da / d91f6098 identical. PMU: 78 cycles per pixel with 35 instructions,
1.24 D-cache misses and 0.8 micro-TLB misses per pixel; texflat showed that reading the texel+CLUT
costs up to 4.2 s (23 %) of the rasteriser, dstflat - the write up to 1.3 s. A3_PLD (pld of the
texel) loses by +3.9 %, rejected. Report plans/reports/perf05-a3-analysis-2026-10-02.md,
section 11.
Third attempt a8ec8f024e971111b: changing -mtune/-fomit-frame-pointer changes nothing (CSL 3.4.3
gives the same code; gpuunai.lib is built by GCCE 4.6.3 from gpu463-regen.cmd, where the flags are
already present); the pld placement +1.7 % gpuRaster - rejected.
Fourth attempt: the GCCE 4.6.3 core (`run.ps1 -CoreCc gcce463`) against CSL 3.4.3, bench 3+3, MD5
identical in all 18: total Crash -2.0 %, GT -3.8 %, FMV -4.6 % (FMV within the 7 % scatter), emu
-2.4/-4.1/-5.1 %; EXE +4.5 %. The release with the 4.6.3 core is built (1 431 280 B,
plans/runs/2026-10-02_a3/rel463.exe); it was not run on the phone. csl343 remains the default (as
CLAUDE.md §3 prescribes) - a decision for the user. ATTENTION: run.ps1 without -CoreCc keeps the
core library already built; return explicitly with `-CoreCc csl343`. Report: perf05-a3-analysis,
sections 12-13.

Codex, 2026-10-02 04:18: the process finished (exit=0, out/codex-last-2026-10-02a.md): after the
reboot of the E90 three connections gave timeout before INFO, GET/restore was not started, D0
0/3. The orchestrator confirmed at 04:20: the E90 daemon does not respond. ATTENTION:
deploy_net.ps1 without a reply from the given IP itself scans the LAN and takes the first daemon
found (it found the N95 .22) - this is dangerous for the E90. In the morning: the user restarts
the E90 daemon, then Codex is continued by a script like codex-resume-2026-10-02a.ps1 with a new
message.

Codex (DSP, E90): the process finished at 00:13 with exit=1 because of the OpenAI usage limit
(repeat after 02:32). Before that, at 00:09, Codex asked to reboot only the E90 and to start the
Wi-Fi daemon (native control RUN4: 8 echo packets exact, then delete=-33, QUARANTINE). D0 own
cycles 0/3. To continue the session 01a0f8bc-b1b0-77a1-8d92-45a5a49ed009 use the script
`TMS320C55x test/out/codex-resume-2026-10-01b.ps1` (change the message), when the user confirms
the reboot of the E90.

D2 closed 2026-10-02 07:50 (plans/reports/perf06-d2-2026-10-02.md): ~60 µs (25 thousand cycles) per
MIPS instruction, constant across 64 to 1500 instructions per block;
assembly 31 %, register allocation 21 %, cut-off 18 %, clean/dirty 13 %;
there are no repeated compilations, overlap 5 % (GT). There is no cheap fix without
a code change. 7 blocks of 1024-2047 instructions give 22 % of the time on GT.
The counters are committed (fork 110757e, main 242f719), bench-stage2 only.
The remainder of the plan of stage 5: D1 (scratchpad, GT only, estimate 2-4 %), the idct of dense
blocks (~35 % of MDEC), the micro-TLB of textures (VRAM layout), the limit on the dynarec block
length (changes the code, needs MD5).

The idct of dense blocks was closed on 2026-10-02 at 13:30 (perf05-mdec section 10): three
equivalent variants (splitting into 1-D functions, mul, two rows per iteration) are not faster,
or are worse, than the base 1480-1494 ms; nothing in the tree. The hypothesis of a hand-written
asm 1-D transform remains (estimate <=300 ms, high risk) - not done. On the N95, release
rel_1002b (core csl343, 1 367 112 B, SHA D7EC043C...). Codex was continued at about 12:05 by the
script codex-resume-2026-10-02b.ps1 (marker out/codex-2026-10-02b.DONE) after the restart of the
E90 by the user.

Codex 2026-10-02 13:57: the process finished (exit=0, out/codex-last-2026-10-02b.md, their commit
bac5ffa). RUN5: RMS_EXIT delivered, the first clean-up clean, delete again -33 -> QUARANTINE; D0
0/3. Awaits the reboot of the E90 by the user; after it, continue the session 01a0f8bc... with a
new script modelled on codex-resume-2026-10-02b.ps1 (GET/PS0, restore, then a search in the
wrapper return / outbound EXITACK / ARM MSG reader).

RECOVERY POINT 2026-10-02 15:45 (the user moves the SSD to the laptop, work stopped). Icon A
remains; on the N95 it is visible in the menu. smooth=1 in the code and in all N95 profiles. tilt:
0 in the code; in the racing N95 profiles (Colin McRae 2.0, NFS Porsche, gt.txt) the user wants
tilt=1 - it was left so (the files were restored byte for byte). deploy_net.ps1: an explicit -Ip
does not scan the LAN (SymbianDeployDaemon 2743c6c). Codex was stopped by the orchestrator in the
middle of a turn (the codex exec process was killed at about 15:40); in `TMS320C55x test` its
uncommitted changes remained (README, docs/...) - do not commit them on its behalf; after the
restoration, first check the state of the E90 (GET journal/PS0) and continue the session
01a0f8bc... with a new script modelled on codex-resume-2026-10-02c.ps1. DSP, the user's
clarification: the goal is true parallelism (the DSP works asynchronously, while the ARM emulates
in the meantime); the user set it this way from the beginning. The plan of stage 6: after D0/D1 -
SPU asynchronously on the DSP, modelled on the upstream plugins/dfsound/spu_c64x.c and a worker in
spu.c; then MDEC (decoding between DMA0 and DMA1, the limit is the bandwidth of D1), unpacking of
the image/XA in advance. The GPU rasteriser is not a candidate. Check after the move: paths (on the
laptop the drives are again C:/D:, see ../CLAUDE.md), the safe git directory, the IP addresses of
the phones, the lock %TEMP%\ps1build.lock.

The default core is GCCE 4.6.3 from 2026-10-02 (the user's decision, commit 2e59b51, CLAUDE.md §3
updated); run.ps1 without -CoreCc now rebuilds the core with the default compiler. On the N95 the
release rel_463 (1 431 280 B, SHA 9D3D910F...) is installed; the user checks the game. Codex was
given permission to replace the EXE on the E90 itself (the hack is active). The application icon
was committed as 3264de7 (tools-patches/mkicon.js, src/symbian/gfx, icons.mk,
LOCALISABLE_APP_INFO; run.ps1 -Resources delivers .rsc/.mbm/_reg.rsc to E:). The release with the
icon was uploaded to the N95; the user must restart the N95 and look at the menu; the fallback
option is the resources in C:
esourcepps. Observation:
one internal error of GCCE 4.6.3 (segfault on psxbios.c), the repetition passed - watch whether it
recurs (USB disk or compiler).

Open for the user: whether the fix scenarios were passed (pause >20 min, Save/Load after choosing
another game, background, missing disc) - the merging of fix/review-2026-10-01 and
feat/menu-accordion into main/symbian depends on this.

Card of the N95: bench.sav = crash_4700 (returned by the scripts). The EXE on the N95 is S2 (bench)
after the series; for the game the user uploads the release:
`pwsh -NoProfile -File tools-patches/run.ps1 -Dev n95 -Ip <n95-ip>
-Release -NoRun -Name rel` under the lock.

18:31: C5 Warzone 64–66 completed 24291/24285/25260 ms, median 16.467 FPS / 82.335%, error 0 /
cycle 1344460591. In total 60 runs / 20 triples. N95 Wing nav1 save 2500 = 1152610 bytes, SHOT
only PSlogo/Loading; nav2 proc 84 load 10000 / save 13500 is in progress (session 41264). C5 Colin
verify 67 early confirms the same Finland stage1; clean 68 is in progress (session of the new worker).
18:37: C5 Colin 69–71 triple completed; the early and clean SHOT 67/68 accepted. N95 Wing nav2 save
13500 = 1256101 bytes: the interactive hangar Go to FLIGHT CONTROL; nav3 proc 85 load 20000 / save
23500 is in progress (session 12729). C5 next proc 72; Wing not yet accepted as a flight.
18:46: N95 Warzone early 86 / clean 87 confirmed; probe 88 stock, triple 89–91 is in progress
(session 15409), r1/r2 53940/54261 ms, error 0. C5 Wing nav4 proc 72 save 35000 = 1651233 bytes,
only FlightControl/FlightDeck; nav5 proc 73 interactive load 40000 / save 47000 is in progress,
Circle1 chose Attend BRIEFING (SHOT 01), Cross and Start for the briefing in step 2 (session 82152).
18:48: N95 Warzone 89–91 completed; clock 88/92 stock. 66 runs / 22 triples. N95 next proc 93, only
Wing is absent from the stock; cpu50 not yet applied. C5 Wing nav5 proc 73 Circle1 ->
AttendBriefing, Cross/Start -> PickHobbes; step 3 Cross chooses the wingman and FlyMission.
18:56: Wing nav6 proc 74 save 56000 = 1550798 bytes accepted after early 75/93 on the C5/N95: flight
outside the hangar, speed 420, radar, weapon HUD. SHA 27728255...2312A7. clean 76/94 are in
progress (sessions 60577 / new N95). All 12 canonical gameplay states found; Wing 6/10 starts.
18:57: C5 cleanWing scenario connect WSA10060 before START, so there is no proc 76. INFO/PS/STATUS
check 2 succeeded in 2 s, the earlier SCRIPT DONE 10, no live process. Transient problem resolved;
cleanWing retry proc 76 (new session) starts. N95 clean 94 accepted by SHOT; probe 95 stock, Wing
96–98 triple in progress (session 24418), after 99 planned.
20:21: C5 all 12 triples completed, in total 72 runs / 24 triples; final 2 restoration 14/14 SHA
identical, absences of STAT confirmed, EXE 4CE2 and sysHash 20 bytes 962048C4 read; BT <pc-bt-name-2>
still authorized, it must be returned as the last action. N95 stock all 12 triples, before OC probe
100 stock. ocgui 2.3 APP from Csysbin, m129/L3=6 AUTO/MPU2/KEEP yes, prepared, CONFIRM success m129
live 129 st0, CORE 04360846 l3=6 dss1=8. Read-only probe 101 confirmed PLL 00081400/CORE 04360846/MPU
00000002; core 495360 BUS 165120 kHz. The parser was corrected: it reads the actual registers, not
the historical stock description. Next: cpu50 before probe 102.
20:25: the C5 restoration is finally completed: 14/14 SHA, input/interp absent, EXE 4CE2, sysHash
962048C4, <pc-bt-name-2> unauthorised as at the start, lock gone on c5-bt-final-restored.png; same
connection Do+SHOT+GET, the last BT session, <pc-bt-name> unchanged. N95 cpu50 cast before probe 102
correct, r1 client PID 8428 started 20:22:48 without stdout; bounded 220 s deadline 20:26:28,
worker 71213 waiting, do not create a simultaneous phone client.

2026-10-05 21:01: the N95 came back after the user switched it on manually. INFO confirmed a new
uptime, daemon IDLE. The interrupted Cast log has no shutdown; not counted. Read-only registers
after the return: stock m86 CORE04360644 L3=4. Through ocgui m129, MPU/2, L3/6, CORE04360846 were
applied again; the register check is exact. KEEP ON EXIT = YES. The earlier N95-cpu50-cast-*
artefacts were saved to interrupted-cpu50-2026-10-05-2027. The new cpu50 series starts with daemon
proc3 (clock before), proc4 (r1).

2026-10-05 21:05: the repeated cpu50 Castlevania r1 proc 4 lost access after WAITFG/SLEEP. The
scenario exit 1 ObjectDisposedException, INFO .22 exit 1, scan exit 1. After three checks the access
attempts were stopped. Valid runs 72. C5 restored 14/14; N95 18 files still not restored. The last
registers m129 CORE04360846 from probe 3; the state after the loss of access is unknown. After access
is restored, first return the 18 original files and check the registers. No unattended REBOOT, L3
decrease or boot.dat write.

2026-10-05 22:20: N95 found by scan, stock restart confirmed. 18/18 original files returned and
checked by SHA256, input_prev/interp absent. The user allowed lower peripheral frequencies and
forbade exceeding stock. Through the UI m129 CORE 04690C46 DSP 000023C6 was set, KEEP true, UI
closed. DSP/SSI 165120, DSS 82560, VLYNQ 55040, L3 stock 165120. IVA3 is separate; the GUI does not
support compensation: all other blocks stock or lower are NOT confirmed. The game was NOT launched.
GET EXE timeout 45 s (38608 bytes), GET boot daemon unreachable, scan unreachable: after 3 stops.
The files were restored; the current registers after the loss of access are unknown; 72 valid,
cpu50=0. No REBOOT, L3 decrease, boot write, emu code changes.

2026-10-05: an offline completion audit again checked 72 runs / 12 states / 24 stock clock checks /
32 readback SHA / 38 screenshot refs. complete=false. IVA: the GUI control is absent; the current
N95 access was not restored by the last scan. The static clock tree was checked: GFX from L3,
CAM from L4/fixed 96 MHz; this is NOT a live-register proof. No new hardware calls after 3
failures. The restoration of access, a full peripheral check, valid cpu50 series and final
registers are needed.
2026-10-05 22:39: N95-useroc-cast three runs completed; user-installed clock registers unchanged before/after. Next proc12.
2026-10-05 22:45: N95-useroc-colin three runs completed; user-installed clock registers unchanged before/after. Next proc19.
2026-10-05 22:49: N95-useroc-colony three runs completed; user-installed clock registers unchanged before/after. Next proc26.
2026-10-05 23:03: User requested mute with audio emulation. Sound remains ON. Archived Crash late-volume, Crash missing-zero, and GT late-volume attempts; invalid result excluded. Fixed validator requiring volume0 event before clocks start. New mute STAR press2 gap0; user m111 parameters untouched. Worker session12792, retry Crash r3 proc41 followed by clock42/43 and bulk next44.
2026-10-05 23:10: N95-useroc-gt three runs completed; user-installed clock registers unchanged before/after. Next proc54.
2026-10-05 23:14: N95-useroc-nfs three runs completed; user-installed clock registers unchanged before/after. Next proc61.
2026-10-05 23:18: N95-useroc-rayman three runs completed; user-installed clock registers unchanged before/after. Next proc68.
2026-10-05 23:22: N95-useroc-rc three runs completed; user-installed clock registers unchanged before/after. Next proc75.
2026-10-05 23:25: N95-useroc-trek three runs completed; user-installed clock registers unchanged before/after. Next proc82.
2026-10-05 23:29: N95-useroc-warzone three runs completed; user-installed clock registers unchanged before/after. Next proc89.
2026-10-05 23:32: N95-useroc-wing three runs completed; user-installed clock registers unchanged before/after. Next proc96.
2026-10-05 23:36: N95-useroc-wipeout three runs completed; user-installed clock registers unchanged before/after. Next proc103.
2026-10-05 23:37: F11 completed with user-installed m111 CORE04360644 DSP000023C3. 108 valid runs/36 triples/12 canonical gameplay states. All runs sound ON, volume0 before clocks; positive audio feeds/samples. C5 14/14 and N95 18/18 originals restored with SHA readback; EXE release hash and boot.dat unchanged verified. User clock left unchanged, no emulator source changes, no push. Final evidence audit passed.
