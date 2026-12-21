# Read-only comparison in the filed coordinates. No inferred installation.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestRecursive,
  AtRestAxleSection,
  TraversalingPurchase,
  CardRelationings
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [sub: 2, norm: 1, dot: 2, cross: 2, unit: 1]

a = AtRestRecursive.atlas(Map.new(AtRestScene.read().things, &{&1.id, &1}))
e = a.seating.excursion
nil = e.installed
25 = length(e.wall)
%{upper: %{index: 0, hit: false}, lower: %{index: 96, hit: true} = lower} = hd(a.pairs.rows)
near = fn p, q -> true = norm(sub(p, q)) < 1.0e-9 end
near.(lower.a, [4.5, -1, -3])
near.(lower.b, [7.5, 2.02, 1.4])

for {p, q} <- Enum.zip(lower.forward, Enum.reverse(lower.reverse)) do
  near.(p.a, q.a)
  near.(p.b, q.b)
  true = abs(p.t + q.t - 1) < 1.0e-9
end

m = TraversalingPurchase.medium()
ax = AtRestAxleSection.read()
IO.inspect({m["seat"], m["sacral"], ax.axle, hd(ax.floor)})
[x, y] = e.xt
"cb:wedge-A" = x["id"]
"cb:wedge-B" = y["id"]
nil = x["trial"]
vs = fn part -> part["source_mesh"]["vertices"] end

for {[u, v, w], [i, j, k]} <- Enum.zip(vs.(y), y["trial"]) do
  near.([i, j, k], [2.92 + v - 0.16, 0.16 - u + 2.92, w])
  near.([u, v, w], [2.92 - j + 0.16, 0.16 + i - 2.92, k])
end

# Positive minimum inward face distance proves strict interior of convex stock.
margin = fn vertices, faces, point ->
  for face <- faces do
    [p, q, r | _] = pts = Enum.map(face, &Enum.at(vertices, &1))
    normal = unit(cross(sub(q, p), sub(r, p)))
    d = fn z -> dot(normal, sub(z, p)) end
    true = Enum.all?(pts, &(abs(d.(&1)) < 1.0e-9))
    signed = Enum.map(vertices, d)
    sign = if Enum.max(signed) > 1.0e-9, do: 1, else: -1
    true = Enum.all?(signed, &(&1 * sign >= -1.0e-9))
    sign * d.(point)
  end
  |> Enum.min()
end

floor = [2.8, 0.15, -2.9]
shared = [2.92, 0.5, -2.8]
[lo, hi] = hd(ax.floor)
for {l, v, h} <- Enum.zip([lo, floor, hi]), do: true = l < v and v < h

for side <- ["A", "B"] do
  tx = &CardRelationings.point(&1, side)

  for {part, vertices, p} <- [{y, vs.(y), floor}, {x, vs.(x), shared}, {y, y["trial"], shared}] do
    gap = margin.(Enum.map(vertices, tx), part["source_mesh"]["faces"], tx.(p))
    true = gap > 1.0e-9
    IO.inspect({side, part["id"], tx.(p), gap})
    near.(CardRelationings.native_point(tx.(p), side), p)
  end
end

for vertices <- [vs.(x), vs.(y), y["trial"]] do
  max_x = Enum.max(Enum.map(vertices, &hd/1))
  IO.inspect({:axle_x_clearance, hd(hd(ax.axle)) - max_x})
end

# Existing executive operand, without calling closure, lock or sweep.
alias PublicSituationMachineTurnZero.Architecture.FifteenthContraption, as: C
chart = C.authority()
{:ok, %{"appointedContact" => contact}} = C.terminal_contact(chart)
"seat-pan:UP" = contact["face"]
near.(contact["point"], [3.175, 1.1, -3])
[hw, ht, _] = contact["halfProfile"]
near.(sub(contact["toward"], [0, ht, 0]), contact["point"])
{:error, :pedal_contact} = C.terminal_contact(put_in(chart, ["pedal", "bearing"], [0, 1, -1]))
{:error, :pedal_contact} = C.terminal_contact(put_in(chart, ["pan", "face"], "seat-pan:DOWN"))

for vertices <- [vs.(x), vs.(y), y["trial"]] do
  gap = hd(contact["point"]) - hw - Enum.max(Enum.map(vertices, &hd/1))
  true = gap > 0.18
  IO.inspect({:pedal_x_gap, gap})
end
