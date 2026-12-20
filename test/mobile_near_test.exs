defmodule PublicSituationMachineTurnZero.MobileNearTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRecursive,
    AtRestScene,
    CardMotor,
    CardRelationings,
    EncompassingCards
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1, dot: 2]

  test "Square and TAMP OUT retain both frames alongside the same 25 Wall poses" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    atlas = AtRestRecursive.atlas(sources)
    t = atlas.tamping
    [a, b] = Enum.sort_by(atlas.seating.excursion.xt, & &1["id"])
    assert a["trial"] == nil and length(b["trial"]) == 8
    assert a["points"] != b["points"]

    for {point, q} <- Enum.zip(b["source_mesh"]["vertices"], b["trial"]) do
      back =
        PublicSituationMachineTurnZero.Workshop.CoBuildingGeometry.rotate_z(
          q,
          b["pivot"]["origin"],
          90
        )

      assert norm(sub(back, point)) < 1.0e-10
    end

    assert t.planes.ground.eye == [nil, nil]
    [l0, l1] = t.planes.inclined.light
    refute l0.inside
    assert l1.inside and l1.parameter > 1
    assert_in_delta List.last(l0.uv) - List.last(l1.uv), 0.25, 1.0e-12
    assert norm(sub(l0.point, l1.point)) < 1.0e-12
    assert_in_delta norm(sub(hd(t.planes.inclined.eye).point, l1.point)), 3.141479897, 1.0e-9
    assert t.planes.ground.charts["A"].delta == [0, 0, -1]
    assert t.planes.ground.charts["B"].delta == [0, -1, 0]
    assert_in_delta Enum.at(t.planes.inclined.charts["A"].delta, 1), 0.5130441023, 1.0e-9
    assert_in_delta t.bow.rise, 0.12, 1.0e-12
    assert t.bow.native_mid != t.bow.up
    assert_in_delta t.wedging.lip_discrepancy, 0.733052389, 1.0e-9
    assert t.wedging.waist_seam == atlas.seating.excursion.seam
    assert t.cage == Enum.take(hd(sources["letter-cage"].shapes).points, 4)
    assert t.slate != t.wedging.monitor

    for {_, plane} <- t.planes do
      assert Map.take(plane.square, [:u, :v, :normal]) == Map.take(plane.out, [:u, :v, :normal])
      assert_in_delta plane.extent, 1, 1.0e-12
      assert plane.along == 0 and plane.inverse_error < 1.0e-12
      assert length(plane.residuals) == 25

      for {row, pose} <- Enum.zip(plane.residuals, atlas.seating.excursion.wall),
          {d, k} <- Enum.zip(row, pose.stations) do
        assert_in_delta d, :math.sqrt(1 + 0.16 * k * k), 1.0e-12
      end

      for {side, c} <- plane.charts do
        assert norm(sub(CardRelationings.native_point(c.to, side), plane.out.where)) < 1.0e-12
      end
    end

    for key <- [:endpoint_binding, :bar_joint, :width, :window, :arrival],
        do: assert(Map.fetch!(t, key) == nil)
  end

  test "signed Wall preview preserves the finite Bar and returns every ordered edge" do
    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestOnOn,
      FurnishingSurface,
      TransverseRegarding
    }

    ref = FurnishingSurface.geometry(0)
    limit = TransverseRegarding.limit()
    assert limit == 5

    for l <- -limit..limit, r <- -limit..limit do
      pose = AtRestOnOn.wall_registration(ref, l, r, ref.lower, [3, 1.63, -3])
      reg = pose.registration

      if l == r do
        assert reg.corner_error < 1.0e-10
        %{forward: f, reverse: b} = reg.cuts
        assert_in_delta f.parameter + b.parameter, 1, 1.0e-10
        assert_in_delta hd(f.uv) + hd(b.uv), 1, 1.0e-10
        assert_in_delta List.last(f.uv), List.last(b.uv), 1.0e-10
      else
        assert is_nil(reg.cuts)
        assert reg.corner_error > 0
      end

      assert reg.common - reg.differential == l
      assert reg.common + reg.differential == r
      assert pose.degrees == [9 * l, 9 * r]
      assert Enum.all?(reg.span_change, &(abs(&1) < 1.0e-10)) == (l == r)
      assert reg.residual < 1.0e-12
      assert_in_delta reg.projected, 4 + 0.4 * (r - l), 1.0e-12
      assert reg.chord + 1.0e-12 >= abs(reg.projected)
      assert is_nil(reg.width) and is_nil(reg.station_arrival)

      for {i, k} <- Enum.with_index([l, r]) do
        assert_in_delta Enum.at(reg.slide, k), 0.4 * i, 1.0e-12
        assert_in_delta Enum.at(reg.margins, k), 1.2 - 0.4 * abs(i), 1.0e-12
        [x, y, z] = Enum.at(reg.grips.b, k)
        assert_in_delta x, 6 + 0.4 * i, 1.0e-12
        assert_in_delta y, 4.02, 1.0e-12
        assert_in_delta z, -0.7, 1.0e-12
      end
    end
  end

  test "paired winding rays clip finite Seat stock and return to the same indexed point" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    atlas = AtRestRecursive.atlas(sources)
    [enter, leave] = atlas.gauge_return.forward
    [back, out] = atlas.gauge_return.reverse
    assert_in_delta enter.t, 9 / 49, 1.0e-12
    assert_in_delta leave.t, 15 / 49, 1.0e-12
    assert_in_delta out.t, 40 / 49, 1.0e-12
    assert_in_delta back.t, 34 / 49, 1.0e-12
    assert enter.faces == out.faces and leave.faces == back.faces
    p = atlas.pairs
    assert p.eye.a == [3, 1.63, -3]
    assert p.stride == 96 and length(p.rows) == 49
    assert p.prepared_zero == hd(p.rows).lower.index
    refute hd(p.rows).upper.hit
    assert hd(p.rows).lower.hit

    assert Enum.map(p.groups, &{&1.first, &1.last, &1.count, &1.upper, &1.lower}) ==
             [
               {0, 10, 11, false, true},
               {11, 13, 3, true, true},
               {14, 32, 19, false, true},
               {33, 41, 9, true, true},
               {42, 48, 7, false, true}
             ]

    assert Enum.count(p.rows, & &1.upper.hit) == 12
    assert Enum.count(p.rows, &(&1.lower.hit and not &1.upper.hit)) == 37
    [low, high] = p.bounds

    for {row, i} <- Enum.with_index(p.rows) do
      assert row.upper.index == i and row.lower.index == i + 96
      assert norm(sub(sub(row.upper.a, row.lower.a), [0, 1, 0])) < 1.0e-9
      assert row.lower.hit

      for q <- [row.upper, row.lower] do
        angle = q.index * :math.pi() / 48
        expected = [3 + 1.5 * :math.cos(angle), -q.index / 96, -3 + 1.5 * :math.sin(angle)]
        assert norm(sub(q.a, expected)) < 1.0e-9
        assert norm(sub(CardRelationings.native_point(q.b, "B"), q.a)) < 1.0e-9
        # Independent check at the upper surface. The eye is above the box
        # center, so both horizontal deviations grow after this first cut.
        t = (Enum.at(p.eye.a, 1) - Enum.at(high, 1)) / (Enum.at(p.eye.a, 1) - Enum.at(q.a, 1))
        assert q.hit == t * max(abs(hd(q.a) - 3), abs(List.last(q.a) + 3)) <= 0.35

        if q.hit do
          [entry, exit] = q.forward
          assert entry.faces == ["+Y"]
          assert 0 <= entry.t and entry.t < exit.t and exit.t <= 1
          assert_in_delta entry.t, t, 1.0e-9

          for {f, r} <- Enum.zip(q.forward, Enum.reverse(q.reverse)) do
            assert_in_delta f.t + r.t, 1, 1.0e-9
            assert f.faces == r.faces and f.faces != []
            assert norm(sub(f.a, r.a)) < 1.0e-9
            assert norm(sub(f.b, r.b)) < 1.0e-9
            assert norm(sub(CardRelationings.native_point(f.b, "B"), f.a)) < 1.0e-9

            for {v, l, h} <- Enum.zip([f.a, low, high]),
                do: assert(v >= l - 1.0e-9 and v <= h + 1.0e-9)
          end
        else
          assert is_nil(q.forward) and is_nil(q.reverse)
        end
      end

      assert List.last(row.lower.forward).faces == ["−Y"]
    end

    assert List.last(Enum.at(p.rows, 12).upper.forward).faces == ["+X", "+Z"]
    [enter, exit] = hd(p.rows).lower.forward
    assert_in_delta enter.t, 0.201520913, 1.0e-9
    assert_in_delta exit.t, 0.224334601, 1.0e-9
  end

  test "Square OVER Circle is a signed comparison with fixed rims, stock and inverse" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    atlas = AtRestRecursive.atlas(sources)
    [here, closure, world, monitor, projected] = atlas.circles
    assert here.a.before.corners == atlas.seal.purchases.a
    assert closure.a.before.corners == atlas.seal.closure
    assert world.a.before.corners == atlas.seal.world
    assert monitor.a.before.corners == atlas.screen
    assert_in_delta dot(monitor.a.normal, projected.a.normal), -1, 1.0e-9
    assert_in_delta List.last(here.a.before.margins), -1 / 65, 1.0e-9
    assert_in_delta List.last(closure.a.comparison.margins), 64 / 65, 1.0e-9
    assert_in_delta List.last(world.a.before.margins), 63 / 130, 1.0e-9
    offsets = [[0, 0, 0], [0, 0, -1], [-1.5, 0, -0.5], [0, 0.7, 0], [0, -1.3, 0]]

    for {trial, delta} <- Enum.zip(atlas.circles, offsets) do
      assert norm(sub(trial.a.delta, delta)) < 1.0e-9

      for point <- trial.rim do
        assert_in_delta norm(sub(point, trial.a.fixed)), trial.radius, 1.0e-9
        assert abs(dot(sub(point, trial.a.fixed), trial.a.normal)) < 1.0e-9
      end

      for q <- [trial.a, trial.b] do
        assert norm(sub(q.fixed, q.delta) |> sub(q.center)) < 1.0e-9
        assert_in_delta dot(q.normal, q.delta), 0, 1.0e-9
        assert_in_delta q.before.rim_margin, trial.a.before.rim_margin, 1.0e-9
        assert_in_delta q.comparison.rim_margin, trial.a.comparison.rim_margin, 1.0e-9

        for {from, back} <- Enum.zip(q.before.corners, q.restored),
            do: assert(norm(sub(from, back)) < 1.0e-9)

        for r <- [q.before, q.comparison] do
          assert norm(sub(r.forward.point, r.reverse.point)) < 1.0e-9
          assert_in_delta r.forward.parameter + r.reverse.parameter, 1, 1.0e-9

          if trial.radius == 1.5 do
            assert r.state == "beyond"
            assert_in_delta r.reverse.parameter, -11 / 13, 1.0e-9
          else
            assert_in_delta r.forward.parameter, 1, 1.0e-9
          end
        end
      end

      for {a, b} <- Enum.zip(trial.a.comparison.corners, trial.b.comparison.corners) do
        assert norm(sub(CardRelationings.native_point(b, "B"), a)) < 1.0e-9
      end
    end

    assert_in_delta monitor.a.before.rim_margin, -0.7, 1.0e-9
    assert_in_delta projected.a.before.rim_margin, -1.3, 1.0e-9

    for trial <- [monitor, projected],
        do: assert_in_delta(trial.a.comparison.rim_margin, 0, 1.0e-9)
  end

  test "Square FOR Regarding and Glass entry are separate finite receivers" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    wedges = AtRestRecursive.atlas(sources).sweep.wedges
    [second] = Enum.filter(wedges, &(&1.patch.area > 0))
    assert second.id == "ROOMING/02"
    assert_in_delta second.patch.area, 0.108302694, 1.0e-9

    square =
      File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
      |> Jason.decode!()
      |> Map.fetch!("things")
      |> Enum.find(&(&1["id"] == "square"))

    for w <- wedges do
      [first, _, glass | _] = w.courses.a.layers
      assert first.corners == Enum.take(hd(square["paths"]), 4)
      assert hd(glass.corners) == [2.2, 1.75, -1.034]

      for {a, b} <- Enum.zip(w.courses.a.layers, w.courses.b.layers) do
        assert a.state == b.state
        assert_in_delta a.forward.parameter, b.forward.parameter, 1.0e-9

        for r <- [a, b] do
          assert_in_delta r.forward.parameter + r.reverse.parameter, 1, 1.0e-9
          assert norm(sub(r.forward.point, r.reverse.point)) < 1.0e-9
        end

        for vertex <- w.patch.vertices do
          eye = w.courses.a.eye

          hit =
            PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.incidence(
              a.corners,
              eye,
              sub(vertex, eye)
            )

          assert hit.parameter >= 0 and hit.parameter <= 1
          assert Enum.all?(hit.uv, &(&1 >= -1.0e-9 and &1 <= 1 + 1.0e-9))
        end
      end
    end

    for {w, margin} <- Enum.zip(Enum.slice(wedges, 1, 2), [-0.39256, -0.41580]) do
      for q <- [w.courses.a, w.courses.b] do
        assert Enum.map(q.layers, & &1.state) ==
                 ~w(inside outside outside outside outside inside outside)

        assert_in_delta List.last(Enum.at(q.layers, 2).margins), margin, 1.0e-5
      end
    end
  end

  test "all eight center segments and signed inverse in both charts" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    wedges = AtRestRecursive.atlas(sources).sweep.wedges

    for side <- [:a, :b] do
      courses = Enum.map(wedges, & &1.courses[side])

      assert Enum.map(courses, & &1.state) ==
               ~w(outside inside inside beyond behind behind behind beyond)

      for q <- courses do
        assert q.distance <= 6
        assert_in_delta norm(sub(q.eye, q.foot)), 2, 1.0e-8
        assert_in_delta q.forward.parameter + q.reverse.parameter, 1, 1.0e-8
        assert norm(sub(q.forward.point, q.reverse.point)) < 1.0e-8
        assert_in_delta q.door.parameter, 1, 1.0e-8
        assert_in_delta q.returning.parameter, 0, 1.0e-8
        assert q.door.inside and q.returning.inside
      end

      for {q, m} <- Enum.zip(Enum.take(courses, 3), [-4 / 9, 1.047272, 8 / 9]) do
        assert_in_delta Enum.min(q.margins), m, 1.0e-6
      end
    end

    q = Enum.at(wedges, 1).courses.a
    assert norm(sub(q.foot, [3, 1.63, -1])) < 1.0e-8
    assert norm(sub(q.forward.point, [3.666667, 1.352728, -1])) < 1.0e-6
  end

  test "Groundward FOUR, finite Gallery encounter and directed Bellows preserve both charts" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    atlas = AtRestRecursive.atlas(sources)
    g = atlas.seal
    assert length(g.purchases.a) == 4
    assert_in_delta g.supports.diagonal, 3, 1.0e-9
    assert_in_delta g.supports.edge, 3 / :math.sqrt(2), 1.0e-9
    assert_in_delta g.foot_offsets.bore, 0.075, 1.0e-9
    assert_in_delta g.foot_offsets.axle, 0.115, 1.0e-9
    assert g.upper == %{extent: [8, 4], corners: nil, stock: nil, attachment: nil}

    for {p, q} <- Enum.zip(g.purchases.a, g.purchases.b) do
      assert norm(sub(CardRelationings.native_point(q, "B"), p)) < 1.0e-9
    end

    [wp, cp, pc, pf] = g.trials
    assert_in_delta wp.margins.here, -1 / 65, 1.0e-9
    assert_in_delta wp.margins.closure, -1 / 65, 1.0e-9
    assert_in_delta wp.margins.world, 63 / 130, 1.0e-9
    assert_in_delta wp.disk, 0.071321, 1.0e-6
    assert wp.encounters == []
    assert cp.parameter < 0
    assert pc.parameter > 1
    assert_in_delta List.last(List.last(pc.a)), 0.242857, 1.0e-6
    assert [%{index: 2, a: [[_, top, _], [_, bottom, _]], b: back}] = pf.encounters
    assert_in_delta top, 0.16, 1.0e-9
    assert_in_delta bottom, 0.12, 1.0e-9
    assert_in_delta g.clearance, 0.04, 1.0e-9

    for {q, p} <- Enum.zip(back, hd(pf.encounters).a) do
      assert norm(sub(CardRelationings.native_point(q, "B"), p)) < 1.0e-9
    end

    for frame <- atlas.sweep.sections, chart <- ~w(A B) do
      r = frame.reciprocal_trials[chart]
      assert frame.section_hit.inside
      assert r.forward.inside == frame.angle in [0, 12]
      assert r.reverse.inside == r.forward.inside
      assert_in_delta r.forward.parameter + r.reverse.parameter, 1, 1.0e-9
      assert norm(sub(r.forward.point, r.reverse.point)) < 1.0e-9

      assert norm(
               sub(CardRelationings.native_point(r.forward.point, chart), frame.opening_hit.point)
             ) < 1.0e-9

      assert Enum.all?(r.margins, &(&1 > 0)) == r.forward.inside
      assert is_nil(r.bump)
    end
  end

  test "one filed Machine Piece and Table return through both charts without coupling" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    m = AtRestRecursive.atlas(sources).sweep
    source = CardRelationings.source()["piece"]
    assert m.piece == Map.take(source, ~w(id lower upper))
    assert [m.tube] == source["fixed"]["tube"]
    assert is_nil(m.coupling)
    assert Enum.map(m.poses, & &1.tilt) == [0, 45, 90, 90, 45, 0]
    assert Enum.map(m.wedges, & &1.id) == Enum.map(1..8, &"ROOMING/0#{&1}")
    assert Enum.map(m.sections, & &1.angle) == [0, 12, 24, 36]
    assert Enum.map(m.sections, & &1.opening_hit.inside) == [true, true, false, false]
    assert Enum.map(m.sections, &(&1.section_hit.parameter <= 1)) == [true, false, false, false]

    for {pose, i} <- Enum.with_index(m.poses) do
      assert pose.source["entry"] == "table"
      assert pose.axis == [1, 0, 0]
      assert pose.a == if(i < 3, do: [0, 0, 0], else: [-3, -2.02, -1])
      assert norm(sub(pose.sample, CardRelationings.native_point(pose.sample_b, "B"))) < 1.0e-9
      assert length(pose.rims) == 4

      for {rim, original} <- Enum.zip(pose.rims, source["fixed"]["table"]),
          {point, start} <- Enum.zip(rim, original) do
        back =
          PublicSituationMachineTurnZero.Workshop.RoomRibbon.rotate(
            sub(point, pose.center),
            pose.axis,
            -pose.tilt * :math.pi() / 180
          )

        assert norm(sub(back, sub(start, hd(m.poses).center))) < 1.0e-9
      end
    end
  end

  test "straight refusal, sequential appointments, historical polygons and reversible paired edges" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    r = AtRestRecursive.atlas(sources).seating
    f = r.excursion
    assert f.direct.from == r.eye
    assert f.direct.to == Enum.at(f.placed, 2)
    assert_in_delta f.direct.length, 6.456073441, 1.0e-9
    assert_in_delta f.direct.length / 6, 1.076012240, 1.0e-9
    assert Enum.map(f.xt, & &1["id"]) == ["cb:wedge-A", "cb:wedge-B"]
    assert hd(f.legs).to == r.issuing
    assert Enum.all?(f.legs, &(&1.length < 6))
    assert Enum.all?(f.halves, &(&1.length == 0.5))

    for course <- [f.legs, f.halves] do
      for {leg, back} <- Enum.zip(course, Enum.reverse(course)) do
        assert leg.from == back.to and leg.to == back.from
        assert_in_delta norm(leg.b), leg.length, 1.0e-9
        assert_in_delta norm(sub(leg.tip, leg.from)), 6, 1.0e-9
      end
    end

    assert hd(f.wall) == List.last(f.wall)
    assert length(Enum.uniq_by(f.wall, & &1.stations)) == 14

    for step <- f.wall,
        {p, q} <- Enum.zip(step.inverse, hd(f.wall).corners),
        do: assert(norm(sub(p, q)) < 1.0e-9)

    assert is_nil(f.installed)
  end

  test "Diorama binds the scene, all eight Bearing witnesses and every signed Card face" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    atlas = AtRestRecursive.atlas(sources)
    assert length(atlas.bearings) == 8
    r = atlas.seating
    assert r.eye == [3, 1.63, -3]
    assert r.issuing == [3, 2.4, -1]
    assert r.screen_residual < 1.0e-9
    assert_in_delta r.outward.extent, 2.143105224, 1.0e-9
    assert_in_delta r.outward.signed_angle, 68.943294409, 1.0e-9
    assert r.returning.signed_angle == -r.outward.signed_angle
    assert r.outward.signed_b == Enum.reverse(r.returning.signed_b)
    assert length(r.binding.squares) == 4
    assert is_nil(r.binding.installed)

    for square <- r.binding.squares do
      assert square.placed != square.original == (square.id == "field-side")
      assert_in_delta square.from_two.parameter + square.toward_two.parameter, 1, 1.0e-9
      assert norm(sub(sub(square.center, r.binding.table), square.table)) < 1.0e-9

      if square.id == "field-side" do
        for {b, placed} <- Enum.zip(square.b, square.placed),
            do: assert(norm(sub(b, placed)) < 1.0e-9)
      end

      for {point, b} <- Enum.zip(square.original, square.b),
          do: assert(norm(sub(point, CardRelationings.native_point(b, "B"))) < 1.0e-9)
    end

    for node <- r.point_course do
      assert_in_delta norm(sub(node.tip, r.issuing)), 6, 1.0e-9
      assert norm(sub(node.a, CardRelationings.native_point(node.b, "B"))) < 1.0e-9
    end

    [base, half, raised, neutral, down, up] = atlas.scissors
    assert base == neutral
    assert [base.tilt, half.tilt, raised.tilt] == [0, 45, 90]
    assert half.lower == base.lower and raised.lower == base.lower
    assert down.table == base.table and up.table == base.table
    assert down.seam == up.seam
    assert down.lower != up.lower

    for {id, ref} <- atlas.public_sources do
      assert ref.source == sources[id].source
      assert norm(sub(ref.a, CardRelationings.native_point(ref.b, "B"))) < 1.0e-9
    end

    assert length(atlas.cloth) == 4
    assert_in_delta Enum.at(hd(atlas.screen), 1) - Enum.at(atlas.hinge, 1), 1.3, 1.0e-9

    for d <- atlas.bearings do
      assert d.opening.inside
      refute d.prepared.inside
      assert d.prepared.parameter > 0 == d.index in [4, 5, 6]
      assert d.face == hd(sources[d.id].shapes).points
    end

    for side <- ~w(A B), n <- 0..9 do
      face = Enum.at(atlas.cards, n)[side]
      assert face.id == CardMotor.face(n, side)["id"]

      assert Enum.map(face.world, &CardRelationings.point(&1, side))
             |> Enum.zip(face.path)
             |> Enum.all?(fn {p, q} -> norm(sub(p, q)) < 1.0e-9 end)

      seat = EncompassingCards.shared_seat(n, side, nil)
      assert seat.material_delta == 0
      if n < 9, do: assert(seat.next.endpoint_gap < 1.0e-9)
      if n > 0, do: assert(seat.previous.endpoint_gap < 1.0e-9)
    end
  end

  test "quarter fold keeps the registered segmented mouth and inverse in its own frame" do
    state = SnailBody.new()

    for q <- 0..3, angle <- [0, 45, 90] do
      f = SnailBody.model(state, angle, q).fold
      assert f.center == SnailBody.arc_point(q / 6)
      assert f[:XT_to_YT] == Enum.reverse(f[:YT_to_XT])
      assert length(f.mouth) == 33

      for {p, r} <- Enum.zip(f.mouth, f.far) do
        assert_in_delta norm(sub(p, f.tunnel_axis)), 0.22, 1.0e-9
        assert_in_delta dot(sub(r, p), f.normal), 0.35, 1.0e-9
      end
    end
  end
end
