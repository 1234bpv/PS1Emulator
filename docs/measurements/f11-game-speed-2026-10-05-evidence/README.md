# F11 evidence — the user's overclocking parameters

Series completed: 108 valid runs, 36 triples, 12 games on C5/N95-stock/N95-useroc. Original files restored: 32/32. Final user registers m111/CORE04360644/DSP000023C3; EXE and boot.dat verified.

The user's latest instruction replaced the initial cpu50 with the parameters the user set personally: m111, CPU 426240 kHz, CORE 852480 kHz, BUS 213120 kHz, DSS 142080 kHz, DSP 284160 kHz. The executor did not change the overclocking during these series. user-oc-baseline.json and N95-useroc-*-clock-* contain full read-only register checks before and after the triples. This is not the cpu50 mode of the initial instruction; its failed attempts are kept separately and are not included in the accepted results.

Main report: ../f11-game-speed-2026-10-05.md. Final audit: final-audit-useroc.json, after completion. summary-progress.json contains the medians and the spread; states/manifest.json — 12 verified reusable gameplay states. export-verification.json contains the SHA-256 of all files of the current export. report-before-useroc.md, stand-stop snapshots, retry3 and completion-audit-current are the history of earlier attempts; their statuses do not describe the new series.

Original EXEs, game images and full backups are not republished. Backup manifests are included. The C5 BT authorisation was restored; evidence c5-bt-final-restored.png. Navigation candidates do not replace the accepted states. The Wing Commander manual is not republished.

Logs, JSON and script files in this folder are raw evidence and are kept in their original form, including Ukrainian comments and messages.

Before publication, local network addresses, Bluetooth addresses and the names of the author's PC and devices were replaced in all files of this folder with placeholders such as `<n95-ip>`, `<lan>/24`, `<bt-addr>` and `<pc-bt-name>`; nothing else was changed.
