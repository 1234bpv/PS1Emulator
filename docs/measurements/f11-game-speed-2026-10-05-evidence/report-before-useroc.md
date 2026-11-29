# F11: game speed of alpha 1.3, 2026-10-05

Status at 2026-10-05 22:21: 72 valid stock runs. The N95 is again unavailable; the files of both phones are restored. The task is not completed.

## Last N95 check, 2026-10-05 22:20

**Original files of both phones restored: C5 14/14, N95 18/18; SHA-256 match.** [Read-back of the N95](f11-game-speed-2026-10-05-evidence/n95-final2-restoration-verification.json) completed at 22:15:36; the temporary input_prev and interp are absent per STAT. Below, the historical messages about the earlier non-restoration are kept; they no longer describe the state of the files.

Under the user's new instruction, access was checked again. INFO .22 did not answer at first, but the scan found the N95 at 22:13:50 with tick178401/startTick64815. The new uptime indicates another restart; the executor did not perform it. Read-only stock registers: PLL00056400, MPU2, CORE04360644; DSP000023C3. All original files were restored before any further actions on the clock configuration.

The full check showed that the previous CORE04360846 compensated L3, but DSS1 was +12.5%, SSI and VLYNQ +50%; DSP /3 at the actual CORE990720 also gave 330240 instead of 220160 kHz. These earlier cpu50 attempts did not meet the user's new requirement. None had a valid measured result.

The user chose: do not exceed the stock frequencies of the other blocks; lower ones are acceptable. Via ocgui, with step-by-step SHOTs, MANUAL, m129, MPU/2, L3/6, L4/2, DSS1/12, DSS2=0, VLYNQ/18, SSI/6, USB=2, DSP/6, KEEP ON EXIT=ТАК (YES) were prepared. DSP was applied separately before the CPU change, then APPLY/CONFIRM. ocgui was closed normally with KEEP: its ShutdownL cancels the DSP timer and keeps the frequencies. L3 only 4→6; boot.dat was not written.

Confirmed registers: [CORE/PLL/MPU](f11-game-speed-2026-10-05-evidence/N95-retry3-switch-clock.log) and [separate DSP after exiting ocgui](f11-game-speed-2026-10-05-evidence/N95-retry3-dsp6.log): PLL00081400, MPU00000002, CORE04690C46, DSP000023C6. The historical line `firmware math` in the DSP probe uses the stock CORE660480, while the actual frequencies below are calculated from the real CORE990720.

| Block | Stock, MHz | After change, MHz | Divider |
|---|---:|---:|---:|
| CPU |330.24|495.36|2|
| L3/SDRAM |165.12|165.12|6|
| L4 |82.56|82.56|2 from L3|
| DSS1 |110.08|82.56|12|
| DSP |220.16|165.12|6|
| SSI |220.16|165.12|6|
| VLYNQ |55.04|55.04|18|
| USB interface |82.56|82.56|2 from L3|
| IVA1 domain |220.16|330.24|3, not compensated|

