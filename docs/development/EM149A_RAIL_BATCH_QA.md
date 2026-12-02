# EM149A — пакетное обновление рельсов (targeted native PASS, research candidate)

Base EM148 48d66590a3a44c87464d4e6d26f760609f63e4b9; exact restored payload 89ffd35938a857cca67217a09cd6012709b73ed64173feba7e66017e799fea7a. Linux Factorio 2.1.25 build 88022. Code commit 98107f399c4edfeb96f375774aec9a2c1580c9fc, power_019.lua blob 24ea385941266e4d895c21b6bd652fbc701b15d6. Only one of 508 files changed vs EM148; 428 PNG and 4 OGG untouched. collect_refresh / apply_refresh deduplicate native nodes and feeder neighbourhood, build_edges once per rail queue batch. Immediate mast events, planner axis056, EM148 inventory, 60/600 audit, technical and energy phases unchanged. No new storage or persistent permission. Exact manifest updated. Code-only ZIP SHA256 dba00d8fbcc38ca08dc85bb6e6214299650891b70d0e5dbadc2743b3c93cdfcf, payload 4004ce90c853e735fa596c2b56262fb36225c5ce7c98fa2858e7a9985cb9f85e.

## Native results

F01/F02, paid, broken/repaired disk load: 5/5 each base and candidate; extra full candidate ZIP paid PASS. Span_J=1000000, paid_J=3766666.666667, max balance error 0.000000536 J, 7 anchors/54 sprites, station x=-40. Foreign wire rejection verified in visual scenario. 18 mass runs all pass actual isolation, cut, restoration counts and untouched second surface. First server creation error (missing saves directory) fixed before timed runs; retained log.

## Mass benchmark: 12 uninstrumented + 6 instrumented runs

Same save per scale, A/B/B/A, 120 ticks, cut at120 and restore180, queue at121/181. Worst wholeUpdate across two runs, calls from separate instrumented copies, no simultaneous QA.

| Rails | calls per queue A/B | max full tick ms A/B | mean script ms A/B |
|---:|---:|---:|---:|
|10|7/1|31.557/8.391|0.628/0.233|
|100|16/1|157.903/24.818|2.223/0.458|
|1000|106/1|7215.916/190.325|66.505/3.297|

## Steady workload

16 A/B/B/A processes, exact EM148 saves, 600 ticks including first tick and one audit, means full tick:
1 idle 0.792/0.852; moving 1.608/1.625; 10 idle 3.989/4.364; moving 10.446/10.151 ms. Excluding first tick: 0.784/0.845; 1.602/1.618; 3.932/4.305; 10.390/10.093. Above budget counts over 1200 ticks per variant: 0/2, 0/0, 5/8, 61/35. Mixed timing variance, no general UPS improvement claim. 50/100 not repeated. Synthetic stand, not owner map.

## Next and limitations

EM149A is a verified rail-batching experiment, not completed EM149, not release or production acceptance. Next EM149B: independent surface/force partitioning and synchronous mast/ghost edit workload; preserve deadlines and test native geometry/forks. Complete EM148 regression, robot/Undo, multiplayer, owner map, Windows, large steady tests still pending for this candidate; no CI run. No main/install/release changes. Evidence in Library /Factorio Electrified Mainline/Archive/QA/EM149A_QA_EVIDENCE.zip (SHA256 1303319ec157e4feec8ee1f666e3cbed6758b857ec5c16e24970ea743ec9d028). Includes source diff, fixtures, raw logs, mass saves, manifests, summary and replay scripts. No promotion or version bump. 
