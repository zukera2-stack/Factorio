# EM151B — проверка сохранённых цепочек ВСМ (исследование, не принят)

Base EM150B runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, exact 508-file tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. Factorio Headless Linux 2.1.25 build88022, 4 CPU quota/4 GiB, --threads 1. Research: [EM151B](../research/em151b-path-certificate.md). Three variants each change only power_019.lua and technical_network_046.lua, other 506 exact. Trees: candidate cab1208ca504dcf052cb34d829be7a7f60d3bceecfb240158378d4c704da9b2f; compact f73d63e8e78b5e3d6d8431ef8b8238d0dd18e764f4dee3096dffcb52d6b631ca; lean 42ac3740c3f0c7f4def1372b90644a6747fcda2ce42457544bd79a2246abc487. Detailed capture, compact sparse six-slot records, and lean also reuse unchanged complete geometric partitions. Validate exact live node set, attachment, rail metadata, segment lists and observed neighbor slots including absent results; original full search fallback. Dirty sync invalidates. Certificate is not energy permission. Unchanged 60/600 audit, actual wire checks, energy phases. Experimental optional storage, not full migration certification.

## Native QA
123/123 test processes: 19 each across six candidate/oracle copies (114), seven new warm-negative tests incl EM150B, two reloads of new lean checkpoint. F01/F02, mixed recovery, paid motion, finite closed-J, regen, cap, priority, outage, empty, split/join/delete, four foreign-wire variants, old broken/repaired reload. New scenario masts 38 tiles apart, zero visual contact sprites; negative t601/1201, same-count silent repair t1799 restores native common network t1801, destruction t2000 splits t2003, repair2399 restores2401. New server checkpoint t1201 after accepted negative certificate, CRC PASS, SHA256 18c37e24ba52a3f32a8dbfdf9d1ce6871d5974c4300dc7aa77500f163399ab55. Independent lean and lean-oracle reload PASS including later changes, not separate proof of successful reuse on reload or MP clients. 32 independent full-plan comparisons per oracle copy, 285 selected edge comparisons each (855 total), exact dependency sets equal, observed slot totals3514/3426/3426. Not exhaustive.

## Performance
24 isolated ABBA processes, same save per quartet, 10 idle1200 ticks or50 idle600 ticks per run, pooled nearest rank. WholeUpdate ms includes QA, first tick included. Each row pair has its own A; do not compare across series as paired. All final checksums equal (10:1258704238,50:3717789657). Variability observed.

| Variant | N | mean A/B | p95 A/B | p99 A/B | max A/B | >16.67 A/B |
|---|---:|---|---|---|---|---|
|detailed|10|3.077/3.366|6.020/9.583|9.158/13.612|65.329/28.912|11/12 of2400|
|detailed|50|18.231/22.562|49.505/88.131|63.737/129.268|243.488/297.937|310/274 of1200|
|compact|10|3.200/3.211|6.646/7.232|10.497/14.619|72.174/30.457|11/17 of2400|
|compact|50|18.248/19.264|51.006/62.903|64.446/81.973|228.739/178.995|281/315 of1200|
|lean|10|3.014/3.512|5.922/8.756|8.581/12.792|52.619/67.797|9/11 of2400|
|lean|50|20.462/20.570|57.638/67.376|80.251/91.797|288.694/284.370|342/348 of1200|

Three separate profile processes, 50 idle1000 ticks, t1800/2400 native_paths original158.269/118.342ms; detailed valid certificate validation175.955/51.413, paths .288/.342; compact valid validation35.950/37.977, paths .370/.359. Repeated search bypass verified. GC mean compact50 .937→1.130ms, lean50 1.068→1.247ms; association only, cause not isolated. Native profile not benchmark.

## Decision
Reject all three for insufficient performance. Compact improves sampled max but worsens p99 and50 mean+5.6%; lean not better. Retain exact EM150B runtime, no manifest/version/game file changes. No CI, no new package/install/main/release. 100, moving, ring/fork/long route, owner map, robots/Undo, MP/GUI, full regression not run. Next hypothesis: native segment/event index and compact exact live input validation with much less persistent allocation, measure before implementing. Do not waive deadlines or use inventory count alone, stale path permission or rejected rolling audit.

Evidence Library /Factorio Electrified Mainline/Archive/QA/EM151B_PATH_CERTIFICATE_EXPERIMENT.zip, SHA256 57c79209900384314ec32b9be584666b4a4c0d1334e603f22ad78a4bce1a933d, 7827966 bytes, 276 entries CRC PASS. Full local report, summary, code/diffs, raw logs, saves, fixtures, runners (/tmp paths adapt). Not installable mod. Streaming exec unavailable, ordinary calls and process completion verification used.
