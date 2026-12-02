# EM151A — cascade geometry preparation (REJECTED for insufficient performance)

Base EM150B runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, exact 508-file tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. Factorio Headless Linux 2.1.25 build88022. Experimental one-file candidate technical_network_046.lua blob f860c26a73fd8ab7a4555e6aa4365dc0faa85fd1, tree 8c9efaa3afa79f4a831f8b75d603222204d92ea677a4b7d13d0b42a4b5442c62. NOT promoted into runtime; this branch preserves exact EM150B. Owner suggested cascade, authorized research. Working analogue original candidates_for; same geometry and sorted pairs. Two passes at 32 masts/tick, final sort, validate all fresh eligible live nodes/name/position/force/surface/rail_id/count on audit tick; synchronous fallback if incomplete or changed. Mark dirty invalidates speculation. Local pure geometry only, discarded on reload; no native paths/connectors/permission cached. All attachment/native path and negative-path selection, watches, copper audit, connect, 60/600 and energy phases unchanged. Snapshot and sort remain synchronous, quota is mast visits not hard CPU limit. No new API or storage schema.

## Native results

19/19 candidate and 19/19 oracle =38/38; 13 full array comparisons 157 candidate pairs, exact a/b/d/order. F01 t601 2 anchors common net3, F02 t601 18 sprites, mixed t310 18/18. Recovered-span paid1MJ, total paid3766666.666667J, closed error .000000536J, 54 sprites/7 anchors, station x=-40. Disk broken/repaired reload, four foreign-wire variants, onboard empty/priority/cap/outage/couple, grid exchange/lifecycle passed. Physical rail ring, fork and long continuous route NOT RUN after negative performance decision. Not full regression, no new moving benchmarks, MP/GUI/owner save/robot/Undo not tested.

## 12 same-save A/B/B/A stationary benchmark runs

Each quartet same exact EM148 save, sequential no concurrent QA. Physically separate corridors 128 tiles long, 40 apart (not independent geometric potential components). Ticks per run 10 trains1200, 50/100600, full audit cycles included. WholeUpdate ms includes engine/mod/QA, first tick included. Pooled nearest-rank percentiles, A/B.

| N | mean | p95 | p99 | max | >16.67ms | checksum |
|---:|---|---|---|---|---|---|
|10|3.935/4.200|7.713/8.340|11.601/12.923|71.202/55.130|9/12 of2400|1258704238|
|50|19.953/20.922|45.798/48.183|64.966/70.423|307.962/323.458|401/436 of1200|3717789657|
|100|48.288/52.074|122.493/146.414|176.204/213.793|844.623/712.420|1200/1200 of1200|1994887389|

All final native checksums equal in each quartet. Host variance noticeable, 100 candidate means48.195/55.953; max712.420 is first tick, recurrent audit651.804/660.718; baseline recurring peaks844.623/742.547. Mean and p99 worse in all workloads. Do not claim causal worsening of unchanged phases or stable speedup.

## Separate native profile, 50 idle at t1800

Initial QA logger tostring(profiler) printed [LuaProfiler] only; corrected localized log as in EM150, retained initial logs. Actual subphase durations one diagnostic pair A/B ms: parent/anchor3.294/3.568, geometry23.948/0.358, partitions1.209/.937, attachments2.612/2.651, native paths144.931/175.065, collect dependencies1.538/1.729, watches8.687/9.487, copper audit22.180/13.588, connect6.453/3.547, components3.968/.448. Instrumented measurement not UPS. Large variance of unchanged phases; native paths remain main measured cost. Geometry work successfully moved, but not enough.

## Decision / next

Reject candidate as performance optimization; retain EM150B. No game files/manifest/version/main/install/release changes. No CI or new package. Preserve negative experiment, not evidence that all cascades fail. Next proposed EM151B: research read-only cascading full path preparation with complete exact native input certificate (including absent neighbours and negative paths), fresh synchronous validation barrier and exact fallback, compare full independent oracle at deadline. Never authorize from stale plan or reduce 60/600 deadlines, do not revive EM146 rolling. If live validation no cheaper, reject. Research-only design, not proven or adopted.

Evidence Library /Factorio Electrified Mainline/Archive/QA/EM151A_CASCADE_EXPERIMENT.zip SHA256 851a835b646f424bd05afdf412f3dd45201d9138f9ae9a5734b9771d79d5d5af, 6169380 bytes, CRC verified; source diff, test scenarios, logs, 3 benchmark saves and 2 recovery saves, profiling copies, replay scripts (adapt /tmp paths), report. Archive NOT installable mod.
