# Detached empty receiver and signed-reference witness

This witness uses committed public inputs at the Bill review baseline `995d275145bfea96710afd4ca1f285a8af29358b`, the inherited executable `54d9cbbe0df27897b76172fb728bc93ed4f879c1` and Gobbs’s exported B-owned reference at `d8b5bf58f7885cc12fdee2d7d93c62fdbf915b1b`. The pure native constructor consumes a Pocketing frame, address and bearing. It can be numerically compared to the authenticated B preview while receiving no A material or grant. This run reconstructs source geometry without exercising LiveView, B authentication, ordinary persistence or material admission.

| Discriminator | Calculated result |
| --- | --- |
| B `/02` stock-independent face | All four corners exactly match the peer export in order. Area `15.999999999999998 u²`. Native A/B endpoint and basis read, right-handed winding and same-source round-trip agree. Substituting `/01` moves the origin. Reversing corners changes signed area against the native normal. A collapsed edge gives zero area. |
| Prepared B SEVENTH | Native phase-0 face reconstructs all four CR-109 B SEVENTH corners at residual `0 u`. The distinct surface is carried in addition to the B saved TWO face. |
| B Table rim | Finite face chord local U `[−2,−.544047566329784]` at V `−.605` and N `0`. Length `1.455952433670216 u`. The signed rim envelope `[−2.2514672949215435,.734522831670523] u` crosses the face but does not provide authored entry and exit surfaces. |
| Head/Tail fallback pair | Reliable HERE vs S-E-A-M, directions and two source labels preserved. Separation `2 u`, reference edge length `.12 u`. Existing nil-origin, nil-direction and absent-material-PINNING guards retained. |
| Prospective nil / explicit numeric zero | `variance(9,6,nil)` and `variance(9,6,0)` both project to 6 u. One holds `nil` and the other stores a numeric `0` in the particular field. |
| Reciprocal NINTH | A perch `(1.97,3.91,−1)`, B perch `(4.97,4.02,−3.51)` and chart round-trip residual `2.22×10⁻¹⁶ u`. Rail direction `+Z` in B. A perch-directed vertical ray is `2.249644416 u` laterally from rail ZERO. |
| EIGHT / SIX | Exact homologous corner map around the shared floor center and eight signed opposite-diagonal clips. Lower-origin `[1/8,3/4]` and upper-origin `[1/4,7/8]`. Endpoint order, reverse intervals and archived 06-r2 IDs/diagonals verified. |
| Inner U | Civic source address `inscription-letter-13`, purchase 12–13, normalized `[.48,.52]`. The neighboring I/T and T/I identities retain their own addresses. |
| Ordinary OAG reference | The two exported effective tick poses yield proper local transports to the Gauge frame. Their **3.318600685547896 u** separation rules out treating both Road origins as the same Gauge position under one rigid pairing. The exact finite station address remains unbound. |

## Reproduce

From the Bill review-tree root, use the provisioned Jason BEAM package for the native test and the checked-in sources for the math. The Git object for each peer input was already fetched for report readback.

