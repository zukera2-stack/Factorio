# EM150A — phase-local energy authorization optimization

Base EM149B handoff 0b22b4387b4bac19e7e1a4f5af96c8273c2056aa, runtime 6fd7385006263171124a1ce06e1cc7c827bb4fb2; payload 717b32058ad723c21606957b240fb65f432cef44f8e2719ec83cb65509f2bac5. Final runtime ddfe3964581a271e723f0fcbf07901fc7e5987ea; payload ce1f7e5064435ef5316560951a56b11bac1466c7ce182ec6c45e28ecf389c0dd. Linux Headless 2.1.25 build88022. Only line_terminal_094, traction_paid_065, onboard_storage_089 changed, 505 other files unchanged. No new storage or persistent authorization; current live raw subnet shortcut inside one call, original parent check fallback, impossible donor rows prefiltered, full authorization on possible donors, store donors collected only for live positive deficits. All wire, isolation, payment and phase boundaries retained. 60/600 audit unchanged.

Research: [hypotheses and profiling](../research/em150a-phase-local.md). Sampled 50 moving median paid 15.699ms, bridge 9.191, begin 9.665, helpers 0.628; terminal prepare 4.664, append_donors sum 3.664, retire 1.288. Initial diagnostic profiler API error corrected only in QA copy, log retained. API reference 2.1.26; actual native 2.1.25 tested. Initial 120-tick A/B/B/A 10 moving 11.510→10.953, 50 58.677→58.738ms: inconclusive. Refined variant below.

## Same-save A/B/B/A

Sequential 1 thread, separate functional processes, same save SHA per group. WholeUpdate includes engine+mod+QA, first tick included. Two runs per variant; pooled distribution, ticks column per run. ms A/B.

| N/mode | ticks | mean | p95 | p99 | max | >16.67ms | checksum |
|---|---:|---|---|---|---|---|---|
|10 moving|240|10.523/9.382|16.360/13.899|20.564/27.292|47.864/78.502|20/12 of480|662405595|
|50 moving|240|62.130/48.564|113.070/83.738|185.931/102.173|266.141/341.004|480/477 of480|2761205056|
|10 idle|600|7.595/4.825|21.436/10.646|43.277/16.975|114.424/73.731|95/14 of1200|2277789380|
|10 moving|600|15.587/11.087|29.362/20.029|41.528/30.990|120.263/100.991|388/130 of1200|4251586073|
|100 moving|120|215.127/133.614|513.376/280.432|815.431/409.784|1537.663/789.508|240/240 of240|821349035|

All final native checksums equal within each group. Movement verified by fixture. Host variance noticeable (10 idle base run means4.644/10.547; longer10 moving13.389/17.785). Short-series peaks increased. 600 tick includes audit; short windows do not give full periodic audit coverage. 100 moving estimate7.5 UPS, not60. No 1 train/50 idle/100 idle or long100 regression. No general UPS guarantee. 8 initial +20 refined benchmark processes; profiling separate.

## Functional and package

19/19 base, 19/19 final, 19/19 separate oracle, total57/57. Native current exchange pair/multi, same-terminal, lifecycle, onboard empty/priority/cap/outage/couple, paid, EM148 audit and visual, EM149B mixed, broken/repaired disk load, direct/cross/switch/cross-switch foreign fault tests. Diagnostic oracle compared old/new auth return tuple and skipped-row predicates, at least10000 comparisons/141 skips logged, no mismatch. Oracle timings excluded. Exact full ZIP 508/508 SHA256 and CRC PASS; ZIP SHA256 3408abc2a92d435e3f461c045112c72a287802c948add2dd69dda1656ee05ba1, 111189530 bytes. Full ZIP paid native PASS t1211; restored-span paid1000000 J, total3766666.666667 J, balance error max0.000000536 J, 54 sprites/7 anchors, station x=-40. Exact integration manifest updated. Code-only version metadata0.2.7, no release.

Evidence archive Library /Factorio Electrified Mainline/Archive/QA/EM150A_QA_EVIDENCE.zip, SHA256 c67db408911e0b95da2be127c1d3705a285439f43f33cc2714c6f367caa59d00. Includes report, research, intermediate/final/oracle sources and diffs, raw benchmark and native logs, saves, QA fixtures, exact manifest, replay scripts (adapt absolute temp paths); engine/full mod binaries excluded.

Decision: retain experimental checkpoint, average speedup on measured workloads but performance gate NOT MET. Next proposed EM150B profile remaining bridge/begin/settlement without cross-phase permission caching, then EM151 periodic audits. Full current-version EM152 regression/CI, owner map, robots/Undo/Redo, MP, GUI and longer large workload still pending. No main, install, release, balance or accepted mechanics changed.
