# EM152 — Windows owner-map smoke QA

2026-12-02. Owner authorized launch and testing. Factorio Space Age Windows 2.1.25 build 88022. Separate profile `%LOCALAPPDATA%/Factorio-EM152-QA`; original mod, settings and original save not edited. Exact 508-file candidate tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. Original local installed tree d601301c6bc71bc15f83dd1826e806e3f3a5493654e4f9b1347b8eee4d05e2bd, verified 508 files. Input owner autosave2 copy SHA256 8745583755192cc76096a3d5296140399cb36dca53ec54fe560cede938c5510c. Source file unchanged at post-launch check. GUI process responsive, actual map loaded and log advanced to t110123 without fatal exit. Engine printed existing enemy collision-mask warnings on internal lab surfaces. Recurring EM069 BUFFER STOP reject:auto-idle log observed; not treated as verified fault or resolved. Visual inspection not completed: safe activation/foreground check failed, no input sent to other window.

Two separate native Windows benchmark processes (candidate first then original), same original save, settings and DLC, --threads 1, 1800 ticks each, additional identical read-only em152-map-qa_0.0.1 probe logs at 120-tick intervals and final tick. No mutation of entities, schedule, charge or settings by probe. Live GUI/other desktop work concurrently active; timing diagnostic only, NOT isolated ABBA. Both complete; native checksum 2395320112. All 16 sampled train position/speed/state/consist and topology records match exactly, all 15 logged energy ledger fields match exactly between original and candidate. On Nauvis 92 HSR, 5 masts, 5 anchors, all anchors in native network90, one automatic 5-carriage train. t90001 to91800, paid delta 19573183.943645507J, motor paid subset 7589850.61031384J. Native paid ledger equal to paid at all samples; bus discrepancy max 0.0000007003545761108398J; storage accounting discrepancy max 0.00000004470348358154297J. No full source-to-load closed balance attempted on owner map; no new braking/regen recovery observed in sampled run. No destruction/rebuild/Undo/Redo induced on owner map, no MP or full GUI acceptance.

|Metric (ms)|Original|EM152|
|---|---:|---:|
|Whole mean|2.6065|2.3876|
|Whole p95|4.5801|3.9972|
|Whole p99|16.8449|14.0314|
|Whole max|78.0348|52.1981|
|Whole >16.67ms|19/1800|17/1800|
|Script mean (incl probe)|1.9143|1.7134|
|Script p99|16.1678|13.1847|
|Script max|77.4029|51.7010|

Native logs and probe source on owner PC under isolated profile native-check and native-public (stdout.log/stderr.log and mods/em152-map-qa_0.0.1). No copy of private save uploaded to repo. GUI remains open for owner observation. Smoke PASS for tested steady automatic movement and paid ledgers, not release certification. Main/release/installed original runtime unchanged. CI and remaining EM152 gates pending.
