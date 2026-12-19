# Insert after the native receipt's signed parameters and CardRelationings alias.
alias PublicSituationMachineTurnZero.Architecture.{SameMaterialSource, SameMaterialCourse}
stock = cards(issuer.token)
%{turn: turn, binding: %{term: term}, marks: marks} = SameMaterialSource.read(stock)
faces = fn start, count -> SameMaterialCourse.selected_faces(stock, turn, term, start, count) end
chosen = faces.(4, 6)
assert chosen.bounds == rec.bounds and rec.bounds == [3, 9]
whole = faces.(1, length(marks))
assert whole.bounds == [0, length(marks)]
assert rec.issuing.provenance != rec.receiving.provenance
assert is_nil(rec.finite_receiving.mounted_width)
IO.inspect({:localities, rec.issuing.here, rec.receiving.here, Map.keys(review)})

for chart <- ["B", "A"] do
  project = fn p -> CardRelationings.point(p, chart) end
  [o, j, _, k] = Enum.map(rec.receiving_native, project)
  normal = V.unit(V.cross(V.sub(j, o), V.sub(k, o)))
  plane = fn p -> V.dot(normal, V.sub(p, o)) end

  depths =
    for i <- 0..3 do
      point = fn face -> project.(Enum.at(face, i)) end
      origin = point.(whole.near)
      step = V.scale(V.sub(point.(whole.far), origin), 1 / length(marks))
      trace = Enum.at(rec.receiving.traces, i)

      for {face, d, hit} <- [{chosen.near, 3, trace.from}, {chosen.far, 9, trace.toward}] do
        assert V.norm(V.sub(point.(face), V.add(origin, V.scale(step, d)))) < 1.0e-10
        assert V.norm(V.sub(CardRelationings.point(Enum.at(face, i), "B"), hit)) < 1.0e-10
      end

      d = -plane.(origin) / V.dot(normal, step)
      assert_in_delta d, 3 + 6 * elem(Enum.at(signed, i), 0), 1.0e-10
      assert_in_delta d, 9 - 6 * parameter.(trace.toward, trace.from), 1.0e-10
      d
    end

  [a1, a2, a3, a4] = depths
  assert_in_delta a1 + a3, 0, 1.0e-10
  assert_in_delta a2 + a4, 0, 1.0e-10
  assert Enum.count(depths, &(&1 >= 0)) == 2
  center = V.scale(V.add(project.(hd(whole.near)), project.(Enum.at(whole.near, 2))), 0.5)
  assert abs(plane.(center)) < 1.0e-10

  counts =
    for lo <- 0..(length(marks) - 1),
        hi <- (lo + 1)..length(marks),
        do: Enum.count(depths, &(&1 >= lo and &1 <= hi))

  assert Enum.max(counts) == 2
  IO.inspect({:zero, chart, center, depths, length(marks), Enum.frequencies(counts)})
end

assert stock == cards(issuer.token)

alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, ProjectioningManifold}
wall = rec.reseating.receiving.facing
assert wall.reference == review.elected_facing
assert wall.bearing == view.bearing.degrees
assert wall.turn == 0 and is_nil(wall.receipt)
assert wall.inverse_residual < 1.0e-9
assert hd(wall.circuit) == List.last(wall.circuit)
assert Enum.uniq(wall.circuit) |> length() == 4
assert V.norm(V.sub(CardRelationings.point(rec.issuing.here, "B"), rec.receiving.here)) < 1.0e-9
IO.inspect({:facing, wall.bearing, wall.width, wall.circuit, Map.keys(wall.through)})
crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))

[a, b] =
  for chart <- ["A", "B"] do
    c = ProjectioningManifold.corner_regard(crossing, "lower-left", chart)
    assert c.legs == ["XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT"]
    assert c.mounted_registration == nil
    assert hd(c.circuit) == List.last(c.circuit)
    assert Enum.map(c.entrances, & &1.from) == Enum.take(c.circuit, 4)

    for e <- c.entrances do
      assert V.norm(V.sub(V.add(e.from, e.direction), c.regard.target)) < 1.0e-10
    end

    IO.inspect({:circuit, chart, c.circuit})
    c.circuit
  end

for {pt, paired} <- Enum.zip(a, b) do
  assert V.norm(V.sub(CardRelationings.point(pt, "B"), paired)) < 1.0e-10
end

# Recover the producer's J05/J06 source and receiving frames independently.
[j5, j6] = turn["reciprocalSuccession"]["conJointing"]["weave"]
assert j5["id"] == "J05" and j6["id"] == "J06"
assert j5["toward"] == j6["from"]
target = j6["toward"]["point"]

assert V.norm(V.sub(target, V.scale(V.add(hd(whole.near), Enum.at(whole.near, 2)), 0.5))) <
         1.0e-10

assert V.norm(
         V.sub(
           V.sub(hd(whole.far), hd(whole.near)),
           V.scale(List.last(j6["toward"]["basis"]), length(marks))
         )
       ) < 1.0e-10

assert wall.through.order == ["ONE", "TWO"]
assert wall.through.from == rec.receiving.here
assert wall.through.path == [wall.through.from, wall.through.toward]
center_b = CardRelationings.point(target, "B")
IO.inspect({:approach, wall.through.path, wall.pivot.road_bearing, j6["from"]["point"], target})
assert V.norm(V.sub(wall.through.toward, center_b)) < 1.0e-9
assert V.norm(V.sub(center_b, wall.through.from)) > 1.0e-9
alias PublicSituationMachineTurnZero.Architecture.ReciprocalRegistration, as: RR
layers = RR.initial() |> RR.command("pose", %{"pose" => "alongside"}) |> RR.read() |> RR.layers()
{"reciprocal-bearing", arrow} = List.keyfind(layers, "reciprocal-bearing", 0)
assert arrow == [RR.source()["eyes"]["B"], RR.source()["cross"]]
join = Computatorium.ninth_join()
assert join.reciprocal == Enum.reverse(join.down_for_regarding)
IO.inspect({:references, arrow, join.reciprocal})

