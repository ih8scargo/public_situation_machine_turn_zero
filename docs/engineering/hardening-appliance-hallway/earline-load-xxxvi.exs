# After acknowledged receipt only. No lock, sweep, event, TURN or material change.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestFitment,
  AtRestGlass,
  CardRelationings,
  Computatorium,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.OneCubicalDoorway

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [sub: 2, add: 2, norm: 1, dot: 2, cross: 2, scale: 2, unit: 1]

near = fn a, b -> true = abs(a - b) < 1.0e-9 end
same = fn a, b -> near.(norm(sub(a, b)), 0) end
near.(OneCubicalDoorway.unit_half_extent(), 0.5)
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
stock = sources["projectioning-crossing"]
course = Map.new(Computatorium.registration().inscriptions, &{&1.id, &1.points})
[start, knee] = course["half-here"]
[^knee, finish] = course["half-across"]
near.(norm(sub(knee, start)), 0.5)
near.(norm(sub(finish, knee)), 0.5)
near.(dot(sub(knee, start), sub(finish, knee)), 0)
IO.inspect({:ordered_halves, start, knee, finish})
%{across: x, up: y, out: z} = Computatorium.axes()
vol = dot(x, cross(y, z))

resolve = fn d ->
  c = for {u, v} <- [{y, z}, {z, x}, {x, y}], do: dot(d, cross(u, v)) / vol
  recovered = Enum.zip_with([x, y, z], c, &scale/2) |> Enum.reduce(&add/2)
  same.(recovered, d)
  c
end

p = OriginatingStanding.read()["pointing"]
nil = p["tenthSeamMount"]
[o, t] = p["outComparison"]
[^o, r] = p["reciprocalComparison"]
same.(sub(t, o), sub(o, r))
near.(norm(sub(t, o)), p["extent"])
IO.inspect({:originating_reference, o, t, resolve.(sub(t, o))})
%{here: here, over_across: there} = AtRestFitment.reservations()
initial = ResponsiveApproach.initial()
nil = initial.pointer
pointed = ResponsiveApproach.command(initial, "point", %{"x" => 300, "y" => 300})
q = pointed.pointer
^initial = ResponsiveApproach.command(pointed, "return", %{})
near.(q.extent, norm(sub(q.tip, q.cob)))
from = sub(q.tip, scale(unit(sub(q.tip, q.cob)), here))
glass = AtRestGlass.traversaling_reservation("A")
near.(glass.extent, there)

for {label, u, v} <- [{:pointer_here, from, q.tip}, {:over_across, glass.from, glass.toward}] do
  near.(norm(sub(v, u)), 0.01)
  IO.inspect({label, u, v, resolve.(sub(v, u))})
end

for chart <- ["A", "B"] do
  f = &CardRelationings.point(&1, chart)
  g = AtRestGlass.traversaling_reservation(chart)
  same.(g.from, f.(glass.from))
  same.(g.toward, f.(glass.toward))

  for v <- [from, q.tip, o, t, r, start, knee, finish],
      do: same.(CardRelationings.native_point(f.(v), chart), v)

  c = ProjectioningManifold.crossing_regard(stock, chart)
  nil = c.installed_crossing
  nil = c.common_square_binding

  for {id, diag} <- c.diagonals do
    [a, b] = diag.halves
    same.(a.toward, c.center)
    same.(b.from, c.center)
    near.(a.extent, b.extent)
    near.(a.extent + b.extent, diag.chord)
    IO.inspect({chart, id, c.edge_extent, a.extent, a.from, c.center, b.toward})
  end
end

# Finite stock control. A positive projection gap separates the whole sampled
# convex hull from the entire shaft, independent of how its strips triangulate.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestInscriptioning,
  HelicalNext,
  TraversalingPurchase,
  RibbonSection
}

shaft = TraversalingPurchase.medium()["needle"] |> Enum.take(2)
[a, b] = shaft
IO.inspect({:filed_shaft, a, b, norm(sub(b, a))})

compare = fn side ->
  f = &CardRelationings.point(&1, side)
  [s, t] = signed = Enum.map(shaft, f)
  d = sub(t, s)
  control = RibbonSection.needle_cage_comparison(signed, side)
  nil = control.supported_contact

  IO.inspect(
    {side, :letter_cage, control.intersection.parameter,
     control.intersection.signed_distance_from_tip}
  )

  for cage <- AtRestInscriptioning.cages(HelicalNext.reference().roundabout, side) do
    %{anchor: p, edges: rows, basis: [_, _, n]} = cage.signed
    points = Enum.concat(rows)

    for [v, w] <- rows do
      true = norm(sub(v, w)) > 0
    end

    origin = sub(p, s)
    nearest = add(s, scale(d, min(1, max(0, dot(origin, d) / dot(d, d)))))
    axis = unit(sub(p, nearest))
    lower = Enum.min(Enum.map(points, &dot(sub(&1, s), axis)))
    upper = max(0, dot(d, axis))
    gap = lower - upper
    true = gap > 0
    # Test whether a vertex and the first shaft endpoint attain the
    # separating bound. If so their segment is a minimum-distance witness.
    {v, i} = Enum.with_index(points) |> Enum.min_by(fn {v, _} -> norm(sub(v, s)) end)
    u = unit(sub(v, s))
    bound = Enum.min(Enum.map(points, &dot(sub(&1, s), u))) - max(0, dot(d, u))
    if cage["letter"] in ["O", "N"], do: near.(bound, norm(sub(v, s)))

    best =
      for [left, right] <- rows do
        direction = sub(right, left)
        k = min(1, max(0, dot(sub(s, left), direction) / dot(direction, direction)))
        pos = add(left, scale(direction, k))
        dir = unit(sub(pos, s))
        low = Enum.min(Enum.map(points, &dot(sub(&1, s), dir))) - max(0, dot(d, dir))
        {low, norm(sub(pos, s)), k, pos}
      end
      |> Enum.max_by(&elem(&1, 0))

    near.(elem(best, 0), elem(best, 1))
    IO.inspect({:best, cage["letter"], best})
    IO.inspect({:vertex, side, cage["letter"], i, v, bound, norm(sub(v, s))})
    parameter = if abs(dot(d, n)) > 1.0e-9, do: dot(origin, n) / dot(d, n)
    IO.inspect({side, cage["id"], length(points), axis, gap, parameter})
    {cage["id"], gap}
  end
end

for {{id, g1}, {other, g2}} <- Enum.zip(compare.("A"), compare.("B")) do
  ^id = other
  near.(g1, g2)
end
