# Gobbs · Deterministic COB and ONE axle

## Receiving Return

The Human delivered the [XXV THREE-PACK](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b4424f9ef754438fdc6b51580fb221cdcffd3594/docs/correspondencing/conjoint-recommissioning-xxv-deterministic-cob-common-axle-groundward-rereferencing-2026-12-19.md) to the continuing Gobbs Office. It carries both earlier PRINTs and the [previous source findings](seat-steering-recovery.md) forward. [Governing AGENTS.md](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/4d312b228fe9d5132b1a248e9a1bf01a7c4e0196/AGENTS.md) (blob 288935767debde28f9240554b91e9c1c1cb30ce4) and [Engineering Coming-Aboard](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e62c90232c1c0604ddf5300442d9b13fb4b0ae88/docs/engineering/hardening-appliance-hallway/engineering-coming-aboard.md) govern. Clean Gobbs Cloud baseline 05c3e0c7, [entry](../../../architecture/constitutional-invariants/rounds/gobbs-common-axle-cob/entry.json) at 1b637f5f. Source preflight passed with 138 dependencies.

XT and YT share ONE axle. Keep the reliable reference straight and curvature FOR PRETENDING. Steering Wheel next is FOR Regarding through NINE Facetings. Neither an idle interval nor a change of view elects RE-STEP. Recover the original targets, signed offsets, reciprocal response and actual COB guard before claiming any coupling. Keep the prepared invitation exact.

> When you are feeling ready from here, you may begin.

AT REST YELLOW. Human Furnishing suspended. RE-SOUNDING PENDING UN-BUTTONING. Outside-Floor FOR PRETENDING. All inherited holds continue. This receipt establishes delivery only.

## Interim Engineering Return

**A nine-position control exists on the Engineering Diorama.** It samples a circuit about the fixed Post, with the start repeated at the end. Its nine positions alone cannot establish nine distinct Facetings about the transverse SEAM.

### Steering and the adverse direction change

- [Diorama controls][controls] expose horizontal steering on the ordinary route. The separate Post bearing and Reciprocal Post buttons are inside the Engineering comparison panel. The [pointer handler][drag] converts horizontal distance to an angle. The [detached view][view] takes the selected pivot, source, revision and world direction and checks the swept Eye against scene stock. The [registered axis][axis] uses the Groundward foot [3, 0, −3] and +Y, with fitting still YELLOW.
- [Rotation next and back][buttons] each step modulo nine within their own order. [Rotation][rotation] loads one of [18 comparison poses][poses], keeping an existing selection when present. HERE–THERE uses 0° through 360° in 45° steps. THERE–HERE reverses that list. All 18 records retain one selection and one rest digest. The [eight sectors][sectors] address pipe surfaces. Card navigation, NAV and Rail have separate handlers.
- **Adverse** — at HERE–THERE index 3 (135°), pressing the other order selects THERE–HERE index 0 (360°). The two recorded Eye positions differ by 7.8529760263 units. This is an order restart, not an inverse step from that occurrence. The calculation follows the handler and data. No browser click is claimed.
- Ran the native [sweep function][sweep] on all 16 directed intervals with empty synthetic stock, repeated each, then inverted from each resulting Eye. Maximum position error was 8.89 × 10⁻¹⁶ units or less. Zero input preserved the Eye. A zero radius refused motion. With a synthetic opaque wall at x = 2.7 the first forward sweep stopped at 2.5°. This isolates the math. Loaded clearance, the original three-region target, the transverse SEAM assignment, actual Motor Card and receiver linkage, and the inverse from a changed order remain open.

### ONE axle and the first missing binding

The [prior measured gap](seat-steering-recovery.md) stands. The common reference does not fill the bore. [RailContinuity][rail] reads Chaining from the selected anchored turn, Stringing from furnished versions, and the reference from [CardThreshold stock][stock] at tongue → cup → rail. That stock identifies sail-cloth:acquisitions/1-to-3, length 0.96, midpoint [3, 1.81, −3.49], direction +X. Relative to the Post at the same height the midpoint differs by [0, 0, −0.49]. This is a coordinate comparison only. It supplies neither a keyed Seat attachment nor an authorized XT/YT offset schedule. Retain the same axle, a straight reference and separate Stringing and Chaining records. A still needs the installed coupling and ordered square attachments before B inherits them.

### COB and voluntary RE-STEP

The exact invitation above was absent from the searched lib, assets/js and priv text. No new opening has been installed. [Regarding][lock] submits ordinary_regarding. A [separate sweep][guard] requires a matching lock token, Face A and downward geometry. [Eligibility][eligible] binds Holding, authored draft, address, pocket, sequence and source. The release check remains synthetic-only.