```sh
source /workspace/.psm-runtime/activate.sh
PSM_ZERO_JASON_BEAMS=/workspace/public_situation_machine_turn_zero/_build/test/lib/jason/ebin
elixir -pa "$PSM_ZERO_JASON_BEAMS" -e '
Code.put_compiler_option(:no_warn_undefined, :all)
root = "lib/public_situation_machine_turn_zero/"
paths = ~w(workshop/material_ribbon workshop/room_ribbon architecture/card_threshold architecture/card_relationings)
paths = paths ++ ~w(architecture/computatorium architecture/civic_instrument architecture/responsive_approach)
paths = paths ++ ~w(architecture/projectioning_manifold architecture/conjoint_diorama architecture/furnishing_surface)
paths = paths ++ ~w(architecture/traversaling_purchase architecture/ninth_perch architecture/anchored_projectioning)
paths = paths ++ ~w(architecture/two_arrows architecture/conjoint_zero architecture/storybooking_course)
paths = paths ++ ~w(architecture/directed_sleeve architecture/received_hailing)
for path <- paths, do: Code.require_file(root <> path <> ".ex")

ExUnit.start()
Code.require_file("test/cr109_test.exs")

alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning, CardRelationings, CardThreshold, ConjointDiorama,
  ConjointZero, NinthPerch, ProjectioningManifold, ReceivedHailing, TraversalingPurchase, TwoArrows
}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
peer = "d8b5bf58f7885cc12fdee2d7d93c62fdbf915b1b:docs/engineering/hardening-appliance-hallway/gobbs-bill-xxii-b-receiver/verification.json"
{json, 0} = System.cmd("git", ["show", peer])
published = Jason.decode!(json)["receiver"]
[first,second] = CardThreshold.source()["pockets"]
bearing = published["bearing"]["degrees"]
prior = ProjectioningManifold.inherited_plane(nil)
plane = ConjointDiorama.receiving(second, [0,0], %{"bearing_offset" => bearing}, prior)
point = &CardRelationings.point(&1,"B")
inverse = &CardRelationings.native_point(&1,"B")
delta = fn a,b -> V.norm(V.sub(a,b)) end
same = fn a,b -> true = delta.(a,b) < 1.0e-9 end
corners = Enum.map(plane["corners"], point)
center = point.(plane["center"])
here = point.(CardThreshold.pocket_reference(first,[0,0],"A")["point"])
Enum.zip_with(corners, published["receiver"]["corners"], same)
Enum.zip_with(Enum.map(corners, inverse), plane["corners"], same)
same.(here, published["here"]["point"])
same.(center, published["receiver"]["origin"])
old_archive = Jason.decode!(File.read!("docs/engineering/hardening-appliance-hallway/gobbs-cr109/verification.json"))
{0,_,_,_,nil,seventh} = TraversalingPurchase.seventh_transfer(plane["center"], plane["basis"], %{})
Enum.zip_with(Enum.map(seventh, point), old_archive["native"]["receiving"]["section"], same)

[_, _, inward] = axes = Enum.map(plane["basis"], &V.sub(point.(&1), point.([0,0,0])))
[a,b,c,d] = corners
area = fn [origin, right, _, far] ->
  V.dot(V.cross(V.sub(right,origin), V.sub(far,origin)),inward)
end
true = abs(area.([a,b,c,d])-16) < 1.0e-9
true = area.([a,d,c,b]) < 0
true = area.([a,a,c,d]) == 0
wrong = ConjointDiorama.receiving(first,[0,0],%{"bearing_offset" => bearing},prior)
true = delta.(wrong["center"],plane["center"]) > 1.0
nil = ReceivedHailing.prepare(nil,nil,nil,nil,nil)

rim = published["second_table"]["path"]
dist = fn p -> V.dot(V.sub(p,center),inward) end
hits = Enum.flat_map(Enum.chunk_every(rim,2,1,:discard), fn [a,b] ->
  da = dist.(a)
  db = dist.(b)
  if da*db < 0, do: [V.add(a,V.scale(V.sub(b,a),da/(da-db)))], else: []
end)
[[u0,v0,_],[u1,v1,_]] = Enum.map(hits,&CardThreshold.chart(&1,center,axes))
true = u0 < -2 and u1 > -2 and u1 < 2
true = abs(v0+0.605) < 1.0e-9 and abs(v1-v0) < 1.0e-9
true = abs(u1+2-1.455952433670216) < 1.0e-9

%{"precedingPinning" => %{"point" => head}} = TwoArrows.head(%{},nil)
%{"landmark" => tail,"origin" => nil,"direction" => nil,"predecessor" => nil} = TwoArrows.held(nil)
%{"edge" => [e0,e1],"actualPinning" => nil} = ProjectioningManifold.prospective_tail(nil)
true = abs(delta.(head,tail)-2) < 1.0e-9
true = abs(delta.(e0,e1)-0.12) < 1.0e-9
%{material_head_confirmation: nil,material_tail_pinning: nil} = ConjointZero.signed_resolution()
none = AnchoredProjectioning.variance(9,6,nil)
zero = AnchoredProjectioning.variance(9,6,0)
true = none["particular"] == nil and zero["particular"] == 0 and none["three"] == zero["three"]
rail = NinthPerch.reciprocal_regard()
true = rail.residual < 1.0e-9
IO.inspect({here,center,axes,area.(corners),{u0,u1,v0}}, label: "B-local native reference")
IO.inspect({head,tail,point.(head),point.(tail),rail}, label: "Fallbacks and signed NINTH")
'
node --input-type=module <<'JS'
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {execFileSync} from "node:child_process"
const get = path => JSON.parse(readFileSync(path))
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-9)
const norm = (a,b) => Math.hypot(...a.map((x,i)=>x-b[i]))
const world = get("docs/architecture/inspectioning/machine-atlas/source-world.json")
const [eMin,eMax] = world.eight, [sMin,sMax] = world.six
const p = [(eMin[0]+eMax[0])/2,eMin[1],(eMin[2]+eMax[2])/2]
const toB = ([x,y,z]) => [x+3,z+5.02,.4-y]
const toA = ([x,y,z]) => [x-3,.4-z,y-5.02]
const clips = new Map()
for (const z of [1,0]) for (const [x,y] of [[0,0],[0,1],[1,1],[1,0]]) {
  const bits = [x,y,z]
  const from = bits.map((b,i)=>b?eMax[i]:eMin[i])
  const to = bits.map((b,i)=>b?eMin[i]:eMax[i])
  const six = bits.map((b,i)=>b?sMax[i]:sMin[i])
  near(norm(six,from.map((v,i)=>p[i]+.75*(v-p[i]))),0)
  near(norm(toA(toB(from)),from),0)
  near(norm(toA(toB(six)),six),0)
  const slabs = from.map((v,i)=>[(sMin[i]-v)/(to[i]-v),(sMax[i]-v)/(to[i]-v)].sort((a,b)=>a-b))
  const entry = Math.max(...slabs.map(row=>row[0])), exit = Math.min(...slabs.map(row=>row[1]))
  near(entry, y ? .25 : .125); near(exit, y ? .875 : .75)
  clips.set(bits.join(""),[entry,exit])
}
for (const [key,[entry,exit]] of clips) {
  const reverse = clips.get([...key].map(bit=>bit==="0"?"1":"0").join(""))
  near(reverse[0],1-exit); near(reverse[1],1-entry)
}
const signed = get("docs/engineering/hardening-appliance-hallway/bill-xx-fitment-atlas/corners.json")
assert.deepEqual(signed.entrances.map(row=>row.id),["LL","UL","UR","LR"])
for (const row of signed.entrances) {
  near(norm(toB(row.chart_a.from),row.chart_b.from),0)
  near(norm(toB(row.chart_a.toward),row.chart_b.toward),0)
}
assert.notDeepEqual(signed.local_diagonals.a,signed.local_diagonals.b)
const source = get("priv/grounding/eighteenth/civic-registration.json").registration.inscription.letters
assert.deepEqual([11,12,13,15,16].map(index=>source[index-1].letter),["I","T","U","T","I"])
const u = source[12]
near(u.samples[0].purchase/25,.48); near(u.samples.at(-1).purchase/25,.52)
const oag = "66627237dda268be0187a21cb9c54588f3e8c169:docs/engineering/hardening-appliance-hallway/gobbs-bill-xxii-oag-tick/verification.json"
const {ticks} = JSON.parse(execFileSync("git",["show",oag]))
assert.equal(ticks.length,2)
assert.ok(ticks.every(tick=>tick.stationArrival===null))
const residual = norm(ticks[0].roadPose.origin,ticks[1].roadPose.origin)
near(residual,3.318600685547896)
console.log("Eight signed solid clips, preserved FOUR corner IDs, native U and OAG datum separation",residual)
JS
node --test test/js/cr109_test.mjs
```

The material finite fit, B-authenticated local Return and reload, mounted EIGHT/SIX, and paired ordinary Gauge station remain unexecuted. The native positive is a detached geometry witness. Earline’s connected prepared face came through A’s authorized offer, a different execution boundary. [B connected preparation][preview] · [Exact Invariants Return][return]

[preview]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d8b5bf58f7885cc12fdee2d7d93c62fdbf915b1b/docs/engineering/hardening-appliance-hallway/gobbs-bill-xxii-b-receiver/README.md
[return]: ../../../architecture/constitutional-invariants/rounds/bill-xxii-empty-receiver-holding-zeroes/return.json
