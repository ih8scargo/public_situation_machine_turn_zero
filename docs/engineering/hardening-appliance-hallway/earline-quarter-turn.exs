# Insert inside each elected Hailing after extracting rec and defining V.
alias PublicSituationMachineTurnZero.Architecture.{CageCensus, GroundwardUpstanding}
alias PublicSituationMachineTurnZero.Architecture.CardRelationings, as: CR

[seq_a, seq_b] =
  for side <- ~w(A B) do
    office = Grounding.here_engaging(visitor.token, "personal", guard(visitor.token), side)
    c = office.receiving_course
    assert c.sequence.bound_intervals == nil
    assert c.binding.reference == review.elected_facing
    [m, l, t] = c.sequence.ordered
    assert [m.station, l.station, t.station] == [:medium_bump, :little_bump, :tail]
    assert m.inverse_regarding == Enum.reverse(m.directed_reference)
    assert m.road_contact.disposition == :road_start and m.road_contact.developed == 0.0
    assert l.road_contact.disposition == :road_end
    assert_in_delta l.road_contact.developed, 3.592112571239, 1.0e-9
    assert c.pinning.fitted_opening == nil
    assert c.pinning.receiving_face.xt_toward_yt.disposition == :parallel
    assert c.pinning.receiving_face.yt_toward_yt.disposition == :coplanar
    assert c.new_occupancy == 0 and is_nil(c.receipt)
    assert c.sequence.calibration_comparison == GroundwardUpstanding.calibration()

    IO.inspect(
      {:bumps, rec.bounds, side, m.directed_reference, l.directed_reference, m.road_contact,
       l.road_contact}
    )

    for bump <- [m, l] do
      [start, finish] = bump.directed_reference
      vector = V.sub(finish, start)
      assert_in_delta V.norm(vector), 6.0, 1.0e-9
      along = V.unit(vector)
      assert V.norm(V.sub(along, if(side == "A", do: [0, 1, 0], else: [0, 0, -1]))) < 1.0e-9

      distances =
        for edge <- rec.receiving.traces, edge.position == "through" do
          point = CR.point(CR.native_point(edge.hit.point, "B"), side)
          station = V.dot(V.sub(point, start), along) |> max(0.0) |> min(6.0)
          distance = V.norm(V.sub(point, V.add(start, V.scale(along, station))))
          assert distance > 1.0e-9
          distance
        end

      if side == "B", do: IO.inspect({:edge_to_reference, rec.bounds, bump.station, distances})
    end

    [m, l]
  end

for {a, b} <- Enum.zip(seq_a, seq_b),
    {u, v} <- Enum.zip(a.directed_reference, b.directed_reference) do
  assert V.norm(V.sub(CR.point(u, "B"), v)) < 1.0e-9
end

if rec.bounds == [3, 9] do
  for chart <- ~w(A B) do
    assert Enum.all?(GroundwardUpstanding.plate(chart).resounding.echo_cups, &is_nil(&1.shell))
  end

  cells = CageCensus.inventory()
  summary = CageCensus.summary(cells)
  assert summary["addresses"] == 512 and summary["localFaces"] == 3072
  assert summary["interiorInterfaces"] == 1344 and summary["boundaryFaces"] == 384

  four =
    Jason.decode!(
      File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
    )["things"]
    |> Enum.find(&(&1["id"] == "quadrangling"))

  assert length(four["paths"]) == 6
  # Counterfactual co-roll only. Minimize the signed height across the eight actual vertices.
  pivot = [3.0, 2.4, -3.0]
  corners = four["paths"] |> Enum.concat() |> Enum.uniq()
  assert length(corners) == 8

  lowest = fn theta ->
    Enum.min(
      for pt <- corners do
        q =
          PublicSituationMachineTurnZero.Workshop.RoomRibbon.rotate(
            V.sub(pt, pivot),
            [1, 0, 0],
            theta
          )

        Enum.at(V.add(pivot, q), 1)
      end
    )
  end

  critical = :math.atan2(2.5, 0.4)

  {_, hit} =
    Enum.reduce(1..55, {0.0, critical}, fn _, {lo, hi} ->
      mid = (lo + hi) / 2
      if lowest.(mid) > 0, do: {mid, hi}, else: {lo, mid}
    end)

  assert_in_delta lowest.(critical), 2.4 - :math.sqrt(6.41), 1.0e-10
  assert_in_delta lowest.(:math.pi() / 2), -0.1, 1.0e-10
  IO.inspect({:co_roll, hit * 180 / :math.pi(), critical * 180 / :math.pi(), lowest.(critical)})

  inside =
    Enum.filter(cells, fn c ->
      Enum.zip(c["center"], four["anchor"]) |> Enum.all?(fn {x, y} -> abs(x - y) < 2 end)
    end)

  assert length(inside) == 64
  # Metric subvolume of the existing EIGHT. Retain cell IDs and face parity.
  [lx, ly, lz] = Enum.map(four["anchor"], &(&1 - 2))

  for path <- four["paths"] do
    assert hd(path) == List.last(path)
    assert length(Enum.uniq(path)) == 4

    for [x, y, z] <- path do
      assert x in [lx, lx + 4] and y in [ly, ly + 4] and z in [lz, lz + 4]
    end
  end

  for c <- inside do
    [i, j, k] = Enum.map(c["indices"], &(&1 - 2))
    assert c["center"] == [lx + i + 0.5, ly + j + 0.5, lz + k + 0.5]
    b = [5.5 + i + 0.5, 0.52 + k + 0.5, -1.6 - j - 0.5]
    assert V.norm(V.sub(b, c["frameB"])) < 1.0e-9
    assert V.norm(V.sub(c["center"], CR.native_point(b, "B"))) < 1.0e-9
  end

  assert Enum.sort(Enum.map(inside, & &1["indices"])) ==
           for(i <- 2..5, j <- 2..5, k <- 2..5, do: [i, j, k])

  faces = Enum.flat_map(inside, & &1["faces"])
  assert Enum.count(Enum.frequencies_by(faces, & &1["interface"]), fn {_, n} -> n == 1 end) == 96

  for f <- faces do
    assert is_nil(f["office"]) and is_nil(f["seam"]) and is_nil(f["stitch"])

    for [u, v, w] <- [f["basis"], f["basisB"]] do
      assert V.norm(V.sub(V.cross(u, v), w)) < 1.0e-9
    end
  end

  IO.inspect(
    {:axis, Computatorium.reference().seam, Computatorium.reference().bar, Computatorium.axes()}
  )
