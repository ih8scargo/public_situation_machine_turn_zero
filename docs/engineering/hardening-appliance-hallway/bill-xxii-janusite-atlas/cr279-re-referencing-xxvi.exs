defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR279NativeTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    AtRestIncidencePlate,
    AtRestNeedlePurchases,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ClaspedSections,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  @epsilon 1.0e-9

  test "the two finite U13 contacts retain their original face, ordered points and depths" do
    for ordinal <- 0..9, chart <- ~w(A B) do
      cards = %{CardMotor.initial() | "ordinal" => ordinal}
      read = AtRestNeedlePurchases.profile(cards, chart)
      assert [%{id: left}, %{id: right}] = read.faces
      refute left == right
      assert_in_delta read.separation, 0.02, @epsilon
      assert read.actual_purchases == nil
      assert read.inverse_residual < @epsilon
      assert %{contacts: [first, second], return_order: order} = read.finite_pair
      assert first.forward.parameter < second.forward.parameter
      assert order == [second.face, first.face]
      assert read.finite_pair.travel > read.separation

      [image1, image2] = read.projected_line
      close(image1, image2)

      native_hits =
        for hit <- [first, second] do
          face = Enum.find(read.faces, &(&1.id == hit.face))
          assert %{normal: normal} = ProjectioningManifold.finite_basis(face.corners)
          assert hit.forward.signed * hit.reverse.signed < 0
          assert_in_delta hit.forward.parameter + hit.reverse.parameter, 1, @epsilon
          assert Enum.all?(hit.forward.uv, &(&1 > 0 and &1 < 1))
          close(hit.forward.point, hit.reverse.point)
          close(hit.forward.uv, hit.reverse.uv)
          assert abs(dot(normal, sub(hit.forward.point, hd(face.corners)))) < @epsilon
          native = CardRelationings.native_point(hit.forward.point, chart)

          assert %{normal: native_normal} =
                   ProjectioningManifold.finite_basis(face.native_corners)

          assert abs(dot(native_normal, sub(native, hd(face.native_corners)))) < @epsilon
          close(CardRelationings.point(native, chart), hit.forward.point)
          native
        end

      assert norm(sub(hd(native_hits), List.last(native_hits))) > 0.02
      [p, q] = CardMotor.project(native_hits, chart, CardMotor.view(cards, chart))
      close(p, q)

      reverse = AtRestNeedlePurchases.finite_pair(read.faces, read.line.toward, read.line.from)
      assert Enum.map(reverse.contacts, & &1.face) == order

      for {back, original} <- Enum.zip(reverse.contacts, [second, first]),
          do: close(back.forward.point, original.forward.point)

      [front, rear] = read.faces
      [a, b, c, d] = front.corners

      for bad <- [[front, front], [%{front | corners: [a, c, b, d]}, rear]],
          do:
            assert(
              is_nil(AtRestNeedlePurchases.finite_pair(bad, read.line.from, read.line.toward))
            )

      structural = AtRestCenterThrough.fifth_endpoint_comparison(chart)
      assert structural.extent == 0.01
      assert structural.rotated != structural.unrotated
    end
  end

  test "each isolated PRETEND String keeps its retained point through both native phases" do
    for holding <- ~w(a-first b-first) do
      [first, second] = CardThreshold.source()["pockets"]

      base =
        CardMotor.initial()
        |> Map.put("developed_pretend", true)
        |> command(holding, "originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
        |> command(holding, "take_seat")
        |> open(holding, first, 0)
        |> open(holding, second, 1)
        |> open(holding, first, 2)
        |> command(holding, "fashion", %{
          "text" => holding <> " inherited",
          "door" => "ROOMING/01"
        })
        |> command(holding, "puff_seat")
        |> command(holding, "fashion", %{"text" => holding, "door" => "ROOMING/01"})
        |> command(holding, "regard_posture", %{"posture" => "CLASPING"})

      id = base["piece"]["id"]
      staged = command(base, holding, "stage_clasped", %{"id" => id})
      original = ClaspedPassage.active(staged)
      assert original["standing"] == "STAGING FOR STANDING"
      elected = command(staged, holding, "elect_pocket", %{"id" => second["key"]})
      data = %{"id" => second["key"], "preceding" => 3, "holding" => holding}

      assert {:error, _} =
               CardMotor.command(elected, :ft, "open_pocket", %{data | "preceding" => 2})

      assert {:error, _} =
               CardMotor.command(elected, :ft, "open_pocket", %{data | "holding" => "foreign"})

      pinned = command(elected, holding, "open_pocket", data)
      pin = ClaspedPassage.active(pinned)
      assert pin["standing"] == "PROVISIONALLY PINNED"
      refute pin["confirmation"]
      refute pin["finiteSecuring"]
      assert pin["aperture"]["index"] == 4
      assert pin["interimInterimTail"]["point"] == original["frame"]["yt"]

      ready =
        pinned
        |> command(holding, "elect_pocket", %{"id" => first["key"]})
        |> command(holding, "puff_seat")

      next = %{"id" => first["key"], "preceding" => 4, "holding" => holding}
      assert {:error, _} = CardMotor.command(ready, :ft, "open_pocket", next)

      assert {:error, _} =
               CardMotor.command(ready, :ft, "take_receiving_purchase", %{
                 "id" => "different",
                 "holding" => holding
               })

      carrying = command(ready, holding, "take_receiving_purchase", %{"id" => id})
      confirmed = command(carrying, holding, "open_pocket", next)
      assert [record] = ClaspedPassage.records(confirmed)
      assert record["standing"] == "RE-ZIPPERED"
      assert record["confirmation"]["point"] == pin["interimInterimTail"]["point"]
      assert record["confirmation"]["preceding"] == 4
      assert record["confirmation"]["turn"] == 5

      assert Map.take(record, ~w(material digest source frame aperture interimInterimTail)) ==
               Map.take(pin, ~w(material digest source frame aperture interimInterimTail))

      assert Map.has_key?(record["confirmation"], "nextPin")

      if next_pin = record["confirmation"]["nextPin"],
        do: refute(next_pin["point"] == record["confirmation"]["point"])

      assert record["receipt"] == nil and record["finiteSecuring"] == nil
      assert {:error, _} = CardMotor.command(confirmed, :ft, "open_pocket", next)
      assert {^confirmed, nil} = ClaspedPassage.advance(confirmed, nil, nil)

      signed = CardRelationings.point(record["confirmation"]["point"], "B")
      close(CardRelationings.native_point(signed, "B"), pin["interimInterimTail"]["point"])
    end
  end

  test "the signed perpendicularizing Return preserves native ideal and finite Monitor identities" do
    plates = Map.new(~w(A B), &{&1, AtRestIncidencePlate.read(CardMotor.initial(), &1)})

    for {chart, read} <- plates do
      square = read.pretend.square_pair
      assert square.normals_dot == 0
      assert_in_delta square.signed_degrees, -90, @epsilon
      close(square.axis, [1, 0, 0])
      assert square.corner_residual < @epsilon and square.inverse_residual < @epsilon
      assert square.seam == Enum.take(square.here.corners, 2)
      assert square.seam == Enum.take(square.monitor.corners, 2)

      for {actual, restored} <- Enum.zip(square.here.corners, square.restored),
          do: close(actual, restored)

      assert read.real.measured_support == nil and read.material_incidence == nil
      assert read.real.near.source == read.real.far.source
      refute read.real.near.native_depth == read.real.far.native_depth
      refute read.real.near.corners == square.monitor.corners
      refute read.origins.rays.eye.origin == read.origins.rays.light.origin
      assert_in_delta read.real.near.width, 2.4, @epsilon
      assert_in_delta read.real.near.height, 1.8, @epsilon
      close(square.here.center, CardRelationings.point([3, 2.4, -3], chart))
      close(square.monitor.center, CardRelationings.point([3, 0.4, -1], chart))
      close(List.last(square.here.basis), ClaspedSections.vector([0, 1, 0], chart))
      close(List.last(square.monitor.basis), ClaspedSections.vector([0, 0, -1], chart))
    end

    for side <- [:near, :far] do
      a = Map.fetch!(plates["A"].real, side)
      b = Map.fetch!(plates["B"].real, side)

      for {p, q} <- Enum.zip(a.corners, b.corners),
          do: close(p, CardRelationings.native_point(q, "B"))
    end
  end

  defp open(cards, holding, pocket, index) do
    cards
    |> command(holding, "puff_seat")
    |> command(holding, "elect_pocket", %{"id" => pocket["key"]})
    |> command(holding, "open_pocket", %{"id" => pocket["key"], "preceding" => index})
  end

  defp command(cards, holding, name, data \\ %{}) do
    assert {:ok, next} = CardMotor.command(cards, :ft, name, Map.put(data, "holding", holding))
    next
  end

  defp close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR279OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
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
  @database "psm_thirtieth_restep_cr279_xxvi"
  @fixture "test/browser/cr222_staged_harbor_fixture.exs"
  @executable "fdb08108e64b4bc19625f0a270276da151adb3e5"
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
