# Run with MIX_ENV=test mix run --no-start witness.exs EARLINE_MATRIX.json.
alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CardThreshold,
  ProjectioningManifold,
  NinthPerch
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[path] = System.argv()
matrix = path |> File.read!() |> Jason.decode!()
[turn5, turn6] = Enum.take(matrix["rows"], -2)
[opening, retained] = matrix["fifth_receipts"] |> Enum.take(-2) |> Enum.map(& &1["binding"])
true = opening["phase"] == "confirmed" and retained["phase"] == "retained"
true = opening["purchase"] == retained["purchase"]
true = retained["fromHead"] == Map.put(turn5["authored"], "turn", 5)
true = opening["fromHead"]["turn"] == 4
true = turn5["tail"] == turn6["tail"]
true = turn6["pin"] == turn6["tail"]["point"]
true = matrix["persisted_finite_matches_native"]

purchase = retained["purchase"]
nil = purchase["fifthPoint"]
[a, b, c, d] = purchase["four"]
u = unit(sub(b, a))
v = unit(sub(d, a))
n = unit(cross(u, v))
center = scale(add(a, c), 0.5)
true = abs(dot(u, v)) < 1.0e-9
true = norm(sub(c, add(b, sub(d, a)))) < 1.0e-9
offsets = Enum.map(purchase["four"], &CardThreshold.chart(&1, center, [u, v, n]))

for {point, offset} <- Enum.zip(purchase["four"], offsets) do
  true = norm(sub(CardThreshold.resolve(offset, center, [u, v, n]), point)) < 1.0e-9

  true =
    norm(sub(CardRelationings.native_point(CardRelationings.point(point, "B"), "B"), point)) <
      1.0e-9
end

lengths =
  for {i, j} <- [{0, 1}, {1, 2}, {2, 3}, {3, 0}, {0, 2}, {3, 1}] do
    norm(sub(Enum.at(purchase["four"], j), Enum.at(purchase["four"], i)))
  end

[xt_from, xt_to] = purchase["xtTowardYt"]
[yt_from, yt_to] = purchase["ytTowardYt"]
true = norm(sub(sub(xt_to, xt_from), sub(yt_to, yt_from))) < 1.0e-9
true = norm(sub(sub(yt_from, xt_from), sub(yt_to, xt_to))) < 1.0e-9

ray = sub(center, NinthPerch.origin())
hit = ProjectioningManifold.incidence(purchase["four"], NinthPerch.origin(), ray)
true = hit.inside and abs(hit.parameter - 1.0) < 1.0e-9
true = abs(dot(unit(ray), n)) < 1.0 - 1.0e-9

structural = turn6["fifth"]["a"]
new_terminal = matrix["onward_road_terminal"]
true = new_terminal["point"] == turn6["tail"]["point"]

terminal_angle =
  :math.acos(dot(new_terminal["direction"], turn6["tail"]["direction"])) * 180 / :math.pi()

# These are existing comparison sources. The Cup rail is not a claim
# that the Human's full Plan View rail has these endpoints.
rail = get_in(CardThreshold.source(), ~w(tongue cup rail))
[a_rail, middle_rail, b_rail] = hd(rail["paths"])
true = norm(cross(sub(middle_rail, a_rail), sub(b_rail, a_rail))) < 1.0e-9

alias PublicSituationMachineTurnZero.Workshop.SnailBody

coil_residual =
  for index <- 0..144, reduce: 0 do
    worst ->
      t = index / 144
      point = SnailBody.arc_point(t)
      reciprocal = CardRelationings.point(point, "B")
      back = CardRelationings.native_point(reciprocal, "B")
      [_x, y, _z] = back
      recovered_t = (-0.55 - y) / 1.5
      max(worst, max(norm(sub(point, back)), abs(t - recovered_t)))
  end

true = coil_residual < 1.0e-9

IO.puts(
  Jason.encode!(%{
    opening_occasion: purchase["establishedAt"],
    receiver: purchase["receiver"],
    center: center,
    axes: [u, v, n],
    ordered_offsets: offsets,
    ordered_lengths: lengths,
    structural_fifth: structural,
    structural_fifth_gap: norm(sub(structural, center)),
    actual_fifth: purchase["fifthPoint"],
    common_terminal: new_terminal["point"],
    road_terminal_direction_difference_degrees: terminal_angle,
    developed: turn6["filed_tail"]["a"]["current"]["length"],
    ordered_reservation: turn6["filed_tail"]["a"]["current"]["extent"],
    signed_departure: turn6["filed_tail"]["a"]["current"]["departure"],
    ninth_center_uv: hit.uv,
    ninth_normal_cosine: dot(unit(ray), n),
    camera: matrix["camera"],
    coil_samples: 145,
    coil_inverse_residual: coil_residual,
    straight_cloth_rail: %{
      source: rail["id"],
      endpoints: [a_rail, b_rail],
      length: rail["length"]
    },
    pointingable: purchase["pointingable"]
  })
)
