### Stop of continuation: local PowerShell, 2026-10-05 15:56

48 runs in 16 triples for eight games on C5/N95-stock were accepted.
There are no new measured rows after this. The N95 remains stock; cpu50
was not applied. The original files have NOT YET been returned after the
current testing; the earlier restoration audits concern the previous phase.
The temporary <pc-bt-name-2> authorisation in the C5 Bluetooth has also not yet been returned.

A stop under the rule of three attempts to eliminate a bench failure: local launch
pwsh without profile, Windows PowerShell without profile (plain/encoded simple
command Write-Output 123) and a separate child Windows PowerShell with
PSModulePath pointing only to the existing Windows directory produced no stdout/stderr.
The last check was limited to 15 s: ETIMEDOUT, SIGTERM; exact marker
shell-startup-check.json. cmd, Node and reading D: work. The cause
of the PowerShell delay is not established; it does not prove that the C5 is disconnected.
New connections to the phones were not made after the diagnostics.

The C5 Trek nav2/proc49 saved frame14000; the early FB verification/proc50
showed the ship/HUD and the R2 training. Nav3/proc51 saved frame23000
rc=0 size 1835418; GET complete, shutdown frames 3001 ms 74490, exit0.
The scenario client exceeded 330 s; there is no local complete scenario.log.
This state is NOT accepted into the manifest without an early FB/SHOT after loading.
After the PC is restored, check the live C5 processes before launching proc52.

The N95 Colin nav6/proc65 saved frame42500, nav7/proc66 — frame52000
rc=0 size 1173050. Both nav7 SHOTs show the map/preparation for the stage,
not gameplay; the state is not accepted. The next navigation is attempt 8/10,
proc67: switch from Information to the Race tab, then start the stage.
Trek 3/10, Colin 7/10; other counters of the previous section are unchanged.

Next work after restoring the local PowerShell: INFO/PS of both
phones, check of Trek 23000 and Colin navigation 8; complete stock,
only then cpu50. Before final completion, return the files and verify
by SHA256 read-back, return the C5 <pc-bt-name-2> to the unauthorised
state as the last action; do not return the N95 to stock after cpu50.


Additional diagnostics: two local reads eventually completed
with a delay of about 5–6 minutes (15:51→15:56 and 15:52→15:58).
This is a launch delay, not a proven final failure of PowerShell.
A fresh simple command at 15:58 again gave no answer within 10 s;
normal launch within the client timeouts has not been restored.

The separate C5 Cast proc38 was rejected because of a Bluetooth dialog:
DSA covered=0 rgn=5, therefore its FPS was not accepted. The repeated triple
proc41–43, after the temporary <pc-bt-name-2> authorisation, has the full DSA area
and is included in the 48 runs. The rejected journals are kept separately.

