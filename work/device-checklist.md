# What has to be done by hand on the phone

One sheet instead of searching `state.md`. As of 2026-09-22 seven of the ten
items of the plan are closed, and the list below has shrunk: what used to be
considered hands-on work was for the most part measured from the PC. What is
left is what cannot be measured.

As of 2026-09-22 everything was done by hand: both the installation of the
package and the pressing of the side keys. There is no hands-on work left in
the plan, and this sheet remains as a record of what exactly was checked and
by what means.

## 0. Close the menu window on the N95 when the phone disappears from the network

While the S60 shell is open full screen on the N95, the phone keeps appearing on
and disappearing from the network. Pressing the red key is enough.

The same, only stronger, applies during an emulator run: it has been measured
that while a full-screen run with direct writes to the screen buffer holds the
screen, the phone does not answer any daemon command until the end of the run.
This is not a fault and needs no treatment - simply do not wait for a reply
during a run.

Sign of success: `tools\deploy_net.ps1 -Ip 192.168.3.22 -Info` answers twice in
succession, not every other time.

## 1. Full package on the phone: DONE 2026-09-22 (F7)

`ps1emu_full.sis` was opened in the N95 file manager and installed. The phone did
not show a warning about the self-signed certificate at all, the installation went
through without error, and the application started from the menu without a
`USER 23` panic. This removes the one question that EKA2L1 could not check: whether
the real platform accepts a package with the `SwEvent` capability.

## 2. Side keys: DONE 2026-09-22 (F8)

A press with a finger refuted the scan-code table. The phone sends `0xa9`, `0xac`,
`0xe2` and `0xe6`, while the guessed `Device6`, `Device7` and `Application2..5` never
arrive, that is, all assignments to them were dead. After correcting the table the
physical key reaches the application while capture is active, the focus stays in the
game, and on exit the log shows `released=8` - all captures were returned to the
system. Details: `docs/measurements/f8-side-keys-2026-09-22.md`.

## 3. What is no longer here

The item on listening to the sound (F2) was closed on 2026-09-22 by measurement
instead of by ear: a recording of what goes to the speaker was made on the phone
and analysed on the PC. The pitch-preservation switch stays off, because with it the
recording contains a hum at exactly the frequency of the synthesis step.

The item on control presets (F3) was closed on 2026-09-21 by a check through the
daemon.

The experiment with interrupting a run (F9) no longer needs a person beside the
phone: the bench build can interrupt itself with the argument `selfint`, sending its
own window group to the back and then bringing it to the front again. For the window
server this is the same interruption as the arrival of a foreign application.
