# EM151C — общий индекс наблюдений и объединение прямых нативных сегментов

Base EM150B runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, exact 508 files tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. Factorio Headless Linux 2.1.25 build88022, 4 CPU quota/4 GiB, --threads 1. See [research](../research/em151c-rail-index.md). C1 flat exact tree d21192325697d63bb7c6c974b16abcfc18c167ac4f090e00f878df87331b9e56, two Lua files changed. Fixed-stride array with 14 slots per rail, numeric neighbor IDs, one native rail reference per row; segment memberships flattened, full original read-set live validation and fallback. C2 chain exact tree cc029ceac08671ded234ca257c777f98ec4c917ce13d653122c74d679bc33185, one Lua file power_019.lua changed. Existing cardinal native segment shortcut extended through reciprocal single straight continuations at signals/stops, exact 2-tile spacing, same HSR name/force/surface, native segment lists and seam checks, cap1024 rails/32 segments, original 64/192 bounds; original walker fallback. Phase-local only, no new storage. No changes to energy rules, native copper audits, 60/600 deadlines, assets or version. C1/C2 not adopted.

## Native results

40/40 flat/flat-oracle including 19 each standard scenarios plus 2 warm-negative same-count silent repair. 32 full oracle comparisons, 285 selected edges and exact dependencies equal, 3426 slot observations. 38/38 chain/chain-oracle (19 each standard scenarios), including F01/F02, mixed recovery, actual paid motion, finite closed-J, regen, cap, priority, outage, empty, split/join/delete, four foreign-wire variants, old broken/repaired reload. Chain paid restored span1MJ, total paid3766666.666667J, closed error .000000536J, 54 sprites/7 anchors, arrival x=-40. Chain oracle 63 diagnostic syncs, 770 path comparisons, 19 chains built, 229 positive and 134 negative chain answers; exact reachability, length, curved and dependency sets. Separate 10-idle1200 diagnostic run: 3 syncs, 369 comparisons, 30 chains, 180 positive/189 negative answers. Historical EM087C native-segment test reused unmodified from EM094 archive: 2/2 base/chain, 8935 comparisons each against walker with segment shortcuts disabled, incl cut/restore, signal added/removed and native copper loop split/rejoin; native segment hits 3603 base/3501 chain (chain-specific hits not counted by historical fixture). Total 80/80 functional processes plus separate diagnostic benchmark. Initial ordinary execution was interrupted after 16 completed flat tests; incomplete processes rerun; streaming exec unavailable. No claim of full topology coverage or new certificate checkpoint reload for C1.

## Performance — 16 independent same-save ABBA processes

Each quartet uses exact EM148 save, sequential, no concurrent QA, 10 idle1200/50 idle600 ticks per run; pooled nearest-rank percentiles. WholeUpdate includes engine+mod+QA and first tick. All final checksums equal in each quartet (10:1258704238,50:3717789657). Each variant uses its own baseline quartet; do not compare unpaired baselines. ms A/B.

| Variant | N | mean A/B | p95 A/B | p99 A/B | max A/B | >16.67 A/B | GC mean A/B |
|---|---:|---|---|---|---|---|---|
|flat|10|3.173/3.108|6.558/7.255|11.078/9.976|87.296/60.772|15/9 of2400|.1209/.1299|
|flat|50|19.221/19.278|51.866/75.649|66.198/95.061|266.492/194.082|345/286 of1200|1.1826/1.0536|
|chain|10|3.073/2.882|5.982/5.951|10.262/8.804|79.405/39.109|14/6 of2400|.1318/.1003|
|chain|50|18.985/20.784|51.307/60.631|72.173/83.109|364.510/234.449|324/376 of1200|.9903/1.0495|

Chain 50 candidate means17.754/23.814 vs base19.269/18.700, host variance significant. Recurrent max excluding first tick chain 10 base60.207/79.405 vs candidate21.277/23.544; 50 base364.510/230.471 vs candidate137.789/184.642. Cold first tick retained in main metrics. GC association not causal proof. No general UPS improvement claim.

## Separate native profile, 50 idle1000

Native path phase at tick1800 153.757836→54.091246 ms, tick2400 163.395686→22.739743 ms. Instrumented pair only; not final timing evidence. Path-specific gain verified in this fixture, but ordinary 50-line ABBA mixed/worse. Profile scripts/logs retained.

## Decision

Reject flat, retain chain as promising research only, not adopted: materially lower sampled audit peaks and exact tested paths, but 50 mean/p95/p99 worse, insufficient overall acceptance. Keep exact EM150B as working runtime. No game files/manifest/version/main/install/release/CI changes. 100, moving, physical rail forks/rings/long routes, owner map, robots/Undo/Redo, MP/GUI, full regression not run. Next: repeat chain benchmark across more matched host runs and isolate ordinary per-tick cost before any promotion, then focus on larger persistent ordinary train workload. Do not waive 60/600 or live native checks.

Evidence Library /Factorio Electrified Mainline/Archive/QA/EM151C_RAIL_INDEX_EXPERIMENT.zip, SHA256 d55578a1438a4d5e1f89235b64d1a90d1358cacd6e9f5a7dae0928acbe08e353, 4984272 bytes, 207 entries, CRC PASS. Archive contains changed source and diffs, fixtures, raw logs, benchmark/recovery saves, reproduction scripts (/tmp paths adapt), research and report. Not installable mod.
