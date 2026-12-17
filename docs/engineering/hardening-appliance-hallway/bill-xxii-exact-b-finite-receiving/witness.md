# Detached witnesses and signed operands

The application paths at Bill’s round baseline `31da1fec27140797e0a26730e397587337d4454d` agree with the inherited executable `54d9cbbe0df27897b76172fb728bc93ed4f879c1`. Load the pinned working-tree Elixir modules and only the provisioned Jason dependency. This exercise has no connected authenticated events. The older CR-109 connected election and peer Glyph/Line readbacks retain their attributed scopes. [Previous Bill checkpoint](../bill-xxii-green-joint-build-order/README.md) · [CR-109 fixture evidence](../gobbs-cr109/verification.json)

## Executed finite tests

- **10 detached ExUnit tests passed.** Three CR-109 checks cover two-Screen clipping, finite before/after gap and eligibility of A’s section. Seven signed `SeventhQualification` tests cover separate .01 offices, independent grant/frame, finite order/direction, authenticity, disconnected arcs and once-only elected Tone with its carried closure.
- **2 readout JavaScript tests passed.** The view reports bounded UV and longitudinal depth separately and puts the measured separation on the owning side.
- **Prepared stock arithmetic replayed with native `DirectedSleeve.trace/4` and `ReceivedHailing.depth_gap/2`.** The checked ordered bounds, inverse, UV and measures appear below. B’s private Hailing registration itself was absent from the public evidence.
- **Synthetic Footing arrangement discriminator passed.** For both unit-box end sections spanning x/z `[0,1]`, moving y `[−1,0]` and fixed y `[1,2]`, positive Y travel `[0,3]` enters contact at 1 u with the native tolerance giving `[.999999999,3]`. Setting the adjacent Pocket’s x 1.5 u apart gives positive x clearance 0.5 u throughout, preserving distinct arrangement IDs and returning no installed-clear assertion.
- **Gauge reference clip passed.** The native stock interval was recomputed from all three Cartesian slabs. Both limiting planes are the seat-back’s signed Z bounds `−3.40` and `−3.34 u`. The two hit points are `(3.179591837,1.711632653,−3.4)` and `(3.152653061,1.699387755,−3.34) u`. The reference chord through that stock is `.066900188 u`. This says where the native return segment intersects existing stock. The ordinary paired Road-to-Gauge pose, signed track address, phase and actual producer stay pending. [Native Gauge source](../../../architecture/inspectioning/one-working-machine/fourteenth-gauge-office.json)

| Trace | A t | B t | B UV |
| --- | ---: | ---: | --- |
| 1 | −.145432692 | −.161032916 | (.559567445,.256356229) |
| 2 | −.145432692 | −.006743686 | (.956708058,.256356229) |
| 3 | −.354567308 | −.338967084 | (.440432555,.743643771) |
| 4 | −.354567308 | −.493256314 | (.043291942,.743643771) |

- A ordered face normal `(.502389294,.858362248,−.104015617)`, B `(.397074228,.324878914,−.858362248)`. Both face edges are 4 u. The normal separation intervals of the convex stock are `[.596907081,5.559622148] u` (A) and `[.017423593,3.858111307] u` (B). The extrapolated B hit’s projected edge margin can be as small as `.173167769 u`, while the retained longitudinal interval is empty. That margin describes the material edge extensions at the prepared plane. No positive material clearance exists at the actual elected boundaries from the available record.
- The native forward/reverse trace residual was ≤`1.84×10⁻¹⁵` over both reads. The historical whole transport inverse `5.402578412×10⁻¹⁵` remains independently recorded. The A and B retained Eye and Light rays each missed on native replay. The source has all eight ordered vertices per side, so the affine hull claim follows from the minimum signed endpoint. [Exact archive](../gobbs-cr109/verification.json)

## Reproduce the detached native course

Run from the Bill review-tree root. `PSM_WITNESS_JASON_BEAMS` can point to the provisioned Jason ebin in the current profile.

