defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR281ReferencesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestBilateralPurchasing,
    AtRestCenterThrough,
    AtRestIncidencePlate,
    AtRestNeedlePurchases,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    NinthPerch,
    ProjectioningManifold,
    TransverseCircuit,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{AlongsideStaging, RoomRibbon}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @eps 1.0e-9
  @preview_target [5.498361316135508, 1.63, -0.9558861958891294]

  test "the two original bodily frame offices and two finite apertures preserve their separate returns" do
    m = TraversalingPurchase.medium()
    [near, far] = NinthPerch.read().aperture
    r23 = AlongsideStaging.aperture()
    assert r23.center == [3, 3, 0] and r23.radius == 0.4
    assert r23.physical_passage == :unproved
    refute r23.center == center(near)
    refute center(near) == center(far)
    assert_in_delta norm(sub(hd(far), hd(near))), 0.12, @eps

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)

      body = %{
        seat: sign.(m["seat"]),
        hip_three: Enum.map([m["hips"]["left"], m["sacral"], m["hips"]["right"]], sign)
      }

      read = AtRestBilateralPurchasing.read(%{body: body}, @preview_target, chart)
      b = read.un_vanishing
      assert b.seat == body.seat and b.hip_three == body.hip_three
      assert b.within.source =~ "c-voice" and b.across.source =~ "c-cage"
      refute b.within.frame.origin == b.across.frame.origin
      assert b.outward_residual < @eps and b.reciprocal_residual < @eps
      assert b.bodily_origin == nil and b.mounted_transfer == nil
      Enum.zip_with(b.within.toward, b.across.points, &close/2)
      Enum.zip(b.within.points, b.across.toward) |> Enum.each(fn {p, q} -> close(p, q) end)

      for office <- [b.within, b.across] do
        [u, v, n] = office.frame.basis
        assert_in_delta dot(cross(u, v), n), 1, @eps
      end

      refute read.rays.regarding.from == read.rays.projectioning.from
      assert read.rays.regarding.toward == read.rays.projectioning.toward
      assert read.oag.accepted_harbor == nil

      a = Enum.map(near, sign)
      z = Enum.map(far, sign)
      from = sign.(sub(center(near), [0, 0, 0.1]))
      toward = sign.(add(center(far), [0, 0, 0.1]))

      hits =
        for face <- [a, z],
            do: ProjectioningManifold.finite_incidence(face, from, sub(toward, from))

      inverses =
        for face <- [z, a],
            do: ProjectioningManifold.finite_incidence(face, toward, sub(from, toward))

      [first, last] = hits
      assert first.inside and last.inside and first.parameter < last.parameter
      assert_in_delta first.parameter, 0.3125, @eps
      assert_in_delta last.parameter, 0.6875, @eps

      for {hit, returned} <- Enum.zip(hits, Enum.reverse(inverses)) do
        close(hit.point, returned.point)
        close(hit.uv, returned.uv)
        assert_in_delta hit.parameter + returned.parameter, 1, @eps
      end

      refute ProjectioningManifold.finite_incidence(a, from, [1, 0, 0])
      outside = sign.(add(sub(center(near), [0, 0, 0.1]), [2, 0, 0]))

      assert %{inside: false} =
               ProjectioningManifold.finite_incidence(a, outside, sub(toward, from))

      [p, q, r, t] = a
      refute ProjectioningManifold.finite_incidence([p, r, q, t], from, sub(toward, from))
      plate = AtRestIncidencePlate.read(CardMotor.initial(), chart)
      assert plate.material_incidence == nil and plate.real.measured_support == nil
      refute plate.real.near.native_depth == plate.real.far.native_depth

      forward = Enum.find(TransverseCircuit.ordinary(chart, "forward").legs, &(&1.id == "tunnel"))
      reverse = Enum.find(TransverseCircuit.ordinary(chart, "reverse").legs, &(&1.id == "tunnel"))
      assert forward.source == reverse.source
    end
  end

  test "structural ONE, round Table references and the oriented .10 fold keep separate extents" do
    t = Computatorium.registration().optics.structural_table
    assert t == [6, 3, -2]
    assert Computatorium.measures().cob_up == 1
    assert Computatorium.measures().cob_ahead == 0.5
    marks = Computatorium.table_support_marks()
    assert length(marks) == 4 and length(Enum.uniq(marks)) == 4

    for [x, y, z] <- marks do
      assert_in_delta y, 2.98, @eps
      assert_in_delta abs(x - 6), 1.5 / :math.sqrt(2), @eps
      assert_in_delta abs(z + 2), 1.5 / :math.sqrt(2), @eps
      assert_in_delta norm([x - 6, z + 2, 0]), 1.5, @eps
    end

    fold = [t, add(t, [0, 0, 0.1]), add(t, [0, 0.1, 0.1])]
    [start, mid, stop] = fold
    assert_in_delta norm(sub(mid, start)) + norm(sub(stop, mid)), 0.20, @eps
    assert_in_delta norm(sub(stop, start)), 0.1414213562373095, @eps
    assert norm(sub(stop, start)) < 0.20
    assert_in_delta norm(sub([6.2, 3, -2], t)), 0.20, @eps

    for chart <- ~w(A B) do
      [a, b, c] = Enum.map(fold, &CardRelationings.point(&1, chart))
      close(sub(b, a), ClaspedSections.vector([0, 0, 0.1], chart))
      close(sub(c, b), ClaspedSections.vector([0, 0.1, 0], chart))
      close(add(add(c, sub(b, c)), sub(a, b)), a)
      view = AtRestCenterThrough.fifth_endpoint_comparison(chart)
      assert view.extent == 0.01
      refute view.rotated == view.unrotated
      close(add(view.rotated, view.reciprocal), view.unrotated)
      pair = AtRestNeedlePurchases.profile(CardMotor.initial(), chart)
      assert_in_delta pair.separation, 0.02, @eps
      assert pair.actual_purchases == nil
      assert length(pair.finite_pair.contacts) == 2
    end
  end

  test "3.21 sampled and 3.22 analytic carry different method and the same ordered quarter source" do
    a = CardThreshold.quarter_comparison("A")
    b = CardThreshold.quarter_comparison("B")
    assert a.revision == b.revision and a.source == b.source
    assert a.order == [:p, :w, :n]
    assert a.return == a.toward and a.reciprocal == Enum.reverse(a.toward)
    assert b.return == b.toward and b.reciprocal == Enum.reverse(b.toward)
    assert Enum.map(a.toward, &CardRelationings.point(&1, "B")) == b.toward
    assert Enum.all?(a.quarters, &(&1.appointed_tangent_degrees == 45))
    sampled = Enum.sum(Enum.map(a.quarters, & &1.sampled))
    assert_in_delta sampled, 3.214843828457425, @eps
    assert_in_delta a.analytic_developed, 3.2151666176302363, @eps
    assert_in_delta a.analytic_developed - sampled, 0.000322789172811, @eps
    assert Float.round(sampled, 2) == 3.21
    assert Float.round(a.analytic_developed, 2) == 3.22
    assert_in_delta a.direct_chord, 2.66085630014099, @eps
    assert_in_delta a.historical_half.remaining, 0.31416740417640465, @eps
    assert_in_delta a.sum_local_excess, 0.32049965261407887, @eps
    assert_in_delta a.developed_minus_direct_chord, 0.5543103174892463, @eps

    for f <- [nil, 0, 0.125, 1] do
      row = AnchoredProjectioning.variance(sampled, a.direct_chord, f)
      assert row["humanFraction"] == f
      assert_in_delta row["three"]["projected"], row["four"]["return"], @eps
    end

    assert a.effect == :none and b.effect == :none
  end

  test "source-bound yaw varies signed Hip projection with an unchanged Seat and no new world height" do
    [zero, left, right] =
      Enum.map([0, -15, 15], &EmbodiedRegarding.read(&1, "monitorPlane", nil, "A"))

    a_axis = zero["axis"]
    pivot = zero["sacral"]
    assert a_axis == [0, -1, 0]
    v = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "constitutional:HERE"))["v"]

    for candidate <- [zero, left, right] do
      angle = candidate["degrees"] * :math.pi() / 180
      assert candidate["seat"] == zero["seat"] and candidate["sacral"] == pivot
      signed = EmbodiedRegarding.read(candidate["degrees"], "monitorPlane", nil, "B")
      assert signed["axis"] == ClaspedSections.vector(a_axis, "B")

      for side <- ~w(left right) do
        actual = candidate["hips"][side]
        original = zero["hips"][side]
        assert_in_delta Enum.at(actual, 1), Enum.at(original, 1), @eps
        close(CardRelationings.native_point(signed["hips"][side], "B"), actual)
        close(add(pivot, RoomRibbon.rotate(sub(actual, pivot), a_axis, -angle)), original)
      end

      difference = sub(candidate["hips"]["right"], candidate["hips"]["left"])
      reciprocal = sub(candidate["hips"]["left"], candidate["hips"]["right"])
      assert_in_delta dot(difference, v), -dot(reciprocal, v), @eps
      assert_in_delta Enum.at(difference, 1), 0, @eps

      assert_in_delta dot(
                        ClaspedSections.vector(difference, "B"),
                        ClaspedSections.vector(v, "B")
                      ),
                      dot(difference, v),
                      @eps
    end

    values = Enum.map([zero, left, right], &dot(sub(&1["hips"]["right"], &1["hips"]["left"]), v))
    assert length(Enum.uniq(values)) == 3
    assert_in_delta hd(values), 0.052168564059330916, @eps
  end

  defp center(corners), do: scale(Enum.reduce(corners, &add/2), 0.25)
  defp close(a, b), do: assert(norm(sub(a, b)) < @eps)
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR281OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBoundedFurnishing,
    AtRestFivePocketing,
    AtRestReceivingCourse,
    AtRestRestep,
    AtRestScene,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    HeadTailRegistration,
    ResoundingReadiness,
    SameMaterialSource,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, scale: 2, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @database "psm_thirtieth_restep_cr281_xxvi"
  @executable "1ab4945936915dc7738bb5e6eee1de720ede0245"
  @fixture "test/browser/cr222_staged_harbor_fixture.exs"
  @epsilon 1.0e-9

  setup %{tmp_dir: cabinet} do
    assert Repo.config()[:database] == @database
    File.chmod!(cabinet, 0o700)
    file = Path.join(cabinet, "paired-harbor.json")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => @database,
      "PSM_DEV_DATABASE" => @database,
      "PSM_CR222_FIXTURE_FILE" => file
    }

    held_env = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    held_app = Map.new([:dev_routes, :private_machine], &{&1, Application.fetch_env(@app, &1)})

    on_exit(fn ->
      for {key, value} <- held_env do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      for {key, value} <- held_app do
        case value do
          {:ok, setting} -> Application.put_env(@app, key, setting)
          :error -> Application.delete_env(@app, key)
        end
      end
    end)

    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)
    ordinary = [database: @database, synthetic_restep: false, constitutional_succession: true]
    source = File.read!(@fixture)
    old_db = ~s|"psm_thirtieth_restep_cr222" = database = Repo.config()[:database]|
    assert String.contains?(source, old_db)

    seed =
      String.replace(
        source,
        old_db,
        inspect(@database) <> " = database = Repo.config()[:database]"
      )

    try do
      Application.put_env(@app, :private_machine, Keyword.put(ordinary, :synthetic_restep, true))
      Code.eval_string(seed, [], file: @fixture)
    after
      Application.put_env(@app, :private_machine, ordinary)
    end

    refute AtRestRestep.synthetic?()
    %{pairs: file |> File.read!() |> Jason.decode!()}
  end

  test "both authenticated owner pairs retain their own Head and Tail, B58 and the exact ordinary FOUR",
       %{conn: conn, pairs: pairs} do
    assert Enum.map(pairs, & &1["chart"]) == ~w(B A)

    for pair <- pairs do
      start = pair["chart"]
      owner = auth(pair["pupil"])
      supplier = auth(pair["teacher"])
      foreign = auth(pair["foreign"])
      inv = %{"invitation" => pair["invitation"]}
      assert {:ok, %{guard: guard}} = exchange(owner, "metadata", inv)

      assert {:ok, %{receipt: hailing}} =
               exchange(
                 owner,
                 "respond",
                 Map.merge(inv, %{"answer" => "receive-hailing", "guard" => guard})
               )

      assert %{bearing: %{degrees: bearing}} =
               Grounding.here_engaging(owner, @holding, expected(owner), start)

      assert {:ok, _} =
               apply(CR058HarborFixture, :event, [
                 owner,
                 "ordinary_square",
                 %{"index" => 3, "bearing" => bearing}
               ])

      initial = request(inv, hailing, start)
      assert {:ok, %{stage: _}} = exchange(owner, "stage-center", initial)
      assert {:ok, %{ordinary_five: elected}} = center(owner, "elect-five", initial)
      assert {:error, :unauthorized_pathway} = center(foreign, "read-five", initial)
      assert {:error, :unauthorized_pathway} = center(supplier, "read-five", initial)
      saved = Grounding.diorama_standing(owner).cards
      source_cards = Grounding.diorama_standing(supplier).cards
      assert %{marks: marks, turn: turn} = SameMaterialSource.read(source_cards)
      assert turn["index"] == 1 and turn["ship"] == @holding
      proposal = FurnishingSurface.ordinary_proposal(saved)
      road = FurnishingSurface.road_registration(proposal)
      registered = HeadTailRegistration.read(proposal, road, nil)
      assert registered["acquisition"] == "prospective"
      expected_head_axis = [0.4708931476855, 0.4367145797183, 0.7665115911219]
      close(hd(registered["head"]["frame"]["basis"]), expected_head_axis)
      sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
      tables = AtRestBoundedFurnishing.read("tables", saved, sources, nil).course
      assert tables.supports == Computatorium.table_support_marks()
      assert tables.mounted_support == nil and length(tables.table["corners"]) == 4
      refute tables.table["corners"] == tables.supports
      cob = Computatorium.ordinary_road_measures(road).cob
      assert cob.rise == [[6, 3, -2], [6, 4, -2]]
      [from, toward] = cob.prospective
      assert_in_delta norm(sub(toward, from)), 0.5, @epsilon

      for chart <- [start, opposite(start)] do
        renewed = auth(pair["pupil"])
        input = request(inv, hailing, chart)
        assert {:ok, %{stage: stage}} = center(renewed, "read-center", input)
        assert {:ok, %{ordinary_five: five}} = center(renewed, "read-five", input)
        assert five.receipt == elected.receipt and five.screen == elected.screen
        assert stage.path.selected_section.authored_extent == [3, 10]
        assert stage.path.road == get_in(turn, ["reciprocalSuccession", "road", "registration"])
        assert List.last(stage.seventh_bridge.caging.selected_adjacencies) == [9, 10]

        assert Enum.map(Enum.slice(marks, 2, 8), & &1["address"]) ==
                 stage.seventh_bridge.caging.selected_addresses

        r = stage.station_registration
        assert r.scope.local_term == proposal["draftDigest"]
        assert r.head_tail.tf_prepared.road == road["registration"]
        strings = HeadTailRegistration.interim_strings(registered, chart)

        assert Map.take(r.head_tail.tf_prepared, [
                 :term,
                 :road,
                 :interim_head,
                 :interim_interim_tail
               ]) ==
                 Map.delete(strings, :chart)

        own_tail = r.head_tail.tf_prepared.interim_interim_tail
        assert length(own_tail.point) == 3 and own_tail.confirmation == nil
        assert r.head_tail.tf_prepared.interim_head.source == registered["head"]["source"]
        assert r.head_tail.tf_acquired_tail == nil and r.material_point == nil
        assert r.w_m.ft.office == "W FROM HERE"
        assert r.w_m.tf.office == "M FROM approaching Standing"
        assert r.w_m.mounted_strokes == nil
        assert r.bodies.hip.neutral_up_difference == 0
        assert_in_delta r.bodies.hip.constitutional_v_difference, 0.052168564059330916, @epsilon

        assert_in_delta r.bodies.hip.constitutional_normal_difference,
                        0.031181210702128828,
                        @epsilon

        close(r.bodies.hip.signed_up, ClaspedSections.vector([0, 1, 0], chart))

        assert %{applied: false, signed_intermediate_handoff: nil, supported_cup: nil} =
                 ResoundingReadiness.twist(saved)

        verify_twist(stage, five, r, chart)
        verify_ordinary_hooks(conn, renewed, pair["pupil"], input, stage, five)

        assert {:ok, %{stage: after_read}} = center(renewed, "read-center", input)

        assert after_read.station_registration.head_tail.tf_prepared.interim_interim_tail ==
                 own_tail

        assert after_read.station_registration.station_24.seat == r.station_24.seat
        assert Grounding.diorama_standing(renewed).cards == saved
        assert TheatreStanding.current_turn(saved) == nil
      end

      assert {:ok, %{withdrawn: true}} =
               exchange(supplier, "withdraw", %{"outgoing" => pair["outgoing"]})

      assert {:error, :unauthorized_pathway} = center(auth(pair["pupil"]), "read-five", initial)
    end
  end

  defp verify_twist(stage, five, registration, chart) do
    seat = registration.station_24.seat
    occasion = registration.scope.seat_occasion

    preview = %{
      status: :preview,
      binding: registration.scope.reference,
      comparison: %{choice: "center"},
      seat: %{point: seat, occasion: occasion},
      b58: %{
        receipt: five.receipt,
        center: stage.center.point,
        corners: stage.center.corners,
        seat: seat,
        seat_occasion: occasion
      }
    }

    assert %{twist: twist} = AtRestFivePocketing.twist(preview, chart)
    assert twist.status == :pretend and twist.determinant == 1 and twist.degrees == 180
    assert twist.material_attachment == nil and twist.inverse_error < @epsilon
    assert twist.ordered_four == stage.center.corners and twist.seat == seat
    [a, b | _] = twist.ordered_four
    edge = sub(b, a)
    close(twist.axis, scale(edge, 1 / norm(edge)))
    [normal, opposed] = twist.normals
    close(normal, scale(opposed, -1))
    Enum.zip_with(twist.ordered_four, twist.returned_four, &close/2)
    wrong_occurrence = put_in(preview, [:b58, :seat_occasion], "another Seat occasion")
    assert %{twist: %{status: :held}} = AtRestFivePocketing.twist(wrong_occurrence, chart)
    off_center = put_in(preview, [:comparison, :choice], "corner-1")
    assert %{twist: %{status: :held}} = AtRestFivePocketing.twist(off_center, chart)
  end

  defp verify_ordinary_hooks(conn, owner, name, input, stage, five) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => @executable,
      "tenth_machine_owner" => owner,
      "steward_profile_name" => name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    source = Enum.find(AtRestScene.read().things, &(&1.id == "ninth-perch")).source
    render_hook(view, "at-rest-context", %{"restore" => "ninth-perch", "source" => source})
    assert_reply(view, %{context: %{selected: %{source: ^source}} = current})

    ctx =
      current
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:source, source)

    render_hook(
      view,
      "at-rest-harbor-exchange",
      ctx |> Map.merge(input) |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{center_clip: ref})
    packet = Map.merge(ctx, %{reference: ref, chart: stage.chart})
    before = [stage.center.point]

    for id <- ~w(finished-table monitor glass/c-pane-near glass/c-pane-far cb:yt-pipe/station/24) do
      fields = Map.merge(packet, %{action: "reference", target: id})
      render_hook(view, "at-rest-center-clip", Map.put(fields, :phase, "preview"))

      assert_reply(view, %{
        reference_read: read,
        reference_phase: :preview,
        reference_stamp: stamp
      })

      assert read == AtRestReceivingCourse.signed_reference(stage, id)
      assert read.out_reading.return == before and read.out_reading.effect == :none
      assert read.inverse < @epsilon

      if id == "finished-table" do
        cross_target =
          Map.merge(fields, %{phase: "hold", target: "monitor", reference_stamp: stamp})

        render_hook(view, "at-rest-center-clip", cross_target)

        assert_reply(view, %{
          refusal: _,
          out_reading: %{return: ^before, after: nil, effect: :none}
        })
      end

      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(fields, %{phase: "hold", reference_stamp: "another scope"})
      )

      assert_reply(view, %{refusal: _, out_reading: %{return: ^before, after: nil, effect: :none}})

      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(fields, %{phase: "hold", reference_stamp: stamp})
      )

      assert_reply(view, %{reference_read: ^read, reference_phase: :held, reference_stamp: held})

      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(fields, %{phase: "regard", reference_stamp: held})
      )

      assert_reply(view, %{
        reference_read: ^read,
        reference_phase: :regarded,
        reference_stamp: ^held
      })
    end

    fields = Map.merge(packet, %{action: "regard", choice: "center", center_target: "center"})
    render_hook(view, "at-rest-center-clip", fields)

    assert_reply(view, %{
      clip: %{groundward_incidence: incidence, oag: %{center_through: optical}}
    })

    assert incidence.near.source != incidence.far.source and incidence.physical_place == nil
    assert optical.cob.comparison == nil and optical.out_reading.return == before
    offices = optical.cob.elevation_offices
    assert offices.near_prepared.qualification == :prepared
    assert is_number(offices.near_prepared.elevation)
    assert offices.near_actual.actual == nil
    assert offices.down_under_originating_actual.actual == nil
    assert offices.down_under_upstanding_actual.actual == nil

    refute offices.down_under_originating_actual.origin_source ==
             offices.down_under_upstanding_actual.prepared_origin_source

    render_hook(view, "at-rest-center-clip", Map.put(fields, :reference, "different occurrence"))
    assert_reply(view, %{refusal: _})

    render_hook(view, "at-rest-incoming-five", Map.put(packet, :action, "return-five"))
    receipt = five.receipt
    retained = five.retained_four
    assert_reply(view, %{returned: ^retained, receipt: ^receipt})
  end

  defp auth(name) do
    assert {:ok, token} =
             CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    token
  end

  defp request(invite, hailing, chart),
    do:
      Map.merge(invite, %{
        "chart" => chart,
        "registration" => hailing.registration,
        "center" => hailing.projected_hailing.charts[chart].own_two
      })

  defp expected(token) do
    assert {:ok, state} = Grounding.read(token)
    [state["scope"], state["revision"], get_in(state, ["cardMotor", "sequence"])]
  end

  defp exchange(owner, action, data),
    do:
      Grounding.harbor_exchange(
        owner,
        @holding,
        expected(owner),
        action,
        Map.put(data, "purpose", "harbor-regard")
      )

  defp center(owner, action, data),
    do:
      Grounding.harbor_center_read(
        owner,
        @holding,
        expected(owner),
        Map.put(data, "purpose", "harbor-regard"),
        action
      )

  defp opposite("A"), do: "B"
  defp opposite("B"), do: "A"
  defp close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end
