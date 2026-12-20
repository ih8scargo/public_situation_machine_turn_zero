# Independent inspection. Extends earline-antecedent.exs on the same isolated [3,9] fixture.
defmodule PublicSituationMachineTurnZero.Grounding.EarlineExTentioningTest do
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
    [setup, _] = String.split(File.read!(path), "\nFile.write!(", parts: 2)
    {_, ctx} = Code.eval_string(setup, [], file: path)
    visitor = ctx[:visitor]
    IO.inspect(DateTime.utc_now(), label: "UTC Gallery reviewed")
    gallery_before = {cards(ctx[:issuer].token), cards(visitor.token)}

    assert {:ok, %{gallery: %{turn: 0}}} =
             ctx[:pathway].(visitor, "gallery-regard", %{"invitation" => ctx[:gallery_invitation]})

    assert gallery_before == {cards(ctx[:issuer].token), cards(visitor.token)}

    assert {:error, :unauthorized_pathway} =
             ctx[:pathway].(visitor, "gallery-regard", %{"invitation" => ctx[:stale_invitation]})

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
    IO.inspect(DateTime.utc_now(), label: "UTC received")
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
    IO.inspect(DateTime.utc_now(), label: "UTC returned")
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

    IO.inspect(
      {Map.keys(turn["reciprocalSuccession"]["headTail"]), Map.keys(rec.issuing),
       Map.keys(rec.receiving)},
      label: "roles",
      width: 500
    )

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
    source = turn["reciprocalSuccession"]
    ht = source["headTail"]
    assert ht["road"]["registration"] == source["road"]["registration"]
    assert ht["tail"]["point"] == List.last(source["road"]["path"])
    assert ht["carrier"]["chartInverseResidual"] < 1.0e-9
    assert is_nil(rec.receiving.acquired_tail)
    refute is_nil(rec.issuing.acquired_tail)
    assert rec.issuing.chart == "A" and rec.receiving.chart == "B"

    IO.inspect({ht["head"]["source"], ht["tail"]["point"], is_nil(rec.issuing.acquired_tail)},
      label: "lineage"
    )

    for owner <- [rec.issuing, rec.receiving] do
      chart = owner.chart
      native = &CardRelationings.native_point(&1, chart)
      signed = &CardRelationings.point(&1, chart)
      axes = PublicSituationMachineTurnZero.Architecture.Computatorium.axes()
      [p, q, _, s] = owner.screen
      [u, v, _, w] = owner.section
      normal = fn a, b, c -> unit(cross(sub(b, a), sub(c, a))) end
      n = normal.(p, q, s)
      n7 = normal.(u, v, w)
      distance = dot(n, sub(u, p))
      alias PublicSituationMachineTurnZero.Architecture.CommonPittoning
      comparison = CommonPittoning.compare(rec.issuing.incidence, rec.receiving.incidence)
      assert comparison.residual < 1.0e-9
      assert_in_delta comparison.degrees, -50.986759909, 1.0e-8
      assert CommonPittoning.compare(rec.receiving.incidence, rec.issuing.incidence) == false
      cut = owner.incidence
      assert is_nil(cut.supported_pivot)
      assert is_nil(CommonPittoning.read(owner.screen, owner.screen))

      assert is_nil(
               CommonPittoning.read(
                 owner.screen,
                 Enum.map(owner.section, &add(&1, [0, 0.001, 0]))
               )
             )

      assert is_nil(CommonPittoning.read(rec.issuing.screen, rec.receiving.section))
      [lo, hi] = cut.ends
      assert norm(sub(scale(add(lo, hi), 0.5), cut.center)) < 1.0e-9
      assert_in_delta norm(sub(hi, lo)), cut.length, 1.0e-9
      axis = unit(sub(hi, lo))
      angle = :math.atan2(dot(axis, cross(n, n7)), dot(n, n7))
      assert_in_delta angle * 180 / :math.pi(), -59.133190549, 1.0e-8
      assert_in_delta cut.length, 4, 1.0e-9
      assert_in_delta cut.purchase.parameter, 0.5, 1.0e-9
      assert cut.purchase.area == 0
      assert norm(sub(cut.center, cut.purchase.hit)) < 1.0e-9
      assert norm(sub(native.(cut.purchase.hit), ht["tail"]["point"])) < 1.0e-9
      refute norm(sub(cut.center, owner.seams.readings["eye"].origin)) < 1.0e-9
      [a0, a1] = rec.issuing.incidence.ends
      [b0, b1] = Enum.map(rec.receiving.incidence.ends, &CardRelationings.native_point(&1, "B"))
      da = unit(sub(a1, a0))
      db = unit(sub(b1, b0))
      assert norm(cross(da, db)) > 0.5
      if chart == "A", do: IO.inspect({dot(da, db), cross(da, db)}, label: "scissors")
      assert_in_delta abs(angle) * 180 / :math.pi(), 59.133190549, 1.0e-8

      for {a, b, c} <- [{p, q, s}, {u, v, w}], x <- cut.ends do
        assert abs(dot(normal.(a, b, c), sub(x, a))) < 1.0e-9

        for e <- [sub(b, a), sub(c, a)] do
          uv = dot(sub(x, a), e) / dot(e, e)
          assert uv >= -1.0e-9 and uv <= 1 + 1.0e-9
        end
      end

      assert_in_delta abs(distance), 1.7167244963, 1.0e-9

      IO.inspect({chart, angle * 180 / :math.pi(), cut.ends, cut.length, cut.purchase},
        label: "cut",
        width: 500,
        limit: 12
      )

      delta = sub(native.(u), native.(owner.here))

      for k <- [axes.up, axes.out] do
        assert_in_delta dot(delta, k),
                        dot(sub(u, owner.here), sub(signed.(k), signed.([0, 0, 0]))),
                        1.0e-9
      end

      assert length(owner.squares) == 2

      for x <- owner.screen ++ owner.section do
        assert norm(sub(signed.(native.(x)), x)) < 1.0e-9
      end

      IO.inspect(
        {chart, owner.here, u, dot(delta, axes.up), dot(delta, axes.out), dot(n, n7), distance,
         Enum.map(owner.section, &dot(n, sub(&1, p)))},
        label: "owner",
        width: 450
      )
    end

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

      alias PublicSituationMachineTurnZero.Architecture.{
        AtRestConjoint,
        BoundedStageOne,
        HelicalNext,
        TraversalingPurchase,
        ConjointZero,
        NinthPerch,
        Computatorium,
        ProjectioningManifold
      }

      chart = side.chart
      pt = &CardRelationings.point(&1, chart)
      vec = fn v -> sub(pt.(v), pt.([0, 0, 0])) end
      scene = AtRestScene.read()
      sources = Map.new(scene.things, &{&1.id, &1})
      basis = HelicalNext.reference()

      context =
        BoundedStageOne.context(
          "fixture",
          scene.geometry_revision,
          "personal",
          %{turn: side.turn},
          cards
        )

      local =
        AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)

      pair = local.ray_line
      medium = TraversalingPurchase.medium()
      assert pair.closed_crossing_witness
      assert is_nil(pair.mounted_common_pittoning) and is_nil(pair.material_permission)
      assert is_nil(pair.line.mounted_transfer)
      assert pair.line.authored_road == local.string_regarding.ordered_road

      if chart == "A" do
        assert pair.line.authored_road == turn["reciprocalSuccession"]["road"]["path"]
      else
        assert is_nil(pair.line.authored_road)
      end

      assert local.optical_origins.signed.eye == body["eye"]["origin"]
      assert local.optical_origins.signed.projectioning == body["light"]["origin"]
      assert local.string_regarding.sacral == body["sacral"]
      assert local.string_regarding.hips == body["hips"]
      assert body["sacralRay"]["origin"] == body["sacral"]
      assert is_nil(body["acquiredPin"])
      [t, sac] = body["rayParameters"]
      e = pair.regarding.origin
      l = pair.projectioning.origin
      h = body["sacral"]
      d = pair.regarding.direction
      g = pair.projectioning.direction
      sv = body["sacralRay"]["direction"]
      landmark = body["cross"]
      assert norm(sub(add(e, scale(d, t)), landmark)) < 1.0e-9
      assert norm(sub(add(h, scale(sv, sac)), landmark)) < 1.0e-9

      assert norm(
               sub(
                 add(h, vec.(medium["wedging"]["sacralToCenter"])),
                 pt.(medium["wedging"]["center"])
               )
             ) < 1.0e-9

      assert norm(sub(landmark, pt.(medium["wedging"]["center"]))) > 0.5
      assert norm(cross(sub(h, e), d)) > 0.5
      assert norm(cross(sub(h, l), g)) > 0.5
      gap = abs(dot(sub(l, e), unit(cross(d, g))))
      assert gap > 0.1
      # Closest parameters for two directed half-lines; independent of planes.
      c = dot(d, g)
      delta_le = sub(l, e)
      tl = (c * dot(d, delta_le) - dot(g, delta_le)) / (1 - c * c)
      te = dot(d, delta_le) + c * tl
      assert tl > 0 and te > 0
      sep = sub(add(e, scale(d, te)), add(l, scale(g, tl)))
      assert abs(dot(sep, d)) < 1.0e-9 and abs(dot(sep, g)) < 1.0e-9
      assert_in_delta norm(sep), gap, 1.0e-9
      assert_in_delta gap, 1.532737823, 1.0e-9
      assert_in_delta norm(sub(e, h)), 0.558144247, 1.0e-9
      assert norm(sub(landmark, side.incidence.center)) > 1
      assert norm(sub(pair.regarding.hit.point, landmark)) < 1.0e-9
      moved = add(e, scale(vec.([1, 0, 0]), 0.01))
      moved_hit = ProjectioningManifold.incidence(Enum.map(thing.crossing.corners, pt), moved, d)
      assert moved_hit.inside
      assert_in_delta norm(sub(moved_hit.point, landmark)), 0.01, 1.0e-9
      assert_in_delta abs(dot(sub(h, moved), unit(cross(d, sv)))), 0.01, 1.0e-9
      assert norm(sub(moved, side.seams.readings["eye"].origin)) > 0.009
      # Same two optical offices are already readable on unelected Cards.
      seed = PublicSituationMachineTurnZero.Architecture.CardMotor.initial()

      init_context =
        BoundedStageOne.context("fixture", scene.geometry_revision, "personal", %{turn: 0}, seed)

      before_pair =
        AtRestConjoint.read(seed, sources, chart, %{folder: nil, file: nil}, basis, init_context).ray_line

      assert before_pair.regarding == pair.regarding
      assert before_pair.projectioning == pair.projectioning
      assert is_nil(before_pair.line.authored_road) and is_nil(before_pair.material_permission)
      assert is_nil(before_pair.mounted_common_pittoning)
      assert_in_delta norm(sub(l, e)), 2 * :math.sqrt(2), 1.0e-9
      IO.inspect({chart, e, l, d, g, landmark, t, sac, gap}, label: "optical", width: 400)
      corners = Enum.map(thing.crossing.corners, pt)
      [aa, bb, _, dd] = corners
      nn = unit(cross(sub(bb, aa), sub(dd, aa)))

      for {name, record, key} <- [
            {"eye", pair.regarding, "human-bearing"},
            {"light", pair.projectioning, "main-projection"}
          ] do
        [x, y] = hd(medium["machinePiece"]["fittings"][key])
        delta = sub(y, x)
        assert norm(sub(pt.(x), record.origin)) < 1.0e-9
        assert norm(sub(vec.(unit(delta)), record.direction)) < 1.0e-9
        assert norm(sub(record.direction, side.seams.readings[name].direction)) < 1.0e-9
        assert norm(sub(record.origin, side.seams.readings[name].origin)) < 1.0e-9
        u = dot(nn, sub(aa, record.origin)) / dot(nn, record.direction)
        hit = add(record.origin, scale(record.direction, u))
        assert_in_delta record.hit.parameter, u, 1.0e-9
        assert norm(sub(hit, record.hit.point)) < 1.0e-9
        assert norm(sub(sub(hit, scale(record.direction, u)), record.origin)) < 1.0e-9

        for {edge, q0} <- Enum.zip([sub(bb, aa), sub(dd, aa)], record.hit.uv) do
          assert_in_delta dot(edge, sub(hit, aa)) / dot(edge, edge), q0, 1.0e-9
        end

        other = if chart == "A", do: rec.receiving, else: rec.issuing

        other_section =
          Enum.map(other.section, &pt.(CardRelationings.native_point(&1, other.chart)))

        aimed =
          ProjectioningManifold.incidence(
            other_section,
            record.origin,
            sub(side.incidence.center, record.origin)
          )

        assert aimed.inside
        assert_in_delta aimed.parameter, 1, 1.0e-9
        actual = ProjectioningManifold.incidence(other_section, record.origin, record.direction)
        refute actual.inside
        refute side.seams.readings[name].interface.forward_hit
        assert actual.parameter < 0 == (chart == "B" and name == "eye")

        assert norm(cross(unit(sub(side.incidence.center, record.origin)), record.direction)) >
                 0.01

        assert record.hit.inside == (name == "eye")
        assert u > norm(delta) == (name == "light")
        [x0, x1, _, x3] = other_section

        reverse =
          ProjectioningManifold.incidence(
            other_section,
            record.origin,
            scale(record.direction, -1)
          )

        assert_in_delta reverse.parameter, -actual.parameter, 1.0e-9
        assert norm(sub(reverse.point, actual.point)) < 1.0e-9

        for {edge, z0} <- Enum.zip([sub(x1, x0), sub(x3, x0)], actual.uv),
            do: assert_in_delta(dot(edge, sub(actual.point, x0)) / dot(edge, edge), z0, 1.0e-9)

        for axis <- [Computatorium.axes().up, Computatorium.axes().out] do
          assert_in_delta dot(vec.(axis), sub(pt.(y), pt.(x))), dot(axis, delta), 1.0e-9
          assert_in_delta dot(vec.(axis), sub(pt.(x), pt.(y))), -dot(axis, delta), 1.0e-9
        end

        IO.inspect(
          {chart, name, norm(delta), dot(delta, Computatorium.axes().up),
           dot(delta, Computatorium.axes().out), u, record.hit.uv, actual,
           side.seams.readings[name].interface},
          label: "reading",
          width: 600
        )
      end

      companion =
        ConjointZero.regard(
          medium,
          basis,
          NinthPerch.read(),
          %{folder: %{"id" => "personal"}},
          nil,
          chart
        ).paired_extent

      assert length(companion.stations) == 17
      assert is_nil(companion.mounted_lanterning)

      diffs =
        for st <- companion.stations do
          a = sub(st.ray_target, e)
          b = sub(st.offset_target, l)
          assert norm(sub(a, b)) < 1.0e-9
          assert norm(sub(st.offset_target, st.ray_target)) > 2.8
          norm(a) - norm(sub(st.ray_target, l))
        end

      assert Enum.all?(diffs, &(&1 < -1.18))
      IO.inspect({chart, Enum.min_max(diffs)}, label: "ranges")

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

        [_, slate | _] =
          PublicSituationMachineTurnZero.Architecture.Computatorium.native_world()["gallery"]

        center = CardRelationings.point(slate["origin"], side.chart)
        ts = dot(n, sub(center, ray.origin)) / dot(n, ray.direction)

        if key == :eye do
          assert_in_delta ts, 1.965, 1.0e-9

          assert_in_delta dot(unit(v), sub(center, add(ray.origin, scale(ray.direction, ts)))) -
                            0.75,
                          0.02,
                          1.0e-9
        else
          assert ts < 0
        end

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
      [start, tip] = reading.terminal.road_comparison
      assert_in_delta norm(sub(tip, start)), 0.01, 1.0e-9
      assert reading.terminal.reservations.over_across == 0.01
      assert length(reading.directed.regarding) == 4
      traces = reading.directed.regarding ++ reading.directed.lattice ++ reading.directed.toes

      for t <- traces do
        if t.hit, do: assert(is_number(t.inverse) and t.inverse < 1.0e-8)
      end

      IO.inspect(
        {side, Enum.map(reading.directed.regarding, & &1.position),
         Enum.frequencies_by(traces, & &1.position)},
        label: "UTC boundaries",
        width: 300
      )

      glass = AtRestGlass.traversaling_reservation(side)
      assert_in_delta norm(sub(glass.toward, glass.from)), 0.01, 1.0e-9
      assert norm(sub(glass.toward, tip)) > 3

      assert norm(
               sub(
                 tip,
                 CardRelationings.point(
                   List.last(turn["reciprocalSuccession"]["road"]["path"]),
                   side
                 )
               )
             ) <
               1.0e-9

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

  test "seated survey, directed Floor and inverse, whole Computatorium and Perch" do
    alias PublicSituationMachineTurnZero.Architecture.{
      Computatorium,
      CardRelationings,
      NeedleMixingRegarding,
      WorkshopNeedleCollar,
      CardMotor
    }

    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon
    w = Jason.decode!(File.read!("docs/architecture/inspectioning/mixing-chamber-witness.json"))
    f = w["floor"]
    trial = f["inlet_trial"]
    a = f["rim_center"]
    b = f["door_center"]
    assert norm(sub(sub(b, a), [-0.16, 0.94, 0])) < 1.0e-9
    assert_in_delta Enum.at(b, 1) - 0.30 - Enum.at(a, 1), 0.64, 1.0e-10
    frames = w["r58"]["section_frames"]
    assert Enum.map(frames, & &1["station"]) == Enum.to_list(55..88)

    length_of = fn first, last ->
      frames
      |> Enum.slice((first - 55)..(last - 55))
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [x, y] -> norm(sub(y["center"], x["center"])) end)
      |> Enum.sum()
    end

    assert_in_delta length_of.(55, 63) + length_of.(62, 88) - length_of.(62, 63),
                    w["r58"]["union"],
                    1.0e-9

    low =
      frames
      |> Enum.drop(8)
      |> Enum.flat_map(& &1["vertices"])
      |> Enum.map(&Enum.at(&1, 1))
      |> Enum.min()

    assert_in_delta low - f["ground_y"], 0.459961095, 1.0e-9
    [floor, door | _] = Computatorium.native_world()["gallery"]
    assert floor["origin"] != a and door["origin"] != b
    assert door["half_spans"] == [0.9, 0.75]
    assert_in_delta Enum.at(door["origin"], 1) - 0.75 - 1.63, 0.02, 1.0e-9
    assert_in_delta abs(List.last(door["origin"]) + 1.034), 0.001, 1.0e-9
    p = Computatorium.ninth_join()
    assert p.reciprocal == Enum.reverse(p.down_for_regarding)
    assert is_nil(p.fitted_mount)
    assert_in_delta norm(sub(p.perch, p.opening)), 1.5 * :math.sqrt(2), 1.0e-9
    assert_in_delta dot(sub(p.opening, p.perch), Computatorium.axes().out), 0, 1.0e-9
    [lo, _, hi | _] = hd(Computatorium.world_paths())
    assert sub(hi, lo) == [0, 8, 8]
    cards = CardMotor.initial()
    original = NeedleMixingRegarding.read(cards, "A")

    for chart <- ~w(A B) do
      pt = &CardRelationings.point(&1, chart)
      vec = fn v -> sub(pt.(v), pt.([0, 0, 0])) end
      d = sub(pt.(hi), pt.(lo))
      [_, _, opposite | _] = Enum.at(Computatorium.world_paths(), 1)
      body = sub(pt.(opposite), pt.(lo))
      assert_in_delta norm(body), 8 * :math.sqrt(3), 1.0e-9
      assert norm(body) < 10 * :math.sqrt(2)
      assert_in_delta dot(body, vec.(Computatorium.axes().out)), norm(d), 1.0e-9
      assert_in_delta norm(sub(body, d)), 8, 1.0e-9
      assert_in_delta dot(d, vec.(sub(p.opening, p.perch))), 0, 1.0e-9
      assert_in_delta dot(body, vec.(sub(p.opening, p.perch))), 0, 1.0e-9

      assert_in_delta norm(sub(CardRelationings.native_point(pt.(opposite), chart), opposite)),
                      0,
                      1.0e-9

      assert_in_delta dot(d, vec.(Computatorium.axes().out)), 8 * :math.sqrt(2), 1.0e-9

      assert_in_delta dot(scale(d, -1), vec.(Computatorium.axes().out)),
                      -8 * :math.sqrt(2),
                      1.0e-9

      assert_in_delta dot(d, vec.(Computatorium.axes().up)), 8, 1.0e-9
      axis = vec.([0, 0, 1])
      perch = PublicSituationMachineTurnZero.Architecture.NinthPerch.read()

      assert perch.optics.eye.through and perch.optics.aimed_light.through and
               perch.optics.reciprocal_eye.through

      refute perch.optics.upper_inherited.through or perch.optics.five_control.through

      for {x, y} <-
            Enum.zip(
              Enum.take(perch.optics.eye.hits, 2),
              Enum.reverse(perch.optics.reciprocal_eye.hits)
            ) do
        assert norm(sub(pt.(x.point), pt.(y.point))) < 1.0e-9
        assert_in_delta x.parameter + y.parameter, 1, 1.0e-9
      end

      IO.inspect({chart, pt.(perch.origin), Enum.map(perch.optics.eye.hits, & &1.parameter)},
        label: "UTC perch"
      )

      for {x, y} <- Enum.zip(trial["floor_chart_corners"], trial["door_chart_corners"]) do
        u = sub(pt.(x), pt.(a))
        v = sub(pt.(y), pt.(b))
        rot = fn z, hand -> add(scale(axis, dot(axis, z)), scale(cross(axis, z), hand)) end
        assert norm(sub(rot.(u, -1), v)) < 1.0e-9
        assert norm(sub(rot.(v, 1), u)) < 1.0e-9
        assert norm(sub(rot.(u, 1), v)) > 0.11
        assert_in_delta 0.3 - abs(dot(v, vec.([0, 1, 0]))), 0.24, 1.0e-9
      end

      n = NeedleMixingRegarding.read(cards, chart)
      assert map_size(n.medium.hips) == 2
      for {key, v} <- original.medium.hips, do: assert(pt.(v) == n.medium.hips[key])
      assert pt.(original.medium.sacral) == n.medium.sacral
      assert pt.(original.medium.seat) == n.medium.seat

      IO.inspect({chart, n.medium.sacral, n.medium.hips, n.medium.seat},
        label: "seat",
        width: 400
      )

      assert is_nil(n.origin.first_xt.mounted) and is_nil(n.origin.second_xt.mounted)
      assert is_nil(n.cushion.fitted_contact)
      c = WorkshopNeedleCollar.read(cards, chart, n)

      for {x, y} <- Enum.zip(original.stations, n.stations) do
        assert norm(sub(pt.(x.point), y.point)) < 1.0e-9
        assert norm(sub(CardRelationings.native_point(y.point, chart), x.point)) < 1.0e-9
      end

      [x, y, _, z, k] = Enum.map(n.stations, & &1.point)
      assert_in_delta (norm(sub(x, y)) - norm(sub(z, k))) / 2, 0.04, 1.0e-9
      refute n.valve.native_needle["finiteContact"]

      assert n.valve.native_lower["finiteContact"] and
               n.valve.native_upper_reverse["finiteContact"]

      assert is_nil(n.valve.installed_actuation) and is_nil(c.xt.mounted_joint)
      assert Enum.all?(c.cushion.comparisons, &(!&1.finite_contact))
      assert is_nil(c.cushion.loaded_center)
    end
  end

  test "antecedent candidate faces, hinge and seated maps without fitting" do
    alias PublicSituationMachineTurnZero.Workshop.{
      CubicalConstruction,
      JanusiteInheritance,
      RoomRibbon
    }

    alias PublicSituationMachineTurnZero.Architecture.{
      CardRelationings,
      ResponsiveApproach,
      ProjectioningManifold,
      EmbodiedRegarding,
      CardThreshold
    }

    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon
    model = CubicalConstruction.model()
    get = &CubicalConstruction.inscription(model, &1)
    assert model.actual_footings == []
    alias PublicSituationMachineTurnZero.Workshop.GeometryExploration
    refs = Map.new(GeometryExploration.references(), &{&1.id, &1.points})
    assert refs["NEXT"] == get.("footing-one-floor").points
    assert get.("inherited-HERE").points == refs["HERE"]

    assert Enum.all?(refs["seat"], fn [x, y, z] ->
             x > 0 and x < 6 and y == 1 and z < 0 and z > -6
           end)

    assert Enum.all?(refs["seat"], fn [_, _, z] -> z <= -2.6 end)

    assert MapSet.intersection(MapSet.new(refs["HERE"]), MapSet.new(refs["NEXT"])) ==
             MapSet.new([[0, 0, 0], [6, 0, 0]])

    alias PublicSituationMachineTurnZero.Architecture.Extent
    xt = Extent.geometry()["xt-course"]
    path = Extent.course()
    assert xt["upon"] == "track-standing"
    assert length(path) == 33
    assert Enum.at(path, 18) == hd(xt["bends"])["at"]

    for {x, y} <- Enum.zip(path, xt["points"]),
        do: assert(norm(sub(sub(y, x), [0, 0, 0.12])) < 1.0e-9)

    for x <- Enum.slice(path, 6..18),
        do: assert_in_delta(norm(sub(x, [-3.5, -1, 1])), 1.5, 1.0e-9)

    for [u, v] <- Enum.chunk_every(path, 2, 1, :discard), do: assert(norm(sub(u, v)) > 0)
    assert Enum.map_join(Extent.material(), & &1["glyph"]) == "JANUSITE→XT"
    assert Enum.all?(Extent.material(), &(&1["course"] == xt["id"]))
    assert Extent.spindle(0)["square"] == "center-square"
    assert model.halfway == [3, 3, 0]
    assert get.("stage-door").points == [[0, 0, 0]]
    assert get.("footing-one-ceiling").points == get.("footing-two-floor").points
    assert Enum.all?(model.footings, &(is_nil(&1.actual_entrance) and not &1.acquired))
    assert hd(model.footings).entrance_reference == model.halfway
    screens = ResponsiveApproach.source()["screens"]
    assert screens["here"] == screens["apron"] ++ [hd(screens["apron"])]
    assert is_nil(screens["mounted"])
    [base, last] = screens["hinge"]
    ax = unit(sub(last, base))
    angle = fn u, v, axis -> :math.atan2(dot(axis, cross(u, v)), dot(u, v)) end
    slope = fn name -> sub(hd(screens[name]), base) end
    tilt = angle.(slope.("down"), slope.("apron"), ax)
    assert tilt > 0

    for {x, y} <- Enum.zip(screens["down"], screens["apron"]) do
      assert norm(sub(add(base, RoomRibbon.rotate(sub(x, base), ax, tilt)), y)) < 1.0e-9
      assert norm(sub(add(base, RoomRibbon.rotate(sub(y, base), ax, -tilt)), x)) < 1.0e-9
    end

    state = ResponsiveApproach.initial()
    toggled = ResponsiveApproach.command(state, "apron", %{})
    assert toggled.apron and toggled.consoles

    assert Map.take(state, [:human_pivot, :seated_plane, :yaw, :distance]) ==
             Map.take(toggled, [:human_pivot, :seated_plane, :yaw, :distance])

    r = ProjectioningManifold.reliable()

    IO.inspect(
      {tilt * 180 / :math.pi(), r["seam"], Enum.map(~w(here monitor staging), &r[&1]["center"])},
      label: "datum",
      width: 400
    )

    for chart <- ~w(A B) do
      pt = &CardRelationings.point(&1, chart)
      undo = &CardRelationings.native_point(&1, chart)
      vec = fn v -> sub(pt.(v), pt.([0, 0, 0])) end

      for {id, y} <- [
            {"footing-one-floor", 0},
            {"footing-one-ceiling", 3},
            {"footing-two-floor", 3},
            {"footing-two-ceiling", 6}
          ] do
        f = get.(id)
        assert f.points == [[0, y, 0], [6, y, 0], [6, y, 6], [0, y, 6]]
        assert f.physical_join == :unproved and not f.acquired
        [p, q, _, s] = Enum.map(f.points, pt)
        assert norm(sub(unit(cross(sub(q, p), sub(s, p))), vec.([0, -1, 0]))) < 1.0e-9
        for x <- f.points, do: assert(norm(sub(undo.(pt.(x)), x)) < 1.0e-9)
      end

      [p, q, _, s] = Enum.map(screens["apron"], pt)
      for z <- [q, s], do: assert_in_delta(norm(sub(z, p)), 4, 1.0e-9)
      assert abs(dot(sub(q, p), sub(s, p))) < 1.0e-9
      body = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
      assert body == EmbodiedRegarding.read(toggled.human_pivot, toggled.seated_plane, nil, chart)

      for name <- ~w(here monitor staging) do
        sq = r[name]
        for {x, y} <- Enum.zip(sq["corners"], r["seam"]), do: assert(norm(sub(x, y)) < 1.0e-12)

        for x <- sq["corners"] do
          coords = CardThreshold.chart(undo.(pt.(x)), sq["center"], sq["basis"])
          assert norm(sub(CardThreshold.resolve(coords, sq["center"], sq["basis"]), x)) < 1.0e-9
        end
      end

      axis = vec.([1, 0, 0])
      inward = fn key -> vec.(Enum.at(r[key]["basis"], 1)) end
      assert_in_delta angle.(inward.("here"), inward.("monitor"), axis), -:math.pi() / 2, 1.0e-9

      assert_in_delta norm(sub(pt.(r["here"]["center"]), pt.(r["monitor"]["center"]))),
                      2 * :math.sqrt(2),
                      1.0e-9

      refute pt.(r["monitor"]["center"]) == body["eye"]["origin"]
    end

    flat = CubicalConstruction.new()

    assert CubicalConstruction.project([[0, 0, 0]], flat) ==
             CubicalConstruction.project([[0, 0, 6]], flat)

    j = JanusiteInheritance.model(JanusiteInheritance.new())
    assert j.source_line.points == j.cob_course.points
    assert j.id == model.inherited_janusite.id
    assert length(j.guide_rail) == 17

    for {rail, source} <- Enum.zip(j.guide_rail, j.source_line.points),
        do: assert_in_delta(norm(sub(rail, source)), 0.75, 1.0e-9)

    for [u, v] <- Enum.chunk_every(j.road.cells, 2, 1, :discard),
        do: assert(Enum.take(u.vertices, -4) == Enum.take(v.vertices, 4))

    assert is_nil(j.inheritance.actual_landing)
    assert model.inherited_janusite.head_pinning == :not_appointed

    IO.inspect(
      {j.id, hd(j.guide_rail), List.last(j.guide_rail), j.road.length,
       Enum.map(j.letters, &{&1.letter, &1.address})},
      label: "guide",
      width: 400
    )
  end
end
