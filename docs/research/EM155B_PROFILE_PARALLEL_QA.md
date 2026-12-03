# EM155B — energy phase profile and parallel native QA
2026-12-03. Owner explicitly requires normal game speed (no artificial acceleration to obtain desired FPS/UPS) and parallel execution of independent tests. Factorio Headless 2.1.25 build 88022, Linux x64; 4 CPU quota, 4096 MiB RAM. No owner PC used. Main, published release and installed mod unchanged.
## Mandatory test method
- Real-time load/performance and profiling: game.speed=1, actual headless server with --threads 1, no --benchmark or speed multiplication to claim FPS/UPS. Separate performance runs, no competing QA processes. Headless measures simulation UPS, not rendered FPS. Do not equate uncapped functional-test throughput with actual game UPS. Old archived shuttle benchmark save used game.speed=64; diagnostic speed assertion rejected it before measurement. New fixture explicitly sets game.speed=1, no other speed writes. Profiling builds assert speed 1 each on_tick; plain run logs speed every 120 ticks. Preserve physical energy/accounting, contact and technical audit deadlines.
- Functional QA: separate native --test-scenario processes with independent writable config, mods/settings, logs and saves, shared immutable engine and game payload. No speed multiplier on active fixture paths; test mode executes logical ticks without real-time pacing and timings here are not UPS metrics. Calibration before admission, conservative 700 MiB worker budget, 768 MiB reserve, max 3 workers in present cgroup; recompute for other workloads. Explicit test completion and exit0 required.
## Sequential EM152 profiling
Exact frozen EM152 508-file manifest SHA256 checked against the library archive. Not the published v0.2.7 runtime. Fresh 50 shuttles /100 electric locos, auto departure at t120, normal-speed localhost headless server. Three separate runs: plain runtime, function timer instrumentation, selected property read counters. All reached t720, 50/50 moving at t240..720 (all five 120-tick samples), same seven ledger/load samples t0..720 across variants, same paid 783333333.333499074 J and stored 806222517.766304493 J at t720. Instrumentation has no gameplay intent; sampled equality only, not full-state checksum.
Measured plain t240..720: 480 ticks /20.867 s = 23.0028 UPS (43.4729 ms/tick); timer 22.4173 UPS, counter 23.5710 UPS. Host variation, not improvement claims. No graphical FPS. Normal speed confirmed. 
46 sampled ticks per diagnostic (36 non-audit, 9 ticks divisible by60 except600, one t600); inclusive function timers contain nested calls, never add them as independent phase cost. Mean normal ticks:
|Top-level phase|ms|t600 ms|
|---|---:|---:|
|power_bridge_058.on_tick|18.121|50.001|
|traction_paid_065.on_tick|18.382|10.897|
|brake_recovery_091.begin|4.303|1.841|
|brake_recovery_091.settle|0.951|3.647|
|brake_recovery_091.finish|5.556|7.720|
|pantograph_visual_049.sync|3.775|2.892|
|technical_network_046.on_tick|0.003|164.869|
|catenary_art_030.on_tick|0.003|16.773|
Measured top-level phase sum ordinary 52.758 ms, energy phases 47.313 ms (89.68%). Timers sampled independently and inclusive overhead; not the same quantity as plain whole update. On t600 the technical audit dominates; retain original 60/600 deadlines, no partial/delayed coverage unless demonstrated equivalent.
Nested inclusive normal ms: fair_charge 11.201; network_for_contact 8.476 across parents; terminal.prepare 6.360; traction.requests 5.412; terminal.authorized 4.164; regen.inspect 4.182; contact_at 3.960; dispatch.plan 3.825; next_charge 3.503. 
Count-only diagnostic sampled selected syntactic property reads in eight energy modules (not complete native API instrumentation; some names may be Lua table fields, not every read site captured, no write timing). Ordinary mean total 18693.06; force 4501.39, electric_network_id 3945.83, surface 3602.78, train 3352.78, energy 752.78. line_terminal_094 force1913.89/network1525/surface1525, onboard_storage_089 train1836.11, traction force1359.72/train1283.33/network1254.17. t600 total21925. Numbers count instrumented reads, not proof all redundant.
## Parallel functional QA 
Reconstructed original v0.2.7 payload from verified EM152 and five exact original Git blobs (control, power_019, line_terminal_094, traction_paid_065, onboard_storage_089); 508 file SHA256 manifest fingerprint matches original owner manifest (FNV-1a64 98ebd7f609896372 of sorted path/tab/SHA256/newline), not byte-identical release ZIP. First calibrated EM152 exchange 242.3 MiB; available3187MiB, 3 workers admitted, peak combined child RSS749.65MiB, cgroup peak1537.82MiB. No new OOM events. All processes finished. Same archived fixture args/settings:
|Case|EM152|Original 0.2.7|
|---|---|---|
|Multi train energy exchange|PASS541|PASS541|
|Same terminal|PASS541|PASS541|
|Outage and autonomous movement|PASS1441|PASS1441|
|Couple/deletion|PASS962|PASS962|
|Paid restored span|PASS1211|FAIL601|
|Warm negative/silent repair|PASS2406|PASS2406|
|Foreign cross-switch|PASS366|PASS366|
|Wagon charge priority|PASS2401|PASS2401|
15 explicit passes out of16, EM152 8/8; original7/8. Original paid fixture failure `__level__/control.lua:67: restored geometry or duplicates`, tick601; reproduces known repair problem, does not imply a new defect or complete regression. Historical EM148 pass and remaining failures still retained. No full release certification.
## Decision and next step
Profile points to bridge/paid/terminal authorization and contact requests, with independent technical audit spike. Continue on stable 2.1.25, preserve safety. First compare exact public phase profile to EM152 sequentially at speed1; then test narrowly scoped read-only reuse of identity/geometry within one phase; never reuse live network permission after topology or energy mutations. Prior EM150A/B changes already in EM152, EM154C and EM155A not adopted; avoid repeating failed experiments. No new production optimization implemented; instrumentation diagnostic-only. For next candidate run parallel functional checks then independent speed1 performance tests, verify energy/repair/deletion, no claim of 60 UPS until measured. Archive evidence: /Factorio Electrified Mainline/Archive/QA/EM155B_PROFILE_PARALLEL_QA.zip, 644957 bytes, SHA256 e50f1462eeda910d1c1d28ab6abda13c69fa67a5e878fdf1c29e641b59f9c9de, 312 entries CRC PASS, scripts/logs/counters/manifest/configs. Reproduction requires separately archived engine and EM152/EM154 packages and adapted paths. No owner PC/main/runtime/release changes.
