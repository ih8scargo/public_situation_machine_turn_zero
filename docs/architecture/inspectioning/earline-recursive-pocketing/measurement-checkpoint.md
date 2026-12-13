# Earline · First measured Qualificationing

December 13, 2026. This interim ties the independent [BEAM and SQL record](beam.json) and [connected browser record](browser.json) to executable `31ed0c90e4cab4352eebc813abe646a7154f5aad`. The BEAM run uses Elixir 1.18.3, OTP 27 with four schedulers, local PostgreSQL 18.7 and an isolated synthetic Cabinet. Browser data come from anonymous local 4402 reads and a separate 4449 reproduction. The latter has a development bundle and four simultaneously active contexts. These are local samples with explicit workload limits.

| Measured path | Median / p95 | Work in the measured call |
| --- | --- | --- |
| Authorized Folder root | 0.210 / 0.317 ms | Two SELECTs, zero writes. |
| Authorized depth-two File | 0.213 / 0.254 ms | Two SELECTs, zero writes. Different sibling resource 0.219 / 0.287 ms. |
| Native signed ROUNDABOUT | 0.083 / 0.095 ms | 145 stations, about 42,000 median caller reductions, zero SQL. |
| Conjoint NINTH with encoding | 17.953 / 18.876 ms | About 1.82 million median caller reductions; 83,626-byte synthetic A packet. |
| First and second existing acquired TURNs | 4.352 / 5.087 and 8.870 / 9.569 ms | Each has one locked Standing read and one UPDATE across five SQL statements. |
| Existing identical retry | 1.555 / 1.713 ms | One locked entry, zero updates. Eight simultaneous same-owner pairs produced one verified receipt each; the replay median rose to 6.510 ms. |
| Parallel Fashioning and other-owner Filing read | 1.186 / 1.325 and 0.365 / 0.631 ms | Twelve paired trials. Authoring retains the draft and acquires no TURN; the other owner reads authorized stock. |
| Served NINTH B | 27.921 / 30.889 ms | Approximately 86.8 kB application reply. The 108-byte Return acknowledgement differs markedly from the full A/B reads. |
| Served ROUNDABOUT burst | 15.854 / 28.516 ms | Twelve overlapping requests, 49.9 kB median reply; all responses retained the 145 signed stations and identical source control. |

The read-only browser trial reproduced exact entering Regard and focus after a delayed A reply and an intervening pivot. A reply arriving after Escape remained ineffective. Re-entry after reload retained the same Standing. No preference or material mutation left the browser witness. HEEx changes, process lifecycle, queueing and pending recursive authority receive separate treatment in the completed Return.

The current .35 Needle, mounted cloth/receiver and consequential holds stay in Gobbs’s separate professional scope. This measured Cabinet transaction supports exact acquired File provenance, a prior TURN trace and retry. No benchmark here claims acquisition of a nested Pocketing Folder. Two stock manifest levels below the root and two acquired TURNs are separate observations.

[Preflight](scope.md) · [BEAM reproduction](beam.exs) · [Browser reproduction](browser.mjs)
