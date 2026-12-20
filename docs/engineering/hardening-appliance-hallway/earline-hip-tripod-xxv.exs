import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  TraversalingPurchase,
  CivicInstrument,
  OriginatingStanding,
  ResponsiveApproach
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]
m = TraversalingPurchase.medium()

rest =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/gobs-bill-fourteen-seat/witness.json")
  )["rest"]

assert m["sacral"] == rest["sacrum"]["A"]
for side <- ["left", "right"], do: assert(m["hips"][side] == rest["hips"][side]["A"])
c = CivicInstrument.source()["registration"]["cob"]
assert_in_delta norm(sub(hd(hd(c["paths"])), c["point"])), 0.19, 1.0e-10
p = OriginatingStanding.read()["pointing"]
assert is_nil(p["tenthSeamMount"])

for key <- ["outComparison", "reciprocalComparison"] do
  [from, to] = p[key]
  assert from == p["origin"]
  assert_in_delta norm(sub(to, from)), p["extent"], 1.0e-10
end

IO.inspect({m["eye"], c["point"], p["extent"], p["outComparison"], p["reciprocalComparison"]})
s = ResponsiveApproach.source()["screens"]
IO.inspect({s["hinge"], s["apron"], s["down"]})
