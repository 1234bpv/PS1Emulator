# Executor sessions

Role, area and session identifier for repeated briefs. Losing a session does
not stop the work: the reports are in `plans/reports/`.

## Cycle 2026-10-01

| Role | Executor | Area | Identifier |
|---|---|---|---|
| reviewer | Claude Sonnet | shell: app/stage1/snd/pmu/i18n | aeb0e0e998fe66562 |
| reviewer | Claude Sonnet | output, archives, our changes in the fork | aa1110a18d38ac175 |
| researcher | Claude Sonnet | ARM and DSP C55x acceleration | af53cfb20510406c1 |
| researcher | Gemini 3.8 Flash (agy) | menu inventory | see `plans/reports/menu-inventory-2026-10-01.raw.json` |
| programmer | Claude Sonnet | shell fixes (S-*) | a5d5be61af3e02390 |
| programmer | Claude Sonnet | fixes of import, output, core (V-*, C-*) | aa0cd6779f568b358 |
| reviewer | Gemini 3.8 Flash (agy) | check of the fixes of cycle 2026-10-01 | ec76cf57-9bb0-4393-b8b6-c3d204b05759 |
| programmer | Claude Sonnet | menu: accordion, help, first launch, warnings (branch feat/menu-accordion) | aa7216ab2c5f22a6a |
| programmer | Claude Sonnet | stages 0–1 of the acceleration plan: instrument and box scaling (vout, stage1, run.ps1) | a54e3ceec01be2d66 |
| programmer | Claude Sonnet | stage 2: WSOLA core on smlad (snd_symbian.cpp) | a3e06c445fd5d6a88 |
| DSP D0–D2 | Codex, GPT 6.1 Sol | folder `TMS320C55x test`, brief `work/CODEX_TASK_2026-10-01.md`, E90 only | 01a0f8bc-b1b0-77a1-8d92-45a5a49ed009 |
| tester (Sonnet) | equivalence of the ADPCM decoder, plans/bench/adpcm-equiv | a2314f7f8216453fb |
| programmer (Sonnet) | stage 2: profiling bench build (PC sampling, D1, D2, PMU) | a6f42de7c8b99f52c |

## 2026-10-02, stage 5

- programmer MDEC (Sonnet): ac349c1a51a3fb9ae, area libpcsxcore/mdec.c, own files plans/bench/mdec-prog, report plans/reports/perf05-mdec-2026-10-02.md
- tester MDEC (Sonnet): a61f9f19a11d92bdf, plans/bench/mdec-equiv (does not read mdec-prog)
- analyst programmer A3 (Sonnet): a8ec8f024e971111b, gpu_unai poly_4bp_*; the first turn is analysis and a draft in plans/bench/a3-prog only, report plans/reports/perf05-a3-analysis-2026-10-02.md; permission for the tree and the phone is given by a separate message after MDEC
- programmer D2 (Sonnet): ac50e27a4f970aa5b, cost of recompilation in new_dynarec (the slen and pass counters under PS1_STAGE2_PROFILE), report plans/reports/perf06-d2-2026-10-02.md
- a8ec8f024e971111b (A3) closed after the fourth turn (comparison of the core's compilers)
- programmer, icon (Sonnet): a2ea56b17a3ffe972, application icon and caption modelled on SymbianOverclock (mkicon.js, icons.mk, LOCALISABLE_APP_INFO), report plans/reports/icon-2026-10-02.md

## 2026-10-18, preparing the phones for video 2 (`plans/video2-measurements-2026-10-18.md`)

- tester (Haiku, xhigh), C5 over Bluetooth COM12: 1.4, state and measurements of FF7, then Tekken and T2: a4da2ac9d0ee7616e
- tester (Haiku, xhigh), N95 over Wi-Fi: slot 5, state and measurements of Tekken, then FF7 and T2: ad5640959bcc27400
- programmer (Haiku, xhigh), publication/edit: cutting the paragraph s6:5 from video 1, subtitles in 34 languages: a96846f6224099e01
- tester (Haiku, xhigh), E90 over Wi-Fi 192.168.3.21: T4, m104 and stock, if safe: a7941574073c1af6c

## 2026-10-19, after Pavlo logged back into Claude Code (the sessions of 18.10 were lost)

- E90, finish Tekken (tester): a2d72999cba11d396
- C5, finish T2 and FF7 (tester): a733a8a7fac433b1f
- N95, monitoring of `run-stage3.ps1` and its completion (tester): aed24e8071d1f80cd
- reviewer (Codex gpt-6.1-sol, read-only), script and posts of video 2 after the measurements of 2026-10-19: 01a15424-2c36-78e2-86e4-7668ceaf6b6b (continuing a session for a role without write access is forbidden); 3 blocking findings, 3 should-fix, 1 minor, all incorporated by the orchestrator
- N95, repeat of FF7 at stock clock (the same session aed24e8071d1f80cd, resumed at 22:11 after a false refusal of the size check in `rep-put-ff7.ps1`)
- E90, restoring `ps1_settings.txt` from `backup` and removing `bench.sav`, which the session created (tester): a0e3ab1ee861a3a64
- tester ac91b3cb2ba32c223 — C5: state of Doom E1M1 and the F11 triple (2026-10-19 23:55), folder runs/2026-10-18_video2-c5/doom/
