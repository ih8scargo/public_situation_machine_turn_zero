defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR280ReferencesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestIncidencePlate,
    AtRestStagePlate,
    AtRestWedgingNeedle,
    CardMotor,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    ConjointZero,
    ProjectioningLaw,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @eps 1.0e-9
  @view_b "11643b9aa1a506ec9bdd71df797140e2bce7ad56:docs/engineering/hardening-appliance-hallway/view-b-remainders/geometry.json"

  test "the selected variance keeps nil, ZERO, one eighth and ONE in their separate arithmetic offices" do
    for {fraction, used, remaining} <- [
          {nil, nil, 0.39},
          {0, 0, 0.39},
          {0.125, 0.04875, 0.34125},
          {1, 0.39, 0}
        ] do
      reading = AnchoredProjectioning.variance(3.02, 2.63, fraction)
      assert reading["humanFraction"] == fraction
      assert_in_delta reading["available"], 0.39, @eps
      assert_in_delta reading["remaining"], remaining, @eps
      assert reading["reciprocalResidual"] < @eps

      if is_nil(used) do
        assert reading["particular"] == nil
      else
        assert_in_delta reading["particular"], used, @eps
      end

      assert_in_delta reading["three"]["projected"], reading["four"]["return"], @eps
    end
  end

  test "the exact View B quarters and historical HALF terminal keep their original P–W–N" do
    {raw, 0} = System.cmd("git", ["show", @view_b])
    archive = Jason.decode!(raw)
    [n, w, p] = archive["join"]["ordered"]
    medium = norm(sub(w, p))
    little = norm(sub(n, w))
    quarters = Enum.map([medium, little], &(:math.pi() * &1 / (2 * :math.sqrt(2))))
    excess = Enum.sum(quarters) - medium - little
    half = CardThreshold.source()["seam"]
    consumed = List.last(half["halfSections"])["extent"]
    terminal = half["totalSampleLength"] - consumed

    assert_in_delta medium, archive["medium"]["chord"], @eps
    assert_in_delta little, archive["tiny"]["chord"], @eps
    assert_in_delta Enum.sum(quarters), 3.2151666176302363, @eps
    assert_in_delta excess, archive["variance"]["arcAnalyticExcessSum"], @eps
    assert_in_delta terminal, 0.31416740417640465, @eps
    assert_in_delta excess - terminal, 0.006332248437674215, @eps
    assert_in_delta Enum.sum(quarters) - norm(sub(n, p)), 0.5543103174892461, @eps
    assert_in_delta archive["join"]["joinAngle"], 16.830565983210665, @eps
    assert archive["join"]["mountedReceivingConnection"] == nil
    assert half["tenthCorner"] == nil

    for {from, toward} <- [{p, w}, {w, n}, {n, p}] do
      b_from = CardRelationings.point(from, "B")
      b_toward = CardRelationings.point(toward, "B")
      close(sub(b_toward, b_from), ClaspedSections.vector(sub(toward, from), "B"))
      close(CardRelationings.native_point(b_toward, "B"), toward)
    end
  end

  test "the physical-stock model's filed Monitor offset and the conditional slope calculation have different operands" do
    body = CivicInstrument.source()["registration"]
    monitor = body["monitor"]
    seat = body["seat"]
    p = body["sacral"]
    eye = body["eye"]
    native = ProjectioningManifold.reliable()
    [w0, w1] = AtRestWedgingNeedle.wedge().seam
    w = scale(add(w0, w1), 0.5)
    [u0, u1] = Computatorium.reference().seam
    waistband = scale(add(u0, u1), 0.5)
    here = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "constitutional:HERE"))
    normal = monitor["normal"]
    origin = monitor["origin"]
    assert monitor["id"] == "monitor-native-here-face"
    assert_in_delta CivicInstrument.reference(), 1.99, @eps
    assert_in_delta dot(sub(origin, seat), normal), CivicInstrument.reference(), @eps
    assert_in_delta CivicInstrument.regard("approach").distance, 1.4925, @eps
    close(sub(eye, seat), [0, 0.63, 0])
    close(sub(origin, seat), [0, 1.4, 1.99])
    close(sub(origin, p), [0, 1.3, 2.165])
    close(sub(origin, eye), [0, 0.77, 1.99])
    touch = AtRestStagePlate.first_touch_monitor()
    assert touch.eye == eye and touch.faces["A"].origin == origin
    close(touch.centerward, [0, 0.77, 2])
    close(CardRelationings.native_point(touch.faces["B"].eye, "B"), eye)
    close(touch.faces["B"].origin, CardRelationings.point(origin, "B"))
    assert_in_delta :math.atan2(0.77, 2) * 180 / :math.pi(), 21.056705591, @eps
    close(sub(native["monitor"]["center"], waistband), [0, -0.7, 0])
    close(sub(w, p), [0, 1.3, 2.175])
    close(unit(sub(w, p)), here["v"])

    hip = sub(body["hips"]["right"], body["hips"]["left"])
    assert_in_delta Enum.at(hip, 1), 0, @eps
    assert_in_delta dot(hip, here["v"]), 0.052168564059330916, @eps
    assert_in_delta dot(hip, here["normal"]), 0.031181210702128828, @eps

    resolution = ConjointZero.signed_resolution()
    actual = :math.atan(1 / :math.sqrt(2)) * 180 / :math.pi()
    assert resolution.prepared == 45
    assert_in_delta resolution.appointed_seventh, actual, @eps
    assert_in_delta resolution.difference, -9.735610317245346, @eps
    assert_in_delta resolution.reciprocal, -resolution.difference, @eps
    assert_in_delta 1.1 * (1 - 1 / :math.sqrt(2)), 0.3221825406947978, @eps
    assert_in_delta 1.99 * (1 - 1 / :math.sqrt(2)), 0.5828575054387704, @eps

    for chart <- ~w(A B) do
      plate = AtRestIncidencePlate.read(CardMotor.initial(), chart)
      square = plate.pretend.square_pair
      assert_in_delta square.signed_degrees, -90, @eps
      assert square.normals_dot == 0 and square.inverse_residual < @eps
      assert plate.material_incidence == nil and plate.real.measured_support == nil
      assert plate.real.near.native_depth != plate.real.far.native_depth
      assert plate.origins.rays.eye.origin != plate.origins.rays.light.origin

      s = CardRelationings.point(seat, chart)
      t = CardRelationings.point(origin, chart)
      axis = ClaspedSections.vector(normal, chart)
      assert_in_delta dot(sub(t, s), axis), 1.99, @eps
      close(CardRelationings.native_point(t, chart), origin)

      corners = plate.real.near.corners
      d = unit(sub(t, s))
      hit = ProjectioningManifold.finite_incidence(corners, s, d)
      assert hit.inside and hit.parameter > 0
      close(hit.point, t)

      reverse = ProjectioningManifold.finite_incidence(corners, s, scale(d, -1))
      assert_in_delta reverse.parameter, -hit.parameter, @eps
      close(reverse.point, t)

      assert ProjectioningManifold.finite_incidence(corners, s, [1, 0, 0]) == nil

      assert %{inside: false} =
               ProjectioningManifold.finite_incidence(corners, add(s, [4, 0, 0]), d)
    end
  end

  test "each installed Projectioning Law obligation remains separately gated" do
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})

    for chart <- ~w(A B) do
      read = ProjectioningLaw.requirement_status(law, chart)
      assert read.catalogue == :registered

      assert Enum.map(read.obligations, & &1.id) ==
               ~w(ordered_extent finite_opening half_turn gallery_mount u13_return)a

      assert Enum.all?(read.obligations, &(&1.installed == :unbound))
      assert List.last(read.obligations).bounded.standing == :qualified_in_scope

      assert {:error, [_bar, _sweep, _turn, _gallery, _u13]} =
               ProjectioningLaw.require_integrated(law)
    end
  end

  defp close(a, b), do: assert(norm(sub(a, b)) < @eps)
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR280OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestReceivingCourse,
    AtRestRestep,
    AtRestScene,
    CardMotor,
    CardThreshold,
    CagingPassage,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface,
    SeamContacts,
    SameMaterialSource,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @database "psm_thirtieth_restep_cr280_xxvi"
  @executable "eb0238fac0900a19111c92adc2eb149bad652105"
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

  test "authenticated HALF returns all five indices exactly and the source supplies the unspent scalar",
       %{pairs: pairs} do
    seam = CardThreshold.source()["seam"]
    assert seam["half"] == 0.5 and seam["tenthCorner"] == nil
    assert length(seam["halfSections"]) == 5

    for pair <- pairs, {role, chart} <- [{:ft, "A"}, {:tf, "B"}] do
      owner = auth(pair["pupil"])
      first = Grounding.diorama_standing(owner).cards
      assert {:ok, first} = motor(owner, role, "card", %{"ordinal" => 3}, first)
      original = CardMotor.view(first, chart)
      assert original.threshold_c.seam_half == 0

      {last, native_reads} =
        Enum.reduce(1..5, {first, %{0 => CardMotor.geometry(original)}}, fn index,
                                                                            {cards, seen} ->
          assert {:ok, next} = motor(owner, role, "seam_half", %{"delta" => 1}, cards)
          reading = hd(next["events"])["reading"]
          assert reading["from"] == (index - 1) * seam["half"]
          assert reading["toward"] == index * seam["half"]
          assert reading["extent"] == seam["half"]
          assert reading["far"] == seam["far"]
          assert reading["office"] =~ "PRETEND"
          refute Map.has_key?(reading, "remaining")
          view = CardMotor.view(next, chart)
          assert view.threshold_c.seam_half == index
          paths = Map.new(CardMotor.geometry(view))["c-half-course"]
          assert length(paths) == index
          assert TheatreStanding.current_turn(next) == nil
          assert CardMotor.view(next, opposite(chart)).threshold_c.seam_half == 0
          {next, Map.put(seen, index, CardMotor.geometry(view))}
        end)

      assert {:error, reason} = motor(owner, role, "seam_half", %{"delta" => 1}, last)
      assert reason =~ "last complete half extent"
      assert Grounding.diorama_standing(owner).cards == last

      returned =
        Enum.reduce(5..1//-1, last, fn index, cards ->
          assert {:ok, next} = motor(owner, role, "seam_half", %{"delta" => -1}, cards)
          reading = hd(next["events"])["reading"]
          assert reading["from"] == index * seam["half"]
          assert reading["toward"] == (index - 1) * seam["half"]

          assert Map.fetch!(native_reads, index - 1) ==
                   CardMotor.geometry(CardMotor.view(next, chart))

          next
        end)

      assert TheatreStanding.current_turn(returned) == nil
      assert {:error, _} = motor(owner, role, "seam_half", %{"delta" => -1}, returned)
      assert Grounding.diorama_standing(owner).cards == returned
      assert_in_delta seam["totalSampleLength"] - 5 * seam["half"], 0.31416740417640465, @epsilon
    end
  end

  test "both current author courses keep the filed 9→10 adjacency, W and signed Monitor through exact ordinary Return",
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

      for chart <- [start, opposite(start)] do
        renewed = auth(pair["pupil"])
        input = request(inv, hailing, chart)
        assert {:ok, %{stage: stage}} = center(renewed, "read-center", input)
        assert {:ok, %{ordinary_five: five}} = center(renewed, "read-five", input)
        assert five.receipt == elected.receipt and five.screen == elected.screen
        assert stage.path.road == get_in(turn, ["reciprocalSuccession", "road", "registration"])
        assert stage.path.selected_section.authored_extent == [3, 10]

        supplier_toes = CagingPassage.read(source_cards, chart).authored
        bridge = stage.seventh_bridge
        selected = Enum.slice(marks, 2, 8)
        assert Enum.map(selected, & &1["address"]) == bridge.caging.selected_addresses
        assert List.last(bridge.caging.selected_adjacencies) == [9, 10]
        assert [ninth, tenth] = Enum.slice(supplier_toes.toe_order, 8, 2)
        assert {ninth.address, tenth.address} == {9, 10}

        assert Enum.at(supplier_toes.adjacency, 8) == %{
                 trailing: ninth.mark_identity,
                 leading: tenth.mark_identity
               }

        assert bridge.caging.mounted_toes == nil and supplier_toes.mounted_stitches == nil
        assert bridge.helix.common_caging_point == nil and bridge.common_seam == nil

        verify_standing_offsets(stage, five, chart)
        verify_receiving_road(saved, stage.station_registration, chart)
        verify_ordinary_hooks(conn, renewed, pair["pupil"], input, stage, five)
        assert Grounding.diorama_standing(renewed).cards == saved
        assert TheatreStanding.current_turn(saved) == nil
      end

      assert {:ok, %{withdrawn: true}} =
               exchange(supplier, "withdraw", %{"outgoing" => pair["outgoing"]})

      assert {:error, :unauthorized_pathway} = center(auth(pair["pupil"]), "read-five", initial)
    end
  end

  defp verify_standing_offsets(stage, five, chart) do
    r = stage.station_registration
    hip = r.bodies.hip
    assert hip.order == ["XT", "sacral", "YT"]
    assert hip.neutral_up_difference == 0
    assert_in_delta hip.constitutional_v_difference, 0.052168564059330916, @epsilon
    assert_in_delta hip.constitutional_normal_difference, 0.031181210702128828, @epsilon
    close(hip.signed_up, ClaspedSections.vector([0, 1, 0], chart))
    close(r.w_m.from_sacral_to_reliable_w.vector, ClaspedSections.vector([0, 1.3, 2.175], chart))
    assert r.w_m.ft.office == "W FROM HERE"
    assert r.w_m.tf.office == "M FROM approaching Standing"
    assert r.w_m.mounted_strokes == nil
    assert r.collar_sail.term == r.scope.local_term
    assert r.collar_sail.valve_face["standing"] == "parallel-miss"
    assert r.collar_sail.mounted_support == nil
    assert length(r.collar_sail.transport["transported"]) == 4
    assert stage.seventh_bridge.seventh.variance["humanFraction"] == 0

    assert_in_delta stage.seventh_bridge.seventh.variance["available"],
                    0.2735118856906871,
                    @epsilon

    for advance <- r.out_readings.staged_advances do
      assert advance.return == advance.before and advance.effect == :none
      assert Enum.all?(advance.offsets, &(abs(&1.extent - 0.13) < @epsilon))
    end

    assert length(r.out_readings.staged_advances) == 3
    landing = r.out_readings.landinging

    assert landing.return == stage.center.corners and landing.after == nil and
             landing.effect == :none

    assert r.material_point == nil and r.actual_material.first_missing == "material_point"
    assert r.head_tail.tf_acquired_tail == nil
    assert five.purchase_section.comparison.actual_purchases == nil
  end

  defp verify_receiving_road(cards, registration, chart) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    assert road["registration"] == registration.head_tail.tf_prepared.road
    assert proposal["draftDigest"] == registration.scope.local_term

    collar =
      CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, chart), chart)

    assert collar["cupToCollar"]["cupSource"] == "/tongue/cup/center"
    assert collar["cupToCollar"]["collarSource"] == "/piece/fittings/collar/0"
    assert registration.collar_sail.native_through["valve"]["forwardInsideSection"]
    assert_in_delta registration.collar_sail.native_through["valve"]["parameter"], 0.27, @epsilon

    for {office, point, parameter} <- [
          {"xtTowardYt", hd(road["path"]), 0},
          {"ytTowardYt", List.last(road["path"]), 1}
        ] do
      line = Enum.map(collar[office], &CardRelationings.native_point(&1, chart))
      hit = SeamContacts.finite_course(line, road["path"], chart)
      assert hit["distinctContacts"] == 1
      assert [contact] = hit["contacts"]
      assert contact.residual < @epsilon
      assert_in_delta contact.parameter, parameter, @epsilon
      close(contact.point, CardRelationings.point(point, chart))
    end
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

    for id <-
          ~w(monitor here glass/c-pane-near glass/c-pane-far assembly:coil/station/8 cb:yt-pipe/station/24) do
      fields = Map.merge(packet, %{action: "reference", target: id})
      render_hook(view, "at-rest-center-clip", fields)
      assert_reply(view, %{reference_read: read})
      assert read == AtRestReceivingCourse.signed_reference(stage, id)
      assert read.out_reading.return == [stage.center.point] and read.out_reading.effect == :none
      assert read.inverse < @epsilon

      if id == "monitor" do
        assert read.source == "Computatorium.native_world/0 · cb:monitor stock bounds"
        assert_in_delta read.native_up, 0.77, @epsilon

        close(
          read.vector,
          ClaspedSections.vector([-2.498361316135508, 0.77, -0.044113804110871], stage.chart)
        )
      end

      render_hook(view, "at-rest-center-clip", fields)
      assert_reply(view, %{reference_read: ^read})
    end

    fields = Map.merge(packet, %{action: "regard", choice: "center", center_target: "center"})
    render_hook(view, "at-rest-center-clip", fields)

    assert_reply(view, %{
      clip: %{groundward_incidence: incidence, oag: %{center_through: optical}}
    })

    assert incidence.near.source != incidence.far.source
    assert incidence.physical_place == nil
    assert optical.cob.comparison == nil
    assert optical.out_reading.return == [stage.center.point]

    render_hook(view, "at-rest-center-clip", Map.put(fields, :reference, "different occurrence"))

    assert_reply(view, %{
      refusal: "Recover this owner's current signed Harbor CENTER, accepted Hailing and chart."
    })

    render_hook(view, "at-rest-incoming-five", Map.put(packet, :action, "return-five"))
    receipt = five.receipt
    retained = five.retained_four
    assert_reply(view, %{returned: ^retained, receipt: ^receipt})
  end

  defp motor(owner, role, name, data, cards),
    do:
      Grounding.card_event(owner, role, name, Map.put(data, "expected_holding", @holding), cards)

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
