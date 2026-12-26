defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR278CensusTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestStationRegistration,
    CageCensus,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  @prior "2e1e9855e0a28e625878fef1be33b3591493f26d"
  @prior_path "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr277-station-face-xxvi.json"
  @tolerance 1.0e-9

  test "the old 576 oriented occurrences identify every present named face without changing its winding" do
    {raw, 0} = System.cmd("git", ["show", @prior <> ":" <> @prior_path])
    archived = Jason.decode!(raw)["circular_source"]
    a = AtRestStationRegistration.ring("A")
    b = AtRestStationRegistration.ring("B")
    assert archived["revision"] == a.revision and a.revision == b.revision
    assert Enum.map(archived["stations"], & &1["point"]) == Enum.map(a.stations, & &1.point)
    assert Enum.map(archived["regions"], & &1["id"]) == Enum.map(a.regions, & &1.source)

    faces =
      for interval <- archived["intervals"], cell <- interval["cells"], face <- cell["faces"] do
        {interval["from"], cell["sector"], face}
      end

    assert length(faces) == 576
    emitted = Enum.filter(faces, fn {_, _, face} -> face["native_mesh_boundary"] end)
    assert length(emitted) == 200

    assert Enum.frequencies_by(emitted, fn {_, _, face} -> face["native_cell_face"] end) == %{
             1 => 8,
             2 => 96,
             4 => 96
           }

    exterior = Enum.filter(emitted, fn {_, _, face} -> face["native_cell_face"] == 2 end)
    assert length(exterior) == 96

    assert Enum.count(exterior, fn {_, _, face} ->
             is_binary(face["published_ordinary_outer_id"])
           end) == 32

    assert Enum.map(a.edges, & &1.address) == Enum.map(20..31, &["cb:yt-pipe", &1, &1 + 1])

    for {{station, sector, face}, native, signed} <- Enum.zip([exterior, a.faces, b.faces]) do
      next_sector = rem(sector + 1, 8)
      id = "cb:yt-pipe/outer/#{station}-#{station + 1}/#{sector}-#{next_sector}"
      assert native.address == id and signed.address == id
      assert [station, station + 1] == native.stations
      assert [sector, next_sector] == native.sectors
      [first, across, opposite, along] = corners = archived_corners(archived, face)
      assert native.corners == corners
      assert native.source_order == [first, along, opposite, across]
      assert Enum.map(native.corners, &CardRelationings.point(&1, "B")) == signed.corners

      assert Enum.map(native.source_order, &CardRelationings.point(&1, "B")) ==
               signed.source_order

      assert Enum.map(native.basis, &ClaspedSections.vector(&1, "B")) == signed.basis

      assert Enum.map(native.source_basis, &ClaspedSections.vector(&1, "B")) ==
               signed.source_basis

      assert dot(List.last(native.basis), List.last(native.source_basis)) < -1 + @tolerance
      assert norm(sub(native.center, face["center_a"])) < @tolerance
      assert signed.inverse_residual < @tolerance
      if earlier = face["published_ordinary_outer_id"], do: assert(earlier == id)
    end

    groups =
      (faces -- emitted) |> Enum.group_by(fn {_, _, face} -> Enum.sort(face["corners"]) end)

    assert Enum.frequencies_by(groups, fn {_, mates} -> length(mates) end) == %{1 => 8, 2 => 184}
    assert Enum.all?(groups, fn {_, group} -> length(group) == 2 or elem(hd(group), 0) == 20 end)
    assert CageCensus.summary()["addresses"] == 512
    assert CageCensus.summary()["localFaces"] == 3072
    assert is_nil(CageCensus.resolve(hd(a.faces).address))
  end

  test "finite shape and current source gates are independent of available coordinates" do
    [a, b, c, d] = corners = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]
    center = [1, 1, 0]

    assert %{center: ^center} =
             AtRestStationRegistration.finite_face("known", center, corners, "A")

    refute AtRestStationRegistration.finite_face("known", center, [a, c, b, d], "A")
    refute AtRestStationRegistration.finite_face("known", center, [a, b, b, d], "A")
    refute AtRestStationRegistration.finite_face("known", [1, 1, 0.001], corners, "A")
    refute AtRestStationRegistration.finite_face("known", center, corners, "X")
    refute ProjectioningManifold.finite_incidence(corners, [3, 1, -1], [0, 0, 1]).inside
    assert AtRestStationRegistration.datum(%{}, "cb:yt-pipe/station/24") == nil
  end

  test "a paired Bar PRETEND retains both source frames and the separately held Landinging" do
    face = Enum.find(AtRestStationRegistration.ring("A").faces, &(&1.stations == [27, 28]))
    candidate = Enum.map(face.corners, fn [x, y, z] -> [x, y + 0.125, z] end)

    pair = %{
      station: 27,
      prior: face.corners,
      corners: candidate,
      contacts: [%{delta: 0}, %{delta: 1}]
    }

    prepared = %{plane: %{"corners" => face.corners}, pocket: "prepared comparison"}

    paired = AtRestRestep.paired_line(pair, prepared)
    assert paired.phase == "PRETEND" and paired.ordered_stations == [27, 28]
    assert paired.elected == nil and paired.result == nil
    assert paired.comparison.maximum < 0.125 + @tolerance
    assert paired.comparison.maximum > 0.125 - @tolerance

    for chart <- ~w(A B) do
      read = paired.charts[chart]
      assert read.reliable == Enum.map(face.corners, &CardRelationings.point(&1, chart))
      assert read.candidate == Enum.map(candidate, &CardRelationings.point(&1, chart))
      assert read.ordinary == read.reliable and read.return == read.reliable
      assert read.out_reading.before == read.reliable
      assert read.out_reading.after == read.candidate
      assert read.out_reading.return == read.reliable
      assert read.out_reading.status == :read_only and read.out_reading.effect == :none
    end
  end

  defp archived_corners(archived, face) do
    Enum.map(face["corners"], fn [station, vertex] ->
      Enum.at(archived["sections_a"][Integer.to_string(station)], vertex)
    end)
  end
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR278OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false
  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestReceivingCourse,
    AtRestRestep,
    AtRestScene,
    CardRelationings,
    ClaspedSections,
    FurnishingSurface,
    HeadTailRegistration,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @executable "fdb08108e64b4bc19625f0a270276da151adb3e5"
  @fixture "test/browser/cr222_staged_harbor_fixture.exs"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert database == "psm_thirtieth_restep_cr278_xxvi"
    seed_file = Path.join(cabinet, "paired-fixture.json")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => database,
      "PSM_DEV_DATABASE" => database,
      "PSM_CR222_FIXTURE_FILE" => seed_file
    }

    original_env = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)

    original_app =
      Map.new([:dev_routes, :private_machine], &{&1, Application.fetch_env(@app, &1)})

    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)
    ordinary = [database: database, synthetic_restep: false, constitutional_succession: true]

    on_exit(fn ->
      for {key, value} <- original_env do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      for {key, value} <- original_app do
        case value do
          {:ok, setting} -> Application.put_env(@app, key, setting)
          :error -> Application.delete_env(@app, key)
        end
      end
    end)

    # Run the filed two-pair seed unchanged apart from the exact disposable DB name.
    source = File.read!(@fixture)
    expected_db = ~s|"psm_thirtieth_restep_cr222" = database = Repo.config()[:database]|
    assert String.contains?(source, expected_db)

    seed =
      String.replace(
        source,
        expected_db,
        inspect(database) <> " = database = Repo.config()[:database]"
      )

    try do
      Application.put_env(@app, :private_machine, Keyword.put(ordinary, :synthetic_restep, true))
      Code.eval_string(seed, [], file: @fixture)
    after
      Application.put_env(@app, :private_machine, ordinary)
    end

    refute AtRestRestep.synthetic?()
    %{pairs: seed_file |> File.read!() |> Jason.decode!()}
  end

  test "both authenticated directions reuse each registered datum while the known CENTER leaves material held",
       %{conn: conn, pairs: pairs} do
    assert Enum.map(pairs, & &1["chart"]) == ~w(B A)

    for pair <- pairs do
      start = pair["chart"]
      supplier = auth(pair["teacher"])
      recipient = auth(pair["pupil"])
      foreign = auth(pair["foreign"])
      invitation = %{"invitation" => pair["invitation"]}
      assert {:ok, %{guard: guard}} = exchange(recipient, "metadata", invitation)

      assert {:ok, %{receipt: hailing}} =
               exchange(
                 recipient,
                 "respond",
                 Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
               )

      assert %{bearing: %{degrees: bearing}} =
               Grounding.here_engaging(recipient, @holding, expected(recipient), start)

      assert {:ok, _} =
               apply(CR058HarborFixture, :event, [
                 recipient,
                 "ordinary_square",
                 %{"index" => 3, "bearing" => bearing}
               ])

      first_request = stage_packet(invitation, hailing, start)
      assert {:ok, %{stage: initial}} = exchange(recipient, "stage-center", first_request)
      assert initial.station_registration.first_missing == "material_point"
      assert {:ok, %{ordinary_five: elected}} = center(recipient, "elect-five", first_request)
      recorded = [standing(supplier), standing(recipient), standing(foreign)]
      assert {:error, :unauthorized_pathway} = center(foreign, "read-five", first_request)
      assert {:error, :unauthorized_pathway} = center(supplier, "read-five", first_request)

      assert {:error, :unauthorized_pathway} =
               center(recipient, "read-center", Map.put(first_request, "term", "other-original"))

      read =
        for chart <- [start, opposite(start)], into: %{} do
          renewed = auth(pair["pupil"])
          packet = stage_packet(invitation, hailing, chart)
          assert {:ok, %{stage: stage}} = center(renewed, "read-center", packet)
          assert {:ok, %{ordinary_five: five}} = center(renewed, "read-five", packet)
          assert five.receipt == elected.receipt
          assert five.screen == elected.screen
          assert five.receiving_turn == 0
          verify_station_and_holds(stage, five)
          verify_known_datums(stage)
          verify_hooks(conn, renewed, pair["pupil"], packet, stage, five)
          assert [standing(supplier), standing(renewed), standing(foreign)] == recorded
          cards = Grounding.diorama_standing(renewed).cards
          verify_purchasing_angles(cards, stage.station_registration)
          assert TheatreStanding.current_turn(cards) == nil
          {chart, stage}
        end

      verify_inverse(read["A"], read["B"])

      assert {:ok, %{withdrawn: true}} =
               exchange(supplier, "withdraw", %{"outgoing" => pair["outgoing"]})

      assert {:error, :unauthorized_pathway} =
               center(auth(pair["pupil"]), "read-five", first_request)

      [_, recipient_before, foreign_before] = recorded
      assert standing(auth(pair["pupil"])) == recipient_before
      assert standing(foreign) == foreign_before
    end
  end

  defp verify_station_and_holds(stage, five) do
    station = stage.station_registration
    course = five.purchase_section.engaging_menting
    assert station.scope.term == stage.path.term
    assert station.scope.road == stage.path.road
    assert station.scope.extent == [3, 10]
    assert station.scope.screen == stage.center.screen
    assert station.scope.turn == 0
    assert station.local_four.center == stage.center.point
    assert station.local_four.corners == stage.center.corners
    assert length(station.local_four.points) == 5
    assert hd(station.local_four.points).point == stage.center.point
    refute stage.center.point in stage.center.corners
    assert length(stage.path.selected_section.ordered_ends.near) == 4
    assert length(stage.path.selected_section.ordered_ends.far) == 4
    assert station.station_24.address == ["cb:yt-pipe", 24]
    assert station.station_24.own_locative["pocketSource"]
    assert station.station_24.from_seat_to_ring.inverse_residual < @tolerance
    assert station.station_24.seat_to_sacral.inverse_residual < @tolerance
    assert station.ring.physical_join == nil
    assert station.bodies.wall.axial_gap == 1.46
    assert station.bodies.wall.straight_trial.extent == 1.5
    assert [_] = station.bodies.wall.straight_trial.occupied_hits
    assert station.bodies.wall.developed_same_source == nil

    for name <- [:gauge, :operating_ribbon, :bellows, :mixing],
        do: refute(is_nil(Map.fetch!(station.bodies, name)))

    assert station.station_24.from_seat_to_ring.toward == Enum.at(station.ring.stations, 4).point
    assert station.w_m.ft.office == "W FROM HERE"
    assert station.w_m.tf.office == "M FROM approaching Standing"
    assert station.w_m.ft.address != station.w_m.tf.address
    close(station.w_m.from_ft_to_tf.vector, [0, 0, 0])
    assert station.collar_sail.term == station.scope.local_term
    assert station.collar_sail.transport["inverseResidual"] < @tolerance
    assert station.collar_sail.valve_face["standing"] == "parallel-miss"
    assert station.collar_sail.valve_face["signedIncidence"] == 0.0
    assert station.collar_sail.valve_face["planeSeparation"] < 0

    for {cut, clothed} <-
          Enum.zip(
            station.collar_sail.valve_face["collarSection"],
            station.collar_sail.transport["transported"]
          ),
        do: close(cut, clothed)

    assert length(station.bodies.hip.from_own_seat) == 3
    assert station.head_tail.ft_disclosed_tail.turn == 1
    assert station.head_tail.tf_prepared.head_to_tail.inverse_residual < @tolerance
    assert station.head_tail.tf_prepared.interim_interim_tail.confirmation == nil
    assert course.first_missing == "material_point" and course.restep == :held
    assert station.first_missing == "material_point"

    for operand <- [
          station.material_point,
          station.station_24.mounted_stanchion,
          station.w_m.mounted_strokes,
          station.collar_sail.mounted_support,
          station.head_tail.tf_acquired_tail,
          station.head_tail.common_supported_pin,
          course.material_point,
          course.mounted_e,
          course.acquisition
        ],
        do: assert(is_nil(operand))

    at_five = five.purchase_section.station_registration
    assert at_five.receipt == five.receipt
    assert at_five.scope == station.scope
    assert at_five.local_four == station.local_four
    assert at_five.out_readings == station.out_readings
    assert length(station.out_readings.staged_advances) == 3

    for advance <- station.out_readings.staged_advances do
      verify_event(advance)
      assert Enum.all?(advance.offsets, &(abs(&1.extent - 0.13) < @tolerance))
    end

    verify_event(station.out_readings.filed_seventh)
    assert station.out_readings.filed_seventh.scope.filed_seventh.turn == 1
    landing = station.out_readings.landinging
    assert landing.station == ["cb:yt-pipe", 27, 28]
    assert landing.return == station.local_four.corners
    assert landing.status == :refused and landing.after == nil and landing.effect == :none
    assert landing.reason =~ "eligible LOCK"
  end

  defp verify_purchasing_angles(cards, registration) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    read = HeadTailRegistration.read(proposal, road, nil)
    prepared = registration.head_tail.tf_prepared

    assert read["head"]["draftRevision"] == registration.scope.local_term
    assert read["head"]["source"] == prepared.interim_head.source
    assert read["road"]["registration"] == prepared.road
    assert read["acquisition"] == "prospective"
    close(hd(read["head"]["frame"]["basis"]), [0.470893147686, 0.436714579718, 0.766511591122])
    assert_in_delta read["receiving"]["signedTailPurchase"]["A"], 78.444680522666, @tolerance
    assert_in_delta read["receiving"]["signedTailPurchase"]["B"], 78.444680522666, @tolerance

    %{"A" => a, "B" => b} = read["tail"]["charts"]

    for name <- ~w(from point), do: close(CardRelationings.native_point(b[name], "B"), a[name])
    for name <- ~w(axis direction), do: close(b[name], ClaspedSections.vector(a[name], "B"))
  end

  defp verify_known_datums(stage) do
    ring = stage.station_registration.ring
    assert length(ring.stations) == 13 and length(ring.faces) == 96

    for {target, point} <-
          Enum.map(ring.stations, &{&1.id, &1.point}) ++
            Enum.map(ring.faces, &{&1.address, &1.center}) do
      out = AtRestReceivingCourse.signed_reference(stage, target)
      assert close(out.toward, point) and out.target == target
      assert out.out_reading.scope.revision == ring.revision
      assert out.out_reading.scope.reference == stage.station_registration.scope.reference
      assert out.inverse < @tolerance
      verify_event(out.out_reading)
      assert AtRestReceivingCourse.signed_reference(stage, target) == out
    end

    for target <- ~w(four here table finished-table monitor camera) do
      out = AtRestReceivingCourse.signed_reference(stage, target)
      assert out.out_reading.scope.term == stage.path.term
      verify_event(out.out_reading)
    end

    assert AtRestReceivingCourse.signed_reference(stage, "four").chord == 0.0

    for target <-
          ~w(24 Gauge/station/24 cb:yt-pipe/station/33 cb:yt-pipe/inner/20-21/0-1 cb:yt-pipe/edge/24-25 EIGHT/0/0/0),
        do: assert(is_nil(AtRestReceivingCourse.signed_reference(stage, target)))
  end

  defp verify_hooks(conn, owner, name, packet, stage, five) do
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

    context =
      current
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:source, source)

    render_hook(
      view,
      "at-rest-harbor-exchange",
      context
      |> Map.merge(packet)
      |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{stage: %{station_registration: registered}, center_clip: reference})
    assert registered.scope == stage.station_registration.scope
    chart = stage.chart
    request = Map.merge(context, %{reference: reference, chart: chart})

    for target <-
          ~w(four finished-table cb:yt-pipe/station/24 cb:yt-pipe/outer/20-21/0-1 cb:yt-pipe/outer/24-25/0-1 cb:yt-pipe/outer/28-29/0-1) do
      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(request, %{action: "reference", target: target})
      )

      assert_reply(view, %{reference_read: result})
      assert result == AtRestReceivingCourse.signed_reference(stage, target)
    end

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, %{action: "reference", target: "24"})
    )

    assert_reply(view, %{refusal: "Choose a registered datum in this signed Harbor stage."})

    verify_optical_return(view, request, stage)

    render_hook(
      view,
      "at-rest-incoming-five",
      Map.merge(request, %{action: "read-five", chart: opposite(chart)})
    )

    assert_reply(view, %{
      refusal: "Recover this owner's current grant, retained Screen and signed local FOUR."
    })

    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "read-five"))
    receipt = five.receipt
    assert_reply(view, %{ordinary_five: %{receipt: ^receipt}})
    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "return-five"))
    retained = five.retained_four
    assert_reply(view, %{returned: ^retained, receipt: ^receipt, chart: ^chart})
  end

  defp verify_optical_return(view, request, stage) do
    for %{id: target, point: point} <- stage.station_registration.local_four.points do
      fields = Map.merge(request, %{action: "regard", choice: "center", center_target: target})
      render_hook(view, "at-rest-center-clip", fields)
      assert_reply(view, %{clip: %{oag: %{center_through: read, eye: %{origin: eye}}} = clip})
      assert read.selected.id == target

      assert read.out_reading.scope.target == target and
               read.out_reading.scope.term == stage.path.term

      assert read.out_reading.operation == :particular_regard
      [toward] = read.out_reading.after
      close(point, toward)
      assert read.out_reading.return == [stage.center.point]
      assert is_list(eye)
      verify_event(read.out_reading)
      render_hook(view, "at-rest-center-clip", fields)
      assert_reply(view, %{clip: ^clip})
    end

    render_hook(view, "at-rest-center-clip", Map.put(request, :action, "return"))
    registration = stage.registration
    chart = stage.chart
    assert_reply(view, %{returned: true, registration: ^registration, chart: ^chart})
  end

  defp verify_event(event) do
    assert event.before == event.return
    assert event.status == :read_only and event.effect == :none
    for %{inverse_residual: inverse} <- event.offsets, do: assert(inverse < @tolerance)
  end

  defp verify_inverse(a, b) do
    assert a.station_registration.scope == b.station_registration.scope
    assert a.seventh_bridge.seventh.variance == b.seventh_bridge.seventh.variance
    assert a.seventh_bridge.seventh.fraction == b.seventh_bridge.seventh.fraction

    for body <- [:seat_to_sacral, :from_seat_to_ring] do
      aa = Map.fetch!(a.station_registration.station_24, body)
      bb = Map.fetch!(b.station_registration.station_24, body)
      close(bb.vector, ClaspedSections.vector(aa.vector, "B"))
    end

    close(CardRelationings.native_point(b.center.point, "B"), a.center.point)

    for {native, signed} <- Enum.zip(a.center.corners, b.center.corners),
        do: close(CardRelationings.native_point(signed, "B"), native)

    for office <- [:ft, :tf] do
      aa = Map.fetch!(a.station_registration.w_m, office)
      bb = Map.fetch!(b.station_registration.w_m, office)
      assert aa.address == bb.address

      for {native, signed} <- Enum.zip(aa.corners, bb.corners),
          do: close(CardRelationings.native_point(signed, "B"), native)
    end

    if System.get_env("PSM_CR278_REPORT") == "1" do
      IO.inspect(
        %{
          center_a: a.center.point,
          seat_a: a.station_registration.station_24.seat,
          offset_to_24_a: a.station_registration.station_24.from_seat_to_ring.vector,
          offset_to_center_a: sub(a.center.point, a.station_registration.station_24.seat),
          w_to_m_a: a.station_registration.w_m.from_ft_to_tf.vector,
          collar: a.station_registration.collar_sail.valve_face["standing"],
          valve_incidence: a.station_registration.collar_sail.valve_face["signedIncidence"],
          valve_separation: a.station_registration.collar_sail.valve_face["planeSeparation"],
          tf_head_to_tail_a: a.station_registration.head_tail.tf_prepared.head_to_tail.vector
        },
        label: "CR-278 synthetic geometry"
      )
    end
  end

  defp auth(name) do
    assert {:ok, token} =
             CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    token
  end

  defp standing(token) do
    assert {:ok, owner} = CoStewardingProfile.owner(token)
    Repo.get!(Standing, owner)
  end

  defp expected(token) do
    assert {:ok, state} = Grounding.read(token)
    [state["scope"], state["revision"], get_in(state, ["cardMotor", "sequence"])]
  end

  defp stage_packet(invitation, hailing, chart) do
    Map.merge(invitation, %{
      "chart" => chart,
      "registration" => hailing.registration,
      "center" => hailing.projected_hailing.charts[chart].own_two
    })
  end

  defp exchange(owner, action, fields),
    do:
      Grounding.harbor_exchange(
        owner,
        @holding,
        expected(owner),
        action,
        Map.put(fields, "purpose", "harbor-regard")
      )

  defp center(owner, action, fields),
    do:
      Grounding.harbor_center_read(
        owner,
        @holding,
        expected(owner),
        Map.put(fields, "purpose", "harbor-regard"),
        action
      )

  defp opposite("A"), do: "B"
  defp opposite("B"), do: "A"
  defp close(a, b), do: assert(norm(sub(a, b)) < @tolerance)
end