The isolated Elixir probe accepted the geometric boundary from [300,108] to [300,140]. Eight requests failed before an operative call. Wrong token and wrong Face returned the lock refusal. Late start, short stroke, equal diagonal, off-screen endpoint, missing origin and idle stroke returned the direction refusal. Only the three named modules were loaded. Compiler warnings for uncalled application dependencies were expected. No owner, authenticated event, persisted TURN or measured Lanterning latency is claimed.

**Still open** — actual prepared invitation and Toy Box/Needle path, signed offset election and resulting Groundward RE-REFERENCING, Bellows/Bar, Letter Caging, reciprocal owner-local responses, explicit single RE-STEP and COB receipt, render timing and the separate measured budgets. No application source changed. The protected FOUR A and all holds continue.

### Reproduce the isolated checks

At executable 57d3c4242f37fb153e5391dbdfae5ad990d25495, run the first block as Node module input from the repository root.

```js
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
import {sweepRegarding} from './assets/js/workshop/floatationing/inspection.js'
const data=JSON.parse(readFileSync('priv/floatationing/commissioning-90544.json'))
const poses=data.roundabout, axis=[0,1,0], open={surfaces:[]}
const gap=(p,q)=>Math.hypot(...p.map((v,i)=>v-q[i]))
const pivot=poses[0].anchor
assert.equal(poses.length,18)
assert.equal(new Set(poses.map(p=>p.selection)).size,1)
assert.equal(new Set(poses.map(p=>p.rest_digest)).size,1)
console.log(poses.map(p=>p.angle_about_plus_Y))
let worst=0
for (const offset of [0,9]) {
  const leg=poses.slice(offset,offset+9)
  for(let i=1;i<9;i++){
    const start=leg[i-1].eye, end=leg[i].eye
    const angle=(leg[i].angle_about_plus_Y-leg[i-1].angle_about_plus_Y)*Math.PI/180
    const result=sweepRegarding(open,start,pivot,axis,angle)
    assert.deepEqual(result,sweepRegarding(open,start,pivot,axis,angle))
    assert.equal(result.angle,angle)
    const back=sweepRegarding(open,result.eye,pivot,axis,-angle)
    worst=Math.max(worst,gap(result.eye,end),gap(back.eye,start))
  }
}
console.log('worst',worst,'direction switch at index 3',gap(poses[3].eye,poses[9].eye))
assert(worst<1e-12)
const eye=poses[0].eye
assert.deepEqual(sweepRegarding(open,eye,pivot,axis,0).eye,eye)
assert.equal(sweepRegarding(open,pivot,pivot,axis,Math.PI/4).angle,0)
const wall={id:'test',face:[[2.7,0,-9],[2.7,4,-9],[2.7,4,-6],[2.7,0,-6]]}
const blocked=sweepRegarding({surfaces:[wall]},eye,pivot,axis,Math.PI/4)
assert.equal(blocked.obstruction.id,wall.id)
console.log('last admitted degrees',blocked.angle*180/Math.PI)
```

Save the next block as a temporary .exs file. Run Elixir with -r for lib/public_situation_machine_turn_zero/workshop/material_ribbon.ex, then architecture/inaugural_coming_aboard.ex and architecture/at_rest_restep.ex under the same application directory, followed by that file.

```elixir
alias PublicSituationMachineTurnZero.Architecture.AtRestRestep, as: R
true = R.upper_sweep?([300,108], [300,140])
lock = %{token: "sample", command: %{}, pending: nil}
base = %{"token"=>"sample","face"=>"A","from"=>[300,108],"toward"=>[300,140]}
for patch <- [%{"token"=>"other"},%{"face"=>"B"},%{"from"=>[300,109]},
              %{"toward"=>[300,139]},%{"toward"=>[332,140]},
              %{"toward"=>[300,601]},%{"from"=>nil},%{"toward"=>[300,108]}] do
  {:error, reason} = R.sweep(nil, %{}, nil, lock, Map.merge(base,patch), :legacy)
  IO.puts(reason)
end
```

[controls]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero_web/live/diorama_at_rest_live.ex#L300-L375
[drag]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/workshop/floatationing/diorama.js#L1592-L1646
[view]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/workshop/floatationing/diorama.js#L559-L593
[axis]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/floatationing/diorama.ex#L141-L146
[buttons]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/workshop/floatationing/diorama.js#L1344-L1376
[rotation]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/workshop/floatationing/diorama.js#L717-L722
[poses]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/priv/floatationing/commissioning-90544.json
[sectors]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero_web/live/diorama_at_rest_live.ex#L257-L269
[sweep]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/workshop/floatationing/inspection.js#L65-L84
[rail]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/rail_continuity.ex#L12-L49
[stock]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/priv/grounding/twentieth/twentieth-c-relationings.json
[lock]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/at_rest_restep.ex#L52-L99
[guard]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/at_rest_restep.ex#L100-L134
[eligible]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/at_rest_restep.ex#L356-L409
