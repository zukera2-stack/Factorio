# EM155 — Linux native same-save EM154C retest
2026-12-03. Owner supplied Linux Headless archive; no owner PC used. Engine Factorio 2.1.25 build 88022 linux64 headless, archive SHA256 78da2f5aa99e9e0af7586d6bf82c04aae91165d53036720dabb26e855688f3ae, successful extraction/version command and eight completed native benchmark processes. Effective cgroup CPU quota 4, RAM 4 GiB. Sequential runs with --threads 1; no other QA processes intentionally run concurrently.
## Inputs
- Exact EM152 ZIP from Library SHA256 b936b4d6be41b4bce0e3c211a492339235715fb8ec88ab7b15938053bc3f6115, 508 files, not the published v0.2.7 payload.
- EM154 evidence ZIP SHA256 4532fb83e21e0e4d89804c78e5139d54e7741d2673e380db1d5dd84f97431640; extracted original benchmark mods and saves. EM154C variant only replaces scripts/onboard_storage_089.lua; exact base file equal to archived base; changed file SHA256 f4802a0eec7b3d1db573fa0b2dc4e36af7db6a3ac6c141455083e9b78c20fa2d. No other changes.
- 10 moving save SHA256 607309fc85ecacffe779ba95dac56d6bc3d534081feddf0b909c7d665bb8bbf8; 50 moving save SHA256 f938bc4b716cb4ed8282a44e7d810f46e66e623ad1b65fe23b48e4e8dc51e724.
- Same save and QA fixture per ABBA quartet, separate write dirs, --benchmark-ticks 600 --benchmark-runs 1 --benchmark-verbose all. 600 ticks each, first tick included; 4800 ticks total. Native wholeUpdate includes engine/QA, scriptUpdate includes QA. This is controlled same-save retest, not the full planned long 3600+ matrix; host noise not eliminated.
## Results
Per-run mean wholeUpdate ms: 10 moving A1 5.952476 B1 6.540053 B2 5.930880 A2 6.410762; 50 moving A1 41.251624 B1 40.196290 B2 42.672800 A2 40.760153.
Pooled nearest-rank percentiles and means, 1200 ticks per variant/size:
|N|variant|whole mean|script mean|P95 whole|P99 whole|max whole|ticks >16.667ms|effective uncapped UPS|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|10|base|6.181619|5.730397|10.442485|13.164171|38.400011|7|161.77|
|10|C|6.235466|5.799895|10.724599|13.748379|42.453463|8|160.37|
|50|base|41.005889|38.306147|78.893177|94.238418|297.526092|1178|24.39|
|50|C|41.434545|38.684717|82.845846|97.340185|254.412646|1181|24.13|

WholeUpdate means +0.87% / +1.05% at 10/50 (slightly worse); run-to-run variance overlaps; reduced max50 does not establish improved distribution. 10 final checksums all 4251586073, 50 all 3246602904; expected motion present in each run, no fatal error, all 600 rows/run. No new explicit functional pass, full ledger, save/reload/migration, multiplayer or full 1/10/50/100 idle/moving matrix. Headless throughput not actual owner GUI UPS.
Decision: prior observed EM154C gain not reproduced; retain EM152 experimental baseline, do not adopt C, no release modifications. This does not reject the entire phase-local dispatcher direction. Next: exact published-release phase profile, identify dominant repeated native API calls and isolate new hypotheses before editing; longer ABBA only for promising candidates. Native engine transfer blocker for current conversation resolved.
Evidence: Library /Factorio Electrified Mainline/Archive/QA/EM155_NATIVE_ABBA_QA.zip, 1986250 bytes, SHA256 701d8137bedbeabead9847a213ce24f602d79d4bd1f09a7d64573a89cbe66cd0. Includes 8 raw logs/results/configs, both benchmark saves, two source files, runner and pooled summary. Original EM154 archive required by runner and engine/base ZIP separately. No owner PC, main, release, or production runtime changes.
