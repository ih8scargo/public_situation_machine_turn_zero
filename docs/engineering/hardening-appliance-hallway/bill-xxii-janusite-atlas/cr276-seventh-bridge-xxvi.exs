defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR276Witness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestConjoint,
    AtRestGaugeStationing,
    AtRestGlass,
    AtRestInscriptioning,
    AtRestScene,
    AtRestStorybooking,
    AtRestTableGauge,
    BoundedStageOne,
    CagingPassage,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    FurnishingSurface,
    HelicalNext,
    NeedleMixingRegarding,
    ProjectioningManifold,
    ResponsiveApproach,
    SeventhReference,
    StandingLandinging,
    TheatreStanding,
    TraversalingPurchase,
    UpstandingRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9
  @comparison %{
    registration: "accepted-hailing-comparison",
    screen: "retained-screen-comparison",
    term: "recorded-term-comparison",
    road: "recorded-road-comparison",
    selected_section: %{authored_extent: [3, 10]}
  }

  setup_all do
    cards = CardMotor.initial()
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})

    context =
      BoundedStageOne.context(
        String.duplicate("0", 40),
        scene.geometry_revision,
        "test",
        %{turn: 0},
        cards
      )

    helical = HelicalNext.reference()
    groundward = %{folder: nil, file: nil, acquired_file: nil}

    charts =
      Map.new(~w(A B), fn chart ->
        {chart, AtRestConjoint.read(cards, sources, chart, groundward, helical, context)}
      end)

    %{cards: cards, charts: charts, helical: helical}
  end

  test "the held Hip THREE and fixed W return while an unelected repeated pitch refuses", %{
    cards: cards,
    charts: charts
  } do
    [_, inclined_v, inclined_n] = CardThreshold.source()["here"]["basis"]
    [_, flat_v, flat_n] = ProjectioningManifold.reliable()["here"]["basis"]
    %{"axis" => upper, "step" => degrees} = CardRelationings.continuing()["pivot"]["upper"]

    for chart <- ~w(A B) do
      akimbo = charts[chart].tupleship.akimbo
      [xt, sacrum, yt] = akimbo.body.points
      up = akimbo.seam.axes.up
      reference = akimbo.seam.bar_course
      assert akimbo.body.order == ~w(L S R)
      assert_delta(akimbo.body.area, 0.02042708067737528)
      assert_close(sacrum, signed([3, 1.10, -3.175], chart))
      assert_close(akimbo.seam.seat, signed([3, 1, -3], chart))
      assert_close(akimbo.seam.w, signed([3, 2.4, -1], chart))
      assert akimbo.seam.w_seam == Enum.map([[1, 2.4, -1], [5, 2.4, -1]], &signed(&1, chart))
      assert_delta(dot(sub(hd(akimbo.seam.w_seam), hd(akimbo.seam.working_waistband)), up), 1.30)

      assert {reference.push.station, reference.push.lock, reference.pull.station,
              reference.pull.lock} == {1, "from", -1, "toward"}

      assert reference.push.residual < @epsilon and reference.pull.residual < @epsilon
      assert reference.exchanged_end_residual > @epsilon
      refute akimbo.body.installed_pose
      refute akimbo.seam.hip_offices.coupled_bar_purchase
      refute akimbo.seam.registry.mounted_stitch
      [u, v, n] = akimbo.body.basis
      assert_delta(dot(cross(u, v), n), 1)
      hip_delta = sub(yt, xt)
      assert_delta(dot(hip_delta, up), 0)
      assert_delta(dot(hip_delta, vector(inclined_v, chart)), 0.052168564059)
      assert_delta(dot(hip_delta, vector(inclined_n, chart)), 0.031181210702)
      assert_delta(dot(hip_delta, vector(flat_v, chart)), -0.060776862183)
      assert_delta(dot(hip_delta, vector(flat_n, chart)), 0)

      for angle <- [-degrees, degrees] do
        pitch = fn point ->
          add(
            sacrum,
            RoomRibbon.rotate(sub(point, sacrum), vector(upper, chart), angle * :math.pi() / 180)
          )
        end

        pitched = [new_xt, new_yt] = Enum.map([xt, yt], pitch)
        assert_delta(dot(sub(new_yt, new_xt), up), -angle / degrees * 0.042975731389)
        assert_close(pitch.(sacrum), sacrum)
        repeat = Enum.zip_with(pitched, Enum.map(pitched, pitch), &norm(sub(&1, &2)))
        assert_delta(Enum.max(repeat), 0.106653113186)

        if angle < 0 do
          assert_delta(Enum.at(CardRelationings.native_point(new_xt, chart), 1), 1.194271637228)
          assert_delta(Enum.at(CardRelationings.native_point(new_yt, chart), 1), 1.237247368617)
        end
      end
    end

    [archived | _] = TraversalingPurchase.comparison_courses()
    [first, second] = archived["turns"]
    assert second["precedingOrigin"] == first["origin"]
    assert second["precedingBasis"] == first["basis"]
    assert {:ok, replay} = AtRestStorybooking.replay(second)
    assert {:ok, ^replay} = AtRestStorybooking.replay(second)
    assert length(replay["carried"]) == 4
    assert replay["inverse"] < @epsilon
    assert :unavailable = AtRestStorybooking.replay(put_in(second, ["regarding", "cross"], 45))

    assert :unavailable =
             AtRestStorybooking.replay(
               put_in(second, ["deformation", "carried"], Enum.reverse(replay["carried"]))
             )

    refute TheatreStanding.current_turn(cards)
  end

  test "axial offices, Needle and Table maintain distinct support bounds and Computer readings",
       %{cards: cards, charts: charts} do
    for chart <- ~w(A B) do
      gauge = AtRestGaugeStationing.read(chart, @comparison)
      wall = gauge.axial.wall
      assert_delta(wall.axial_gap, 1.46)
      assert_delta(gauge.axial.above_pan, 1.30)

      assert Enum.map(gauge.axial.landing.intervals, &Float.round(&1.extent, 2)) == [
               0.06,
               0.04,
               0.06
             ]

      assert wall.axle_intersections == []
      assert length(wall.straight_trial.occupied_hits) == 1

      assert_close(CardRelationings.native_point(wall.straight_trial.endpoint, chart), [
        3,
        0.90,
        -3
      ])

      assert_delta(wall.bore.side_clearance, 0.04)
      refute wall.developed_same_source
      refute gauge.station_arrival
      refute gauge.stationings.station_binding
      assert_delta(gauge.monitor_entry.signed_gap, 0.005)
      assert_delta(gauge.monitor_entry.opaque_overlap, 0.020)
      refute gauge.monitor_entry.fitted_entry

      partition = ClaspedSections.valve_partition(ClaspedSections.valve(), [0, 0.04])
      assert partition.source == ["/route/ribbon/15", "/route/ribbon/16"]

      for {cut, distance} <- Enum.zip(partition.cuts, [0.08, 0.12]) do
        assert_delta(cut.forward, distance / 0.27)
        assert_delta(cut.returning, 1 - cut.forward)
      end

      assert gauge.axial.landing.boundary["nativeStation24"]["occupiedPassageAvailable"] == false

      mixing = NeedleMixingRegarding.read(cards, chart)
      [low, high] = mixing.cushion.shaft_vertical_overlap_native
      assert_delta(low, 1.2)
      assert_delta(high, 1.28)
      assert_delta(mixing.cushion.plan_separation, 1.3104197800704935)
      assert_delta(mixing.cushion.prepared_pan_interface_area, 0.4624)
      refute mixing.cushion.fitted_contact
      refute mixing.cushion.fitted_support
      refute mixing.valve.installed_actuation
      table = ClaspedSections.table(chart)
      assert_close(table.center, signed([6, 3, -2], chart))
      assert_delta(table.top - table.underside, 0.04)
      assert AtRestTableGauge.table().finished_table == [6, 3.02, -2]
      computers = charts[chart].tupleship.stage_plate.computers
      refute computers.real_real.point
      assert computers.real_pretend.point.signed != computers.pretend_pretend.point.signed
      glass = AtRestGlass.engagingmenting(cards, chart)
      assert glass.current.eye.origin != glass.current.light.origin
      refute glass.mounted_e3_transform
      refute glass.mounted_independent_receiver
    end
  end

  test "distinct THREE/FOUR retain the same SEVENTH remainder while the mounted common point is absent",
       %{cards: cards} do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    path = Enum.map(proposal["wedgings"], & &1["center"])
    readings = SeventhReference.registered_zero(cards)
    assert readings["A"].zero.qualified and readings["B"].zero.qualified

    refute SeventhReference.ordered_zero(0, Enum.reverse(readings["A"].bar.points), path).qualified

    for chart <- ~w(A B) do
      for station <- [-5, 0, 5] do
        approach = cards |> get_in(["native", chart]) |> ResponsiveApproach.restore()

        approach =
          approach
          |> ResponsiveApproach.command("bar-regarding", %{"station" => to_string(station)})
          |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
          |> Map.put(:seventh_reference, true)

        report = StandingLandinging.read(cards, approach, proposal, chart).seventh_reference
        assert_delta(report["bar"]["degrees"], station * 9)
        assert report["bar"]["returning"] == Enum.reverse(report["bar"]["approaching"])
        assert_delta(report["three"]["carrier"]["width"], 0.12)
        assert_delta(report["four"]["carrier"]["width"], 0.36)

        for joint <- ~w(sixth seventh commonPoint), do: assert(is_nil(report["seams"][joint]))

        refute report["receivingPan"]["mountedDatum"]
      end
    end

    half = AnchoredProjectioning.lettering_chart(path, 0.5)
    law = half["seven"]
    assert_delta(law["four"]["developed"], 1.825054052722123)
    assert_delta(law["three"]["reliable"], 1.6860901518009055)
    assert_delta(law["available"], 0.13896390092121758)
    assert_delta(law["particular"], 0.06948195046060879)
    assert_delta(law["remaining"], law["particular"])
    assert_delta(law["three"]["projected"], law["four"]["return"])
    assert_delta(half["presented"], law["four"]["return"])
    offset = AnchoredProjectioning.lettering_variance(path, law["four"]["developed"], half)
    refute offset["coincident"]
    assert_delta(offset["roadAddress"], 0.6000030473033442)
    assert_close(offset["currentA"], offset["returnedA"])
    assert_close(offset["deltaB"], vector(offset["deltaA"], "B"))

    assert_delta(
      AnchoredProjectioning.variance(law["four"]["developed"], law["three"]["reliable"], 1)[
        "remaining"
      ],
      0
    )
  end

  test "ordered prepared Cage Toe faces, separable Bridge and helix phases return without a mounted joint",
       %{cards: cards, helical: helical} do
    cages_a = AtRestInscriptioning.cages(helical.roundabout, "A")
    cages_b = AtRestInscriptioning.cages(helical.roundabout, "B")

    assert Enum.map(cages_a, & &1["id"]) ==
             ~w(inscription-letter-17 inscription-letter-18 inscription-letter-19)

    assert Enum.map(cages_a, & &1["letter"]) == ~w(O N M)

    for {a, b} <- Enum.zip(cages_a, cages_b) do
      assert a.carrier == b.carrier
      assert a["interval"] == b["interval"]
      [leading, trailing | sides] = a.face_registration.faces
      assert length(sides) == 16 and Enum.all?(sides, &Map.has_key?(&1, :refusal))

      for {from, toward} <- Enum.zip([leading, trailing], Enum.take(b.face_registration.faces, 2)) do
        assert from.id == toward.id
        assert from.inverse_residual < @epsilon and toward.inverse_residual < @epsilon

        for {native, inverse} <- Enum.zip(from.ordered_four, toward.native_return),
            do: assert_close(native, inverse)

        assert_close(vector(from.normal, "B"), toward.normal)

        for face <- [from, toward] do
          span = scale(face.normal, 0.40)
          origin = sub(face.center, scale(span, 0.50))
          hit = ProjectioningManifold.finite_incidence(face.ordered_four, origin, span)

          returned =
            ProjectioningManifold.finite_incidence(
              face.ordered_four,
              add(origin, span),
              scale(span, -1)
            )

          [first, second | _] = face.ordered_four
          outside = add(origin, sub(second, first))
          miss = ProjectioningManifold.finite_incidence(face.ordered_four, outside, span)
          assert hit.inside and returned.inside
          assert_delta(hit.parameter, 0.50)
          assert_delta(returned.parameter, 0.50)
          assert_delta(hit.signed, 0.40)
          assert_delta(returned.signed, -0.40)
          assert_close(hit.point, returned.point)
          refute miss.inside
        end
      end

      for office <- [:leading, :trailing] do
        toe_a = Map.fetch!(a.face_registration.toes, office)
        toe_b = Map.fetch!(b.face_registration.toes, office)
        assert toe_a.face == toe_b.face
        assert_close(signed(toe_a.point, "B"), toe_b.point)
      end

      report({a["id"], a["interval"], a.face_registration.toes})
    end

    assert Enum.at(cages_a, 1).face_registration.following == List.last(cages_a)["id"]

    for [predecessor, successor] <- Enum.chunk_every(cages_a, 2, 1, :discard) do
      assert List.last(predecessor["interval"]) == hd(successor["interval"])

      separation =
        norm(
          sub(
            successor.face_registration.toes.leading.point,
            predecessor.face_registration.toes.trailing.point
          )
        )

      assert separation > @epsilon
      report({:prepared_toe_separation, predecessor["id"], successor["id"], separation})
    end

    refute CagingPassage.read(cards, "A").authored

    a = HelicalNext.regarding(helical, "A")
    b = HelicalNext.regarding(helical, "B")
    assert a.courses.spatial.count == 145
    assert Enum.map(a.stations, & &1.index) == Enum.to_list(0..16)
    assert Enum.map(Enum.take(a.stations, 9), & &1.degrees) == Enum.to_list(0..360//45)
    assert_close(a.station_step.up, [0, 0.125, 0])
    assert_close(b.station_step.up, [0, 0, -0.125])
    assert_close(sub(Enum.at(a.stations, 8).point.a, hd(a.stations).point.a), [0, 1, 0])

    for {native, reciprocal} <- Enum.zip(a.stations, b.stations),
        do: assert_close(native.point.a, reciprocal.point.inverse)

    refute a.gauge_station_binding
    refute a.mounted_wheel
    refute a.opening.mounted_boundary
    bridge = ClaspedSections.course("A")
    assert bridge.bridge_supported
    assert_delta(bridge.bridge_receiver_difference, 0.10)

    report(
      {:helix, a.courses.spatial.developed, a.courses.spatial.winding_developed,
       length(bridge.bridge)}
    )
  end

  defp signed(point, chart), do: CardRelationings.point(point, chart)
  defp vector(direction, chart), do: ClaspedSections.vector(direction, chart)
  defp assert_close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
  defp assert_delta(a, b), do: assert_in_delta(a, b, @epsilon)

  defp report(value) do
    if System.get_env("PSM_CR276_REPORT") == "1", do: IO.inspect(value, label: "CR-276")
  end
end

defmodule PublicSituationMachineTurnZero.Grounding.BillXXVICR276InvitationWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  @purpose "situation-pathway"
  @venue "Example Public Garden"
  @undertaking "Synthetic adult dahlia discussion and garden visit at Example Public Garden."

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

  test "an elected adult-interest Hailing offers public-venue text privately to the chosen adult" do
    from = adult("cr276-offering-adult")
    recipient = adult("cr276-receiving-adult")
    unrelated = adult("cr276-unrelated-adult")
    save_line(from.token, @undertaking)
    request = %{"pupil" => recipient.name, "purpose" => @purpose}
    before = read(recipient.token)

    assert {:ok, %{conditioning: preview, prepared: prepared}} =
             pathway(from.token, "preview", request)

    assert preview.audience == recipient.name
    assert preview.derivative["text"] == @undertaking
    assert preview.source["id"] == "garden-notes"
    assert read(recipient.token) == before

    assert {:error, :unauthorized_pathway} =
             pathway(from.token, "preview", %{request | "purpose" => "geographical-proximity"})

    assert {:ok, %{invitation: withdrawn}} =
             pathway(from.token, "offer", Map.put(request, "prepared", prepared))

    assert {:ok, %{revoked: true}} = pathway(from.token, "revoke", %{"invitation" => withdrawn})

    assert {:error, :unauthorized_pathway} =
             pathway(recipient.token, "regard", %{"invitation" => withdrawn})

    assert {:ok, %{conditioning: current, prepared: next}} =
             pathway(from.token, "preview", request)

    assert {:ok, %{invitation: invitation}} =
             pathway(from.token, "offer", Map.put(request, "prepared", next))

    controls = %{"invitation" => invitation}

    for _ <- 1..2 do
      assert {:error, :unauthorized_pathway} = pathway(unrelated.token, "regard", controls)
      assert {:ok, %{hailing: hailing}} = pathway(recipient.token, "regard", controls)
      assert hailing.term == current.term
      assert hailing.state == "Available private Hailing"
      refute Map.has_key?(hailing, :derivative)
    end

    assert read(recipient.token) == before
    assert {:ok, %{receipts: []}} = pathway(recipient.token, "read", %{})
    assert {:ok, %{received: derivative}} = pathway(recipient.token, "receive", controls)
    assert derivative == current.derivative
    assert String.contains?(derivative["text"], @venue)
    refute Map.has_key?(derivative, "location")
    refute Map.has_key?(derivative, "proximity")
    assert read(recipient.token)["cardMotor"] == before["cardMotor"]
    assert {:error, :unauthorized_pathway} = pathway(recipient.token, "receive", controls)
    assert {:error, :unauthorized_pathway} = pathway(unrelated.token, "receive", controls)
  end

  defp adult(role) do
    owner = Ecto.UUID.generate()
    name = role <> "-" <> String.slice(owner, 0, 8)
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    assert {:ok, prospect} =
             InauguralComingAboard.prospect(
               door,
               pocket["key"],
               [0, 0],
               ResponsiveApproach.initial()
             )

    assert {:ok, _} = card_event(owner, "inaugural_seat", %{})
    assert {:ok, _} = card_event(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = card_event(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = card_event(owner, "inaugural_confirm", %{"lock" => prospect})

    assert {:ok, token} =
             CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    %{name: name, token: token}
  end

  defp save_line(token, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             card_event(token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    for locality <- ~w(one two) do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               Grounding.rooming_operation(token, :ft, "personal", nil, %{
                 "action" => "save",
                 "frame" => current["frame"]["identity"],
                 "expected" => current["revision"],
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end
  end

  defp pathway(token, action, fields) do
    state = read(token)
    guard = [state["scope"], state["revision"], get_in(state, ["cardMotor", "sequence"])]
    Grounding.situation_pathway(token, "personal", guard, action, fields)
  end

  defp read(token) do
    assert {:ok, state} = Grounding.read(token)
    state
  end

  defp card_event(token, action, fields),
    do: Grounding.card_event(token, :ft, action, fields, CardMotor.initial())
end
