# Stage ZERO Appliancing

## Measured startup and idle

Fresh desktop Chromium, one read-only context per profile, same host and loopback, before any elective read. HTML rows are decoded body size. Join rows are the first inbound application JSON frame, before WebSocket framing and compression. These are observed local fixture bytes.

| Profile | Decoded HTML | Initial LiveView reply | Manifest | Existing scene packet | Automatic primitive events in 500 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Ordinary 4351 | 122,464 B | 111,474 B | 0 B | ordinary packet | 0 |
| Accepted 4390 | 271,038 B | 265,851 B | 0 B | 190,977 B | 0 |
| Refused 4395 | 271,461 B | 266,302 B | 0 B | 190,977 B | 0 |
| Stage ZERO 4396 | 276,288 B | 271,113 B | 3,634 B | 190,977 B | 0 |

Stage ZERO adds 5,250 decoded HTML bytes and 5,262 unframed join bytes relative to accepted 4390. The immutable geometry packet length is identical. The next 500 ms produced no automatic primitive read or changed Shell witness. Fresh 4351 attempted its existing context sync, which the audit denied alongside all other non-read events. LiveView’s initial render and connected mount each construct the scene and packet. The manifest is encoded in the template assigns on both phases. Short idle samples do not measure long-session memory, hardware display or hosted transport. [Direct measurements](evidence/reader.json) · [Mount and read sources][live]

## Elective reads and shared motion

| Warm 4396 read | Median callback | Slowest of 12 | Application reply |
| --- | ---: | ---: | ---: |
| G07 Letter summary | 4.10 ms | 4.90 ms | 8,795 B |
| Letter 13 | 4.50 ms | 5.00 ms | 20,952 B |
| EIGHT cell 1/0/1 | 2.80 ms | 3.10 ms | 6,480 B |
| Its X/+1 face | 2.40 ms | 2.80 ms | 3,651 B |
| Rail station 4 | 2.35 ms | 2.60 ms | 3,408 B |
| G28 Grounding summary | 2.15 ms | 2.50 ms | 3,890 B |

Twelve serial interleaved rounds, localhost, fresh actor, measured in the browser hook through the instrumented socket. The largest family reply in the paired sample was G26 at 63,741 bytes. Request messages in the warm sample were 181–199 bytes. The separate local BEAM probe below removes the browser, socket, HTTP and database from the measured function. [Read sizes and samples](evidence/reader.json)

| Matched 12-move orbit | Median input→witness 4390 / 4395 / 4396 | rAF p95 4390 / 4395 / 4396 |
| --- | --- | --- |
| Desktop 1280 × 900 | 2.70 / 2.65 / 2.70 ms | 33.4 / 33.4 / 33.4 ms |
| Portrait 390 × 844 | 3.25 / 3.05 / 2.65 ms | 16.8 / 16.8 / 16.7 ms |
| Landscape 844 × 390 | 2.55 / 2.70 / 2.55 ms | 16.8 / 16.7 / 16.8 ms |

Twenty-seven fresh cases tested the familiar canvas gesture with rotated build order and the note folded. Each kept 12 witness updates per 12 delivered moves and exact tested view/COB Return, with zero outgoing application events. Stage ZERO median main-thread task totals were 67.92 ms desktop, 64.67 ms portrait and 64.71 ms landscape. These paired samples identify no consistent motion regression from the Stage ZERO manifest, and reaffirm the earlier shared one-update-per-move and 74–75 layout baseline in a separately executed 4396 comparison. Screen presentation timing, full process CPU/heap, device GPU use and the Human’s reported 4395 experience remain separate. [Replay script](evidence/motion.mjs) · [Raw motion, render and heap measurements](evidence/motion.json)

## Source and bounded recommendations

