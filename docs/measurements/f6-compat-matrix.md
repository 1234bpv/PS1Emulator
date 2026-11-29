# Game compatibility matrix (F6)

New measurements for alpha 1.3: [F11, 2026-10-05](f11-game-speed-2026-10-05.md) — 108 runs completed: 12 games on C5, N95-stock and the N95-useroc (m111) set up by the user; files restored.

Answers the question: which of the twelve images on the card start, reach
the picture and the gameplay, and at what speed.

An empty cell means that this has not been checked yet, not that it does not work.

## Measurement conditions

All existing rows were recorded on 2026-09-20 on a Nokia C5-00.2 (ARM11 at
about 600 MHz, without overclocking; no overclocking profile exists for this
phone), with the build `E:\sys\bin\ps1stage1.exe` of 1359832 bytes dated
2026-08-18. Transport: Bluetooth, COM12. Details of each run, screenshots and
the list of bench defects found are in `compat-c5.md`; here only the summary.

The game is selected by the line `game=<full path>` in
`E:\PS1\cfg\ps1_settings.txt`, because the `img` argument cuts the name at the
first space, and eleven of the twelve files contain a space.

## Summary

| Game | File, MB | Phone | Launch | Picture | Gameplay | Time per 1000 frames, ms |
|---|---|---|---|---|---|---|
| Castlevania: Symphony of the Night | 398 | C5 | yes | yes | yes, File select menu | 22580 |
| Colin McRae Rally 2.0 | 263 | C5 | yes | yes, intro screen | not confirmed | 22811 |
| Colony Wars (Disc 1) | 366 | C5 | yes | yes, main menu | not confirmed | 22444 |
| Crash Bandicoot | 478 | C5 | yes | yes, main menu | not confirmed | 22829 |
| Gran Turismo | 407 | C5 | yes | yes | yes, race from state 7700 | 15051 for 600 frames |
| Need for Speed: Porsche Unleashed | 520 | C5 | yes | yes, game frame | yes, reached the race on its own | 22399 |
| Rayman | 498 | C5 | yes | yes, character on screen | not confirmed | 23973 |
| RC Helicopter | 13 | C5 | yes | disc loaded | run did not last to the end | - |
| Star Trek: Invasion | 310 | C5 | yes | yes | 1199 frames without errors | 16974 |
| Warzone 2100 | 414 | C5 | yes | yes | 1199 frames without errors | 17472 |
| Wing Commander III (Disc 1) | 589 | C5 | yes | yes | 1199 frames without errors | 17192 |
| WipEout | 451 | C5 | yes | yes | 1200 frames without errors | 18206 |

None of the twelve games produced an event with a non-empty `error` field. Two
`INPUT_OPEN_FAIL` events in each run are the missing input record
`ps1_input.rec` on C5, which is not needed for runs without `loadstate`.

## Conditions for the last five rows

Recorded on 2026-09-21 with the build `ps1stage1.exe` of 1356020 bytes (release
set, zero capabilities) on C5 over Bluetooth, with the line
`gui play nosnd frames1200 light blend dsa`; the game is set through `game=` in
`ps1_settings.txt`. All five loaded their own image: this was verified by the
`Loaded CD Image` line with the file size, not by the launch alone.

Four of the five rows reached the end. RC Helicopter loaded the disc, but the
run broke off at `EXIT -1059 WSERV`, and this cannot be attributed to the game:
an hour later the same death struck all twelve games on the same build, so it
belongs to the state of the phone rather than to the game. See the next section.

## Why the numbers must be taken on a freshly rebooted phone

The death `EXIT -1059 WSERV` always follows shortly after the line `fore=0` in
the log. Right after rebooting C5, four of the five games ran to completion;
after fifteen launches in a row, all five began to die, on the same build, and
reverting to the previous build changed nothing. There are no hung processes in
the list at that point, and the `WAKE` command does not help.

So something accumulates from launch to launch, and the only known remedy is a
reboot. Practical consequence: a matrix row recorded after a long series of
runs is unreliable, and a series must start with a reboot.

On the N95 the picture is the same, except that the phone had stood for several
hours before the first run: there every run with `dsa` longer than about ten
frames dies. On the E90, reachable the same evening, the same 200 frames with
`dsa` completed in full.

## What is still missing

All twelve games now launch and load their own image. No run on the N95 was
made for any game except Gran Turismo, so the “Phone” column is uniform, and
these numbers cannot be carried over to the N95: C5 has a different core and no
three-dimensional accelerator.

RC Helicopter must be re-recorded on a freshly rebooted phone: this is one run.

Sound and save states have been checked only for Gran Turismo. For the rest of
the games these are separate runs that have not been done yet.

## How to continue filling in the table

One run per game: `gui play nosnd frames1200 light blend dsa`, with the game set
through `ps1_settings.txt`. Three things are taken from the log: the
`Loaded CD Image` line, which proves that the right game was loaded; the summary
line `gui: frames=...`; and the number of events with a non-empty `error`. The
original `ps1_settings.txt` must be taken from the phone BEFORE the first
substitution and put back at the end: once this file was already lost from the
project.

One run per game is enough to tell “does not start” from “starts”. Where a
failure is visible, three runs are needed: a failure that happened once is not
yet a property of the game.

## Twelve rows on the N95 8GB (2026-09-21)

Phone: Nokia N95 8GB, stock clock configuration, verified from the registers
(core 330240 kHz, bus 165120 kHz). Build `ps1stage1.exe` of 1385036 bytes, that
is, already with the direct-write fix described in
`f9-dsa-restart-2026-09-21.md`. Transport: WiFi. Bench:
`gui play nosnd frames1200 light blend dsa`; the game is selected by the line
`game=` in `E:\PS1\cfg\ps1_settings.txt`.

All twelve images loaded their own disc — verified by the `Loaded CD Image` line
with the file size, not by the mere fact of the launch — and all twelve
completed 1200 frames without a single break. Before the fix, on this same
phone, all twelve died.

| Game | Time for 1200 frames, ms |
|---|---|
| Castlevania: Symphony of the Night | 24842 |
| Colin McRae Rally 2.0 | 24547 |
| Colony Wars (Disc 1) | 24716 |
| Crash Bandicoot | 24332 |
| Gran Turismo | 32961 |
| Need for Speed: Porsche Unleashed | 24545 |
| Rayman | 24829 |
| RC Helicopter | 25056 |
| Star Trek: Invasion | 24201 |
| Warzone 2100 | 24511 |
| Wing Commander III (Disc 1) | 25191 |
| WipEout | 24613 |

Eleven numbers lie within the band 24201-25191, that is, within four percent,
and this is expected: without loading a state, all these runs go through intros
and menus, where almost nothing is drawn, so they measure the ceiling of the
bench rather than the game. Only Gran Turismo stands out, at 32961, precisely
because its start is heavier.

No conclusion about speed can be drawn from this table. It answers the question
of compatibility: it launches, opens its own disc and lives through 1200 frames.
Phones should be compared for speed on a loaded state, as the bench line with
`loadstate7700` does.

## A method error that cost one full run

On 2026-09-21 the first replayed run gave all twelve games as “successful”, with
times of 39-40 seconds. The numbers were false: the game list contained only
file names without a directory, the disc did not open, the journal shows
`CDRA_FAIL`, and the emulator honestly ran 1200 frames of emptiness. The sign
was precisely the uniformity of the times. Since then the script `f6_games.sh`
refuses a list in which the path contains no directory.
