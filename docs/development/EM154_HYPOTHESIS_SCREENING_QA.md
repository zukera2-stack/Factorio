# EM154 — first independent hypothesis screening

2026-12-02. Owner authorized test execution in agent Linux environment. Base exact EM152/EM150B runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, 508-file tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. Factorio Headless 2.1.25, cgroup4 CPUs/4GiB, --threads 1. No Windows use. See EM154_PARALLEL_TEST_PLAN.md. All variants independently derived from same base. No gameplay runtime adopted or published.

## Experimental implementations
- A: requests-only geometry memo keyed by physical unit, x/y, surface/force. Original pantograph policy and native anchor checks on every use. Art result and negative result only inside synchronous requests, no mutation of art within scope; not a new independent render validation on each hit, oracle re-reads in diagnostic only. One Lua traction_paid_065. Exact tree da6b818cb50d1ad1e6a0f3a8b5af28581653dc937979dc2da16fe6c797f08389.
- B: lazy sorted terminal candidate index by stored surface/force and live raw network inside regen.finish, original fresh authorization and first-match early return retained, no topology edits in this interval; separate oracle compares full filtered original candidate list before mutation. Two Lua brake_recovery_091 and line_terminal_094. Exact tree f6dd463576155e3c43eea0948092686776f37f08fd723f4789e1a3c3f388554a.
- C: eliminate repeated physical wagon checks when selecting already-validated typed charge store; same arithmetic/order, fresh J every call, oracle compares want_one for each considered eligible store. One Lua onboard_storage_089. Exact tree d8c6c94990a9e0536dbe0537dfb4a4313c8bafca31c6a52efc7bfdf6b8830b0d.

No persistent cache, no cadence/energy contract changes; all other payload files match base.

## Native results

56/56 (8 baseline, 24 candidate, 24 oracle), 3 parallel workers. Eight cases: multi exchange, same-terminal, outage, coupling, paid recovery, late same-count silent repair, cross-switch, wagon priority. 83 exact fixture-level log records per variant matched baseline. Paid span1MJ, total paid3766666.666667J, closed error .000000536J,54 sprites7 anchors arrival x−40. Outage closed100MJ. Wagon priority60/40/0MJ. Additional large100: base/B/B-oracle 3/3 with max2 parallel processes, 50 sending and50 receiving trains across independent corridors, all50 receivers move, grid3334780.5515065J, receiver27502562.497932J, closed100MJ (99999999.999991J), pending0,16 log records equal. Oracle totals A2794/B2648/C23831=29273. B oracle candidate groups all single-entry in these fixtures; multi-candidate order, negative/missing port and topology mutations inside offer interval not separately exercised. Native tests exit0 and explicit Test passed at tick. 59/59 total. Not full regression.

## Performance

24 sequential ABBA benchmark runs; 50 moving120 ticks/run, 10 moving600 ticks/run, identical save per quartet, first tick included. WholeUpdate ms includes engine/mod/QA. Each candidate has own baseline, host variance significant; p95/p99 pooled nearest rank. No parallel functional processes during timing. All checksums match.

|Variant|N|mean A/B|p95 A/B|p99 A/B|max A/B|>16.67 A/B|checksum|
|---|---:|---|---|---|---|---|---|
|A|50|49.278/48.829|97.120/100.071|115.130/143.105|250.160/252.565|237/235 of240|1399790249|
|B|50|57.324/58.687|124.387/133.525|191.635/219.883|431.831/233.850|237/237 of240|1399790249|
|C|50|59.655/54.686|118.681/105.324|168.437/152.218|346.532/322.487|236/235 of240|1399790249|
|A|10|7.225/6.982|12.550/12.117|18.378/16.901|56.626/48.015|16/13 of1200|4251586073|
|B|10|8.671/8.026|17.778/15.636|25.994/21.197|68.525/66.678|72/44 of1200|4251586073|
|C|10|7.916/6.740|16.096/11.247|26.403/15.704|72.945/78.879|50/10 of1200|4251586073|

C best observed average (-14.85% at10, -8.33% at50), but max10 up and baseline variation: 10 base8.870/6.963 vs candidate6.990/6.490;50 base62.482/56.827 vs candidate52.388/56.984. A small/mixed. B 10 better, 50 mixed/worse, no isolated synchronized-regeneration performance proof; parallel large100 wall times not a speed comparison. Keep EM152. Full 1/10/50/100 idle/moving 1200-tick ABBA matrix, longer/repeated C, dedicated B regen timing, full regression/save/reload/pending-at-removal/GUI/MP/CI not done. Candidate source/diffs and logs preserved; not installable package. No main/install/release modifications.

Evidence: Library /Factorio Electrified Mainline/Archive/QA/EM154_HYPOTHESIS_SCREENING_QA.zip, 3593144 bytes, SHA256 4532fb83e21e0e4d89804c78e5139d54e7741d2673e380db1d5dd84f97431640, 968 entries CRC PASS. Exact changed sources/diffs for candidate and oracle, raw logs, fixture configs/source and benchmark saves, runners and summary. Baseline full package and engine separately archived; reproduce with /tmp paths adapted. No background jobs remaining.
