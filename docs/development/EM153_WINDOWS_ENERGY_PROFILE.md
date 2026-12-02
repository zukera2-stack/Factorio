# EM153 — Windows 50-shuttle phase profile (diagnostic only)

2026-12-02. User requested diagnosis on running game. Original graphical process31148 remained responsive, screenshot of its window captured without input/focus takeover; debug timing overlay was not enabled. Live EM152 profile %LOCALAPPDATA%/Factorio-EM152-Load50 exact508 files tree 02cca3e2a56aad3d1a86c31a1a768ad4f615b5044a52395f5d7941bcd11c6810 reverified after profiling. Live t15840 moving50, cumulative paid14690000000.084J. See EM152_WINDOWS_LOAD50_QA.md for live mean13.437UPS. No changes to running game, installed mod or owner saves.

Separate diagnostic profile %LOCALAPPDATA%/Factorio-EM153-Profile50, same 50-shuttle scenario and mod settings, Windows native Factorio2.1.25 build88022, --test-scenario em148-qa/shuttle --test-ticks 720 --threads 1. This is a recreation from scenario, not same loaded save or direct in-process live GUI instrumentation. GUI and other work remained active, so timings are diagnostic, not isolated benchmark. First diagnostic attempt stopped at240 due to obsolete game.create_profiler API, fixed instrumentation only to helpers.create_profiler. Two subsequent processes completed720 ticks without finish_test (duration-limited profiling, not functional acceptance). Identical six logged samples t0..600 across both profile processes and live GUI, exact cumulative paid_J and moving count; at600 moving50, paid708333333.33341J. Not a complete checksum equivalence claim. Probe source and profile.stdout.log/profile2.stdout.log/profile3.stdout.log on PC. Diagnostic copies changed only control.lua then additionally bridge058 and paid065 to insert timers. Timing log overhead and profiler allocation may affect measurements; no conclusions about a performance patch.

## Profile 2 — full phase measurements

50 sampled ticks240..710 including 42 ordinary t%60!=0, 7 regular60 audits and 1 full600 audit. Sampling every10 ticks plus599/601 may alias train movement; not distribution of all ordinary ticks. Mean / median / maximum for sampled ordinary phase duration ms:
|Phase|Mean|Median|Max|
|---|---:|---:|---:|
|init|.0198|.0186|.0359|
|regen_begin|4.3852|3.4905|11.5291|
|power_graph|.0076|.0063|.0192|
|technical|.0036|.0029|.0084|
|mast|.0027|.0024|.0048|
|bridge|19.7416|19.1759|35.6117|
|art_ghost|.0068|.0065|.0140|
|helper|1.2506|1.1151|4.7756|
|settle|1.5584|.0493|5.9314|
|paid|19.3208|17.7869|39.1313|
|regen_finish|7.4651|4.3322|14.9701|
|cooling|.0250|.0048|.1292|
|retire|1.3028|1.5622|3.5050|
|enumeration|.0410|.0366|.0984|
|headlight|.6748|.6134|1.6676|
|pantograph|4.7763|4.5273|11.6751|
|legacy|.0409|.0350|.0773|

Sum of phase means60.62306669ms, not whole engine tick nor all callbacks. bridge+paid+regen begin/settle/finish=52.4711ms (~86.55%). Technical ordinary negligible. Full t600 total447.097ms, technical312.5548, art+ghost42.5549, bridge33.8414, paid17.5569. Regular60 audit phase technical range16.3756..28.609ms (t240,300,360,420,480,540,660); sum of measured phases64.192..126.426ms. Need fix steady load as well as occasional audit spikes.

## Profile 3 — nested energy measurements

Same42 ordinary ticks. Separate instrumented process (do not sum or compare as exact shares of profile2). Nested paid_fair_total includes fair_* and instrumentation logging, not additive. Mean/median ms:
|Subphase|Mean|Median|
|---|---:|---:|
|bridge_sync|.0037|.0028|
|bridge_station_scan|1.0007|.4390|
|bridge_devices|.1601|.1198|
|bridge_station_validation|3.3387|2.6418|
|bridge_requests|7.6151|7.1244|
|bridge_demand_merge|.0252|.0231|
|bridge_dispatch|3.1584|.2030|
|bridge_idle_or_candidates|.1875|.1675|
|bridge_isolation|.9691|.9639|
|bridge_transfer|2.4952|1.3386|
|paid_disable_sinks|.1006|.0974|
|paid_owners|.7239|.6546|
|paid_terminal_prepare|7.1345|5.9040|
|fair_eligible_loco|2.4942|3.2986|
|fair_eligible_helper|.0111|.0100|
|fair_grid_credit|1.0183|1.3520|
|fair_pre_discharge|.0033|.0033|
|fair_discharge|.1729|.2809|
|fair_charge_plan|4.0573|3.4414|
|fair_charge_credit|2.9812|2.9360|
|paid_fair_total|12.3221|12.8875|

Key costs are traction065.requests, term094.prepare, contact/donor checks and charging. dispatch median .203ms but mean3.1584 (max18.1626), variable. Device scan .1601ms on this synthetic stand, not unrelated large factory. No helper motor wagon workload here. The code queries live contact multiple times across different phases: requests -> term094.prepare -> fair eligible -> charge plan; validity rules differ (for_charge and actual mutations). Hypothesis next: measure exact redundant Lua/native API reads, reuse only proven stable in-phase observations across code that cannot mutate prerequisites. Do not share stale electrical authorization across bridge/terminal mutation, skip actual debits, relax live checks or reduce audit cadence. Regen inspect before/after is intentional; research separating invariant consist properties from changing reserve observations only with proof. No candidate optimization tested/adopted in this stage. No main/install/release changes, live game remains running.
