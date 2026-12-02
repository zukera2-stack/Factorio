# EM154 — анализ энергетического цикла, начало исследования

2026-12-02. Владелец одобрил начало оптимизации/анализ. База integration/em152-stabilization-0.2.7, runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, 508-file tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. Read architecture contract, EM153 profile, current traction065, bridge058, term094, storage089, pantograph049, art030, dispatch059. Do not change main/installed runtime or energy contract. EM151 rejected experiments excluded.

## Native read audit
Windows Factorio 2.1.25 build88022, isolated %LOCALAPPDATA%/Factorio-EM154-ReadAudit copied exact live 50-shuttle profile, same scenario/settings. Only diagnostic control.lua wrappers added to count art030.contact_at and onboard089.want and tag requests, prepare, paid, regen_finish, visual. No cached return value used. Contact key exact formatted x/y 17 significant digits + surface/force; want key unit_number. Compare repeated observations only within same tagged phase and tick; false means absent contact. Samples 240..710 every10 (48, including periodic audits). Ran720 ticks without finish_test, no execution error. Six sampled moving/paid records t0..600 equal live GUI, t600 paid708333333.33341J; no full checksum claim. Raw audit.stdout.log/stderr.log and instrumented control.lua on owner PC. Live last observed t17640 moving50 paid16368333333.449J; no modification to it.

|Phase|Read|Calls|Repeated|Changed repeat|
|---|---|---:|---:|---:|
|requests|contact|3750|700|0|
|terminal_prepare|contact|4600|0|0|
|paid|contact|3750|700|0|
|regen_finish|contact|700|0|0|
|visual|contact|4600|0|0|
|requests|want|2500|0|0|
|paid|want|4800|2300|0|
Totals contact17400 / repeated1400, want7300 / repeated2300. Sampled mean362.5 and152.083 per tick. Not every tick, no motor wagons or battery wagons here; these are function counts, not exact API cost. Intra-phase identical observations do not imply mutation safety. In particular paid.want after actual charge must be fresh. No optimization tested yet.

## Analysis and safe experiment order
EM153 ordinary sampled phase mean bridge19.7416, paid19.3208, begin/settle/finish13.4087ms total; 86.55% of60.623ms measured phases. requests7.6151ms, terminal_prepare7.1345, charge_plan4.0573, station validation3.3387; dispatch median .2030ms vs mean3.1584, noisy. Pure dispatcher not first target. Full audit312.55ms technical on t600 is separate. Current code already has per-phase donor index, eligible contact cache for helper+owner, EM150B lowest eligible physical store selection. Do not reimplement.

1. EM154A research: split contact geometry observation from electrical authorization. First test requests-only reuse of identical geometry per locomotive within read-only interval, keeping distinct train_state(for_charge) policy and fresh anchor force/surface/native network checks; validate render object still valid/visible and dirty status; preserve nil semantics and original call order. No permission cache. If exact validation no cheaper, reject. Do not share across bridge, art, helper, terminal creation, sink mutation.
2. EM154B research: regeneration offer selection scans sorted terminal IDs for each braking consist; worst-case nested train x terminal scans. Evaluate phase-local candidate index by live force/surface/network and ascending mast ID with original authorization on eligible rows, exact fallback on mutations, preserve first match/early reject semantics; no persistent index. Verify positive and negative candidate coverage and actual pending settlement. Measure on synchronized braking, mixed networks and real regen. terminal_prepare remains separate live authorization, creates ports/wires, cannot reuse stale pre-creation permission.
3. EM154C research: reduce repeated consist/station/native prototype metadata reads within proven immutable scopes; preserve begin/finish live identity, speed, weight, brake and reserve observation across helper and paid changes. Charge plan/credit/post-credit want must reflect actual remaining J, no memo across charge/discharge. Consider distinct pure selection and mutation-aware refresh, not whole-tick cache.
4. Gate: exact baseline/candidate/oracle; 1/10/50/100 idle and moving, repeated600+ tick cycles, ABBA same saves, closed J, paid native movement, regen one/two receivers, full storage/priority, split/join/delete, late silent repair, foreign wire and terminal pending/reload. Check median/mean/p95/p99/max and phase costs. No full performance claim based on counts or instrumented timings.

Status analysis complete, no adopted runtime change; next EM154A narrow experiment. Main/install/release unchanged.
