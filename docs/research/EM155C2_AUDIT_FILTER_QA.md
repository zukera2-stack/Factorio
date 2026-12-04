# EM155C.2 — conservative component filter cost screening
2026-12-04. Base EM152 runtime e0f7016abcb098107c40c40d58e1ba40b732c5f7, ZIP b936b4d6be41b4bce0e3c211a492339235715fb8ec88ab7b15938053bc3f6115; all 508 hashes verified against EM152 QA manifest. Previous EM155C experimental source not found in persistent branch/library: reconstructed independent conservative variant; not an exact replay of previous chat variant.
## Implementation
One candidate file scripts/technical_network_046.lua, SHA256 5cc75043babc23c4bd5e33f0fe0b524402b8760712ac4019757102ec8c32fe06 (base 7882f15e96497cccb34ef8ec8dd18df8af5fefe412a8a4c5e09770631700149f). Complete HSR-only connected components within synchronous full plan, 256 rails/component and 8192 total visited rails cap. Unknown/partial components retain candidate edges. Reuse identical ordered rail neighbour data only within current plan. No persistent permission, unchanged original stored potential-group partition and dirty-event plan, all 60/600 audits, native wiring and energy transfer unchanged. Diagnostic grouping filtered work into 50 components is not implementation of persistent local registry. Oracle selected edge set equality and inclusion of original captured path dependencies; not exact equality of extra dependencies.
## Functional QA
Linux headless 2.1.25 build88022, 4 CPU quota/4GiB; 3 independent parallel functional workers. 16 explicit passes (8 candidate,8 oracle): paid repair, warm negative/late repair, cross-switch, outage, coupling/deletion, wagon priority, exchange and same terminal. 13 periodic oracle markers among small tests. Additional independent Load50 oracle verified selected edges and original path dependencies on tick600, 893->550 candidates, 50 diagnostic groups; explicit PASS tick602, exit0. Total17/17 targeted passes. No owner PC.
## Performance
Sequential actual local headless servers, speed=1 asserted, no benchmark or speed multiplication, fresh same fixture each, 1320 ticks/run. Single AB pair, not ABBA/same-save certification. Full sync measured including instrumentation. 
|metric|base|candidate|
|---|---:|---:|
|sync t600 ms|313.154418|252.734215|
|sync t1200 ms|313.345633|212.086181|
|mean sync ms|313.2500255|232.410198|
|t240..1320 wall seconds|82.985|81.756|
|interval mean ms/tick|76.837963|75.700000|
|interval UPS|13.014400|13.210040|
Filter cost t600 128.091096 ms, t1200 51.083849 ms, both 893->550 candidates and 50 diagnostic groups. Observed sync reduction25.8068%, not reproducibility claim. All12 sampled motion/energy records match. Whole interval UPS change ~1.5%, host variation and short sample; not proof of overall gain. Baseline runner incorrectly counted expected two sync records instead of three including tick0; native server reached END/Goodbye, raw log parsed; runner fixed before candidate. No graphical FPS. 
## Decision
Research candidate retained only. Not adopted or released; no changes to main/installed mod. Need repeat ABBA and wider ring/fork/large-network/real-save/MP tests; persistent independent dirty group registry and cheaper native segment enumeration remain next hypotheses, no loosening of audit or safety. All test processes finished. Evidence archive /Factorio Electrified Mainline/Archive/QA/EM155C2_AUDIT_FILTER_QA.zip, 345274 bytes, SHA256 de93e5959eadb5d536905d60b0a53c31f1476185e32c53be4a2e5c6d559e267f, 252 entries CRC PASS, includes exact base/candidate/oracle code, diff, diagnostic code, fixtures, raw logs, summaries and runners. Reproduction requires separately archived engine, EM152 package/QA manifest, EM155B evidence and adapted paths.
