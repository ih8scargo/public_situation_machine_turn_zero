# CR-135 · Reproduction and evidence boundaries

[Return](README.md) · [Ledger](ledger.md) · [Executable 765c8304](https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/765c8304751040b88c93f8c20a57bfea10ddfe45) · [Tests](../../../../test/js/cr135.mjs)

## Read the public synthetic pair

Run from the repository root on the sealed review branch. The following commands need only Node and the checked-in evidence. They do not start the appliance or open any private material.

```sh
D=docs/engineering/hardening-appliance-hallway/gobbs-cr135
node --test test/js/cr135.mjs
node "$D/plates.mjs"
node --input-type=module - "$D" <<'JS'
import {readFileSync} from "node:fs"
import assert from "node:assert/strict"
const dir = process.argv[2]
const {calculate} = await import("./"+dir+"/witness.mjs")
const saved = JSON.parse(readFileSync(dir+"/verification.json"))
const actual = JSON.parse(JSON.stringify(calculate()))
for(const key of Object.keys(actual)) assert.deepEqual(actual[key],saved[key])
console.log(saved.election,actual.purchaseConstraint)
JS
```

The comparison reads the exact checked-in capture and the original Rail source. The plate script also checks the two ordered HERE frames against both Road departures. SVG coordinates serve only as projections. The 3D values, signs and bounds are available in [witness.json](witness.json) and [verification.json](verification.json).

## Fresh connected capture

Only the existing isolated synthetic CR-130 fixture can furnish the pair for this test. In its authorized local test environment set `PSM_CR135_EVIDENCE` to a separate private output path in addition to its normal outputs. The optional [hook](../../../../test/browser/cr130_fixture.exs#L221-L244) invokes [CR135Fixture](../../../../test/browser/cr135_fixture.exs). It adds no acquisition. Do not publish the fixture’s authentication file. The existing fixture subsequently tests the synthetic successor and the extra guard expects the prior read to fail. Supply the fresh geometric output as the sole argument to `node "$D/plates.mjs"` to compare against the public snapshot. Two captures here compared equal as parsed data. Object key order differed after recompilation. Array order remains significant.

The first attempted repeated capture after succession encountered an unavailable receipt. The final hook captures once and checks refusal explicitly. The numerical controls reject a reversed material sequence, reversed winding, mirrored orientation, substituted A, wrong H, changed phase, wrong TERM, reversed authored order, stale Rail revision, shifted helix phase and lost presentation. They also exercise coplanar overlap, disjoint planes, a transverse cut and a tangent that misses the bounded patch. The pinned snapshot check provides reproducibility only. Live authority remains in Grounding.

## Supplemental native readings

I exported the following independent native values from the same application. The fixture export and these native readings have different jobs. No additional interpretation of the Gallery curve is needed to recover the prepared station sequence.

```elixir
alias PublicSituationMachineTurnZero.Architecture.{HelicalNext,NeedleMixingRegarding,ProjectioningLaw}
alias PublicSituationMachineTurnZero.Workshop.{CubicalConstruction,HereWedging}
ref=HelicalNext.reference()
trial=HereWedging.model().snail
gauges=for label <- ~w(FOUR SIX EIGHT) do
 g=CubicalConstruction.gauge(label)
 Map.take(g,[:candidate,:signed_radius_difference,:parameter,:source_to_cubical])
end
w=%{prepared: ref.stations,pitch: ref.next_pitch, gauges: gauges, ceiling: Map.take(trial,[:height_range,:fits_six_height,:sixth_purchase,:scale]),terminal: Map.new(~w(A B),&{&1,NeedleMixingRegarding.terminal_orientation(&1)}),projection: Map.take(ProjectioningLaw.read(%{opened_yt_toward_yt: nil}),[:half_turn,:gallery,:opening])}
IO.inspect(w, limit: :infinity)
```

For each prepared row use phase 2π − degrees·π/180. Check the point and radial against the signed source and the tangent against the reversed analytic derivative. The ledger flags phases outside the retained descending interval. For each entry and exit face apply the chosen frame to its four corners, then record depth and inward margin of each prepared point as in [the ledger](ledger.md). The supplementary Seat comparison uses [Bill’s independent values](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b6a0dd6f970c27107411ea8c70e85a986b5013ba/docs/engineering/hardening-appliance-hallway/bill-cr134/witness.json) in each corresponding chart.

## Actual verification

The [Harbor](../../../../test/browser/cr115.mjs) and [TURN 2 Card](../../../../test/browser/cr124.mjs) ran at 1280×920 pointer, 390×844 touch and 844×390 keyboard. The first keyboard Harbor restart timed out after 60 seconds waiting for the authenticated page of the second profile. A fresh private server with the same retained profiles and signing context passed. That retry does not identify the cause of the timeout. The [adverse Harbor](../../../../test/browser/cr109.mjs) and [editor](../../../../test/browser/cr132_editor.mjs) checks also passed, including restarts. A supplemental pointer check discarded the local chart comparison during the abbreviated response. A fresh authorized full response restored identical data. Changing the source cleared the previous presentation.

The ordinary nine-locality check refused BUTTONING. The pulse advanced from 1 to 11 without an acquired TURN. The positive issuer succession occurred in the isolated synthetic regression only. In the separate directed exchange the receiver stayed at TURN 0. The shorter editor replay preserved focus, pose and stale refusal. The longer CR-118 hidden-input observation remains open.

The [prior CR-132 record](../gobbs-cr132/README.md) retains the matching four Helmet hashes and lower call counts, the two negative civic margins, eight adverse J06 material traces and the finite Light miss of 2.498750747. No new performance measurement. The eight J06 material traces and eight optical comparisons have separate identities. The Human’s connection to the EIGHT Bearings remains distinct from a signed assignment of every face. No code change under lib or assets.
