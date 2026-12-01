# EM146 — conservative UPS experiment (research only)

Base: published v0.2.7, tag commit 4a6de5ef20529def2411a7102b1ac25557063c6a, exact payload d601301c6bc71bc15f83dd1826e806e3f3a5493654e4f9b1347b8eee4d05e2bd. Factorio 2.1.25 build 88022. No production code change on this branch.

History EM087E/F/G/L/P reviewed. Preserve actual native wire audit every 60 ticks and independent full native path replan every 600 ticks. No persistent electrical permission cache. Rolling experiments reduced recurrent peaks but violated the historical repair deadline: silent rail creation at tick599 not detected by601. Base passed. REJECT rolling and rolling2. First synchronous experiment reduced worst peak 125.78->108.62ms; exact native segment interior experiment inconclusive.

Conservative safe test copy: three changed Lua scripts (technical_network_046.lua, power_019.lua, catenary_art_030.lua), all other 505 files byte-identical. Exact geometry input comparison permits reusing candidate groups only; fresh native path plan retained. Synchronous metadata reuse and exact visual input check with actual rendering object validity/repair. Full audit deadlines and energy rules retained.

Same-save isolated benchmarks, combined ScriptUpdate includes QA:
- 10 idle trains, 2x600 ticks each: mean 4.982->4.866ms; worst 131.736->99.428ms. End checksum 3842773479.
- 10 moving trains, 1x240 ticks each: mean 13.753->13.936ms; max 44.013->33.721ms. End checksum 2865316053.
- Limited sample, peak still >16.67ms, no stable mean gain.

Native QA, base and safe: 10 targeted tests PASS incl. late restore and 8935 native path comparisons; eight historical energy cases PASS; two historical cases fail equally on both versions (mix-train tick0 new energy source enabled; scale t240 energy balance 594868101.08842). Old fixture assumptions conflict with current onboard/regen defaults; do not count as passes. Current-version 10-train route PASS both (all moving t240/480, all arrived t900/1500). EM142 fanlive PASS both incl. 9399 phase checks, 256 directions, 16 stops, 536 speed changes. Total 20 passes + 2 baseline failures each. Not full regression, no owner save, multiplayer, GUI or complete migration verification.

Evidence archive in project Library: /Factorio Electrified Mainline/Archive/QA/EM146_UPS_EXPERIMENT.zip
SHA256 e210a233ca4a6bcede29667d32332c90eab43ab2d3c07c9f5a2984c7489ea0e9
Contains raw logs, benchmark summary, three candidate files, diff, test scripts and report.

Decision: retain live 0.2.7. Candidate is research-only, metadata unchanged for exact comparison. No 0.2.8 release, main merge, installation or CI promotion. Performance gate not met. Before promoting: current-version energy conservation QA, full regression, repeat longer same-save moving/idle and actual owner map performance. Do not revive rejected rolling audit or loosen safety checks.
