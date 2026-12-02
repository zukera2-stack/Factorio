# EM150B — phase-local charge selection (experimental)

Base EM150A ddfe3964581a271e723f0fcbf07901fc7e5987ea; exact 508 files tree ce1f7e5064435ef5316560951a56b11bac1466c7ce182ec6c45e28ecf389c0dd. Runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, onboard_storage_089 blob e169132bba9d293b836a143952f7402afdd17483. Linux Headless 2.1.25 build88022. One Lua file changed, remaining 507 unchanged. next_charge selects minimum physical ID with want>.0001 among eligible real locomotives, then battery wagons. No sort/extra wagon scan if locomotive selected. Recovery ordered_stores unchanged; no storage change, new API, persistent permission, energy/phase/cadence change.

Profile 50 moving120, six samples, median ms begin2.054, bridge9.399 (requests4.843, native station validate2.109, dispatch0.153, corridor/idle0.764), paid13.423, finish2.345, visual3.755. Pure dispatch not priority on this workload. Diagnostic measurements not final performance.

## 16 same-save A/B/B/A native benchmarks
Sequential, two runs per variant, pooled nearest-rank percentiles. WholeUpdate includes engine+mod+QA and first tick. Ticks per run; ms A/B.

| N/mode | ticks | mean | p95 | p99 | max | >16.67ms | checksum |
|---|---:|---|---|---|---|---|---|
|10 moving|240|10.890/10.378|20.749/17.182|40.564/31.271|78.976/75.795|44/26 of480|662405595|
|50 moving|120|56.832/49.461|104.874/82.937|154.443/159.713|278.696/263.025|239/239 of240|1399790249|
|10 idle|600|4.702/4.073|9.791/8.034|17.354/14.232|110.783/64.051|13/8 of1200|2277789380|
|10 moving|600|12.120/10.759|21.505/19.518|28.774/33.432|148.520/102.917|173/100 of1200|4251586073|

All final native checksums equal in each group; verified workload markers. Mean improved in samples; 50 and long10 moving p99 worse, host variability (long10 base means13.868/10.372, candidate10.902/10.616). Only 600-tick groups include periodic audit; short windows do not. 1/100 trains, long50 and 50 idle not run; no confidence interval, no universal UPS claim.

## Functional QA
19/19 candidate, 19/19 oracle, plus new wagon-priority 3/3 base/candidate/oracle =41/41. Oracle >=32400 old/new entity/want comparisons equal. New fixture finite100MJ source, locomotive60MJ first battery wagon40MJ second0J, all three identical, per-tick priority and closed balance checked. Existing tests include F01/F02, mixed recovery, native payment, split/join/delete, cap, outage, isolation, exchange, lifecycle, disk reload and four foreign wire variants. Exact full ZIP 508/508 hashes/CRC PASS; additional paid test PASS tick1211 (42nd process): restored span1MJ, total paid3766666.666667J, closed error .000000536J, 54 sprites/7 anchors, arrival x=-40. ZIP SHA256 f259faf622d0b9102dc2badc4bc6d0913b011c7c80925cec1a9c3b725c1f68ea (111189719 bytes); payload tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. Manifest synchronized.

Evidence Library /Factorio Electrified Mainline/Archive/QA/EM150B_QA_EVIDENCE.zip SHA256 092f0568f0e4bf4d7752aa4d3bae2f885ae4f48386b9d8f6d81a6345c2a5da81. Includes sources, diff, fixtures, raw logs, saves, manifest, reproduction scripts. Scripts use /tmp paths; adapt to environment. First streaming exec unavailable, ordinary execution worked. Retain experimental candidate for EM151 full audit profiling, no weakening real checks/deadlines or rejected rolling audit. Full EM152 regression, large/long workloads, owner save, robot/Undo/Redo, MP/GUI and CI pending. No main/install/release changes.
