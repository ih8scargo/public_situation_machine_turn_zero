# Earline · CR-057 Baseline Ledger

This continuation of CR-011 measures the exact CR-053 comparator `ae624c253d422648f35742d084031c4caff70b2b` on the shared Linux Cloud development runtime, with BEAM restricted to four schedulers. Matched synthetic inputs alternated order within each batch. Wall time is local elapsed work, and reductions count work charged to the measuring BEAM process. Reported p95 is nearest rank and equals the observed maximum in these small batches. [Exact comparator](https://github.com/ih8scargo/public_situation_machine_turn_zero/tree/ae624c253d422648f35742d084031c4caff70b2b)

| Stage and condition | n per path | Min / p50 / p95 ms | Median process reductions |
| --- | ---: | ---: | ---: |
| Beam faces, fresh full projection at fixed camera | 16 | 13.930 / 49.895 / 70.624 | 1,548,356 |
| Beam faces, prepared groups, changed face derivation and global ordering | 16 | 1.151 / 1.845 / 34.270 | 106,899 |
| Beam faces, grouping included ahead of changed derivation and ordering | 16 | 17.028 / 54.088 / 66.079 | 1,679,658 |
| Room model, Doorway open, base only | 6 | 115.312 / 133.655 / 170.213 | 18,513,668 |
| Room model, Doorway open, retained Room | 6 | 24.095 / 26.415 / 31.386 | 2,977,553 |
| Room model, Doorway passed, base only | 6 | 123.719 / 134.989 / 156.134 | 18,510,076 |
| Room model, Doorway passed, retained Room | 6 | 22.547 / 34.503 / 48.319 | 2,988,849 |

The Doorway open→passed input changed face and label groups for `doorway:letter-R` only. Global depth order changed. Recomposition used source-piece order to break depth ties and matched the full ordered 2,582 face terms exactly on every comparison. The separate label read compared 62 labels and located the single changed group. The oblique input invalidated 50 face groups and all 62 labels, changed the camera and exercised full projection fallback. The same-camera measured repeat supports reuse only if eligible organization already exists. Organizing in the measured path increased median time versus fresh. The Room timing starts from preexisting retained resources and matched the complete fresh model terms. [Exact geometry producer](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ae624c253d422648f35742d084031c4caff70b2b/lib/public_situation_machine_turn_zero/workshop/room_from_here.ex)

| Native panel stage, six alternating matched pairs | Base min / p50 / p95 ms | Retained min / p50 / p95 ms |
| --- | ---: | ---: |
| Component and model, through creation of rendered term | 115.847 / 129.020 / 307.096 | 34.440 / 39.474 / 108.561 |
| HEEx expansion through `Phoenix.HTML.Safe.to_iodata/1` | 13.396 / 14.375 / 47.536 | 11.964 / 14.758 / 70.971 |
| Flattening iodata to binary | 1.382 / 1.833 / 4.738 | 1.421 / 2.348 / 15.083 |

All matched panel binaries equaled 1,333,419 bytes. A separate changed-revision control updated the revision on 2,712 controls, preserving the control count. The first single pair of complete component, expansion and flattening took 295.653 / 223.245 ms. The six-pair split located the benefit in component and model work. The matched test held the scene, Standing digest and revision constant and used the direct panel call. It measures uncompressed HTML, with no implied LiveView diff or wire saving. Gobbs’s distinct exact witness saw equal 1,204,996-byte HTML, Room base-only / retained median 106.797 / 25.023 ms, face preparation median 1.536 ms versus fresh 35.510 ms, and separately sampled changed-face derivation / ordering of .634 / .552 ms. CR-051’s slower prepared median 39.7 ms versus 35.3 ms fresh and CR-049’s 261.5→50.8 ms are separate workloads. [Gobbs CR-053 source and scoped measurements](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/275768d9cbbf434e0e6c6100f3356a07626a8e2a/docs/engineering/hardening-appliance-hallway/gobbs-cr053-continuing-undertaking/verification.json)

Gobbs’s native Next witness reported 389 request bytes and 451–495 reply bytes at the application-frame boundary, 7.5–61.0 ms loopback send-to-reply and .1–.5 ms synchronous callback. The carried independent CR-055 observation recorded the same byte ranges and 8.3–67.2 ms send-to-reply with .1–.2 ms callback on four application frames. CR-057’s three-layout course qualified gestures, receipts, refused states and Return. It did not newly measure native Next timings. Actual link bytes, WebSocket and TLS/frame overhead, scheduler run queue, heap peaks, query counts, persistent write/log cost, worker lifetime, DOM work, GPU draw and paint timing remain unmeasured in this round. [CR-055 independent Return](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/37#issuecomment-7749680204)

## Prioritized findings for the existing Human course

1. Retain the eligible Room model input first. The open and passed Doorway work shows a materially smaller model cost while the full projected output and controls remain equivalent. Preserve the source and revision that authorize each control. Separate each signed camera, scope and source variant and run the full source path on uncertainty.
2. Consider reusing already organized immutable face groups for a repeated fixed-camera read. Recompute the altered group, retain exact depth and tie ordering and qualify the separate label path before delivering cached labels. Include organization in any native end-to-end timing. Prepared Regard and lifted Pivoting may change camera or chart and require full reprojection.
3. For the two Screens and Harbor, share the verified immutable public reference where eligible. Current acquisitive TURN, elected earlier TERM, private source derivative, camera, phase and outgoing and receiving authority still need explicit validation. A committed TURN may affect both Screen readbacks, and an earlier read must never stand in for the present one. Compare the complete affected and unaffected Card outputs and exact Return before relying on a narrower invalidation.
4. Keep the whole authorized File/Folder integrity check while the current bound governs exercised steps. A candidate cursor should prove equivalent File integrity, safe refusal and revocation, effect on cold and warm source work, unchanged Find, Next and Return coverage, and real scheduled work saved. Collect synthetic staged breakdowns through worker cancellation, decoded frame, actual transfer, DOM and paint before claiming a Human responsiveness gain.

[Human Storybooking and source qualification](qualification.md) · [Prospective Public Field Watch](public-field-watch.md)