```sh
source /workspace/.psm-runtime/activate.sh
PSM_WITNESS_JASON_BEAMS=/workspace/public_situation_machine_turn_zero/_build/test/lib/jason/ebin
elixir -pa "$PSM_WITNESS_JASON_BEAMS" -e '
Code.put_compiler_option(:no_warn_undefined, :all)
root = "lib/public_situation_machine_turn_zero/"
paths = ~w(workshop/material_ribbon architecture/card_threshold architecture/card_relationings)
paths = paths ++ ~w(architecture/projectioning_manifold architecture/storybooking_course)
paths = paths ++ ~w(architecture/directed_sleeve architecture/received_hailing architecture/footing_passage)
paths = paths ++ ~w(architecture/sensory_regarding architecture/at_rest_on_on)
for path <- paths, do: Code.require_file(root <> path <> ".ex")

ExUnit.start()
Code.require_file("test/cr109_test.exs")
hall = "docs/engineering/hardening-appliance-hallway/"
Code.require_file(hall <> "bill-xx-seventh-qualification/predicate_test.exs")

alias PublicSituationMachineTurnZero.Architecture.{
  DirectedSleeve, FootingPassage, ProjectioningManifold, ReceivedHailing
}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
data = Jason.decode!(File.read!(hall <> "gobbs-cr109/verification.json"))
bounds = data["directed"]["measured"]["bounds"]

for side <- ~w(issuing receiving) do
  record = data["native"][side]
  section = record["section"]
  [a, b, _, d] = section
  normal = V.unit(V.cross(V.sub(b, a), V.sub(d, a)))
  traces = Enum.map(record["traces"], fn edge ->
    DirectedSleeve.trace(edge["from"], edge["toward"], section, record["chart"])
  end)
  %{side: "before"} = gap = ReceivedHailing.depth_gap(traces, bounds)
  true = Enum.all?(traces, &(&1.hit.inside and &1.hit.parameter < 0))
  distances = for edge <- traces, p <- [edge.from, edge.toward], do: V.dot(V.sub(p, a), normal)
  {low, high} = Enum.min_max(distances)
  true = low > 0
  for name <- ~w(eye light) do
    ray = record["rays"][name]
    %{inside: false} = ProjectioningManifold.incidence(record["screen"], ray["origin"], ray["direction"])
  end
  IO.inspect({side, normal, gap, {low, high}}, label: "Signed stock separation")
end

face = fn y -> [[0,y,0],[1,y,0],[1,y,1],[0,y,1]] end
fixed = %{section: [face.(1), face.(2)]}
moving = %{section: [face.(-1), face.(0)]}
fit = %{basis: [[0,1,0]]}
parent = %{"center" => [0,0,0], "key" => "parent"}
adjacent = %{"center" => [-1.5,0,0], "key" => "adjacent"}
within = FootingPassage.neighbour("within", fixed, moving, fit, [0,3], parent, adjacent)
alongside = FootingPassage.neighbour("alongside", fixed, moving, fit, [0,3], parent, adjacent)
%{parent: "parent", incoming_pocket: nil, contact_interval: [first,3], installed_clear: nil} = within
true = abs(first-1) < 1.1e-9
%{parent: nil, incoming_pocket: "adjacent", contact_interval: nil, installed_clear: nil} = alongside
true = V.norm(V.sub(alongside.offset, [1.5,0,0])) < 1.0e-9
'
node --test test/js/cr109_test.mjs
node --input-type=module <<'JS'
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
const file = "docs/architecture/inspectioning/one-working-machine/fourteenth-gauge-office.json"
const section = JSON.parse(readFileSync(file, "utf8")).returnSection
const from = section.fromThere
const direction = section.towardTwo.map((value, axis) => value - from[axis])
const [minimum, maximum] = section.seatBack.bounds
const slabs = direction.map((component, axis) =>
  [(minimum[axis] - from[axis]) / component, (maximum[axis] - from[axis]) / component]
    .sort((a,b) => a-b))
const enter = Math.max(0, ...slabs.map(slab => slab[0]))
const exit = Math.min(1, ...slabs.map(slab => slab[1]))
assert.ok(Math.abs(enter - 9/49) < 1e-12 && Math.abs(exit - 15/49) < 1e-12)
console.log([enter, exit], (exit - enter) * Math.hypot(...direction))
JS
```

For the Gauge slab computation, write the registered line from source `p` to `q` as `p+t(q−p)`. On each axis sort the two ratios from the filed stock bounds to the direction component. Intersect the three sorted intervals with `[0,1]`. Confirm the source-revision pairing first when a future ordinary Road producer supplies the full Gauge pose. [Ordinary Gauge reference reader](../../../../lib/public_situation_machine_turn_zero/architecture/at_rest_table_gauge.ex#L231)

The connected B metadata/restart read, a current B material ticket, new ordinary witness, Mix/precommit and full executable postflight were unexecuted in this round. The source-only Gate and Hallway checks are reported separately in the [formal Return](../../../architecture/constitutional-invariants/rounds/bill-xxii-exact-b-finite-receiving/return.json).