assert V.norm(
         V.sub(
           center_b,
           V.scale(V.add(hd(rec.receiving.section), Enum.at(rec.receiving.section, 2)), 0.5)
         )
       ) < 1.0e-9

assert rec.seam_accounts.actual_tail_pinning == nil

plate = File.read!(System.fetch_env!("EARLINE_FORWARD_PLATE"))
panels = Regex.split(~r/Chart [AB] · (?:Plan|Elevation)/, plate) |> tl()
assert length(panels) == 4
as_native = fn p -> CardRelationings.native_point(p, "B") end
hits = Enum.map(rec.receiving.traces, &as_native.(&1.hit.point))
eye = rec.issuing.rays["eye"]
IO.inspect({:eye, eye.origin, eye.direction, rec.receiving.rays["eye"].direction})

for {panel, i} <- Enum.with_index(panels) do
  project = fn [x, y, z] ->
    u = 122.48 + (x - 3) * 39.2 + if(i < 2, do: 0, else: 620)

    v =
      case i do
        0 -> 394 - (z + 4) * 155 / 6
        1 -> 672 - y * 155 / 3.25
        2 -> 394 - (z + 4) * 155 / 6
        3 -> 536.0769230769231 - (0.4 - y) * 155 / 3.25
      end

    [u, v]
  end

  check = fn line, points ->
    printed = Regex.scan(~r/-?\d+\.\d+/, line) |> List.flatten() |> Enum.map(&String.to_float/1)
    expected = Enum.flat_map(points, project)
    assert length(printed) == length(expected)
    for {u, v} <- Enum.zip(printed, expected), do: assert_in_delta(u, v, 0.00501)
  end

  shapes = Regex.scan(~r/<polygon points="([^"]+)"/, panel, capture: :all_but_first)
  assert length(shapes) == 5

  for {[line], points} <-
        Enum.zip(shapes, [rec.receiving_native, rec.issuing.section, chosen.near, chosen.far]),
      do: check.(line, points)

  [_, road] = Regex.run(~r/<polyline points="([^"]+)"/, panel)
  check.(road, j6["path"])
  circles = Regex.scan(~r/<circle cx="[^"]+" cy="[^"]+"/, panel)

  for {[line], pt} <-
        Enum.zip(circles, [eye.origin, rec.issuing.here, as_native.(rec.receiving.here)] ++ hits),
      do: check.(line, [pt])

  assert length(circles) >= 7
  [_, last_leg] = Regex.run(~r/<line (.*?) stroke="#057666" [^>]*marker-end=/, panel)
  check.(last_leg, Enum.take(j6["path"], -2))

  if i in [0, 2] do
    [_, ray] = Regex.run(~r/<line (.*?) stroke="#744b8c" [^>]*marker-end=/, panel)
    check.(ray, [eye.origin, V.add(eye.origin, V.scale(eye.direction, 1.15))])
  end

  edges =
    Regex.scan(~r/<line (.*?) stroke="#9d4527" [^>]*marker-end=/, panel, capture: :all_but_first)

  assert length(edges) == 4

  for {[line], {p1, p2}} <- Enum.zip(edges, Enum.zip(chosen.near, chosen.far)),
      do: check.(line, [p1, p2])
end

assert rec.receiving.rays["eye"].direction == [0.0, 1.0, 0.0]
assert eye.direction == [0.0, 0.0, 1.0]
assert V.norm(V.sub(as_native.(rec.receiving.rays["eye"].origin), eye.origin)) < 1.0e-10

for {y, count, sign} <- [{"815.00", 2, 1}, {"910.00", 1, -1}] do
  arrows =
    Regex.scan(
      ~r/<line x1="([0-9.]+)" y1="#{y}" x2="([0-9.]+)" y2="#{y}" [^>]*marker-end=/,
      plate,
      capture: :all_but_first
    )

  assert length(arrows) == count
  for [l, r] <- arrows, do: assert(sign * (String.to_float(r) - String.to_float(l)) > 0)
end

# Partial span control
assert rec.bounds == [0, chosen_count]
assert rec.seam_accounts.accounting.selected_j06.interval == [0, chosen_count]

for {edge, d} <-
      Enum.zip(rec.receiving.traces, [
        0.711736668171,
        1.946050512832,
        -0.711736668171,
        -1.946050512832
      ]) do
  t = parameter.(edge.from, edge.toward)
  assert edge.hit.inside
  assert_in_delta t, edge.hit.parameter, 1.0e-10
  assert_in_delta chosen_count * t, d, 1.0e-9
  assert (edge.position == "through") == (d > 0 and d < chosen_count)
end

IO.inspect(
  {:partial, rec.bounds, Enum.map(rec.receiving.traces, & &1.position), rec.receiving_gap}
)

assert rec.receiving_gap == nil
refute rec.finite_receiving.through_selected_span
refute rec.finite_receiving.common_forward_light
assert is_nil(rec.finite_receiving.mounted_width)
assert rec.mounted == nil and rec.receiving.turn == 0
assert rec.seam_accounts.actual_tail_pinning == nil
assert rec.seam_accounts.material_receipt == nil and rec.seam_accounts.new_occupancy == 0
assert Enum.all?(rec.seam_accounts.seams, &is_nil(&1.accepted_interval))
assert before == {cards(issuer.token), cards(visitor.token)}