- **Share the immutable mount work.** Exact candidate BEAM functions, without the application/Repo started, used three batches of 40 calls. Median batch means were 223.28 ms for scene build, 82.93 ms for Shell packet build, 1.64 ms for encoding the already built Shell packet and 0.028 ms for building/encoding the manifest. Separate HTTP/LiveView timings from these function costs. `ApplianceShell.read` calls both `CageCensus.summary` (which builds inventory) and `CageCensus.inventory` again. Cache or reuse the immutable scene, census and serialized display geometry by executable and geometry/source revision. Keep per-owner context, signed receipts and config-varying readings live. Replay mount/reconnect, wrong source generation, blob equivalence and 4351 ordinary behavior before accepting the change. [Native sample](evidence/native-cost.json) · [Packet][packet] · [Census][census]
- **Index Letter geometry; preserve cell locality.** A Letter read currently reconstructs all 25 cages then finds its ID. The BEAM probe measured G07 at 1.59 ms, Letter 13 at 1.61 ms and nonexistent Letter 26 at 1.55 ms, each approximately half a million reductions. Index the existing replayed immutable source by source/build revision and stable ID or derive a single Cage from the same existing producer. Compare all 25 full geometry digests, exact intervals and wrong-ID cost. One cell read already resolves one cell and its six faces. It measured 0.079 ms, the individual face 0.062 ms and an existing Rail station 0.021 ms. Per-cell reader results do not support claiming another full census rebuild. Avoid eager per-frame or high-frequency whole-family polling. [Registration dispatch][register] · [Letter producer][letters] · [Function replay](evidence/native-cost.exs)
- **Reduce payload by selected office when a Human-facing reader is appointed.** The read path digests/serializes exact source and explanatory evidence even with unchanged geometry. Static datum/frame/digest reuse can preserve the immutable reply. Keep dynamic G16/G19/G26 and G27/G28 components tied to the current socket cards/Standing. Never use a shared geometry-cache identity as an owner boundary. Measure accepted read frequency and joined response growth, review the exact nested payload under distinct authorized fixture owners, and check stale generation and unchanged Standing. [Geometry ownership][geometry] · [Socket context][live]
- **Keep rendering and contextual Return independent.** The source adds no per-frame hooks. Existing Shell hook owns the ignored subtree, observes size, manages pointer listeners, and on destroy aborts them, disconnects its observer and disposes its Three resources. A mounted manifest needs an explicit revision invalidation rule before a future UI reuses it through reconnect. Coalesce expensive rendering/DOM work between admitted samples. Keep signed sweep, final input, view/focus, release/cancel and exact independent CENTER/Return through large text and resize. [Shell lifecycle][hook] · [Prior absolute churn evidence][prior]

## Verification and replay

The exact Gobbs browser fixture reproduced its published 54,529-byte JSON; its console prints one extra newline. Five exact native ExUnit cases passed when run independently with no Repo or endpoint. A detached exact `mix precommit` in the test environment compiled 299 files and passed TOWARD NEXT before reproducing the named historical Seat inventory assertion. The remaining alias suite did not run after that assertion. The closed Seat and Twentieth C comparisons carry 20 and 3 paths respectively. The active broad Seat-base → Stage ZERO interval contains 190 paths. GitHub Actions exact SHA queries for push, pull_request and workflow_dispatch returned no matching runs. Authentic owner, physical Human testing, named hosted constituents and aggregate remain open. [Exact witness][exact] · [Gate source][gate] · [Candidate checks][checks]

Run from a checkout with the exact objects in the published evidence. Use the four running loopback fixtures at their stated profiles, or separately started isolated equivalents. Browser replays require a local Chromium and Playwright installation. Set STEERING_PLAYWRIGHT and STEERING_CHROMIUM when needed.

```sh
audit=docs/architecture/inspectioning/earline-stage-zero/evidence
node "$audit/reader.mjs" /tmp/earline-stage-zero-reader.json
node "$audit/motion.mjs" /tmp/earline-stage-zero-motion.json
python3 "$audit/contract.py" > /tmp/earline-stage-zero-families.tsv
elixir -pa '/path/to/exact-stage-zero/_build/test/lib/*/ebin' "$audit/native-cost.exs"
```

[live]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex
[register]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/lib/public_situation_machine_turn_zero/architecture/primitive_registration.ex
[geometry]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/lib/public_situation_machine_turn_zero/architecture/primitive_geometry.ex
[packet]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/lib/public_situation_machine_turn_zero/architecture/appliance_shell.ex
[census]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/lib/public_situation_machine_turn_zero/architecture/cage_census.ex
[letters]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/lib/public_situation_machine_turn_zero/architecture/inscription_resolution.ex#L24-L37
[hook]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/assets/js/appliance-shell.js
[prior]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/91b3c0ff0ce6dbfa244d9fde92e8cad45878658c/docs/architecture/inspectioning/earline-encompassing-appliance/appliancing.md
[exact]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/66fad9cf6d6e8421336774a469d4f7ac52139461/docs/engineering/hardening-appliance-hallway/gobbs-one-appliance-zero/evidence/primitive-browser.json
[gate]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e3d22bf97811f74f8a0b211cb84d28022f126050/docs/architecture/constitutional-invariants/eighteenth-conformity.mjs#L321
[checks]: https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/e3d22bf97811f74f8a0b211cb84d28022f126050/checks