end

if rec.bounds == [3, 9] do
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  alias PublicSituationMachineTurnZero.Architecture.DirectedSleeve
  carrier = cards(issuer.token)

  [%{}, j] =
    PublicSituationMachineTurnZero.Architecture.SameMaterialSource.read(carrier).turn[
      "reciprocalSuccession"
    ]["conJointing"]["weave"]

  zero = j["toward"]["point"]
  [u, v, w] = j["toward"]["basis"]
  [med, lit] = seq_a
  assert V.norm(V.sub(hd(med.directed_reference), j["from"]["point"])) < 1.0e-9
  assert V.norm(V.sub(hd(lit.directed_reference), zero)) < 1.0e-9
  assert V.norm(V.sub(V.cross(u, v), w)) < 1.0e-9

  native =
    Enum.map(rec.receiving.traces, fn edge ->
      Enum.map([edge.from, edge.toward], &CR.native_point(&1, "B"))
    end)

  fixed = rec.receiving_native
  # Convex hull bounds. Each offered vertex has forward depth >= 3.
  # The fixed face fits entirely in the closed radius sqrt(8) ball.
  for chart <- ["A", "B"] do
    sign = &CR.point(&1, chart)
    origin = sign.(zero)
    along = V.sub(sign.(V.add(zero, w)), origin)
    assert_in_delta V.norm(along), 1, 1.0e-10

    for pair <- native, {vertex, d} <- Enum.zip(pair, [3, 9]) do
      assert_in_delta V.dot(V.sub(sign.(vertex), origin), along), d, 1.0e-9
    end

    for corner <- fixed do
      assert_in_delta V.norm(V.sub(sign.(corner), origin)), :math.sqrt(8), 1.0e-9
    end
  end

  assert V.norm(V.sub(v, Computatorium.axes().up)) < 1.0e-10

  xgap =
    Enum.min(Enum.map(List.flatten(Enum.map(native, fn [l, r] -> [hd(l), hd(r)] end)), & &1)) -
      Enum.max(Enum.map(fixed, &hd/1))

  assert xgap > 0
  IO.inspect({:basis, u, v, w, xgap})
  [p0, p1] = Computatorium.reference().bar
  axis = V.unit(V.sub(p1, p0))
  assert axis == Computatorium.axes().across

  road =
    PublicSituationMachineTurnZero.Architecture.SameMaterialSource.read(carrier).turn[
      "reciprocalSuccession"
    ]["road"]

  %{opening: opening, re_step: l13} = Computatorium.ordinary_road_measures(road)
  assert opening.degrees == 90
  assert opening.origin == j["from"]["point"]
  assert opening.axis == axis
  assert_in_delta l13.extent, 1, 1.0e-9
  assert opening.from == [0, 0, -1]
  assert V.norm(V.sub(opening.toward, v)) < 1.0e-9
  IO.inspect({:source, opening, l13.points})
  plate = File.read!(System.fetch_env!("EARLINE_QUARTER_PLATE"))
  panels = Regex.split(~r/<g id="axes_\d+">/, plate) |> tl() |> Enum.take(12)
  assert length(panels) == 12

  for {g, i} <- Enum.with_index(panels) do
    # Derive a signed pixel map from the first two labeled grid lines per axis.
    [px, py] =
      for {dim, col} <- [{"x", 0}, {"y", 1}] do
        [[a, b, c], [d, e, f] | _] =
          Regex.scan(
            ~r/<g id="#{dim}tick_\d+">.*?<path d="M ([0-9.]+) ([0-9.]+).*?<text [^>]*>([^<]+)<\/text>/s,
            g,
            capture: :all_but_first
          )

        parse = fn n -> String.to_integer(String.replace(n, "−", "-")) end
        l = String.to_float(Enum.at([a, b], col))
        r = String.to_float(Enum.at([d, e], col))
        fn t -> l + (t - parse.(c)) * (r - l) / (parse.(f) - parse.(c)) end
      end

    side = if i < 6, do: "A", else: "B"
    ord = Enum.at([2, 1, 1, 2], div(i, 3))

    project = fn pt ->
      signed = CR.point(pt, side)
      [px.(hd(signed)), py.(Enum.at(signed, ord))]
    end

    theta = rem(i, 3) * :math.pi() / 4

    pairs =
      for pair <- native do
        for pt <- pair,
            do: V.add(opening.origin, RoomRibbon.rotate(V.sub(pt, opening.origin), axis, theta))
      end

    traces = for [p, q] <- pairs, do: DirectedSleeve.trace(p, q, fixed, "A")
    assert Enum.all?(traces, &(&1.position != "through"))
    if i < 3, do: IO.inspect({:plane, i, Enum.map(traces, &{&1.hit.parameter, &1.hit.inside})})
    [near, far] = for k <- [0, 1], do: Enum.map(pairs, &Enum.at(&1, k))

    [[face] | _] =
      Regex.scan(~r/<path d="([^"]+)" [^>]*fill: #d9eaf4/, g, capture: :all_but_first)

    shapes =
      Regex.scan(~r/<path d="([^"]+)" [^>]*stroke: #a44726/, g, capture: :all_but_first)
      |> Enum.take(6)

    assert length(shapes) == 6

    for {[line], points} <-
          Enum.zip([[face] | shapes], [fixed, near ++ [hd(near)], far ++ [hd(far)] | pairs]) do
      printed =
        Regex.scan(~r/-?\d+(?:\.\d+)?/, line)
        |> List.flatten()
        |> Enum.map(&(Float.parse(&1) |> elem(0)))

      expected = Enum.flat_map(points, project)
      assert length(printed) == length(expected)

      for {observed, wanted} <- Enum.zip(printed, expected),
          do: assert_in_delta(observed, wanted, 0.00002)
    end
  end

  for {line, center, direction} <- [
        {:opening, opening.origin, opening.axis},
        {:bar, p0, axis},
        {:reference, FurnishingSurface.writing_reference()["center"], axis},
        {:local_u, zero, u}
      ],
      hand <- [-1, 1],
      deg <- [0, 22.5, 45, 67.5, 90] do
    angle = hand * deg * :math.pi() / 180
    spin = fn pt -> V.add(center, RoomRibbon.rotate(V.sub(pt, center), direction, angle)) end
    delta = V.norm(V.sub(spin.(zero), zero))
    moved_up = RoomRibbon.rotate(v, direction, angle)
    assert_in_delta V.dot(v, moved_up), :math.cos(angle), 1.0e-9

    if line == :local_u and deg == 90 do
      assert V.norm(V.add(RoomRibbon.rotate(w, u, angle), V.scale(v, hand))) < 1.0e-9
    end

    assert_in_delta delta,
                    2 * V.norm(V.cross(V.sub(zero, center), direction)) *
                      :math.sin(abs(angle) / 2),
                    1.0e-9

    phases =
      for chart <- ["A", "B"] do
        sign = &CR.point(&1, chart)
        face = Enum.map(fixed, sign)
        signed_axis = V.unit(V.sub(sign.(V.add(center, direction)), sign.(center)))

        for pair <- native do
          [from, to] =
            for pt <- pair do
              expected = sign.(spin.(pt))

              actual =
                V.add(
                  sign.(center),
                  RoomRibbon.rotate(V.sub(sign.(pt), sign.(center)), signed_axis, angle)
                )

              assert V.norm(V.sub(actual, expected)) < 1.0e-9
              if line != :local_u, do: assert_in_delta(hd(pt), hd(spin.(pt)), 1.0e-9)
              actual
            end

          assert_in_delta V.norm(V.sub(to, from)), 6.0, 1.0e-9
          DirectedSleeve.trace(from, to, face, chart).position
        end
      end

    assert hd(phases) == List.last(phases)
    refute Enum.all?(hd(phases), &(&1 == "through"))
    IO.inspect({:motion, line, hand * deg, delta, Enum.count(hd(phases), &(&1 == "through"))})
  end

  assert carrier == cards(issuer.token)
end