**The condition for all other blocks is not fully met:** the DSP register contains a separate IVA[12:8]=3; the installed ocgui has no control over this field. IVA1 is a separate ARM7 block, its source is CORE, and the subsequent MPU divider 2 also preserves the proportional excess. USB interface comes from L3; the functional USB comes from a separate 48 MHz source. This is confirmed by [primary clock-tree code of the OMAP2420, TI/Nokia](https://android.googlesource.com/kernel/common/+/320f5ea0cedc08ef65d67e056bcb9d181386ef2c/arch/arm/mach-omap2/clock2420_data.c). A full audit of all other peripheral domains was not obtained. [Machine description](f11-game-speed-2026-10-05-evidence/retry3-configuration-audit.json) explicitly has allNonCpuClocksVerifiedStockOrLower=false. The game was not run.

After the change the phone lost access already during preparation, without launching the emulator:

1. GET EXE 22:18:58–22:19:43: timeout=true, limit 45 s, only 38608 of 1431280 bytes; the final EXE is not verified, a partial file is not evidence.
2. GET boot.dat 22:19:43–22:19:45: `daemon not responding at 192.168.3.22`, exitCode1; the final boot.dat was not received.
3. Scan 22:20:03–22:20:19: `no daemon found on the LAN - is it running and on WiFi?`, exitCode1.

After three failures the access attempts were stopped. The cause is not established; the failure is now recorded without launching the game, so it cannot be attributed to Castlevania. The current registers after the loss of access are unknown. The data remain 72 stock runs, cpu50=0. The new parameters do not replace the previous configuration in the report. The emulator code was not changed; REBOOT and reduction of L3 were not performed. Further actions require restoring access and a way to check or compensate IVA through the permitted UI.

Repeated audit of the evidence: 72 runs, 12 states, 24 stock register checks, 32 restored files with a repeated local SHA-256 and 38 references to existing snapshots. [Audit of execution against the requirements](f11-game-speed-2026-10-05-evidence/completion-audit-current.json) has complete=false: the new mode for all peripheral blocks is not confirmed, cpu50 series are absent, and the current registers were not read after the connection was lost.

The audit of the primary clock tree separately shows that GFX receives its frequency from L3, and the camera has an interface from L4 and a functional source of 96 MHz. Provided their selectors are unchanged, the L3/L4 compensation does not speed up these blocks; this is a conclusion from the tree, not a new reading of their registers on the N95. IVA depends on CORE and remains unconfirmed with respect to the user's requirement. The list of static parents and the SHA-256 of the primary code are included in the audit; no hardware commands were run during this audit.

## Conditions

Date: 2026-10-05, Europe/Helsinki. Branch measure/game-speed, no push.
Emulator alpha 1.3, EXE 1 431 280 bytes, SHA-256
`4CE2F9720F00FA69A8E2C262B2CFED6393E9B4197AC6B8B80E6FF3E6F0099EE4`.
The EXEs of both phones were verified with a full GET. On the C5, per the user's instruction,
the old EXE was replaced with the ready release and the matching C:\sys\hash\ps1stage1.exe
(SHA-1 962048C437A7D6770CE095C695EFC8A0829882C6). The emulator code was not changed or rebuilt.

C5: Bluetooth A8448113EA78, COM12, direct RFCOMM to the SDP service
PS1 deploy daemon, channel 13. N95: WiFi 192.168.3.22:2323.
Both memory cards carry the same twelve disc images; names and sizes are in games.json.
The C5 is at stock settings. N95-stock: m=86, core 330240 kHz, bus 165120 kHz,
L3=4, CM_CLKSEL1_CORE=04360644. Full read-only ocprobe journals
before and after each completed triple end with == end ==.
- [N95-cpu50-cast-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-cpu50-cast-clock-before.log)
- [N95-stock-cast-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-cast-clock-after.log)
- [N95-stock-cast-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-cast-clock-before.log)
- [N95-stock-colin-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-colin-clock-after.log)
- [N95-stock-colin-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-colin-clock-before.log)
- [N95-stock-colony-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-colony-clock-after.log)
- [N95-stock-colony-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-colony-clock-before.log)
- [N95-stock-crash-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-crash-clock-after.log)
- [N95-stock-crash-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-crash-clock-before.log)
- [N95-stock-gt-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-gt-clock-after.log)
- [N95-stock-nfs-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-nfs-clock-after.log)
- [N95-stock-nfs-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-nfs-clock-before.log)
- [N95-stock-rayman-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-rayman-clock-after.log)
- [N95-stock-rayman-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-rayman-clock-before.log)
- [N95-stock-rc-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-rc-clock-after.log)
- [N95-stock-rc-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-rc-clock-before.log)
- [N95-stock-trek-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-trek-clock-after.log)
- [N95-stock-trek-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-trek-clock-before.log)
- [N95-stock-warzone-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-warzone-clock-after.log)
- [N95-stock-warzone-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-warzone-clock-before.log)
- [N95-stock-wing-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-wing-clock-after.log)
- [N95-stock-wing-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-wing-clock-before.log)
- [N95-stock-wipeout-clock-after.log](f11-game-speed-2026-10-05-evidence/N95-stock-wipeout-clock-after.log)
- [N95-stock-wipeout-clock-before.log](f11-game-speed-2026-10-05-evidence/N95-stock-wipeout-clock-before.log)
- [GT stock, registers before the series](f11-game-speed-2026-10-05-evidence/resume-n95-clock-before.log) — original journal name; read at 00:58 before GT r1 at 01:04.

N95-cpu50 was applied and confirmed before the first attempt; there are no valid cpu50 runs.
N95-cpu50: m=129, MPU=495360 kHz, CORE=990720 kHz, BUS=165120 kHz, L3=6, CM_CLKSEL1_CORE=04360846. The switch was made via ocgui after all N95-stock runs; KEEP enabled.
[Registers after the switch](f11-game-speed-2026-10-05-evidence/N95-cpu50-switch-clock.log).
The executor did not reboot the phones. Later manual N95 switch-ons and uptime changes are described in the latest checks. boot.dat was not written; its final comparison after the loss of access is not available. The installed ocgui 2.3.0 has no separate BUS GUARD line; no protection was toggled. The L3 change is only 4 → 6, the bus before and after the switch is 165120 kHz; no reverse switch was made.
The multiplier is taken from the actual CM_CLKSEL1_PLL[21:12], the dividers from CORE and MPU. The reference stock line in ocprobe describes the initial frequencies and is not evidence of the current clock configuration; the actual registers are given below it. HAL ECPUSpeed was also not used as the core frequency.

Sound=ON, volume=0, profiles disabled. STAR x2 after WAITFG by UID
e0001002 gives vol step=0 before clocks start; this is checked in every run.
The only variable in the settings template is the path to the required image:

```ini
game=E:\PS1\games\Castlevania - Symphony of the Night (USA.pbp
intro=1
bios=
smooth=1
fxaa=0
fps=0
light=1
blend=1
dirty=1
dsa=1
gl=0
swdraw=0
ilace=0
pixskip=0
gpuskip=0
cpu=0
gtenf=0
cycle=175
sound=1
wsola=0
tilt=0
tiltside=1
tiltpitch=3
tiltdead=10
tiltsens=100
lang=1
profile=0
btn0=16 -1 0
btn1=17 -1 0
btn2=14 -1 0
btn3=15 -1 0
btn4=167 53 0
btn5=48 -1 0
btn6=55 -1 0
btn7=57 -1 0
btn8=49 -1 0
btn9=51 -1 0
btn10=52 -1 0
btn11=54 -1 0
btn12=50 -1 0
btn13=56 -1 0
```

## Method and scenes

Exactly 1200 actual PS1 frames after LoadState; the initial VBlanks are not included.
Region from the reset in the JSONL: NTSC → 60, PAL → 50 frames per second.
Speed = 1200 / (gui_ms / 1000) / region frequency × 100%.
Time is taken from gui: frames=1200 ms=…, not from the scenario duration.
The separate emuMs: the release without PS1_BENCH does not log it: n/a.

Shown FPS = sum of five dsa rows counters / 240 / (gui_ms / 1000).
Verified path: active1 gl0 pixB4 covered1 fbOk1 rowCopy0 scr320×240 fxaa0.
This is the emulator's blit rate, including repeated updates; the uniqueness
of each image is not proven. screen presented counts PS1 frames and is not used as the visible FPS.
The series makes no SHOT, diagnostic dumps or saves within the measured interval.

| Game | State / logical loadframe | SHA-256 | Scene evidence |
|---|---|---|---|
| gt | gt-race.sav / 7700 | 8AA4F9A1ED7C5C280204126C22FE9BC3BDE33263F1828DE56BE893EA37162D13 | resume-c5-gt-late.png; resume-n95-gt-late.png |
| crash | crash-start.sav / 4700 | 5FC5B6D32744A239016EDC7DDF65105923AC9222ED50C8356C457641AA17FCC6 | C5-crash-verify.png; N95-stock-crash-verify.png |
| wipeout | wipeout-driven2.sav / 8500 | 627E0B813E29E4C537E99A6FEB7BE2868D6EC9B20C4AE6928016506AD1AB998A | N95-wipeout-driven2.png; N95-stock-wipeout-verify.png |
| nfs | nfs-start.sav / 24000 | 167FBE04475651F2CA16FF4D51B7CA46121AC25468BCFC990E29CF8913D249D0 | N95-stock-nfs-verify.png; N95-nfs-nav3-08.png |
| rc | rc-practice.sav / 23000 | C73034CA0E1DFD91A9E5D5674EE8970E57631A2B0AEDA8AE8893C55A550A837D | N95-stock-rc-verify.png; N95-rc-nav3-04.png; C5-v2-rc-verify.png; N95-stock-rc-verify.png |
| cast | cast-gameplay.sav / 17500 | D7FE9DC17C0F9E254340ADA3AB7A920961958D73AD058DC87B9664847036B006 | N95-stock-v2-cast-verify.png; N95-stock-v2-cast-verify-early.png; C5-authorized-cast-verify.png; N95-stock-v2-cast-verify-early.png |
| colony | colony-flight.sav / 13000 | 4FBECEED3CE16D982523364A9D0A8224C2D4A2828044ECBF0A59B270BB50B8AA | C5-v2-colony-verify.png; C5-v2-colony-verify-early.png |
| rayman | rayman-start.sav / 14000 | 081639BEF8A99A84255FB4C6676C4DA32C77F569F3657244258AADBFAD2B4020 | N95-stock-rayman-verify.png; C5-v2-rayman-verify-early.png; C5-v2-rayman-verify-early.png; navigation SHOT C5-rayman-nav2-04.png |
| trek | trek-flight.sav / 23000 | 68CF57B4983C7C6FE7C40FAD931D8D76703A624690D5D494D7CF4A7DCE0544F9 | C5-clean-continue3-trek-verify.png; C5-continue3-trek-verify-early.png; C5-clean-continue3-trek-verify.png; N95-stock-continue3-trek-verify-early.png; N95-clean-continue3-trek-verify.png |
| colin | colin-start.sav / 67000 | 8CDD564384D0AD17739A5512B1EA8C77F8EB5E6E848C26852AEC8AD872573D4B | N95-clean-continue3-colin-verify.png; N95-stock-continue3-colin-verify-early.png; N95-colin-nav9-04.png; Finland stage 1, player car on track, HUD timer 00:11:37; C5-continue4-colin-verify-early.png; C5-clean-continue4-colin-verify.png |
| warzone | warzone-start.sav / 45000 | 01A9000F16513001BD9A1F291B9E02B57D196ACEE2EEFF2BB53A99F7B660CDE7 | C5-clean-continue3-warzone-verify.png; C5-continue3-warzone-verify-early.png; C5-warzone-nav5-03.png; Normal campaign first mission, vehicles, terrain, resource 1500 and player cursor; N95-stock-continue4-warzone-verify-early.png; N95-clean-continue4-warzone-verify.png |
| wing | wing-flight.sav / 56000 | 27728255081328CC19DB60D93031A1037632FE96CF7B58CCB9197B0B5B2312A7 | C5-clean-retry4-wing-verify.png; C5-continue4-wing-verify-early.png; C5-wing-nav6-04.png; Player cockpit after takeoff, speed 420, radar, weapon HUD; C5-continue4-wing-verify-early.png; N95-stock-continue4-wing-verify-early.png; C5-clean-retry4-wing-verify.png; N95-clean-continue4-wing-verify.png |

Each state was accepted after savestate rc=0 and visual confirmation of the gameplay.
For new scenes the actual framebuffer of the third frame after load is also kept.
The dumpat diagnostic after reading draws a test pattern; in Rayman it remains
on the late SHOT. Therefore the evidence there is an early framebuffer and a separate SHOT without dumpat.
The C5 sometimes has a portrait SHOT 240×320 with a cropped right edge; the original BMPs are kept.

## Results

The cells contain the median of three runs: shown FPS / PS1 speed. “—” means a completed valid triple does not yet exist.

| Game | Region | Native FPS | C5 | N95-stock | N95-cpu50 |
|---|---|---|---|---|---|
| Castlevania - Symphony of the Night (USA.pbp | NTSC | not established | 34.087 / 56.812% | 18.715 / 31.191% | — |
| Colin McRae Rally 2.0 (USA) (En,Fr,Es).pbp | NTSC | not established | 9.514 / 31.980% | 5.478 / 18.413% | — |
| Colony Wars (USA) (Disc 1).pbp | NTSC | 30, inferred¹ | 19.526 / 64.979% | 10.376 / 34.528% | — |
| Crash Bandicoot (USA).pbp | NTSC | 30 | 15.872 / 52.818% | 7.889 / 26.254% | — |
| gt.pbp | NTSC | 30 | 17.504 / 58.250% | 9.212 / 30.655% | — |
| Need for Speed - Porsche Unleashed (USA).pbp | NTSC | not established | 13.768 / 46.670% | 7.691 / 26.071% | — |
| Rayman (USA).pbp | NTSC | not established | 39.600 / 66.000% | 23.681 / 39.469% | — |
| RC Helicopter (USA).pbp | NTSC | not established | 31.886 / 53.143% | 17.591 / 29.318% | — |
| Star Trek - Invasion (USA).pbp | NTSC | not established | 25.399 / 84.663% | 12.573 / 41.909% | — |
| Warzone 2100 (USA).pbp | NTSC | not established | 16.467 / 82.335% | 7.416 / 37.078% | — |
| Wing Commander III - Heart of the Tiger (USA) (Disc 1).pbp | NTSC | not established | 24.018 / 100.075% | 10.595 / 44.144% | — |
| WipEout (USA).pbp | NTSC | 30 | 20.555 / 68.517% | 10.546 / 35.152% | — |

| Series | gui_ms, repeats 1/2/3 | Shown FPS min–max | PS1 speed min–max |
|---|---|---|---|
| C5-cast (3/3) | 34565/35309/35204 | 33.986–34.717 | 56.643–57.862% |
| C5-colin (3/3) | 62539/62438/62618 | 9.502–9.529 | 31.940–32.032% |
| C5-colony (3/3) | 30779/30676/31104 | 19.322–19.592 | 64.300–65.198% |
| C5-crash (3/3) | 37961/37839/37866 | 15.832–15.883 | 52.686–52.856% |
| C5-gt (3/3) | 34328/34335/34403 | 17.469–17.508 | 58.134–58.261% |
| C5-nfs (3/3) | 42839/42854/42883 | 13.758–13.772 | 46.639–46.686% |
| C5-rayman (3/3) | 29263/30303/30367 | 39.517–41.007 | 65.861–68.346% |
| C5-rc (3/3) | 37632/37634/38618 | 31.074–31.888 | 51.789–53.146% |
| C5-trek (3/3) | 23623/23858/23601 | 25.149–25.423 | 83.829–84.742% |
| C5-warzone (3/3) | 24291/24285/25260 | 15.835–16.471 | 79.177–82.355% |
| C5-wing (3/3) | 19985/20039/19984 | 23.953–24.019 | 99.805–100.080% |
| C5-wipeout (3/3) | 28070/29202/29190 | 20.547–21.375 | 68.488–71.250% |
| N95-stock-cast (3/3) | 64121/63669/64126 | 18.713–18.847 | 31.189–31.412% |
| N95-stock-colin (3/3) | 108814/108066/108616 | 5.468–5.506 | 18.380–18.507% |
| N95-stock-colony (3/3) | 58023/57290/57924 | 10.358–10.490 | 34.469–34.910% |
| N95-stock-crash (3/3) | 76309/75450/76178 | 7.876–7.966 | 26.209–26.508% |
| N95-stock-gt (3/3) | 65242/64568/65358 | 9.196–9.308 | 30.601–30.975% |
| N95-stock-nfs (3/3) | 76728/76262/76714 | 7.690–7.736 | 26.066–26.225% |
| N95-stock-rayman (3/3) | 50673/50497/51065 | 23.499–23.764 | 39.166–39.606% |
| N95-stock-rc (3/3) | 68217/68595/68196 | 17.494–17.596 | 29.157–29.327% |
| N95-stock-trek (3/3) | 47653/48003/47722 | 12.499–12.591 | 41.664–41.970% |
| N95-stock-warzone (3/3) | 53940/54261/53867 | 7.372–7.426 | 36.859–37.128% |
| N95-stock-wing (3/3) | 45244/45306/45566 | 10.534–10.609 | 43.892–44.205% |
| N95-stock-wipeout (3/3) | 56751/57893/56895 | 10.364–10.573 | 34.546–35.242% |

Differences within the spread are not interpreted as a gain. Full speed means 100% PS1.

Native FPS: GT 30 — stated in the assignment; Crash 30 — [interview with Andy Gavin](https://arstechnica.com/video/watch/war-stories-how-crash-bandicoot-hacked-the-playstation-to-run/);
WipEout 30 — [description of the original code by its port's author](https://phoboslab.org/log/2023/08/rewriting-wipeout).
¹ Colony Wars 30 — an inference from the description of the inherited engine of earlier games, recorded
on two video frames (30 NTSC / 25 PAL), in [Julian Gold, postmortem Red Sun, Game Developer, August 2000, pp. 54–55](https://media.gdcvault.com/GD_Mag_Archives/GDM_August_2000.pdf).
This is not a direct measurement of the original disc. The searches for other games did not yield a numerical primary
source; VBlank 60 and the FPS of later ports do not replace the native PS1 frequency. Notes: native-fps-sources.txt.

## Bench, rejected results and remainder

### Repeated restoration and stop, 2026-10-05 21:05

After the user's report that the N95 had been switched on, INFO at 20:53:26 answered at 192.168.3.22: tick1604352, startTick1556547, boot0, IDLE, PS ps1stage1=0. The new uptime confirmed a restart after the previous session. The executor did not perform the restart. [Journal of the interrupted first run obtained](f11-game-speed-2026-10-05-evidence/N95-return-failed-cast.jsonl) ends with loadstate17500 rc0 and clocks start, without shutdown, pass or exit: the run is invalid. The first artifacts with the prefix N95-cpu50-cast are kept in interrupted-cpu50-2026-10-05-2027/. Historical references of the first incident with such names should be read in that subfolder.

[Registers after return](f11-game-speed-2026-10-05-evidence/N95-return-clock.log) are stock: m86, PLL00056400, MPU2, CORE04360644, L3=4. RESTORE STOCK is not needed. Via ocgui, m129, MPU/2, L3/6 were prepared again; KEEP ON EXIT = ТАК (YES), APPLY and CONFIRM. After the restart the arrow keys worked in the normal orientation; all unintended movements were kept as snapshots. [Full check after the switch](f11-game-speed-2026-10-05-evidence/N95-return-cpu50-switch-clock.log): m129, PLL00081400, MPU2, CORE04360846, L3=6, core 495360 kHz, bus 165120 kHz. Before the series probe3 confirmed the same registers.

The repeated Castlevania r1, proc4, again lost the connection after WAITFG and the start of SLEEP 86126. Three checks:

1. N95-cpu50-cast-r1-scenario: 21:01:43–21:05:20, seven `link lost while scripting - reconnecting ...`; the GET trace ended with `ObjectDisposedException`, `System.Net.Sockets.NetworkStream`; exitCode1, timeout=false, limit 220 s.
2. N95-return-connect-check2: 21:05:27–21:05:29, `daemon not responding at 192.168.3.22 (explicit -Ip, not scanning; use -Ip scan to search)`; exitCode1.
3. N95-return-connect-check3-scan: 21:05:29–21:05:45, `no daemon found on the LAN - is it running and on WiFi?`; exitCode1.

After three checks the access attempts were stopped. The repetition at the same stage is recorded, but the cause is not established: the transport messages themselves do not prove a power or processor failure. Valid runs remain 72, cpu50=0. The post-series registers, the final boot.dat and the return of 18 N95 files are unavailable. The C5 was not touched; its final return is valid. No autonomous REBOOT, L3 reduction or boot.dat write was performed. This section describes the latest state; the history of the first stop is kept below.


### Stop of N95-cpu50, 2026-10-05 20:27

All 12 games were measured on the C5 and N95-stock: 72 valid runs, 24 triples. After the successful switch to cpu50 the first Castlevania scenario lost the WiFi connection. The JSONL, the full trace and the post-series registers were not received; the run is not accepted. Checks:

1. N95-cpu50-cast-r1-scenario, 20:22:48–20:26:23: SCRIPT started; after WAITFG and SLEEP 86126 the client wrote seven times `link lost while scripting - reconnecting ...`; receiving the journal ended with `ObjectDisposedException`, `System.Net.Sockets.NetworkStream`, exitCode=1. The client returned on its own to the limit of 220 s.
2. INFO for 192.168.3.22, 20:26:53–20:26:55: `daemon not responding at 192.168.3.22 (explicit -Ip, not scanning; use -Ip scan to search)`, exitCode=1.
3. `-Ip scan -Device n95 -Info`, 20:27:26–20:27:42: a scan of all networks, including 192.168.3.0/24, ended with `no daemon found on the LAN - is it running and on WiFi?`, exitCode=1.

After these three checks the calls to the phone were stopped under the task rule. The cause of the loss of access is not established; a freeze or reboot of the phone is not proven. The exact stdout/stderr and markers carry the prefixes of the three checks above; [machine description of the stop](f11-game-speed-2026-10-05-evidence/stand-stop.json).

The last confirmed registers — probe102 before Castlevania: m129, PLL00081400, CORE04360846, MPU00000002. The current state after the loss of access has not been checked. RESTORE STOCK, REBOOT, a repeated switch and a boot.dat write were not performed. The scenes of all twelve games are ready; no game was omitted because of the navigation limit.


The three earlier C5 Castlevania runs from the frame15000 state were excluded: the early repeated
reload on the N95 showed the intro with the castle towers. Artifacts: rejected-cast-intro/.
The new frame17500 state shows Richter with the HUD on the stairs and is used for the new series.
Nav4 Cast did not save the required frame; the earlier bench is not accepted as a new state.
The separate C5 Cast proc38 was excluded because of a BT dialog: covered0/rgn5, the shown FPS is not proven.
Artifacts: rejected-cast-dsa-overlay/. The accepted repeated triple proc41–43 has covered1.
During the series the paired KOMPUTER in the C5 BTUI was temporarily authorised; originally it was unauthorised.
After the final read-back of the files, the KOMPUTER authorisation was returned to its initial state: the lock disappeared; PAVLO was not changed. Evidence: c5-bt-authorization-restored.json and c5-bt-final-restored.png.

Earlier large GETs of the C5 through the virtual COM lost blocks of 1008 bytes
and waited for the announced size until the timeout. This did not mean that the phone had disconnected:
INFO still answered. Direct native RFCOMM gave the full initial bench of 1713024 bytes
with SHA256 8AA4F9A…62D13 and the full EXE with the required SHA256. The local PC scripts
are kept; the original deploy_net.ps1 was not changed.
WAIT hung after the emulator exited; only the daemon was restored with the RESTART command.
Further, SLEEP and ENDAPP/KILL/PS are applied. WAITFG uses the UID because the PS1 name coincided with the daemon's name.
From 15:43 to 15:59 the launch of the local PowerShell was delayed by 5–6 minutes; timeout markers were kept.
At 17:44 the launch recovered, INFO of the C5 and N95 answered, the Trek nav3 scenario was confirmed as DONE29.
These local delays are not considered a disconnection of the phone or a measured game speed.

Omitted because of the loss of access: N95-cpu50 for all twelve games. Completion requires restoring the WiFi/daemon, checking the actual registers and continuing the series.
The navigation limit is 10 attempts per game; bench failures — at most three consecutive attempts.

## File restoration and artifacts

**C5: finally restored and verified 14/14 original files and profiles, SHA-256 identical.** input, input_prev and interp are absent per STAT. The release EXE was re-read: 1431280 bytes, SHA-256 4CE2F972…99EE4. C:/sys/hash/ps1stage1.exe contains the required 20 bytes of SHA-1 962048C4…9882C6. The temporary KOMPUTER authorisation was revoked in the last BT session; SHOT and GET were performed in the same connection. PAVLO remained authorised.

[C5, 14 checks](f11-game-speed-2026-10-05-evidence/c5-final2-restoration-verification.json), [BT after return](f11-game-speed-2026-10-05-evidence/c5-bt-final-restored.png).

**N95: the current original files are still NOT restored and the final state is not verified.** Originals of 18 files are saved with SHA-256. The last things installed on the phone were the temporary stock Castlevania settings and the cast-gameplay bench; input/interp after navigation also need to be restored. The earlier restoration audit concerned the previous phase and does not confirm the current state of the N95.

boot.dat was read before the switch: 68 bytes, SHA-256 3522F5C7A85D48D8807EE8E776CCC73999CBA8C70611EF66FA106C7CF1003FF3. It was not written; the final repeated GET is unavailable. The last confirmed N95 clock configuration is cpu50; after the loss of access it was not touched.

Raw logs, SHOTs and states: plans/runs/2026-10-05_game-speed/. Copy for the commit — [evidence/](f11-game-speed-2026-10-05-evidence/), [machine summary](f11-game-speed-2026-10-05-evidence/summary-progress.json), [audit of 72 runs](f11-game-speed-2026-10-05-evidence/current-run-audit.json). The archive was updated and verified by SHA-256; the emulator code was not changed.
## Conclusion

By median, full speed was reached: C5-wing (100.075%).
The contribution of the core overclocking has not yet been measured.
The accepted states are suitable for repeated measurements and video recording.

## Individual runs

Each JSON link keeps the exact gui/pass/Loaded CD Image values; the raw JSONL has the same name without .result. emuMs for all runs is n/a in this release. The sizes of the loaded images were checked against games.json.

| Run / exact lines | gui: frames | gui: ms | Shown frames | error | Loaded bytes |
|---|---:|---:|---:|---:|---:|
| [C5-cast-r1](f11-game-speed-2026-10-05-evidence/C5-cast-r1.result.json) | 1200 | 34565 | 1200 | 0 | 398057383 |
| [C5-cast-r2](f11-game-speed-2026-10-05-evidence/C5-cast-r2.result.json) | 1200 | 35309 | 1200 | 0 | 398057383 |
| [C5-cast-r3](f11-game-speed-2026-10-05-evidence/C5-cast-r3.result.json) | 1200 | 35204 | 1200 | 0 | 398057383 |
| [C5-colin-r1](f11-game-speed-2026-10-05-evidence/C5-colin-r1.result.json) | 1200 | 62539 | 595 | 0 | 263206654 |
| [C5-colin-r2](f11-game-speed-2026-10-05-evidence/C5-colin-r2.result.json) | 1200 | 62438 | 595 | 0 | 263206654 |
| [C5-colin-r3](f11-game-speed-2026-10-05-evidence/C5-colin-r3.result.json) | 1200 | 62618 | 595 | 0 | 263206654 |
| [C5-colony-r1](f11-game-speed-2026-10-05-evidence/C5-colony-r1.result.json) | 1200 | 30779 | 601 | 0 | 366364329 |
| [C5-colony-r2](f11-game-speed-2026-10-05-evidence/C5-colony-r2.result.json) | 1200 | 30676 | 601 | 0 | 366364329 |
| [C5-colony-r3](f11-game-speed-2026-10-05-evidence/C5-colony-r3.result.json) | 1200 | 31104 | 601 | 0 | 366364329 |
| [C5-crash-r1](f11-game-speed-2026-10-05-evidence/C5-crash-r1.result.json) | 1200 | 37961 | 601 | 0 | 478407220 |
| [C5-crash-r2](f11-game-speed-2026-10-05-evidence/C5-crash-r2.result.json) | 1200 | 37839 | 601 | 0 | 478407220 |
| [C5-crash-r3](f11-game-speed-2026-10-05-evidence/C5-crash-r3.result.json) | 1200 | 37866 | 601 | 0 | 478407220 |
| [C5-gt-r1](f11-game-speed-2026-10-05-evidence/C5-gt-r1.result.json) | 1200 | 34328 | 601 | 0 | 406756372 |
| [C5-gt-r2](f11-game-speed-2026-10-05-evidence/C5-gt-r2.result.json) | 1200 | 34335 | 601 | 0 | 406756372 |
| [C5-gt-r3](f11-game-speed-2026-10-05-evidence/C5-gt-r3.result.json) | 1200 | 34403 | 601 | 0 | 406756372 |
| [C5-nfs-r1](f11-game-speed-2026-10-05-evidence/C5-nfs-r1.result.json) | 1200 | 42839 | 590 | 0 | 519772571 |
| [C5-nfs-r2](f11-game-speed-2026-10-05-evidence/C5-nfs-r2.result.json) | 1200 | 42854 | 590 | 0 | 519772571 |
| [C5-nfs-r3](f11-game-speed-2026-10-05-evidence/C5-nfs-r3.result.json) | 1200 | 42883 | 590 | 0 | 519772571 |
| [C5-rayman-r1](f11-game-speed-2026-10-05-evidence/C5-rayman-r1.result.json) | 1200 | 29263 | 1200 | 0 | 498135871 |
| [C5-rayman-r2](f11-game-speed-2026-10-05-evidence/C5-rayman-r2.result.json) | 1200 | 30303 | 1200 | 0 | 498135871 |
| [C5-rayman-r3](f11-game-speed-2026-10-05-evidence/C5-rayman-r3.result.json) | 1200 | 30367 | 1200 | 0 | 498135871 |
| [C5-rc-r1](f11-game-speed-2026-10-05-evidence/C5-rc-r1.result.json) | 1200 | 37632 | 1200 | 0 | 12839268 |
| [C5-rc-r2](f11-game-speed-2026-10-05-evidence/C5-rc-r2.result.json) | 1200 | 37634 | 1200 | 0 | 12839268 |
| [C5-rc-r3](f11-game-speed-2026-10-05-evidence/C5-rc-r3.result.json) | 1200 | 38618 | 1200 | 0 | 12839268 |
| [C5-trek-r1](f11-game-speed-2026-10-05-evidence/C5-trek-r1.result.json) | 1200 | 23623 | 600 | 0 | 310075072 |
| [C5-trek-r2](f11-game-speed-2026-10-05-evidence/C5-trek-r2.result.json) | 1200 | 23858 | 600 | 0 | 310075072 |
| [C5-trek-r3](f11-game-speed-2026-10-05-evidence/C5-trek-r3.result.json) | 1200 | 23601 | 600 | 0 | 310075072 |
| [C5-warzone-r1](f11-game-speed-2026-10-05-evidence/C5-warzone-r1.result.json) | 1200 | 24291 | 400 | 0 | 414470047 |
| [C5-warzone-r2](f11-game-speed-2026-10-05-evidence/C5-warzone-r2.result.json) | 1200 | 24285 | 400 | 0 | 414470047 |
| [C5-warzone-r3](f11-game-speed-2026-10-05-evidence/C5-warzone-r3.result.json) | 1200 | 25260 | 400 | 0 | 414470047 |
| [C5-wing-r1](f11-game-speed-2026-10-05-evidence/C5-wing-r1.result.json) | 1200 | 19985 | 480 | 0 | 589288424 |
| [C5-wing-r2](f11-game-speed-2026-10-05-evidence/C5-wing-r2.result.json) | 1200 | 20039 | 480 | 0 | 589288424 |
| [C5-wing-r3](f11-game-speed-2026-10-05-evidence/C5-wing-r3.result.json) | 1200 | 19984 | 480 | 0 | 589288424 |
| [C5-wipeout-r1](f11-game-speed-2026-10-05-evidence/C5-wipeout-r1.result.json) | 1200 | 28070 | 600 | 0 | 450941663 |
| [C5-wipeout-r2](f11-game-speed-2026-10-05-evidence/C5-wipeout-r2.result.json) | 1200 | 29202 | 600 | 0 | 450941663 |
| [C5-wipeout-r3](f11-game-speed-2026-10-05-evidence/C5-wipeout-r3.result.json) | 1200 | 29190 | 600 | 0 | 450941663 |
| [N95-stock-cast-r1](f11-game-speed-2026-10-05-evidence/N95-stock-cast-r1.result.json) | 1200 | 64121 | 1200 | 0 | 398057383 |
| [N95-stock-cast-r2](f11-game-speed-2026-10-05-evidence/N95-stock-cast-r2.result.json) | 1200 | 63669 | 1200 | 0 | 398057383 |
| [N95-stock-cast-r3](f11-game-speed-2026-10-05-evidence/N95-stock-cast-r3.result.json) | 1200 | 64126 | 1200 | 0 | 398057383 |
| [N95-stock-colin-r1](f11-game-speed-2026-10-05-evidence/N95-stock-colin-r1.result.json) | 1200 | 108814 | 595 | 0 | 263206654 |
| [N95-stock-colin-r2](f11-game-speed-2026-10-05-evidence/N95-stock-colin-r2.result.json) | 1200 | 108066 | 595 | 0 | 263206654 |
| [N95-stock-colin-r3](f11-game-speed-2026-10-05-evidence/N95-stock-colin-r3.result.json) | 1200 | 108616 | 595 | 0 | 263206654 |
| [N95-stock-colony-r1](f11-game-speed-2026-10-05-evidence/N95-stock-colony-r1.result.json) | 1200 | 58023 | 601 | 0 | 366364329 |
| [N95-stock-colony-r2](f11-game-speed-2026-10-05-evidence/N95-stock-colony-r2.result.json) | 1200 | 57290 | 601 | 0 | 366364329 |
| [N95-stock-colony-r3](f11-game-speed-2026-10-05-evidence/N95-stock-colony-r3.result.json) | 1200 | 57924 | 601 | 0 | 366364329 |
| [N95-stock-crash-r1](f11-game-speed-2026-10-05-evidence/N95-stock-crash-r1.result.json) | 1200 | 76309 | 601 | 0 | 478407220 |
| [N95-stock-crash-r2](f11-game-speed-2026-10-05-evidence/N95-stock-crash-r2.result.json) | 1200 | 75450 | 601 | 0 | 478407220 |
| [N95-stock-crash-r3](f11-game-speed-2026-10-05-evidence/N95-stock-crash-r3.result.json) | 1200 | 76178 | 601 | 0 | 478407220 |
| [N95-stock-gt-r1](f11-game-speed-2026-10-05-evidence/N95-stock-gt-r1.result.json) | 1200 | 65242 | 601 | 0 | 406756372 |
| [N95-stock-gt-r2](f11-game-speed-2026-10-05-evidence/N95-stock-gt-r2.result.json) | 1200 | 64568 | 601 | 0 | 406756372 |
| [N95-stock-gt-r3](f11-game-speed-2026-10-05-evidence/N95-stock-gt-r3.result.json) | 1200 | 65358 | 601 | 0 | 406756372 |
| [N95-stock-nfs-r1](f11-game-speed-2026-10-05-evidence/N95-stock-nfs-r1.result.json) | 1200 | 76728 | 590 | 0 | 519772571 |
| [N95-stock-nfs-r2](f11-game-speed-2026-10-05-evidence/N95-stock-nfs-r2.result.json) | 1200 | 76262 | 590 | 0 | 519772571 |
| [N95-stock-nfs-r3](f11-game-speed-2026-10-05-evidence/N95-stock-nfs-r3.result.json) | 1200 | 76714 | 590 | 0 | 519772571 |
| [N95-stock-rayman-r1](f11-game-speed-2026-10-05-evidence/N95-stock-rayman-r1.result.json) | 1200 | 50673 | 1200 | 0 | 498135871 |
| [N95-stock-rayman-r2](f11-game-speed-2026-10-05-evidence/N95-stock-rayman-r2.result.json) | 1200 | 50497 | 1200 | 0 | 498135871 |
| [N95-stock-rayman-r3](f11-game-speed-2026-10-05-evidence/N95-stock-rayman-r3.result.json) | 1200 | 51065 | 1200 | 0 | 498135871 |
| [N95-stock-rc-r1](f11-game-speed-2026-10-05-evidence/N95-stock-rc-r1.result.json) | 1200 | 68217 | 1200 | 0 | 12839268 |
| [N95-stock-rc-r2](f11-game-speed-2026-10-05-evidence/N95-stock-rc-r2.result.json) | 1200 | 68595 | 1200 | 0 | 12839268 |
| [N95-stock-rc-r3](f11-game-speed-2026-10-05-evidence/N95-stock-rc-r3.result.json) | 1200 | 68196 | 1200 | 0 | 12839268 |
| [N95-stock-trek-r1](f11-game-speed-2026-10-05-evidence/N95-stock-trek-r1.result.json) | 1200 | 47653 | 600 | 0 | 310075072 |
| [N95-stock-trek-r2](f11-game-speed-2026-10-05-evidence/N95-stock-trek-r2.result.json) | 1200 | 48003 | 600 | 0 | 310075072 |
| [N95-stock-trek-r3](f11-game-speed-2026-10-05-evidence/N95-stock-trek-r3.result.json) | 1200 | 47722 | 600 | 0 | 310075072 |
| [N95-stock-warzone-r1](f11-game-speed-2026-10-05-evidence/N95-stock-warzone-r1.result.json) | 1200 | 53940 | 400 | 0 | 414470047 |
| [N95-stock-warzone-r2](f11-game-speed-2026-10-05-evidence/N95-stock-warzone-r2.result.json) | 1200 | 54261 | 400 | 0 | 414470047 |
| [N95-stock-warzone-r3](f11-game-speed-2026-10-05-evidence/N95-stock-warzone-r3.result.json) | 1200 | 53867 | 400 | 0 | 414470047 |
| [N95-stock-wing-r1](f11-game-speed-2026-10-05-evidence/N95-stock-wing-r1.result.json) | 1200 | 45244 | 480 | 0 | 589288424 |
| [N95-stock-wing-r2](f11-game-speed-2026-10-05-evidence/N95-stock-wing-r2.result.json) | 1200 | 45306 | 480 | 0 | 589288424 |
| [N95-stock-wing-r3](f11-game-speed-2026-10-05-evidence/N95-stock-wing-r3.result.json) | 1200 | 45566 | 480 | 0 | 589288424 |
| [N95-stock-wipeout-r1](f11-game-speed-2026-10-05-evidence/N95-stock-wipeout-r1.result.json) | 1200 | 56751 | 600 | 0 | 450941663 |
| [N95-stock-wipeout-r2](f11-game-speed-2026-10-05-evidence/N95-stock-wipeout-r2.result.json) | 1200 | 57893 | 600 | 0 | 450941663 |
| [N95-stock-wipeout-r3](f11-game-speed-2026-10-05-evidence/N95-stock-wipeout-r3.result.json) | 1200 | 56895 | 600 | 0 | 450941663 |
