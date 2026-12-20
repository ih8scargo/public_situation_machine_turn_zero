# Independent inspection. Extends earline-near-aperture.exs on the same isolated [3,9] fixture.
defmodule PublicSituationMachineTurnZero.Grounding.EarlineAFirstTest do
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
    assert rec.bounds == [3, 9]
    assert rec.issuing.turn == 1 and rec.receiving.turn == 0
    assert rec.receiving.phase.carried == nil
    assert is_nil(rec.mounted) and is_nil(rec.finite_receiving.mounted_width)
    assert rec.seam_accounts.new_occupancy == 0 and is_nil(rec.seam_accounts.material_receipt)
    assert Enum.all?(rec.seam_accounts.seams, &is_nil(&1.accepted_interval))
    assert {:ok, %{receipt: ^rec, guard: next}} = metadata.()
    assert {:error, _} = answer.("receive-hailing", next)
    sender = fn who -> exchange.(who, "outcome", %{"invitation" => inv}) end
    assert {:ok, %{outcome: "unreturned", hailingReceived: true} = accepted} = sender.(issuer)
    for who <- [visitor, ctx[:foreign]], do: assert({:error, _} = sender.(who))

    for who <- [issuer, ctx[:foreign]],
        do:
          assert(
            {:error, _} =
              exchange.(who, "respond", %{
                "invitation" => inv,
                "answer" => "returned",
                "guard" => next
              })
          )

    assert {:ok, ^accepted} = sender.(issuer)
    assert {:ok, %{response: "returned"}} = answer.("returned", next)
    assert {:ok, %{receipt: final}} = metadata.()
    assert final.seam_accounts.occurrence == rec.seam_accounts.occurrence
    assert final.registration == rec.registration
    assert final.order == rec.order
    alias PublicSituationMachineTurnZero.Architecture.{ConstitutionalAlignment, TheatreStanding}
    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon
    w = rec.reseating.receiving.facing
    assert w.chart == "B" and w.bearing == 0 and w.pivot.degrees == 0
    assert_in_delta w.width, 4, 1.0e-9
    assert_in_delta w.receiver.width, w.wall.width, 1.0e-9
    assert w.through.order == ~w(ONE TWO)
    assert is_nil(w.through.aperture.through_along)
    assert is_nil(List.last(rec.seam_accounts.seams).finite_receiving)
    a = w.through.from
    b = w.through.toward

    for {face, [record]} <- [
          {w.wall, w.through.aperture.wall},
          {w.receiver, w.through.aperture.two}
        ] do
      [p, q, _, d] = face.corners
      n = cross(sub(q, p), sub(d, p))
      at = fn x, y -> dot(n, sub(p, x)) / dot(n, sub(y, x)) end
      t = at.(a, b)
      assert_in_delta t, record.parameter, 1.0e-9
      assert_in_delta t + at.(b, a), 1, 1.0e-9
      hit = add(a, scale(sub(b, a), t))
      assert norm(sub(hit, record.point)) < 1.0e-9

      for {edge, coord} <- Enum.zip([sub(q, p), sub(d, p)], record.uv),
          do: assert_in_delta(dot(sub(hit, p), unit(edge)), coord * norm(edge), 1.0e-9)
    end

    [entry] = w.through.aperture.wall
    [exit] = w.through.aperture.two
    assert entry.status == :outside_face and exit.status == :inside
    [u, v] = entry.uv
    assert_in_delta (u - 1) * w.width, 4 / 9, 1.0e-9
    assert_in_delta (v - 1) * w.wall.height, 0.53, 1.0e-9

    for side <- [rec.issuing, rec.receiving] do
      [front, rear] = side.seams.ninth_clearance.faces
      eye = side.seams.readings["eye"]
      light = side.seams.readings["light"]
      refute eye.origin == light.origin

      for {face, k} <- [{front, :front}, {rear, :rear}], ray <- [eye, light] do
        [p, q, _, s] = face
        n = cross(sub(q, p), sub(s, p))
        t = dot(n, sub(p, ray.origin)) / dot(n, ray.direction)
        assert_in_delta t, ray[k].t, 1.0e-9
        point = add(ray.origin, scale(ray.direction, t))

        for {e, uv} <- Enum.zip([sub(q, p), sub(s, p)], ray[k].uv),
            do: assert_in_delta(dot(sub(point, p), e) / dot(e, e), uv, 1.0e-9)
      end

      refute eye.front.inside or eye.rear.inside or light.front.forward
      assert light.front.departure and light.rear.forward
    end

    {author, receiver} = before
    turn = TheatreStanding.current_turn(author)
    assert turn["index"] == rec.issuing.turn
    assert is_nil(TheatreStanding.current_turn(receiver))
    collar = ConstitutionalAlignment.read(author, "A")["collar"]

    alias PublicSituationMachineTurnZero.Architecture.{
      SameMaterialSource,
      SameMaterialCourse,
      CardRelationings
    }

    %{binding: binding} = SameMaterialSource.read(author)
    assert binding.road["registration"] == turn["reciprocalSuccession"]["road"]["registration"]
    assert binding.term == turn["reciprocalSuccession"]["revision"]
    assert rec.issuing.provenance == rec.optical_approach.furnishing.provenance
    assert rec.receiving.provenance == rec.optical_approach.approaching.provenance
    assert rec.issuing.provenance != rec.receiving.provenance
    assert rec.seam_accounts.hailing_reference == rec.registration

    alias PublicSituationMachineTurnZero.Architecture.{
      ResponsiveApproach,
      EmbodiedRegarding,
      AtRestOnOn,
      AtRestScene,
      CardThreshold
    }

    thing = AtRestOnOn.instrument(Map.new(AtRestScene.read().things, &{&1.id, &1}))

    alias PublicSituationMachineTurnZero.Architecture.{
      FurnishingSurface,
      ResoundingReadiness,
      AtRestGlass
    }

    plan = FurnishingSurface.ordinary_proposal(receiver)

    resolution =
      FurnishingSurface.ordinary_resolution(plan, FurnishingSurface.road_registration(plan))

    assert is_nil(resolution["prospectiveFrame"])
    assert is_nil(rec.pretending_departure)
    assert thing.eye.hit.inside and not thing.light.hit.inside
    assert is_nil(rec.reference_incidence.mounted_seventh)
    assert is_nil(rec.reference_bar.center_relation.bodily_180_degrees)
    filed = rec.reference_incidence.filed_reference
    assert filed.road == binding.road["registration"]
    assert_in_delta rec.reference_bar.center_relation.chord, 0, 1.0e-9
    assert_in_delta rec.reference_bar.center_relation.normal_dot, 0.629499959604, 1.0e-9

    for {local, owner} <- [
          {rec.reference_bar.here, rec.issuing},
          {rec.reference_bar.over_across, rec.receiving}
        ] do
      assert local.provenance == owner.provenance
      assert local.near.corners == owner.seams.near_aperture.corners
      assert local.screen.eye_to_other_center.inside
      assert local.near.unit_corner_comparison.finite.inside
      refute local.near.unit_corner_comparison.corner_control.inside
      refute local.near.eye_to_other_center.inside
      refute local.near.here_to_other_center.inside

      IO.inspect(
        {:aim, local.chart, local.near.eye_to_other_center.uv,
         local.near.here_to_other_center.uv},
        width: 400
      )
    end

    IO.inspect(
      {filed.literal_near, rec.reference_bar.center_relation, Map.keys(rec.reference_bar),
       filed.road == binding.road["registration"]},
      width: 500
    )

    refute filed.literal_near.coincident
    assert filed.turn == 1
    assert rec.reference_incidence.owner_local["B"].turn == 0
    assert rec.reference_incidence.owner_local["B"].seventh.corners == rec.receiving.section
    assert turn["reciprocalSuccession"]["opticalPurchase"]["pivot"] == 9
    assert_in_delta turn["bearing"], 50.986759909, 1.0e-8
    assert rec.optical_course.same_forward_address == false
    assert is_nil(rec.optical_approach.finite_following)

    for {t, side} <- [{author, "A"}, {receiver, "B"}] do
      assert %{
               degrees: 180,
               direction: "XT TOWARD YT FROM LEFT TO RIGHT",
               receiving_axis: nil,
               applied: false,
               supported_cup: nil,
               signed_intermediate_handoff: nil
             } = ResoundingReadiness.twist(t)

      assert %{mounted_e3_transform: nil, mounted_independent_receiver: nil} =
               AtRestGlass.engagingmenting(t, side)
    end

    for {side, cards} <- [{rec.issuing, author}, {rec.receiving, receiver}] do
      pane = side.seams.near_aperture
      assert pane.source == "twentieth-c-relationings.json#/paths/c-pane-near"
      assert is_nil(pane.signed_ray_span)
      assert_in_delta side.seams.monitor_stock_near.width, 2.4, 1.0e-9
      assert_in_delta side.seams.monitor_stock_near.height, 1.8, 1.0e-9
      assert_in_delta pane.hits.eye.parameter, 1.966, 1.0e-9
      assert_in_delta pane.hits.light.parameter, -0.03744372149, 1.0e-9
      raw = hd(CardThreshold.source()["paths"]["c-pane-near"]) |> Enum.take(4)
      assert pane.corners == Enum.map(raw, &CardRelationings.point(&1, side.chart))
      [p, q, _, s] = pane.corners
      u = sub(q, p)
      v = sub(s, p)
      n = unit(cross(u, v))
      assert_in_delta norm(u), 1.6, 1.0e-9
      assert_in_delta norm(v), 1.3, 1.0e-9
      assert norm(sub(n, if(side.chart == "B", do: [0, 1, 0], else: [0, 0, 1]))) < 1.0e-9
      pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
      body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, side.chart)

      IO.inspect(
        {side.chart, pose.human_pivot, body["camera"], body["eye"]["origin"],
         body["light"]["origin"]}
      )

      assert pose.human_pivot == 0
      assert norm(sub(body["camera"], CardRelationings.point([6, 6, -2], side.chart))) < 1.0e-9

      for {id, key} <- [{"eye", :eye}, {"light", :light}] do
        ray = side.seams.readings[id]
        assert norm(sub(body[id]["origin"], ray.origin)) < 1.0e-9
        assert norm(sub(body[id]["direction"], ray.direction)) < 1.0e-9
        # Same v13 comparison chart only. Both fixed rings have X-normal planes.
        for plane <- [3.65, 4.94] do
          dx = hd(CardRelationings.point([plane, 0, 0], side.chart)) - hd(ray.origin)
          assert dx > 0

          case key do
            :eye -> assert abs(hd(ray.direction)) < 1.0e-10
            :light -> assert dx / hd(ray.direction) < 0
          end
        end

        hit = pane.hits[key]
        t = dot(n, sub(p, ray.origin)) / dot(n, ray.direction)
        point = add(ray.origin, scale(ray.direction, t))
        assert_in_delta t, hit.parameter, 1.0e-9
        assert norm(sub(point, hit.point)) < 1.0e-9

        for {axis, z} <- Enum.zip([u, v], hit.uv),
            do: assert_in_delta(dot(sub(point, p), axis) / dot(axis, axis), z, 1.0e-9)

        refute hit.inside
        back = add(ray.origin, scale(ray.direction, 3))
        assert_in_delta dot(n, sub(p, back)) / dot(n, scale(ray.direction, -1)), 3 - t, 1.0e-9
      end
    end

    for side <- ~w(A B) do
      reading = SameMaterialCourse.read(author, side, binding.token, 4)
      assert is_nil(reading.sleeve) and is_nil(reading.directed.mounted)
      assert reading.binding.road == binding.road
    end

    [here, there] = collar["ytTowardYt"]
    # Signed TWELVE control. The second endpoint is conditional.
    d = unit(sub(there, here))
    far = add(there, scale(d, 6))
    assert norm(sub(add(here, far), scale(there, 2))) < 1.0e-9
    assert_in_delta norm(sub(far, here)), 12, 1.0e-9
    assert_in_delta norm(sub(there, here)) + norm(sub(here, there)), 12, 1.0e-9
    refute norm(sub(here, here)) == 12
    assert norm(sub(sub(here, there), [0, -6, 0])) < 1.0e-9

    for side <- [rec.issuing, rec.receiving] do
      [x, y] = Enum.map([there, here], &CardRelationings.point(&1, side.chart))

      for [p, q, _, s] <- [side.seams.near_aperture.corners | side.seams.ninth_clearance.faces] do
        normal = unit(cross(sub(q, p), sub(s, p)))
        assert abs(dot(sub(y, x), normal)) < 1.0e-9
        assert abs(dot(sub(x, p), normal)) > 1.0e-6
        assert abs(dot(sub(x, y), normal)) < 1.0e-9
        assert abs(dot(sub(y, p), normal)) > 1.0e-6
      end
    end

    assert final.seam_accounts.actual_tail_pinning == nil
    assert is_nil(final.optical_approach.finite_following)

    IO.inspect(
      {collar["ytTowardYt"], turn["bearing"], turn["aperture"], w.wall.height,
       rec.issuing.seams.readings["eye"].front}
    )

    assert final.optical_approach == rec.optical_approach
    assert is_nil(final.seam_accounts.material_receipt)
    assert {:ok, status} = sender.(issuer)

    assert status == %{
             accepted
             | outcome: "returned",
               outgoing: %{accepted.outgoing | response: "returned"}
           }

    assert before == {cards(issuer.token), cards(visitor.token)}
  end

  test "isolate the native leaf by the actual workshop opening" do
    alias PublicSituationMachineTurnZero.Workshop.RoomFromHere, as: R

    step = fn s, op ->
      {:ok, t} = R.change(s, s.revision, {:doorway, op})
      t
    end

    placed = Enum.reduce([:trace, :select, :place], R.new(), &step.(&2, &1))
    opened = step.(placed, :open)
    parts = fn s -> Map.new(R.model(s).pieces, &{&1.id, &1}) end
    a = parts.(placed)
    b = parts.(opened)
    assert MapSet.new(Map.keys(a)) == MapSet.new(Map.keys(b))
    assert for({id, p} <- a, p.geometry != b[id].geometry, do: id) == ["doorway:stage-leaf"]

    for id <-
          ~w(doorway:table-outrigger doorway:table-supports doorway:inner-u doorway:cob-brace doorway:receiving-side-port doorway:corridor doorway:stage-hinge cb:square-axle) do
      assert Map.fetch!(a, id).geometry == Map.fetch!(b, id).geometry
    end

    leaf = "doorway:stage-leaf"
    assert a[leaf].source_geometry == b[leaf].source_geometry
    assert a[leaf].bearing.degrees == 0 and b[leaf].bearing.degrees == 90
    assert b[leaf].bearing.normal == [0, 0, -1]
    assert b[leaf].evidence.hinge == Map.take(a["doorway:stage-hinge"].evidence, [:axis, :origin])
    refute Map.has_key?(a, "doorway:receiving-sleeve")
    alias PublicSituationMachineTurnZero.Workshop.OneCubicalDoorway, as: D
    alias PublicSituationMachineTurnZero.Architecture.CardRelationings
    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon
    assert {:error, :letter_predecessor_required} = D.change(D.new(), :open)
    assert {:error, :letter_predecessor_required} = D.change(placed.doorway, {:progress, 1.0})
    assert {:ok, passing} = D.change(opened.doorway, {:progress, 0.5})
    assert {:error, :passage_progress_cannot_reverse} = D.change(passing, {:progress, 0.25})
    source = a[leaf].source_geometry
    [first, second, _] = D.route()
    assert_in_delta hd(second) - hd(first), 2.6, 1.0e-9
    staged = D.unit_box(first)
    lane = D.unit_sweep(first, second)
    # Full first unit sweep spans Z [-4.70,-3.70]. The furthest Leaf corner
    # lies 1.16 from the hinge along local Z and .01 across.
    theta =
      (:math.acos(0.08 / :math.sqrt(1.16 * 1.16 + 0.01 * 0.01)) + :math.atan2(0.01, 1.16)) * 180 /
        :math.pi()

    assert D.interferes?(lane, D.leaf_pose(source, theta - 0.01))
    refute D.interferes?(lane, D.leaf_pose(source, theta + 0.01))

    assert_in_delta -4.70 - Enum.max(Enum.map(b[leaf].geometry.vertices, &List.last/1)),
                    0.07,
                    1.0e-9

    assert_in_delta theta, 86.539491947, 1.0e-8
    IO.inspect({:unit_lane_threshold, theta})

    for [x, y, z] <- source.vertices do
      assert x >= 3.64 and y >= 4.44 and z >= -4.78
    end

    measurements = D.measurements(R.model(opened))
    legs = measurements.route ++ Enum.flat_map(measurements.offloads, fn {_, legs} -> legs end)
    assert length(legs) == 17 and Enum.all?(legs, &(&1.intersections == []))

    for letter <- D.letters() do
      [p, q | _] = D.offload(letter)
      assert hd(p) > 4.94 and hd(q) < 4.94 and tl(p) == tl(q)
      refute D.interferes?(D.unit_sweep(p, q), a["doorway:receiving-side-port"].geometry)
    end

    assert D.interferes?(lane, source)
    refute D.interferes?(lane, b[leaf].geometry)
    assert D.interferes?(staged, D.leaf_pose(source, -45))
    refute D.interferes?(staged, D.leaf_pose(source, 45))
    assert D.interferes?(lane, D.leaf_pose(source, 45))
    o = a[leaf].evidence.hinge.origin
    # Column points. Multiply right to left, retaining both translations.
    r = [[1, 0, 0, 3], [0, 0, 1, 5.02], [0, -1, 0, 0.4], [0, 0, 0, 1]]
    inv = [[1, 0, 0, -3], [0, 0, -1, 0.4], [0, 1, 0, -5.02], [0, 0, 0, 1]]
    mv = fn m, v -> for row <- m, do: Enum.sum(Enum.zip_with(row, v, &Kernel.*/2)) end
    mm = fn m, n -> Enum.zip_with(n, & &1) |> Enum.map(&mv.(m, &1)) |> Enum.zip_with(& &1) end

    pt = fn m, v ->
      [x, y, z, w] = mv.(m, v ++ [1])
      assert w == 1
      [x, y, z]
    end

    shift = fn [x, y, z] -> [[1, 0, 0, x], [0, 1, 0, y], [0, 0, 1, z], [0, 0, 0, 1]] end
    around = fn p, m -> mm.(shift.(p), mm.(m, shift.(scale(p, -1)))) end

    for pair <- [mm.(r, inv), mm.(inv, r)],
        {u, v} <- Enum.zip(List.flatten(pair), List.flatten(shift.([0, 0, 0]))) do
      assert_in_delta u, v, 1.0e-12
    end

    assert mv.(r, [0, 1, 0, 0]) == [0, 0, -1, 0]
    assert cross([1, 0, 0], [0, 0, -1]) == [0, 1, 0]
    assert norm(sub(pt.(r, o), [6.65, 0.24, -4.62])) < 1.0e-10

    for {"doorway:" <> _ = id, part} <- a, v <- part.geometry.vertices do
      mapped = pt.(r, v)
      assert norm(sub(mapped, CardRelationings.point(v, "B"))) < 1.0e-9
      assert norm(sub(pt.(inv, mapped), v)) < 1.0e-9
      assert norm(sub(CardRelationings.native_point(mapped, "B"), v)) < 1.0e-9
      if id != leaf, do: assert(part.geometry == b[id].geometry)
    end

    hinge = a["doorway:stage-hinge"].geometry
    assert D.interferes?(hinge, a["doorway:stage-frame"].geometry)

    for deg <- [0, 45, 90] do
      t = deg * :math.pi() / 180
      c = :math.cos(t)
      s = :math.sin(t)
      la = around.(o, [[c, 0, s, 0], [0, 1, 0, 0], [-s, 0, c, 0], [0, 0, 0, 1]])
      lb = mm.(mm.(r, la), inv)
      z = [[c, s, 0, 0], [-s, c, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]
      expected = around.(pt.(r, o), z)
      pose = D.leaf_pose(source, deg)
      assert D.interferes?(hinge, pose)

      for {p, q} <- Enum.zip(source.vertices, pose.vertices) do
        assert norm(sub(pt.(la, p), q)) < 1.0e-9
        v = pt.(r, p)
        w = pt.(r, q)
        assert norm(sub(pt.(lb, v), w)) < 1.0e-9
        assert norm(sub(pt.(expected, v), w)) < 1.0e-9
        if deg > 0, do: assert(norm(sub(pt.(z, v), w)) > 1)
      end
    end

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      axis = if chart == "A", do: [0, 1, 0], else: [0, 0, -1]
      pivot = sign.(o)

      rot = fn point, deg ->
        t = deg * :math.pi() / 180
        d = sub(point, pivot)

        add(
          pivot,
          add(
            scale(d, :math.cos(t)),
            add(
              scale(cross(axis, d), :math.sin(t)),
              scale(axis, dot(axis, d) * (1 - :math.cos(t)))
            )
          )
        )
      end

      for deg <- [0, 45, 90],
          {p, q} <- Enum.zip(source.vertices, D.leaf_pose(source, deg).vertices) do
        assert norm(sub(rot.(sign.(p), deg), sign.(q))) < 1.0e-9
        assert norm(sub(rot.(sign.(q), -deg), sign.(p))) < 1.0e-9
      end

      for {id, dir} <- [{"doorway:stage-frame", 1}, {"doorway:receiving-side-port", -1}] do
        e = a[id].evidence
        assert e.opening == [1.2, 1.2] and e.axis == [1, 0, 0]

        corners =
          for {du, dv} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}],
              do: sign.(add(e.centre, [0, 0.6 * du, 0.6 * dv * dir]))

        [p, q, _, s] = corners
        assert norm(sub(unit(cross(sub(q, p), sub(s, p))), [dir, 0, 0])) < 1.0e-9
        IO.inspect({chart, id, corners}, width: 500)
      end
    end
  end
end
