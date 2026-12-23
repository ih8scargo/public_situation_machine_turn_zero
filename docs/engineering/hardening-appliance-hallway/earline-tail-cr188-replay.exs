Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs", File.cwd!())

defmodule EarlineTailCR188Replay do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    CardMotor,
    AtRestConjoint,
    AtRestRegarding,
    ResponsiveApproach,
    FurnishingSurface,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_gobbs_bars_yt_earline_cr188_")
    File.chmod!(root, 0o700)
    app = :public_situation_machine_turn_zero

    for {key, value} <- [
          dev_routes: true,
          private_machine: [synthetic_restep: true, database: database, fixture_extents: 2]
        ] do
      previous = Application.fetch_env(app, key)
      Application.put_env(app, key, value)

      on_exit(fn ->
        case previous do
          {:ok, setting} -> Application.put_env(app, key, setting)
          :error -> Application.delete_env(app, key)
        end
      end)
    end

    for {key, value} <- [
          {"PSM_COMPOSITION_FIXTURE_DB", database},
          {"PSM_GROUNDWARD_CABINET_ROOT", root}
        ] do
      previous = System.get_env(key)
      System.put_env(key, value)

      on_exit(fn ->
        if previous, do: System.put_env(key, previous), else: System.delete_env(key)
      end)
    end

    :ok
  end

  alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile}
  alias PublicSituationMachineTurnZero.Workshop.{RoomFromHere, RoomRibbon}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1]

  @tag :tmp_dir
  @tag timeout: 150_000
  test "B-first own File and distinct authored Bearinging survive reciprocal SIX and stage" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    foreign = Fixture.profile()
    assert ft.owner != tf.owner

    furnish(
      ft,
      ["garden"],
      "garden-notes",
      "Inspect the registered finite Gate and retain its stop.",
      9
    )

    furnish(
      tf,
      ["garden", "plans"],
      "garden-log",
      "The finite Gate was inspected. The stop remains at its registered address.",
      17
    )

    assert {:error, :unauthorized_pathway} = region(ft, tf)
    {withdrawn, _} = offer(ft, tf)
    assert {:ok, %{revoked: true}} = pathway(ft, "revoke", %{"invitation" => withdrawn})
    assert {:error, :unauthorized_pathway} = pathway(tf, "receive", %{"invitation" => withdrawn})
    forward = convey(ft, tf, foreign)
    assert {:error, :unauthorized_pathway} = region(tf, ft)
    reverse = convey(tf, ft, foreign)
    refute forward["id"] == reverse["id"]
    refute forward["digest"] == reverse["digest"]

    assert {:ok, %{tuple_ships: a}} = region(ft, tf)
    assert {:ok, %{tuple_ships: b}} = region(tf, ft)
    assert a.id == b.id
    assert a.outward == b.inward and a.inward == b.outward
    assert a.outward.receipt == forward["id"] and b.outward.receipt == reverse["id"]
    assert a.outward.from == a.inward.toward and a.inward.from == a.outward.toward

    rows = saved_rows([ft, tf, foreign])

    for profile <- [ft, tf] do
      assert %{
               "index" => 1,
               "reciprocalSuccession" => %{
                 "isolatedExtent" => %{"opening" => 2, "issued" => 1, "remaining" => 1}
               }
             } = TheatreStanding.current_turn(cards(profile))
    end

    a_reads = verify_direction_reads(ft, tf, a)
    b_reads = verify_direction_reads(tf, ft, b)
    assert {:error, :unauthorized_pathway} = motor(foreign, ft, "A")
    assert {:error, :unauthorized_pathway} = pathway(tf, "region", motor_query(ft, "A"), "work")

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(
               tf.token,
               "personal",
               ["personal", -1, -1],
               "region",
               motor_query(ft, "A")
             )

    assert saved_rows([ft, tf, foreign]) == rows

    assert {:ok, entrance} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    assert {:error, :unauthorized} = Grounding.read(tf.token)
    tf = %{tf | token: entrance}
    assert verify_direction_reads(tf, ft, b) == b_reads
    assert verify_direction_reads(ft, tf, a) == a_reads

    for {incoming, outgoing} <- [
          {a_reads.inward, b_reads.outward},
          {b_reads.inward, a_reads.outward}
        ] do
      assert Enum.map(incoming, & &1.resolution) == Enum.map(outgoing, & &1.resolution)
    end

    assert saved_rows([ft, tf, foreign]) == rows

    prepare_harbor(ft, "A continuing independently from the retained Seat.")
    prepare_harbor(tf, "B continuing independently toward the TWO Screen.")

    assert {:ok, %{"id" => "personal"}, nil} =
             Grounding.ordinary_resources(tf.token, "personal", [], nil, turn_index(tf))

    assert {:authored, %{"id" => "garden-notes"}, ["garden"]} =
             AtRestConjoint.file_origin(cards(tf))

    assert {:acquired, %{"id" => "garden-log"} = file, ["garden", "plans"]} =
             AtRestConjoint.acquired_file_origin(AuthoredOrigin.read(cards(tf)))

    assert %{source: "Grounding.ordinary_resources/6", material_pinning: "held"} =
             PublicSituationMachineTurnZero.Architecture.TwoZeroLocalities.pointer(file)

    assert {:ok, _} = Fixture.appoint(ft.token, cards(ft))
    assert {:ok, _} = Fixture.appoint(tf.token, cards(tf))
    {to_tf, received_tf} = accept_harbor(ft, tf)
    {to_ft, received_ft} = accept_harbor(tf, ft)
    paired_rows = saved_rows([ft, tf, foreign])

    tf_stage = stage_b_first(tf, ft, foreign, to_tf, received_tf, b.inward)
    ft_stage = stage_b_first(ft, tf, foreign, to_ft, received_ft, a.inward)
    refute tf_stage.path.bearing.native == ft_stage.path.bearing.native
    assert_in_delta tf_stage.path.bearing.native, 50.986759909, 1.0e-9
    assert_in_delta ft_stage.path.bearing.native, 51.174230367, 1.0e-9
    assert tf_stage.receiving_here == ft_stage.supplying_here
    assert ft_stage.receiving_here == tf_stage.supplying_here
    assert saved_rows([ft, tf, foreign]) == paired_rows

    assert {:ok, token} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    tf = %{tf | token: token}
    assert stage_b_first(tf, ft, foreign, to_tf, received_tf, b.inward) == tf_stage
    assert saved_rows([ft, tf, foreign]) == paired_rows

    verify_native_direction(tf, "TF")
    verify_native_direction(ft, "FT")

    assert saved_rows([ft, tf, foreign]) == paired_rows
  end

  defp stage_b_first(owner, peer, outsider, invitation, receipt, line) do
    assert {:acquired, descriptor, path} =
             AtRestConjoint.acquired_file_origin(AuthoredOrigin.read(cards(peer)))

    id = descriptor["id"]
    revision = descriptor["revision"]

    assert {:ok, folder, file} =
             Grounding.ordinary_resources(peer.token, "personal", path, id, 0, revision: revision)

    assert is_map(folder)
    assert file["revision"] == line.file["revision"]

    assert {:error, :resource} =
             Grounding.ordinary_resources(peer.token, "personal", path, id, 0,
               standing: ["personal", -1, -1]
             )

    assert {:error, :resource} =
             Grounding.ordinary_resources(peer.token, "personal", path, id, 0,
               revision: "wrong-revision"
             )

    [b, a] =
      for chart <- ~w(B A) do
        center = receipt.projected_hailing.charts[chart].own_two

        request = %{
          "chart" => chart,
          "invitation" => invitation,
          "registration" => receipt.registration,
          "center" => center,
          "direction" => "inward",
          "pathway_receipt" => line.receipt,
          "term" => line.term
        }

        assert {:ok, %{stage: stage}} = harbor(owner, "stage-center", request)
        assert {:ok, %{stage: ^stage}} = harbor(owner, "stage-center", request)
        assert {:error, :unauthorized_pathway} = harbor(peer, "stage-center", request)
        assert {:error, :unauthorized_pathway} = harbor(outsider, "stage-center", request)

        for input <- [
              %{"center" => stage.supplying_here.center},
              %{"direction" => "outward"},
              %{"chart" => "C"},
              %{"term" => "wrong"},
              %{"pathway_receipt" => "wrong"}
            ] do
          assert {:error, :unauthorized_pathway} =
                   harbor(owner, "stage-center", Map.merge(request, input))
        end

        assert stage.center.point == center and stage.bar.toward == center
        assert stage.path.receipt == line.receipt and stage.path.road == line.chaining.road
        assert stage.path.term == line.term and stage.path.file["revision"] == file["revision"]
        assert stage.path.folder == path
        assert stage.receiving_here.grounding != stage.supplying_here.grounding
        assert stage.turn == 1 and stage.acquisition == nil
        assert %{inside: true} = stage.six.cut.hit
        assert stage.six.cut.radial_clearance > 1.36
        assert_in_delta stage.u13.workshop.forward.parameter, 0.6, 1.0e-12
        assert_in_delta stage.u13.workshop.reverse.parameter, 0.4, 1.0e-12
        stage
      end

    assert norm(sub(CardRelationings.native_point(b.center.point, "B"), a.center.point)) < 1.0e-12
    assert b.center.corners == Enum.map(a.center.corners, &CardRelationings.point(&1, "B"))
    assert b.path.bearing.signed == -a.path.bearing.signed
    assert b.path.bearing.native == a.path.bearing.native
    assert_in_delta a.six.cut.hit.parameter + b.six.cut.hit.parameter, 1.0, 1.0e-12

    assert norm(sub(CardRelationings.native_point(b.six.cut.hit.point, "B"), a.six.cut.hit.point)) <
             1.0e-12

    a
  end

  defp verify_native_direction(profile, label) do
    native = cards(profile)
    source = AtRestRestep.read(native, "personal", nil)

    [b, a] =
      for {chart, role} <- [{"B", :tf}, {"A", :ft}] do
        receiver = AtRestRegarding.receiver(source.prepared || source.acquired, chart)

        reads =
          for ordinal <- 0..9 do
            assert {:ok, selected} =
                     CardMotor.command(native, role, "card", %{"ordinal" => ordinal})

            origin = CardMotor.originating_bar(selected, chart, receiver)
            directed = CardMotor.regard_sacral(selected, origin, receiver, "two-to-sacral")
            assert directed.direction.from == origin.two.registered_cross
            assert directed.direction.toward == origin.zero.pivot

            for section <- directed.direction.sections do
              assert section.incidence.locality == "shared finite vertex"
              assert_in_delta section.incidence.parameter, 1.0, 1.0e-12
            end

            assert CardMotor.regard_sacral(selected, origin, receiver, "unappointed-bearing") ==
                     nil

            medium = directed.medium.two

            case medium.disposition do
              :coplanar ->
                assert %{extent: extent, ordered: [start, _]} = medium.coplanar_interval
                assert start == directed.planes.recepting_framing.origin
                assert extent > 0

              :parallel ->
                assert medium.finite == false and medium.coplanar_interval == nil
                assert [first, last] = medium.signed_depths
                assert_in_delta first, last, 1.0e-12
                assert abs(first) > 1.0e-9
            end

            directed
          end

        assert [same] = Enum.uniq(reads)

        IO.puts(
          "#{label} #{chart} MEDIUM: #{same.medium.two.disposition}; depth #{inspect(same.medium.two.signed_depths)}; extent #{inspect(get_in(same, [:medium, :two, :coplanar_interval, :extent]))}"
        )

        same
      end

    assert norm(sub(CardRelationings.native_point(b.direction.toward, "B"), a.direction.toward)) <
             1.0e-12

    assert norm(sub(CardRelationings.native_point(b.direction.from, "B"), a.direction.from)) <
             1.0e-12

    assert b.medium.two.disposition == a.medium.two.disposition
  end

  @tag :tmp_dir
  test "eight original signed survey addresses remain distinct and return in B-first order" do
    expected = [
      50.710593,
      18.434949,
      -29.054604,
      -78.690068,
      -144.462322,
      156.801409,
      122.471192,
      84.805571
    ]

    grounding = CardMotor.originating_bar(CardMotor.initial(), "A", nil).zero.ground
    five = FurnishingSurface.fifth_projection("A")
    assert grounding == [3, 0, -3]
    assert five.zero == [3, 0, -2]
    assert_in_delta five.angle, :math.pi() / 4, 1.0e-12
    assert norm(sub(five.point, [8, 4.414213562373095, -0.5857864376269049])) < 1.0e-12

    assert FurnishingSurface.fifth_projection("B").point ==
             CardRelationings.point(five.point, "B")

    doors = ResponsiveApproach.source()["doors"]
    assert length(doors) == 8

    for {{door, bearing}, index} <- Enum.with_index(Enum.zip(doors, expected), 1) do
      assert door["id"] == "ROOMING/0#{index}"
      assert is_binary(door["source"])
      assert length(door["points"]) == 4
      [x, _, z] = door["bearing"]
      assert_in_delta :math.atan2(x, z) * 180 / :math.pi(), bearing, 1.0e-6

      for point <- door["points"] do
        signed = CardRelationings.point(point, "B")
        assert norm(sub(CardRelationings.native_point(signed, "B"), point)) < 1.0e-12
      end
    end
  end

  @tag :tmp_dir
  test "the original R toe and M source survive B-first Regarding, rigid course transport and Return" do
    state = RoomFromHere.new()
    baseline = RoomFromHere.model(state)
    r0 = letter_piece(baseline, "doorway:letter-R")
    m0 = letter_piece(baseline, "room:M")
    assert r0.source_identity == "doorway:letter-R"
    refute r0.source_identity == m0.source_identity

    assert {:ok, active} =
             RoomFromHere.change(state, state.revision, {:letter_inspection, :activate})

    assert {:ok, bfirst} = RoomFromHere.change(active, active.revision, {:letter_bearing, 90})
    assert {:ok, posed} = RoomFromHere.change(bfirst, bfirst.revision, {:letter_curvature, 0.5})
    assert {:error, :stale} = RoomFromHere.change(posed, state.revision, {:letter_bearing, 10})

    assert {:error, :unsupported_letter_inspection} =
             RoomFromHere.change(posed, posed.revision, {:letter_bearing, 180})

    assert {:error, :unit_letter_puffing_acceptance_unbound} =
             RoomFromHere.change(posed, posed.revision, {:letter_inspection, :puff})

    for view <- [active, bfirst, posed] do
      model = RoomFromHere.model(view)
      read = model.letter_inspection
      assert model.source_digest == baseline.source_digest
      assert letter_piece(model, "doorway:letter-R").source_geometry == r0.source_geometry
      assert letter_piece(model, "room:M").source_geometry == m0.source_geometry
      assert read.source_hash == baseline.letter_inspection.source_hash
      assert read.toe.id == "specimen:R:1/leading-toe/end-cap"
      assert read.toe.source_face_index == 25
      assert norm(sub(read.toe.source_point, [3.26, 2.05, -1.04])) < 1.0e-12
      assert read.allocation.measure == [1, 1, 1]

      assert read.curvature.source == "doorway:inner-u" and
               length(read.curvature.source_course) == 33

      assert read.curvature.local_discrete_curvature > 0
      assert read.gate.actual_curvature_standing == false
      assert read.gate.acquired_delta == 0
    end

    model = RoomFromHere.model(posed)
    pose = model.letter_inspection.material_pose

    for {source, target} <-
          Enum.zip(
            r0.source_geometry.vertices,
            letter_piece(model, "doorway:letter-R").geometry.vertices
          ) do
      in_b = CardRelationings.point(target, "B")
      native = CardRelationings.native_point(in_b, "B")

      restored =
        RoomRibbon.rotate(sub(native, pose.origin), pose.axis, -pose.degrees * :math.pi() / 180)

      assert norm(sub(restored, source)) < 1.0e-10
    end

    assert {:ok, closed} = RoomFromHere.change(posed, posed.revision, {:doorway, :trace})
    returned = RoomFromHere.model(closed)
    refute returned.letter_inspection.active
    assert returned.source_digest == baseline.source_digest
    assert letter_piece(returned, "doorway:letter-R").geometry == r0.geometry
    assert returned.acquisition.index_delta == 0
  end

  @tag :tmp_dir
  test "the historical C I T M display is separate from missing W and V source definitions" do
    source = File.read!("assets/js/workshop/inspection.js")

    [_, font] =
      Regex.run(
        ~r/^const font=\{([^
]+)\}/m,
        source
      )

    patterns = Regex.scan(~r/([A-Z]):\[([^\]]+)\]/, font, capture: :all_but_first)

    dictionary =
      Map.new(patterns, fn [letter, values] ->
        {letter, Regex.scan(~r/[01]{5}/, values) |> List.flatten()}
      end)

    assert %{
             "C" => ["01111", "11000", "11000", "11000", "11000", "11000", "01111"],
             "I" => ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
             "T" => ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
             "M" => ["10001", "11011", "11111", "11111", "11011", "11011", "11011"]
           } = dictionary

    for letter <- ~w(W V), do: refute(Map.has_key?(dictionary, letter))
  end

  defp letter_piece(model, id), do: Enum.find(model.pieces, &(&1.id == id))

  defp prepare_harbor(%{token: token} = profile, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => to_string(turn_index(profile)),
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    assert {:ok, _} =
             AtRestRestep.regard(
               token,
               cards(profile),
               "personal",
               if(turn_index(profile) == 0, do: 9, else: 17)
             )

    plan = FurnishingSurface.ordinary_proposal(cards(profile))

    assert {:ok, _} =
             Fixture.event(token, "ordinary_square", %{"index" => 3, "bearing" => plan["bearing"]})

    for locality <- ~w(one two) do
      assert {:ok, read} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => read["stringRevision"]
               })
    end
  end

  defp accept_harbor(from, toward) do
    source = %{"kind" => "acquired", "chart" => "A"}
    assert {:ok, %{harbor: own}} = harbor(from, "own", source)

    section =
      if own.occasion do
        own
      else
        selection =
          Map.merge(source, %{
            "binding" => own.source,
            "occasion" => own.occasion,
            "bearing" => "provision",
            "start" => 3,
            "count" => 8
          })

        assert {:ok, %{guard: inquiry}} = harbor(from, "inquire", selection)

        assert {:ok, %{harbor: selected}} =
                 harbor(from, "fashion", Map.put(selection, "guard", inquiry))

        selected
      end

    offer =
      Map.merge(source, %{
        "binding" => section.source,
        "occasion" => section.occasion,
        "includeSection" => true,
        "pupil" => toward.name
      })

    assert {:ok, %{guard: prepared}} = harbor(from, "prepare", offer)

    assert {:ok, %{invitation: invitation}} =
             harbor(from, "hail", Map.put(offer, "guard", prepared))

    request = %{"invitation" => invitation}
    index = turn_index(toward)

    assert {:ok, %{review: %{turn: ^index, prepared_receiver: prepared}, guard: guard}} =
             harbor(toward, "metadata", request)

    assert prepared.frame == local_frame(toward)["identity"]

    assert {:error, :unauthorized_pathway} =
             harbor(
               toward,
               "respond",
               Map.merge(request, %{"answer" => "receive-hailing", "guard" => "stale"})
             )

    assert {:ok, %{receipt: receipt}} =
             harbor(
               toward,
               "respond",
               Map.merge(request, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert receipt.issuing.turn == turn_index(from) and receipt.receiving.turn == index
    assert {:ok, %{receipt: ^receipt}} = harbor(toward, "metadata", request)
    {invitation, receipt}
  end

  defp harbor(%{token: token}, action, request) do
    assert {:ok, state} = Grounding.read(token)
    guard = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]

    Grounding.harbor_exchange(
      token,
      "personal",
      guard,
      action,
      Map.put(request, "purpose", "harbor-regard")
    )
  end

  defp verify_direction_reads(owner, peer, relation) do
    assert {:error, :unauthorized_pathway} =
             pathway(owner, "visit", %{"id" => relation.outward.receipt})

    assert {:ok, visit} = pathway(peer, "visit", %{"id" => relation.outward.receipt})
    assert visit.from == relation.outward.from and visit.toward == relation.outward.toward
    assert visit.term == relation.outward.term

    views =
      for direction <- ~w(inward outward), into: %{} do
        {line, wrong} =
          if direction == "inward",
            do: {relation.inward, relation.outward},
            else: {relation.outward, relation.inward}

        pair =
          for chart <- ~w(A B) do
            assert {:ok, %{motor: %{direction: ^direction} = view}} =
                     motor(owner, peer, chart, %{
                       "direction" => direction,
                       "receipt" => line.receipt,
                       "term" => line.term
                     })

            verify_resolution(view, relation.id, line, chart)

            for substitution <- [%{"receipt" => wrong.receipt}, %{"term" => wrong.term}] do
              assert {:ok, %{motor: %{refusal: _}}} =
                       motor(
                         owner,
                         peer,
                         chart,
                         Map.merge(%{"direction" => direction}, substitution)
                       )
            end

            view
          end

        [a, b] = pair
        assert a.card["returnTo"] == b.card["id"] and b.card["returnTo"] == a.card["id"]

        assert b.resolution.finite_receiver ==
                 Enum.map(a.resolution.finite_receiver, &CardRelationings.point(&1, "B"))

        assert norm(
                 sub(
                   CardRelationings.native_point(b.resolution.law.hit.point, "B"),
                   a.resolution.law.hit.point
                 )
               ) < 1.0e-12

        assert_in_delta a.resolution.law.hit.parameter + b.resolution.law.hit.parameter,
                        1.0,
                        1.0e-12

        assert_in_delta a.resolution.law.hit.signed + b.resolution.law.hit.signed, 0.0, 1.0e-12
        {String.to_existing_atom(direction), pair}
      end

    assert {:ok, %{motor: a}} = motor(owner, peer, "A")
    assert a == hd(views.inward)

    assert {:ok, %{motor: %{refusal: _}}} =
             motor(owner, peer, "A", %{"direction" => "unavailable"})

    assert {:ok, %{motor: %{refusal: _}}} = motor(owner, peer, "C")
    views
  end

  defp verify_resolution(view, relation_id, line, chart) do
    assert %{
             relation: ^relation_id,
             chart: ^chart,
             resolution: %{
               law: law,
               occurrence: occurrence,
               finite_receiver: [_, _, _, _] = screen
             }
           } = view

    assert occurrence ==
             line
             |> Map.take([:receipt, :file, :from, :toward, :turn, :term, :station, :chaining])
             |> Map.put(:holding, "personal")

    assert screen ==
             Enum.map(
               line.receiving_geometry.corners,
               &CardRelationings.point(CardRelationings.native_point(&1, "B"), chart)
             )

    assert law.scope == "Regarding" and law.chart == chart
    assert law.inverse_residual < 1.0e-12
    assert %{inside: true, uv: [u, v]} = law.hit
    assert law.segment == [3, 4]
    assert u > 0 and u < 1 and v > 0 and v < 1
    assert law.radial_clearance > 1.36
  end

  defp local_frame(%{token: token}) do
    assert {:ok, %{"frame" => frame}} = Grounding.rooming_fashion(token, "personal", "read", nil)
    frame
  end

  defp turn_index(profile),
    do: (TheatreStanding.current_turn(cards(profile)) || %{})["index"] || 0

  defp saved_rows(profiles), do: Enum.map(profiles, &Repo.get!(Standing, &1.owner))

  defp motor(owner, peer, chart, extra \\ %{}),
    do: pathway(owner, "region", motor_query(peer, chart, extra))

  defp motor_query(peer, chart, extra \\ %{}),
    do: %{
      "pupil" => peer.name,
      "purpose" => "paired-eighth",
      "motor" => Map.merge(%{"chart" => chart, "ordinal" => 6}, extra)
    }

  defp furnish(%{token: token}, path, id, text, pivot) do
    entered = cards(%{token: token})
    binding = InauguralComingAboard.successor_candidate(entered)

    {:ok, prospect} =
      InauguralComingAboard.successor_prospect(
        entered,
        Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert {:ok, _} =
             Fixture.event(token, "inaugural_successor", %{
               "lock" => prospect,
               "face" => "A",
               "expected_sequence" => entered["sequence"],
               "expected_holding" => "personal"
             })

    assert {:ok, _, file} = Grounding.ordinary_resources(token, "personal", path, id, 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => file}
             })

    assert {:ok, _} = AtRestRestep.regard(token, cards(%{token: token}), "personal", pivot)

    for locality <- ~w(one two) do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end

    assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

    assert {:ok, staged} =
             room(token, %{
               "action" => "pending",
               "locality" => "two",
               "draft" => current["record"]["two"]["id"]
             })

    pending = staged["record"]["pending"]

    assert {:ok, _} =
             room(token, %{
               "action" => "elect",
               "pending" => pending["id"],
               "receiver" => pending["preparedReceiver"]
             })

    assert {:ok, lock} = AtRestRestep.lock(token, cards(%{token: token}), "personal")

    assert {:ok, _} =
             AtRestRestep.sweep(token, cards(%{token: token}), "personal", lock, %{
               "token" => lock.token,
               "face" => "A",
               "from" => [300, 0],
               "toward" => [300, 54]
             })

    assert %{"index" => 1} = TheatreStanding.current_turn(cards(%{token: token}))
  end

  defp room(token, request) do
    assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

    Grounding.rooming_operation(
      token,
      :ft,
      "personal",
      nil,
      Map.merge(request, %{
        "expected" => current["revision"],
        "frame" => current["frame"]["identity"]
      })
    )
  end

  defp offer(from, toward) do
    request = %{
      "purpose" => "situation-pathway",
      "pupil" => toward.name,
      "paired" => true,
      "acquired" => true
    }

    assert {:ok, %{prepared: prepared, conditioning: %{derivative: derivative}}} =
             pathway(from, "preview", request)

    assert %{
             "paired" => true,
             "file" => %{"revision" => revision},
             "course" => %{"order" => marks}
           } =
             derivative

    assert is_binary(revision) and is_binary(marks) and byte_size(marks) == 64

    assert {:ok, %{invitation: invitation}} =
             pathway(from, "offer", Map.put(request, "prepared", prepared))

    {invitation, derivative}
  end

  defp convey(from, toward, foreign) do
    {invitation, derivative} = offer(from, toward)
    input = %{"invitation" => invitation}
    issued = Enum.map([from, toward, foreign], &Repo.get!(Standing, &1.owner))

    for action <- ~w(regard receive) do
      assert {:error, :unauthorized_pathway} = pathway(foreign, action, input)
      assert {:error, :unauthorized_pathway} = pathway(toward, action, input, "work")
    end

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(
               toward.token,
               "personal",
               ["personal", -1, -1],
               "regard",
               input
             )

    assert {:ok, %{hailing: hailing}} = pathway(toward, "regard", input)
    assert hailing.originating.rooming == derivative["from"]
    assert hailing.receiving.rooming == derivative["toward"]
    assert hailing.term == derivative["digest"]
    assert hailing.source == derivative["file"]
    refute Map.has_key?(hailing, :derivative)
    refute Map.has_key?(hailing, :text)
    assert Enum.map([from, toward, foreign], &Repo.get!(Standing, &1.owner)) == issued
    assert {:ok, %{received: ^derivative}} = pathway(toward, "receive", input)
    assert {:error, :unauthorized_pathway} = pathway(from, "revoke", input)
    assert {:error, :unauthorized_pathway} = pathway(toward, "receive", input)
    assert {:ok, %{receipts: [^derivative]}} = pathway(toward, "read", %{})
    assert {:ok, %{receipts: []}} = pathway(foreign, "read", %{})
    assert {:ok, visit} = pathway(toward, "visit", %{"id" => derivative["id"]})
    assert visit.from == derivative["from"] and visit.toward == derivative["toward"]

    for key <- ~w(order count term road standing seventh turn) do
      assert Map.fetch!(visit, String.to_existing_atom(key)) ==
               Map.fetch!(derivative["course"], key)
    end

    assert visit.chart == "B"

    assert visit.signed ==
             Enum.map(
               derivative["course"]["seventh"]["carried"],
               &CardRelationings.point(&1, "B")
             )

    derivative
  end

  defp region(from, toward),
    do: pathway(from, "region", %{"pupil" => toward.name, "purpose" => "paired-eighth"})

  defp cards(%{token: token}), do: Grounding.diorama_standing(token).cards

  defp pathway(%{token: token}, action, request, scope \\ "personal") do
    assert {:ok, state} = Grounding.read(token)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    Grounding.situation_pathway(token, scope, expected, action, request)
  end
end
