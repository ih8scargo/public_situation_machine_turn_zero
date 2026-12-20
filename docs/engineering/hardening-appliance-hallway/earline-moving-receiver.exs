# Isolated ExUnit inspection. Hailing setup adapted from earline-four-a-finite.exs lines 183–269. See companion Return.
defmodule PublicSituationMachineTurnZero.Grounding.EarlineReceiverTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  setup do
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    database = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if database,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", database),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  defp cards(token) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end

  @tag :tmp_dir
  test "independently elected Hailing compared with finite material receiving", %{tmp_dir: root} do
    app = :public_situation_machine_turn_zero
    db = Repo.config()[:database]
    assert String.starts_with?(db, "psm_thirtieth_restep_")
    File.chmod!(root, 0o700)

    env = %{
      "PSM_DEV_DATABASE" => db,
      "PSM_TEST_SYNTHETIC_RESTEP" => "1",
      "PSM_GROUNDWARD_CABINET_ROOT" => root,
      "PSM_HERE_FIXTURE" => Path.join(root, "here.json")
    }

    prior = Map.new(env, fn {k, _} -> {k, System.get_env(k)} end)
    old = Application.fetch_env(app, :private_machine)

    on_exit(fn ->
      for {k, v} <- prior, do: if(v, do: System.put_env(k, v), else: System.delete_env(k))

      case old do
        {:ok, value} -> Application.put_env(app, :private_machine, value)
        :error -> Application.delete_env(app, :private_machine)
      end
    end)

    System.put_env(env)
    Application.put_env(app, :private_machine, database: db, synthetic_restep: true)
    path = Path.expand("test/browser/gobbs_seated_wall_facing_fixture.exs")
    [setup, _] = String.split(File.read!(path), "\npathway = fn", parts: 2)
    {_, ctx} = Code.eval_string(setup, [], file: path)
    visitor = ctx[:visitor]
    issuer = ctx[:issuer]
    inv = ctx[:invitation]
    exchange = ctx[:exchange]
    metadata = fn -> exchange.(visitor, "metadata", %{"invitation" => inv}) end

    answer = fn action, ticket ->
      exchange.(visitor, "respond", %{"invitation" => inv, "answer" => action, "guard" => ticket})
    end

    assert {:ok, %{guard: old_guard, receipt: nil}} = metadata.()
    local = cards(visitor.token)
    expected = guard(visitor.token)
    view = Grounding.here_engaging(visitor.token, "personal", expected, "A")

    assert {:ok, _} =
             Grounding.card_event(
               visitor.token,
               :ft,
               "ordinary_square",
               %{
                 "index" => 3,
                 "bearing" => view.bearing.degrees,
                 "expected_standing" => expected,
                 "expected_sequence" => local["sequence"],
                 "expected_holding" => "personal"
               },
               local
             )

    assert {:ok, %{guard: ticket, review: review}} = metadata.()
    assert review.elected_facing
    assert {:error, _} = answer.("receive-hailing", old_guard)
    before = {cards(issuer.token), cards(visitor.token)}
    assert {:ok, %{receipt: rec}} = answer.("receive-hailing", ticket)
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    [p, q, _, s] = rec.receiving.section
    n = V.unit(V.cross(V.sub(q, p), V.sub(s, p)))
    parameter = fn x, y -> V.dot(n, V.sub(p, x)) / V.dot(n, V.sub(y, x)) end

    signed =
      for edge <- rec.receiving.traces do
        t = parameter.(edge.from, edge.toward)
        assert_in_delta t, edge.hit.parameter, 1.0e-10
        assert_in_delta t + parameter.(edge.toward, edge.from), 1, 1.0e-10
        assert t < 0 and edge.hit.inside
        {t, V.dot(n, V.sub(edge.from, p)), V.dot(n, V.sub(edge.toward, p))}
      end

    assert length(signed) == 4
    assert Enum.all?(signed, fn {_, x, y} -> x > 0 and y > 0 end)
    assert rec.receiving.perpendicular == nil
    endpoints = Enum.flat_map(rec.receiving.traces, &[&1.from, &1.toward])
    assert rec.bounds == [3, 9]
    assert length(endpoints) == 8 and length(rec.receiving.section) == 4
    alias PublicSituationMachineTurnZero.Architecture.CardRelationings

    for chart <- ["A", "B"] do
      to_chart = fn v -> if chart == "A", do: CardRelationings.native_point(v, "B"), else: v end
      lo = Enum.min(for v <- endpoints, do: hd(to_chart.(v)))
      hi = Enum.max(for v <- rec.receiving.section, do: hd(to_chart.(v)))
      assert_in_delta lo - hi, 0.241178470237, 1.0e-10
    end

    alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface
    plan = FurnishingSurface.ordinary_proposal(cards(visitor.token))

    alias PublicSituationMachineTurnZero.Architecture.{
      TraversalingPurchase,
      ProjectioningManifold
    }

    near = fn a, b -> assert V.norm(V.sub(a, b)) < 1.0e-9 end
    plane = plan["plane"]

    {0, _, locals, basis, _, carried} =
      TraversalingPurchase.seventh_transfer(plane["center"], plane["basis"], plan["control"])

    assert basis == plane["basis"]

    for {p, q} <- Enum.zip(carried, rec.receiving.section),
        do: near.(CardRelationings.point(p, "B"), q)

    for {p, local} <- Enum.zip(carried, locals) do
      near.(Enum.map(basis, &V.dot(&1, V.sub(p, plane["center"]))), local)
    end

    o = rec.optical_approach
    e = rec.reference_incidence.eighth_turn
    near.(e.comparison_axis, [0, 0, -1])
    assert length(Map.keys(e.trials)) == 6
    assert rec.optical_course.same_forward_address == false
    assert is_nil(rec.finite_receiving.mounted_width)

    for {id, h} <- e.trials do
      rotate = fn p, n ->
        [x, y, z] = V.sub(p, h.pivot)
        theta = n * :math.pi() / 180

        V.add(h.pivot, [
          x * :math.cos(theta) + y * :math.sin(theta),
          y * :math.cos(theta) - x * :math.sin(theta),
          z
        ])
      end

      for {p, q} <- Enum.zip(rec.receiving.section, h.face) do
        near.(rotate.(p, h.degrees), q)
        near.(rotate.(q, -h.degrees), p)
      end

      hits =
        for edge <- rec.receiving.traces do
          hit = ProjectioningManifold.incidence(h.face, edge.from, V.sub(edge.toward, edge.from))
          hit && hit.inside && hit.parameter > 0 && hit.parameter < 1
        end

      # Fixed offered section only. Exact support of each swept vertex on (X'-Z')/sqrt(2).
      refute Enum.any?(hits) or h.forward_light_on_trial or h.through_selected_span
      sep = fn [x, _, z] -> (x - z) / :math.sqrt(2) end

      support =
        for vertex <- rec.receiving.section do
          [dx, dy, _] = V.sub(vertex, h.pivot)
          peak = :math.atan2(dy, dx) * 180 / :math.pi()

          trials =
            for d <- [0, h.degrees, peak],
                d >= min(0, h.degrees) and d <= max(0, h.degrees),
                do: sep.(rotate.(vertex, d))

          Enum.max(trials)
        end

      lower = Enum.min(Enum.map(endpoints, sep)) - Enum.max(support)
      assert lower > 0.33398214
      IO.inspect({:continuous_lower_bound, id, lower})

      width = fn [p, q, r, s] ->
        [V.norm(V.sub(q, p)), V.norm(V.sub(s, p)), V.norm(V.sub(r, q))]
      end

      near.(width.(h.face), width.(rec.receiving.section))

      IO.inspect(
        {id, h.degrees, h.pivot,
         Enum.min(Enum.map(endpoints, &hd/1)) - Enum.max(Enum.map(h.face, &hd/1)),
         Enum.count(hits, & &1), h.forward_light_on_trial, h.through_selected_span},
        width: 500
      )
    end

    assert o.furnishing.provenance == rec.issuing.provenance and
             o.approaching.provenance == rec.receiving.provenance

    refute o.furnishing.provenance == o.approaching.provenance
    assert o.furnished_ray_in_approaching_chart.inverse_residual < 1.0e-9
    assert is_nil(o.finite_following) and is_nil(rec.mounted)
    assert rec.receiving.phase == %{prepared: 0, carried: nil, office: "prepared"}

    for side <- [rec.issuing, rec.receiving] do
      faces = side.seams.ninth_clearance.faces

      for {name, ray} <- side.seams.readings do
        refute ray.through_ninth_clearance

        for {face, row} <- Enum.zip(faces, [ray.front, ray.rear]) do
          hit = ProjectioningManifold.incidence(face, ray.origin, ray.direction)
          assert_in_delta hit.parameter, row.t, 1.0e-9
          assert hit.inside == row.inside

          rev =
            ProjectioningManifold.incidence(
              face,
              V.add(ray.origin, V.scale(ray.direction, 3)),
              V.scale(ray.direction, -1)
            )

          assert_in_delta rev.parameter, 3 - row.t, 1.0e-9
          near.(rev.point, hit.point)
        end

        if name == "eye" do
          refute ray.front.inside or ray.rear.inside
          assert_in_delta ray.front.uv |> List.last(), -2.581081081, 1.0e-8
        else
          assert ray.front.departure and ray.rear.forward
        end
      end
    end

    IO.inspect(
      {rec.issuing.turn, rec.receiving.turn, rec.receiving.section, plan["bearing"],
       rec.optical_course.same_forward_address},
      limit: 20
    )

    # Independent continuous control on Bill's detached axes. Neither pivot is a live grant.
    m = [7.1609359488049815, 2.969856685385894, -7.23]
    s = [6, 4.02, -0.70]

    rot = fn p, o, k, t ->
      v = V.sub(p, o)

      V.add(
        o,
        V.add(
          V.scale(v, :math.cos(t)),
          V.add(
            V.scale(V.cross(k, v), :math.sin(t)),
            V.scale(k, V.dot(k, v) * (1 - :math.cos(t)))
          )
        )
      )
    end

    z = [0, 0, 1]
    x = [1, 0, 0]
    rm = Enum.max(for p <- endpoints, do: V.norm(V.cross(z, V.sub(p, m))))
    rs = Enum.max(for p <- rec.receiving.section, do: V.norm(V.cross(x, V.sub(p, s))))
    bounds = fn pts, k -> Enum.min_max(Enum.map(pts, &V.dot(&1, k))) end

    for hand <- [1, -1],
        {id, u, v, du, dv} <- [
          {:independent, 0, 0, 180, 45},
          {:paired, 0, 0, 180, 45},
          {:stock_first, 0, 0, 180, 0},
          {:stock_last, 0, 45, 180, 0},
          {:face_first, 0, 0, 0, 45},
          {:face_last, 180, 0, 0, 45}
        ] do
      rad = :math.pi() / 180

      lower =
        for i <- 0..359, j <- if(id == :independent, do: 0..89, else: [0]) do
          t = (i + 0.5) / 360
          stock = Enum.map(endpoints, &rot.(&1, m, z, hand * (u + t * du) * rad))

          face =
            Enum.map(
              rec.receiving.section,
              &rot.(
                &1,
                s,
                x,
                (v + if(id == :independent, do: (j + 0.5) / 90, else: t) * dv) * rad
              )
            )

          [a, b, c, _, _, _, d, _] = stock
          [p, q, _, r] = face
          es = [V.sub(b, a), V.sub(c, a), V.sub(d, a)]
          fs = [V.sub(q, p), V.sub(r, p)]
          axes = es ++ [V.cross(hd(fs), List.last(fs))] ++ for e <- es, f <- fs, do: V.cross(e, f)

          gap =
            for k <- axes, V.norm(k) > 1.0e-8 do
              {l, h} = bounds.(stock, V.unit(k))
              {j, w} = bounds.(face, V.unit(k))
              max(l - w, j - h)
            end

          # A fixed unit projection per cell, diminished by the maximum sum of arc travel.
          Enum.max(gap) - (rm * du + rs * dv * if(id == :independent, do: 4, else: 1)) * rad / 720
        end

      assert Enum.min(lower) > 0.15445445
      if id == :independent, do: assert(length(lower) == 32400)
      IO.inspect({:arc, hand, id, Enum.min(lower), Enum.count(lower, &(&1 <= 0))})
    end

    assert before == {cards(issuer.token), cards(visitor.token)}
  end

  test "separate TURN 2 controls, local axes and signed order" do
    # Detached inspection. Acquisition setup from test/cr089_test.exs at 40d32ff2.
    import ExUnit.Assertions
    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

    alias PublicSituationMachineTurnZero.Architecture.{
      CardRelationings,
      CardMotor,
      FurnishingSurface,
      TheatreStanding,
      AtRestGlass
    }

    alias PublicSituationMachineTurnZero.Architecture.{
      ConstitutionalAlignment,
      SameMaterialSource,
      SameMaterialCourse,
      ProjectioningManifold
    }

    make = fn owner ->
      cmd = fn cards, op, attrs ->
        {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", owner))
        next
      end

      alias PublicSituationMachineTurnZero.Architecture.{
        InauguralComingAboard,
        ResponsiveApproach
      }

      door = InauguralComingAboard.prepared()

      pocket =
        Enum.at(InauguralComingAboard.pockets(door), if(owner == "approaching", do: 0, else: 1))

      {:ok, prospect} =
        InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

      seated =
        Enum.reduce(
          [
            {"inaugural_seat", %{}},
            {"inaugural_within", %{"direction" => 1}},
            {"inaugural_rooming", %{"door" => door}},
            {"inaugural_confirm", %{"lock" => prospect}}
          ],
          CardMotor.initial(),
          fn {op, d}, s -> cmd.(s, op, d) end
        )

      source = %{
        "path" => ["garden"],
        "descriptor" => %{"id" => "synthetic", "revision" => owner}
      }

      draft = fn state, text, n ->
        state
        |> cmd.("ordinary_text", %{
          "draft_source" => source,
          "text" => text,
          "turn" => Integer.to_string(n)
        })
        |> cmd.("ordinary_square", %{"index" => 3})
      end

      open = fn state ->
        cmd.(state, "surface_open", %{
          "token" => FurnishingSurface.token(state, FurnishingSurface.ordinary_proposal(state))
        })
      end

      first = seated |> cmd.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

      first =
        cmd.(first, "ordinary_regarding", %{
          "occasion" => FurnishingSurface.ordinary_occasion(first),
          "action" => "point",
          "along" => 0,
          "pivot" => 0
        })
        |> open.()

      next = draft.(first, "R SECOND · synthetic String " <> owner, 1)
      bearing = TheatreStanding.current_turn(first)["bearing"] - 1.25
      proposal = FurnishingSurface.ordinary_proposal(next, bearing)

      current =
        cmd.(next, "surface_open", %{
          "token" => FurnishingSurface.token(next, proposal),
          "bearing" => bearing
        })

      opened = current
      opened
    end

    alias PublicSituationMachineTurnZero.Architecture.{CardThreshold, EmbodiedRegarding}

    for {owner, side} <- [{"furnisher", "A"}, {"approaching", "B"}] do
      cards = make.(owner)
      t = TheatreStanding.current_turn(cards)
      c = ConstitutionalAlignment.read(cards, side)["collar"]
      p = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == t["aperture"]))
      view = EmbodiedRegarding.receiving(p, t["address"], 0, side)
      alias PublicSituationMachineTurnZero.Architecture.ProjectioningLaw
      assert t["ship"] == owner and t["index"] == 2 and c["openedAt"] == 2
      assert view["pocket"] == t["aperture"] and view["address"] == t["address"]
      assert is_nil(t["reciprocalSuccession"]["opticalPurchase"])
      assert view["directedReceiving"] and not view["monitorThrough"]
      refute view["eye"]["aperture"]["inside"]
      near = fn x, y -> assert norm(sub(x, y)) < 1.0e-9 end
      [a, b] = c["ytTowardYt"]
      alias PublicSituationMachineTurnZero.Architecture.{ResoundingReadiness, TerminalBearinging}
      twist = ResoundingReadiness.twist(cards)

      assert %{applied: false, degrees: 180, signed_intermediate_handoff: nil, supported_cup: nil} =
               twist

      assert %{mounted_terminal: nil, landing_receipt: nil} =
               transfer = TerminalBearinging.read(cards)

      near.(twist.receiving_axis.b.origin, transfer.charts["B"].head)
      near.(twist.receiving_axis.b.direction, [0, 0, -1])

      assert %{mounted_e3_transform: nil, mounted_independent_receiver: nil} =
               AtRestGlass.engagingmenting(cards, side)

      assert_in_delta norm(sub(a, b)), 6, 1.0e-9

      for face <-
            AtRestGlass.engagingmenting(cards, side).current
            |> Map.take([:front, :back])
            |> Map.values() do
        assert is_nil(ProjectioningManifold.incidence(face, a, sub(b, a)))
      end

      if side == "A" do
        %{binding: k} = SameMaterialSource.read(cards)
        r = SameMaterialCourse.read(cards, side, k.token, 4)
        assert r.binding.road["registration"] == t["reciprocalSuccession"]["road"]["registration"]
        assert is_nil(r.directed.mounted) and is_nil(r.sleeve) and is_nil(r.pinning)
        assert is_nil(SameMaterialCourse.read(cards, side, "stale", 4))
        near.(sub(b, a), [0, 6, 0])
      else
        assert is_nil(SameMaterialSource.read(cards))
        near.(sub(b, a), [0, 0, -6])
        [start, finish] = c["ytToXt"]
        near.(start, [7.160935948805, 2.969856685386, -7.23])
        near.(sub(finish, start), [0, 0, 6])
        sign = &CardRelationings.point(&1, "B")
        s = FurnishingSurface.geometry(1)
        origin = sign.(s.seam_center)
        near.(origin, [6, 4.02, -0.7])

        turn = fn p, pivot, k, deg ->
          d = sub(p, pivot)
          rad = deg * :math.pi() / 180

          add(
            pivot,
            add(
              scale(d, :math.cos(rad)),
              add(scale(cross(k, d), :math.sin(rad)), scale(k, dot(d, k) * (1 - :math.cos(rad))))
            )
          )
        end

        screen = fn p, deg -> turn.(p, origin, [1, 0, 0], deg) end
        tail = fn p, deg -> turn.(p, start, unit(sub(finish, start)), deg) end

        for {x, y} <- Enum.zip(s.upper, s.pivot_upper) do
          near.(screen.(sign.(x), s.pivot), sign.(y))
          near.(screen.(sign.(y), -s.pivot), sign.(x))
        end

        marker = [7.485921392, 2.589877131, -7.23]
        assert_in_delta norm(sub(tail.(marker, 90), tail.(marker, -90))), 1, 1.0e-8
        near.(tail.(marker, 180), tail.(marker, -180))
        near.(tail.(tail.(marker, 180), -180), marker)
        # Order sensitivity only. This point does not confer a shared mount.
        u90 = screen.(tail.(marker, 90), s.pivot)
        v90 = tail.(screen.(marker, s.pivot), 90)
        assert_in_delta norm(sub(u90, v90)), 6.995683564, 1.0e-8
        near.(tail.(screen.(u90, -s.pivot), -90), marker)
        assert norm(sub(screen.(tail.(u90, -90), -s.pivot), marker)) > 1
        u = screen.(tail.(marker, 180), s.pivot)
        v = tail.(screen.(marker, s.pivot), 180)
        near.(tail.(screen.(u, -s.pivot), -180), marker)
        assert norm(sub(u, v)) > 1

        IO.inspect(
          {:order_difference, norm(sub(u, v)), s.pivot, tail.(marker, 90), tail.(marker, -90)}
        )

        assert {:error, _} = ProjectioningLaw.horn_release(nil, %{"already_rolled" => true})
      end
    end
  end
end
