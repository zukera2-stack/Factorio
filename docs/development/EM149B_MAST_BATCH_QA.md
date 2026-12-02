# EM149B — mast batching and local ghost preview (experimental targeted native PASS)

Base EM149A 514e7e71c0e0e13e304c291d7bb28fd23ad672fa, exact payload 4004ce90c853e735fa596c2b56262fb36225c5ce7c98fa2858e7a9985cb9f85e. Factorio Headless 2.1.25 build88022 Linux. First experiment scoped the real graph to surface/force; REJECTED: silent repair t300 + unrelated mast build t301, t310 native copper restored in both but visual sprites 18/9, t601 18/18. Ordinary 12 mass runs passed but mixed test failed. Preserve rejected diff/logs.

Final experiment runtime 6fd7385006263171124a1ce06e1cc7c827bb4fb2, power_019.lua blob 22e5737a6d0eb18626e84e09349bfb98b17307f8. One Lua file changed vs EM149A, other 507 exact. Retain full live plan, immediate node/arm events, persistent pending visual plan flushed before technical phase and on explicit graph/status reads. Additive storage v5->6, older v4 inventory init retained. Only ghost preview input scoped to surface/force; full returned nodes retained. Unchanged electrical/energy phases, native audit cadence 60/600, balance, assets. No persistent permission.

## Native results

Final candidate and base 6/6 targeted cases each: mixed t310 18/18, F01/F02 incl foreign wire, paid, separate broken/repaired disk load. Rejected candidate 5/6. Paid 1,000,000 J on restored span, total paid 3,766,666.666667 J, max closed-J error 0.000000536 J, 7 anchors/54 sprites, arrival x=-40. Full ZIP paid PASS independently.

Final group mass: 8 uninstrumented ABBA + 2 diagnostic runs PASS, 10/30 ghosts, construction/removal, two surfaces, distinct forces, native network isolation. Full-vs-local preview incident-edge oracle 30/30 PASS (straight fixture only). New v6-built disk checkpoint t160 loaded and subsequent removal PASS; not proof of serializing dirty flag mid-callback. Rail mass1000 from EM149A four ABBA PASS, mean wholeUpdate 4.145/3.849 ms, max 156.451/165.672 ms.

## Same-save benchmarks

120 ticks per process, isolated sequential, identical save per scale, includes ghost/build/removal events. WholeUpdate includes engine, mod and QA. Worst max over two processes each, averages across both; calls/node counts separate instrumented copies.

| Masts | Build plan calls A/B | Preview input nodes A/B | Mean whole ms A/B | Max whole ms A/B |
|---:|---:|---:|---:|---:|
|10|10/1|1340/120|22.312/4.179|910.656/138.719|
|30|30/1|5220/960|104.909/12.061|4521.850/814.381|

At 30 masts actual build peak 4052.220/239.390 ms, removal 4521.850/234.000; final max is ghost creation. Not a general UPS claim.

Steady 10 trains: 8 ABBA, 600 ticks, same save per mode, mean idle 4.139/4.198, moving 11.191/11.112 ms. Excluding first tick idle 4.070/4.137, moving 11.125/11.045. Max idle 48.804/49.773, moving 85.410/94.411; >16.67 ms counts across 1200 ticks per variant idle 6/5, moving 103/95. Mixed small differences, no stable ordinary UPS gain; 50/100 not repeated.

## Package and decision

508/508 ZIP file hashes and CRC PASS. Code-only ZIP 111188917 bytes, SHA256 47421373723c5aa05019a98b8c9cdc89832ac08b92539010b0ae9b6091ae98ad, payload tree 717b32058ad723c21606957b240fb65f432cef44f8e2719ec83cb65509f2bac5. Exact manifest updated. Evidence Library /Factorio Electrified Mainline/Archive/QA/EM149B_QA_EVIDENCE.zip, SHA256 833c198f75c8583a267aa11b106658ed9449a1193c92e98ec2c0b8e9b52bea47. Logs, both diffs, source, fixtures, saves and replay scripts preserved. Recommend final variant as experimental working candidate for EM150, after targeted review. Full EM148/EM094 regression, curve/fork preview, robots/Undo/Redo, MP, GUI, owner save and 50/100 steady tests still pending; CI not run. No main/install/release changes. Rejected scope never promoted. Same metadata 0.2.7 for code-only comparison, not a public release.
