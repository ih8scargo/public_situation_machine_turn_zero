# Verification and reproduction

Computational runs used the exact native tree at **`d6e37b6b165f369da9bcdaa40cbe79e14483495f`**. The separately installed entrance served **`9004965a38256989fd43fe004f97ba5542e96166`**.

| Verification | Disposition |
| --- | --- |
| Status, standing, appointment, checkout, service and connected browser identity | **PASSED**. Responsive candidate, active user service, legacy accepted predecessor `3eb98bfa37b3431eed2a72486cda7059b9d9837d`. |
| Passive fresh Chromium entrances at 1180 × 920, 390 × 844, 844 × 390 | **PASSED** for square aspect ratio and COB presence at both routes. **FAILED** for full square fit at integrated desktop/landscape and installed landscape. This supplies specific evidence for HU-02/03 and APL-09/10. |
| Existing connected Originating fixture | **PASSED** desktop and touch portrait, from fresh entry. ROOMING/01 at native Pocketings 01 and 02 respectively, then authored G at signed computational TURN 1. Includes stale/off-footprint and repeated-sweep checks, alternate-source refusal and both Groundward formats. After Phoenix restart the exact section and Cabinet identity from TURN 3, with preceding TURN 2, were recovered. The TURN 1 finite station account still reports open closure. |
| Native finite Seat witness | **PASSED** decoded JSON structural equality with the pinned witness, including its measured refusal. |
| `mix precommit` at the pinned computational tree | **PASSED** against separate migrated PostgreSQL. The 11 local filing tests passed. ExUnit ran 520 tests, zero failures, one skipped. |
| `mix precommit` on the publication branch | **FAILED** at the inherited exact Seat source-inventory assertion. It compares the entire later tree against the pinned Seat inventory and sees the four new Inspectioning files. The source gate and its historical inventory retain their original bytes. The publication changes only the Inspectioning index and report artifacts. |
| Ordinary Human Furnishing | **NOT EXECUTED** as an acceptance run. The measured viewport failures and diagnosed Viewing limitations are open. Physical device feel, cross-engine parity, full keyboard operation, authenticated operation on the installed route and protected physical passage remain outside this executed scope. |

[Measurements](measurements.json) · [Inherited connected witness](../../../../test/browser/gobs_inaugural.mjs) · [Native Seat witness and plate](../gobs-bill-fourteen-seat/README.md)

The passive witness measures CSS rectangles after LiveView connects and fonts settle. Coordinates are `[x, y, width, height]` in CSS pixels. Rendered control names come from elements with layout rectangles and serve as an inventory. Viewport containment and accessibility require their own checks. No passive browser page errors were recorded.

## Reproduce

1. Compare the exact installed appointment and checkout with the read-only status and service results. The passive witness uses fresh browser contexts and activates no controls.

   ```sh
   curl --noproxy '*' -fsS http://127.0.0.1:4310/machine/status
   curl --noproxy '*' -fsS http://127.0.0.1:4310/machine/standing
   systemctl --user show public-situation-machine.service -p ActiveState -p SubState -p ExecStart
   PSM_BROWSER_MACHINE_URL=http://127.0.0.1:4310/machine \
   EIGHTEENTH_EXPECT_BUILD=9004965a38256989fd43fe004f97ba5542e96166 \
   node docs/architecture/inspectioning/gobbs-one-working-machine/opening.mjs
   ```

   Set `STEERING_PLAYWRIGHT` to the installed Playwright module path if needed, and `STEERING_CHROMIUM` to a compatible browser executable if Playwright's default browser is unavailable. For a later installed appointment, record its full SHA as the expected build and keep that distinction in the result.

2. Use a separate clean checkout at the computational SHA and the [development prerequisites](../../../development.md). Run `mix assets.build` and migrate a disposable development database prefixed `psm_eighteenth_candidate_` plus a distinct test database. Use the [Twenty-Eighth workflow step](../../../../.github/workflows/constitutional-gate.yml) for the exact alternate source inventory, private session secret and Cabinet setup. Start with `mix run --no-start --no-halt scripts/eighteenth-responsive-private.exs`, setting `PSM_DIORAMA_FIXTURE=true`, `PSM_ROUND27_WITNESS=true` and `PSM_TWENTY_EIGHTH_WITNESS=true`. The tested route is `http://127.0.0.1:4340/machine`. The fixture processes were stopped after verification.
3. Point the publication checkout's passive witness at the isolated route and use the exact computational SHA. From the native checkout run `node test/browser/gobs_inaugural.mjs`. Restart the isolated Phoenix service with the same development database, private secret, Cabinet and restart record, then run `node test/browser/gobs_inaugural.mjs recover-sixth`. The browser verifier compares native Section and Cabinet references within the same run. A fresh run generates distinct owner and material IDs.
4. Run `MIX_ENV=test mix run --no-start docs/architecture/inspectioning/gobs-bill-fourteen-seat/witness.exs` and compare decoded JSON with its sibling `witness.json`. Run `mix precommit` with the separately migrated test database. The first connected attempt lacked the alternate resource root and stopped at Groundward Return. The successful retry used the workflow’s source inventory. The first precommit attempt lacked the isolated test database. The successful retry provisioned it explicitly.

Full fixture logs and custody remain private. GitHub carries the public summary, witness and reproduction instructions.
