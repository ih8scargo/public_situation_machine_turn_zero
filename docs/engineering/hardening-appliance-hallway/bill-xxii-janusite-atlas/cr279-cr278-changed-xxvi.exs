defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR279ChangedTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    AtRestPipeFaces,
    AtRestReceivingCourse,
    AtRestRestep,
    AtRestScene,
    BowStringRegard,
    CardRelationings,
    ClaspedSections,
    FurnishingSurface,
    HeadTailRegistration,
    SameMaterialSource,
    TheatreStanding,
    TransverseCircuit
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @database "psm_thirtieth_restep_cr279_changed_xxvi"
  @fixture "test/browser/cr222_staged_harbor_fixture.exs"
  @executable "eb0238fac0900a19111c92adc2eb149bad652105"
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

  test "the two owner directions recover ordinary U13 and elevation operands with held endpoints",
       %{conn: conn, pairs: pairs} do
    assert Enum.map(pairs, & &1["chart"]) == ~w(B A)

    for pair <- pairs do
      chart = pair["chart"]
      pupil = auth(pair["pupil"])
      teacher = auth(pair["teacher"])
      foreign = auth(pair["foreign"])
      invite = %{"invitation" => pair["invitation"]}
      assert {:ok, %{guard: guard}} = exchange(pupil, "metadata", invite)

      assert {:ok, %{receipt: hailing}} =
               exchange(
                 pupil,
                 "respond",
                 Map.merge(invite, %{"answer" => "receive-hailing", "guard" => guard})
               )

      assert %{bearing: %{degrees: bearing}} =
               Grounding.here_engaging(pupil, @holding, expected(pupil), chart)

      assert {:ok, _} =
               apply(CR058HarborFixture, :event, [
                 pupil,
                 "ordinary_square",
                 %{"index" => 3, "bearing" => bearing}
               ])

      first = request(invite, hailing, chart)
      assert {:ok, %{stage: _}} = exchange(pupil, "stage-center", first)
      assert {:ok, %{ordinary_five: election}} = center(pupil, "elect-five", first)
      assert {:error, :unauthorized_pathway} = center(teacher, "read-five", first)
      assert {:error, :unauthorized_pathway} = center(foreign, "read-five", first)
      before = Grounding.diorama_standing(pupil).cards
      supplier_cards = Grounding.diorama_standing(teacher).cards

      reads =
        for signed <- [chart, opposite(chart)], into: %{} do
          owner = auth(pair["pupil"])
          packet = request(invite, hailing, signed)
          assert {:ok, %{stage: stage}} = center(owner, "read-center", packet)
          assert {:ok, %{ordinary_five: five}} = center(owner, "read-five", packet)
          assert five.receipt == election.receipt and five.screen == election.screen
          assert five.receiving_turn == 0
          assert stage.path.selected_section.authored_extent == [3, 10]
          assert stage.station_registration.head_tail.ft_disclosed_tail.turn == 1
          assert stage.station_registration.head_tail.tf_acquired_tail == nil

          assert stage.station_registration.head_tail.tf_prepared.interim_interim_tail.confirmation ==
                   nil

          verify_purchases(five, stage)
          verify_changed_addresses(stage)
          verify_own_angles(before, stage.station_registration)

          screen = supplier_screen(supplier_cards, signed)
          optical = verify_live(conn, owner, pair["pupil"], packet, stage, five)
          assert Grounding.diorama_standing(owner).cards == before
          assert TheatreStanding.current_turn(before) == nil
          {signed, {screen, optical}}
        end

      {a_screen, a} = reads["A"]
      {b_screen, b} = reads["B"]
      close(a_screen.center, CardRelationings.native_point(b_screen.center, "B"))

      for surface <- [:near, :far, :monitor] do
        aa = Map.fetch!(a.groundward_incidence, surface)
        bb = Map.fetch!(b.groundward_incidence, surface)
        assert aa.source == bb.source

        for {p, q} <- Enum.zip(aa.corners, bb.corners),
            do: close(p, CardRelationings.native_point(q, "B"))
      end

      assert {:ok, %{withdrawn: true}} =
               exchange(teacher, "withdraw", %{"outgoing" => pair["outgoing"]})

      assert {:error, :unauthorized_pathway} = center(auth(pair["pupil"]), "read-five", first)
    end
  end

  defp verify_changed_addresses(stage) do
    current = stage.station_registration
    ring = current.ring
    assert length(ring.stations) == 13 and length(ring.edges) == 12 and length(ring.faces) == 96

    assert %{
             native_cells: 96,
             directed_occurrences: 576,
             emitted_boundary_occurrences: 200,
             native_internal_occurrences: 376,
             carried_outer_addresses: 96,
             added_ordinary_boundary_addresses: 104
           } = ring.cell_face_census

    assert Enum.frequencies_by(
             ring.additional_face_addresses,
             &AtRestPipeFaces.occurrence(&1).native_face
           ) ==
             %{1 => 8, 4 => 96}

    for row <- ring.stations ++ current.ancillary do
      read = AtRestReceivingCourse.signed_reference(stage, row.id)
      close(read.toward, row.point)
      verify_datum(read, stage)
    end

    for face <- ring.faces do
      read = AtRestReceivingCourse.signed_reference(stage, face.address)
      close(read.toward, face.center)
      assert read.out_reading.scope.face_basis == face.basis
      verify_datum(read, stage)
    end

    for id <- ring.additional_face_addresses do
      occurrence = AtRestPipeFaces.occurrence(id)
      read = AtRestReceivingCourse.signed_reference(stage, id)
      assert read.out_reading.scope.native_occurrence == id
      assert read.out_reading.scope.revision == ring.revision

      assert read.out_reading.scope.ordered_corners ==
               Enum.map(occurrence.corners, &CardRelationings.point(&1, stage.chart))

      verify_datum(read, stage)
    end

    own = current.station_24
    assert own.horse_stanchion.own_locative_receipt
    assert current.actual_material.knowledge == :unknown
    assert own.mounted_stanchion == nil and own.mount.consequence == :held
    close(own.seat_to_center.toward, stage.center.point)

    close(
      own.seat_to_center.vector,
      ClaspedSections.vector(
        sub(
          stage.center.native,
          CardRelationings.native_point(own.seat, stage.chart)
        ),
        stage.chart
      )
    )

    close(own.horse_stanchion.from_ring_to_center.toward, stage.center.point)
    assert own.horse_stanchion.from_reference_foot_to_ring.inverse_residual < @epsilon
    assert length(current.ancillary) >= 32
  end

  defp verify_datum(read, stage) do
    assert read.inverse < @epsilon
    assert read.out_reading.effect == :none
    assert read.out_reading.before == read.out_reading.return
    assert read.out_reading.return == [stage.center.point]
    assert AtRestReceivingCourse.signed_reference(stage, read.target) == read
  end

  defp verify_purchases(five, stage) do
    section = five.purchase_section
    assert section.comparison.actual_purchases == nil
    assert section.elected_face == nil and section.fold == nil and section.directed_e == nil
    assert [first, second] = section.comparison.finite_pair.contacts
    assert first.face != second.face
    assert section.independent.workshop.occurrence.reference == five.receipt
    assert section.independent.workshop.occurrence.term == stage.path.term
    assert Enum.map(section.independent.points, & &1.face) == [first.face, second.face]
    assert section.independent.workshop.appointed_point == nil
    assert [p, q] = section.independent.points

    close(p.point, CardRelationings.native_point(first.forward.point, stage.chart))
    close(q.point, CardRelationings.native_point(second.forward.point, stage.chart))

    held = section.engaging_menting
    assert held.first_missing == "material_point" and held.restep == :held
    assert held.material_point == nil and held.acquisition == nil and held.mounted_e == nil
    landing = stage.station_registration.out_readings.landinging
    assert landing.status == :refused and landing.after == nil and landing.effect == :none
    assert landing.return == landing.before and landing.return == stage.center.corners
  end

  defp verify_own_angles(cards, registration) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    read = HeadTailRegistration.read(proposal, road, nil)
    prepared = registration.head_tail.tf_prepared

    assert read["head"]["draftRevision"] == registration.scope.local_term
    assert read["head"]["source"] == prepared.interim_head.source
    assert read["road"]["registration"] == prepared.road
    assert read["acquisition"] == "prospective"
    close(hd(read["head"]["frame"]["basis"]), [0.470893147686, 0.436714579718, 0.766511591122])

    for chart <- ~w(A B) do
      assert_in_delta read["receiving"]["signedTailPurchase"][chart], 78.444680522666, @epsilon
    end
  end

  defp supplier_screen(cards, chart) do
    assert %{turn: %{"ship" => @holding, "index" => 1} = turn} = SameMaterialSource.read(cards)
    assert %{"path" => [_, _ | _]} = FurnishingSurface.acquired_road(turn)

    read =
      TransverseCircuit.longhouse_wall()
      |> BowStringRegard.read(chart)
      |> BowStringRegard.with_recorded(turn, chart)

    assert %{turn: 1, phase: "recorded", mounted: nil} = read.own_screen
    read.own_screen
  end

  defp verify_live(conn, owner, name, packet, stage, five) do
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
      ctx |> Map.merge(packet) |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{center_clip: ref})

    req = Map.merge(ctx, %{reference: ref, chart: stage.chart, choice: "center"})

    for id <-
          ~w(cb:yt-pipe/cell/24/0/face/4 cb:yt-pipe/cell/31/0/face/1 horse-stanchion/reference/foot yt-to-xt/wall/from assembly:coil/station/8 glass/c-pane-near glass/c-pane-far stage-floor/point/0 gallery-rim/point/0) do
      render_hook(view, "at-rest-center-clip", Map.merge(req, %{action: "reference", target: id}))
      assert_reply(view, %{reference_read: read})
      assert read == AtRestReceivingCourse.signed_reference(stage, id)
    end

    for {id, knowledge, consequence} <- [
          {"cb:yt-pipe/cell/24/0/face/0", :known, :ineligible},
          {"cb:yt-pipe/edge/24-25", :unknown, :refused}
        ] do
      render_hook(view, "at-rest-center-clip", Map.merge(req, %{action: "reference", target: id}))

      assert_reply(view, %{
        disposition: %{knowledge: ^knowledge, consequence: ^consequence},
        out_reading: refusal
      })

      assert refusal.after == nil and refusal.effect == :none
      assert refusal.return == [stage.center.point]
    end

    clips =
      for %{id: target, point: point} <-
            AtRestCenterThrough.five_targets(%{
              center: stage.center.point,
              corners: stage.center.corners
            }) do
        fields = Map.merge(req, %{action: "regard", center_target: target})
        render_hook(view, "at-rest-center-clip", fields)
        assert_reply(view, %{clip: clip})
        read = clip.oag.center_through
        assert read.selected.id == target
        assert read.out_reading.scope.term == stage.path.term
        assert read.out_reading.before == read.out_reading.return
        assert read.out_reading.return == [stage.center.point]
        assert read.out_reading.effect == :none
        close(hd(read.out_reading.after), point)
        assert read.cob.comparison == nil and read.cob.parameter == nil
        assert read.particular.retained == nil and read.particular.acquired_pinning == nil
        compare_incidence(clip.groundward_incidence, stage)
        render_hook(view, "at-rest-center-clip", fields)
        assert_reply(view, %{clip: ^clip})
        clip
      end

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(req, %{action: "regard", chart: opposite(stage.chart)})
    )

    assert_reply(view, %{
      refusal: "Recover this owner's current signed Harbor CENTER, accepted Hailing and chart."
    })

    render_hook(view, "at-rest-center-clip", Map.put(req, :action, "return"))
    registration = stage.registration
    chart = stage.chart
    assert_reply(view, %{returned: true, registration: ^registration, chart: ^chart})

    render_hook(view, "at-rest-incoming-five", Map.put(req, :action, "return-five"))
    retained = five.retained_four
    receipt = five.receipt
    assert_reply(view, %{returned: ^retained, receipt: ^receipt, chart: ^chart})
    hd(clips)
  end

  defp compare_incidence(incidence, stage) do
    assert incidence.registration == stage.registration
    assert incidence.physical_place == nil
    assert incidence.near.source != incidence.far.source
    assert incidence.near.source != incidence.monitor.source
    assert incidence.far.corners == stage.center.corners
    assert incidence.near.inverse < @epsilon and incidence.far.inverse < @epsilon
    assert length(incidence.choices) == 16

    statuses =
      for route <- incidence.choices, surface <- [:near, :far] do
        cut = Map.fetch!(route, surface)
        if cut.status == "finite prospective cut", do: assert(cut.inside and cut.parameter > 0)
        cut.status
      end

    assert "finite prospective cut" in statuses
    assert Enum.any?(statuses, &(&1 != "finite prospective cut"))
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

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR279ChangedCensusTest do
  use ExUnit.Case, async: true
  alias PublicSituationMachineTurnZero.Architecture.{AtRestPipeFaces, AtRestStationRegistration}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2]

  test "the exact 576 archived occurrences preserve eligible native identities and both windings" do
    path =
      "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr277-station-face-xxvi.json"

    {bytes, 0} = System.cmd("git", ["show", "2e1e9855e0a28e625878fef1be33b3591493f26d:" <> path])
    stored = Jason.decode!(bytes)["circular_source"]
    ring = AtRestStationRegistration.ring("A")
    assert ring.revision == stored["revision"]
    outward = Map.new(ring.faces, &{&1.address, &1})

    rows =
      for interval <- stored["intervals"], cell <- interval["cells"], face <- cell["faces"] do
        station = interval["from"]
        sector = cell["sector"]
        ordinal = face["native_cell_face"]
        id = "cb:yt-pipe/cell/#{station}/#{sector}/face/#{ordinal}"
        matched = AtRestPipeFaces.occurrence(id)
        assert matched.boundary == face["native_mesh_boundary"]

        corners =
          Enum.map(face["corners"], fn [s, i] ->
            Enum.at(Map.fetch!(stored["sections_a"], Integer.to_string(s)), i)
          end)

        if matched.outer_id do
          registered = Map.fetch!(outward, matched.outer_id)
          assert registered.corners == corners
          [first, across, opposite, along] = matched.corners
          assert registered.source_order == [first, along, opposite, across]

          assert dot(List.last(registered.basis), List.last(registered.source_basis)) <
                   -1 + 1.0e-9

          if early = face["published_ordinary_outer_id"], do: assert(early == matched.outer_id)
          :outer
        else
          assert matched.corners == corners
          if matched.boundary, do: ordinal, else: :internal
        end
      end

    assert Enum.frequencies(rows) == %{:outer => 96, 4 => 96, 1 => 8, :internal => 376}
  end
end
