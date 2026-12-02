# EM152 — стабилизация EM150B

2026-12-02. Владелец одобрил стабилизацию, не публикацию. Ветка от 66a48b497494a8d01ed5780da0a1fa44fbbbf7e5 (EM151C diagnostic). Exact runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, 508-file tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810. EM148/149A/B/150A/B included; EM151 variants excluded. No new runtime modifications. Compared to public v0.2.7 exactly five Lua changed: control, power_019, line_terminal_094, traction_paid_065, onboard_storage_089. 503 other files including428 PNG4 OGG identical. Full rebuilt ZIP 111189719 bytes SHA256 b936b4d6be41b4bce0e3c211a492339235715fb8ec88ab7b15938053bc3f6115, CRC and508 exact hashes PASS; ZIP metadata differs from EM150B reference, same payload; reference manifest unchanged. Exact public payload from EM145 CI inner ZIP SHA256 e699f3f379d8eab58969bd187ffeb447b0dff3abeef3b497ec1fdc25eb49f511, tree d601301c6bc71bc15f83dd1826e806e3f3a5493654e4f9b1347b8eee4d05e2bd.

## Native regression

Linux Headless 2.1.25 build88022, 4 CPU/4GiB, --threads 1, isolated processes; all candidate tests from full ZIP. 83 original processes: current28/28, historical36/55. All19 historical failures reproduced with same error on exact original 0.2.7. Additional5 current EM148 scenarios PASS; 9 old scenarios with explicit em128-charge-at-standstill=true, 2 PASS/7 FAIL; those7 also fail identically on original. Two final exact EM148 checks PASS. Candidate99 processes:73 PASS/26 FAIL; original26 triage processes all fail identically. Current35/35 processes (34 distinct checks; equivalent and exact parallel station fixture both tested). Initial Python runner typo before any game process corrected. Not 111/111 or complete regression. Historical D4 pending/robot tests used current default settings on both; old disabled flags not reinstated.

- F01/F02, silent same-count late repair, mixed recovery, force/surface isolation, 4 foreign copper variants. Native historical segments test 8935 comparisons including native split/rejoin and alternate loop. Actual EM148 rail robot mined339 built652, 9 sprites restored. Mass10/100/1000 rails and10/30 masts incl ghosts/other surface checks, v6 reload, broken/repaired save load PASS.
- Restored span paid1MJ, total paid3766666.666667J, arrival x=-40,54 sprites/7 anchors, closed error .000000536J (1J tolerance). Exact dark test restored=true, source and paid0J, x9 unchanged; vanilla gap negative control passed. Capacity, priority, outage, coupling/deletion, one and two receivers and terminal lifecycle; 100MJ store priority60/40/0MJ.
- Historical20MW limit, exact48-substation6x20MW sources42 recipients, current train and12-corridor3-train finite600MJ closed ledger pass. Thresholds retained. Parallel test first used equivalent named position x/y then repeated exact repository file (blob adc46213dd118587754dff5d51d48be281e05a72); four other extra fixtures and dark match repo blobs. Fanlive256 directions16 stops113 screenshot requests9399 phase checks PASS; headless is not graphics/sound acceptance.
- Original historical FAIL: audit-fair starvation; retain/churn missing sink; attach-dual/same/bidir/grow/shrink no fuel; extended-split no paid J. Explicit stationary charge enables retain/churn only, seven others fail both versions. Old direct burner/idle assumptions differ; current fairness not verified. Energy-train expects disabled energy systems; scale excludes current stores/terminals (594868101.08842J); exact current variants pass, old failures retained. D4 robot92/105/120 and pending anchor/death/tamper/owner/receiver fail missing automatic/active terminal before departure. Actual rail robot pass is not pending-at-deletion robot proof. Open issues #73/#74/#77/#78 not closed.

## 16 same-save ABBA benchmarks

A original exact published payload, B EM150B; isolated sequential runs, first tick included. WholeUpdate includes engine+mod+QA, nearest-rank pooled percentiles. 10 groups600 ticks per run includes one audit; 50/100 moving120 ticks short, no full audit coverage. All native final checksums equal within quartets.

| N/mode | ticks | mean A/B ms | p95 A/B | p99 A/B | max A/B | >16.67 A/B | checksum |
|---|---:|---|---|---|---|---|---|
|10 idle|600|3.507/3.390|7.472/7.944|11.954/12.395|45.409/51.630|6/6 of1200|2277789380|
|10 moving|600|9.004/7.041|16.206/11.934|22.465/16.158|67.313/54.200|48/11 of1200|4251586073|
|50 moving|120|64.654/48.160|118.196/87.793|140.765/129.142|153.608/262.116|240/234 of240|1399790249|
|100 moving|120|150.283/115.068|281.728/225.159|336.241/290.840|348.661/641.622|240/240 of240|821349035|

ScriptUpdate means A/B:10 idle3.177/3.076,10 moving8.375/6.527,50 moving60.308/45.005,100 moving140.524/107.332. Moving means lower21.8/25.5/23.4%; max on50/100 worse, 10 idle p95/p99 slightly worse. 100 moving estimate8.7UPS, not60. No full performance gate; 1,50/100 idle and multiple600 large moving not rerun.

## Decision and evidence

Freeze as stabilized development candidate, not release-certified. No new runtime changes; no observed new functional failure within scope. Remaining current-specific port/fairness/pending-at-deletion, more topology, owner map, Undo/Redo, GUI and actual MP verification, full regression and CI. Push workflow query at branch base empty; no CI certification. No main/install/release/version changes. Next owner visual and actual-map acceptance before proposed 0.2.8, complete remaining current regression and CI separately; ordinary train workload next optimization after freeze.

Library Archive/QA/EM152_STABILIZATION_QA.zip, SHA256 4bdba71aa8c3b0f8cb11e3d66d6a28d147289f8eafe05d5c59ac16561651ac84, 12808573 bytes,3624 entries CRC PASS. Full local report, raw results, case configs/fixture source, changed runtime scripts, selected saves, manifest, reproduction runners (/tmp paths adapt). Original EM094 stand and EM145 CI archive separately retained. Full tested package in /Factorio Electrified Mainline/Archive/Builds/EM152/ElectrifiedMainline_0.2.7.zip, exact SHA above; same version as public copy, not a release, do not install alongside it.
