# Run from the pinned Gobbs executable, using the disposable CR-285 test database.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR285SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestScene,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    FurnishingSurface,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr281_xxv_cr285")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => database
    }

    previous = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    old_routes = Application.fetch_env(@app, :dev_routes)
    old_launch = Application.fetch_env(@app, :private_machine)
    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)

    Application.put_env(@app, :private_machine,
      database: database,
      synthetic_restep: false,
      constitutional_succession: true
    )

    on_exit(fn ->
      for {key, value} <- previous do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      restore(:dev_routes, old_routes)
      restore(:private_machine, old_launch)
    end)

    :ok
  end

  test "B author to A recipient retains one owned original through both signed starts", %{
    conn: conn
  } do
    exercise(conn, "B", ["A", "B"])
  end

  test "A author to B recipient independently retains one owned original through both signed starts",
       %{conn: conn} do
    exercise(conn, "A", ["B", "A"])
  end

  defp exercise(conn, author_chart, charts) do
    author = Fixture.profile()
    recipient = Fixture.profile()
    stranger = Fixture.profile()
    refute author.owner == recipient.owner

    prepare(recipient, "Receiver's own authored frame")
    save(recipient)
    author_file = prepare(author, "ABNN authored source and ordered marks")
    authored_draft = cards(author)
    source_frame = FurnishingSurface.ordinary_proposal(authored_draft)["authoringFrame"]

    assert %{
             "plane" => %{"center" => center, "basis" => axes},
             "region" => region,
             "revision" => revision
           } = source_frame

    ledger = FurnishingSurface.read(authored_draft)["authoredMarks"]
    assert ledger["revision"] == revision and ledger["region"] == region
    [first, second] = Enum.slice(ledger["marks"], 2, 2)
    assert {first["mark"], second["mark"]} == {"N", "N"}
    assert {first["address"], second["address"]} == {3, 4}
    refute first["identity"] == second["identity"]
    verify_formula(center, axes)

    # This deliberately seeds only the supplier's separate antecedent.
    launch = Application.fetch_env!(@app, :private_machine)

    try do
      Application.put_env(@app, :private_machine, Keyword.put(launch, :synthetic_restep, true))
      acquire(author)
    after
      Application.put_env(@app, :private_machine, launch)
    end

    refute AtRestRestep.synthetic?()

    supplier_turn = TheatreStanding.current_turn(cards(author))
    assert supplier_turn["index"] == 1

    assert %{"standing" => "bound", "record" => authored_origin} =
             AuthoredOrigin.read(cards(author))

    assert authored_origin["authoredRevision"] == revision
    assert authored_origin["descriptor"]["id"] == author_file["id"]
    assert authored_origin["acquisition"]["turn"] == 1
    refute Map.has_key?(authored_origin, "material_point")
    refute Map.has_key?(authored_origin, "material_datum")
    invitation = offer(author, recipient, author_chart)

    assert {:ok, %{received: content}} =
             cartridge(recipient, "receive", cartridge_offer(author, recipient, true))

    assert {:ok, %{guard: guard}} = exchange(recipient, "metadata", invitation)
    response = Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
    assert {:ok, %{receipt: hailing}} = exchange(recipient, "respond", response)
    [start | _] = charts

    assert %{bearing: %{degrees: bearing}} =
             Grounding.here_engaging(recipient.token, @holding, expected(recipient), start)

    assert {:ok, _} =
             Fixture.event(recipient.token, "ordinary_square", %{
               "index" => 3,
               "bearing" => bearing
             })

    packet = stage_packet(invitation, hailing, start)
    assert {:ok, %{stage: _}} = exchange(recipient, "stage-center", packet)
    assert {:ok, %{ordinary_five: elected}} = center(recipient, packet, "elect-five")
    assert {:error, _} = center(recipient, packet, "elect-five")
    assert {:error, :unauthorized_pathway} = center(stranger, packet, "read-five")
    before = snapshot(recipient)

    observations =
      Enum.map(charts, fn chart ->
        restored = authenticate(recipient)
        packet = stage_packet(invitation, hailing, chart)
        assert {:ok, %{stage: stage}} = center(restored, packet, "read-center")
        assert {:ok, %{ordinary_five: five}} = center(restored, packet, "read-five")
        assert stage.path.receipt == content["id"] and stage.path.term == content["digest"]
        verify_receiving(stage, five, elected, author_file)
        other_chart = if chart == "A", do: "B", else: "A"

        assert {:error, :unauthorized_pathway} =
                 center(restored, Map.put(packet, "chart", other_chart), "read-five")

        assert {:error, :unauthorized_pathway} =
                 center(restored, Map.put(packet, "term", "superseded term"), "read-five")

        view = mount_receiver(conn, restored)
        request = stage_view(view, packet, stage.registration)
        try_return(view, request, stage)
        # A new live mount restores the elected receipt from the authorized source.
        reloaded = mount_receiver(conn, authenticate(recipient))
        renewed = stage_view(reloaded, packet, stage.registration)
        render_hook(reloaded, "at-rest-incoming-five", Map.put(renewed, :action, "read-five"))
        assert_reply(reloaded, %{ordinary_five: ^five})
        {chart, {five, reloaded, renewed, packet}}
      end)
      |> Map.new()

    {a, _, _, _} = observations["A"]
    {b, _, _, _} = observations["B"]
    assert a.receipt == b.receipt and a.screen == b.screen

    Enum.zip_with(
      [b.retained_four.point | b.retained_four.corners],
      [a.retained_four.point | a.retained_four.corners],
      fn p, q -> assert_close(CardRelationings.native_point(p, "B"), q) end
    )

    assert snapshot(recipient) == before
    assert {:ok, %{withdrawn: true}} = exchange(author, "withdraw", invitation)

    for chart <- charts do
      {_five, view, signed, packet} = observations[chart]
      render_hook(view, "at-rest-incoming-five", Map.put(signed, :action, "return-five"))
      assert_reply(view, %{refusal: reason})
      assert is_binary(reason)
      fresh = authenticate(recipient)
      assert {:error, :unauthorized_pathway} = center(fresh, packet, "read-five")
      after_reload = mount_receiver(conn, fresh)
      context = current_context(after_reload)

      render_hook(
        after_reload,
        "at-rest-harbor-exchange",
        context
        |> Map.merge(packet)
        |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
      )

      assert_reply(after_reload, %{refusal: refused})
      assert is_binary(refused)
    end

    assert snapshot(recipient) == before
    assert TheatreStanding.current_turn(cards(recipient)) == nil
    assert TheatreStanding.current_turn(cards(author)) == supplier_turn

    IO.puts(
      "CR-285 ordinary owner direction #{author_chart} to #{start}: #{Enum.join(charts, ", ")} starts, reentry and withdrawal passed"
    )
  end

  defp verify_receiving(stage, five, elected, file) do
    assert stage.turn == 0 and stage.acquisition == nil
    assert five.receipt == elected.receipt and five.screen == elected.screen
    assert five.source.extent == [3, 10]
    assert String.starts_with?(five.source.particular, "NN")
    assert five.source.file["id"] == file["id"]
    assert five.retained_four == Map.take(stage.center, [:point, :corners])

    assert Map.keys(five.source) |> Enum.sort() == [
             :extent,
             :file,
             :particular,
             :reference,
             :turn
           ]

    joined = five.purchase_section.engaging_menting
    placement = joined.authored_placement
    assert placement.scope.author != placement.scope.recipient
    assert placement.scope.five_receipt == five.receipt and placement.scope.screen == five.screen
    assert placement.scope.extent == [3, 10]
    assert placement.scope.source.term == five.term and placement.scope.source.road == five.road
    assert placement.prepared_center == stage.center.point
    assert placement.first_missing == ["material_point", "material_datum"]
    assert placement.material_point == nil and placement.material_datum == nil
    assert placement.out_reading.after == nil and placement.out_reading.effect == :none
    assert placement.out_reading.return == stage.center.corners

    attachment = five.purchase_section.zero_i.purchasing_surface.five_mounting
    assert attachment.receipt == five.receipt and attachment.grant == five.source.reference
    assert attachment.first_missing == five.purchase_section.first_missing
    assert attachment.first_missing =~ "particular Purchasing Point"
    refute attachment.first_missing =~ "datum"

    assert Enum.all?(
             Map.take(attachment, [
               :material_point,
               :material_datum,
               :ordered_vertices,
               :seat_transform,
               :support
             ]),
             fn {_, value} -> value == nil end
           )

    station = five.purchase_section.station_registration

    assert station.actual_material.knowledge == :unknown and
             station.actual_datum.knowledge == :unknown

    assert stage.station_registration.ribbon_registration.joint.original_material_datum == nil
    assert stage.station_registration.ribbon_registration.passage.pin.original == nil
    assert joined.acquisition == nil
    refute Map.has_key?(placement.scope, :authoring_frame)
    refute Map.has_key?(placement.scope.source, :authoring_frame)
  end

  defp verify_formula(origin, axes) do
    for [q, label] <- [[[0, 0, 0], :center], [[0.19, -0.13, 0], :off_center]] do
      point = CardThreshold.resolve(q, origin, axes)
      assert_close(CardThreshold.chart(point, origin, axes), q)
      if label == :center, do: assert_close(point, origin), else: refute(point == origin)

      b = CardRelationings.point(point, "B")
      signed_origin = CardRelationings.point(origin, "B")
      signed_axes = Enum.map(axes, &ClaspedSections.vector(&1, "B"))
      assert_close(CardThreshold.resolve(q, signed_origin, signed_axes), b)
      assert_close(CardThreshold.chart(b, signed_origin, signed_axes), q)
      assert_close(CardRelationings.native_point(b, "B"), point)

      if label == :off_center do
        [u, v, w] = signed_axes
        wrong = CardThreshold.resolve(q, signed_origin, [u, Enum.map(v, &(-&1)), w])
        assert norm(sub(wrong, b)) > 0.2
      end
    end
  end

  defp mount_receiver(conn, recipient) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr285-review-fixture",
      "tenth_machine_owner" => recipient.token,
      "steward_profile_name" => recipient.name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    view
  end

  defp current_context(view) do
    source = Enum.find(AtRestScene.read().things, &(&1.id == "ninth-perch")).source
    render_hook(view, "at-rest-context", %{"restore" => "ninth-perch", "source" => source})
    assert_reply(view, %{context: %{selected: %{source: ^source}} = current})

    current
    |> Map.take([:scope, :geometry_revision, :receiver_revision])
    |> Map.put(:source, source)
  end

  defp stage_view(view, packet, registration) do
    context = current_context(view)

    render_hook(
      view,
      "at-rest-harbor-exchange",
      context
      |> Map.merge(packet)
      |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{stage: %{registration: ^registration}, center_clip: clip})
    Map.merge(context, %{chart: packet["chart"], reference: clip})
  end

  defp try_return(view, request, stage) do
    retain = %{target: "monitor-reliable", action: "reference", phase: "preview"}
    render_hook(view, "at-rest-center-clip", Map.merge(request, retain))

    assert_reply(view, %{
      reference_phase: :preview,
      reference_stamp: stamp,
      reference_read: monitor
    })

    restore = [stage.center.point]
    assert monitor.out_reading.return == restore

    exchange = %{target: "finished-table", phase: "hold", reference_stamp: stamp}
    render_hook(view, "at-rest-center-clip", Map.merge(request, Map.merge(retain, exchange)))
    assert_reply(view, %{out_reading: %{after: nil, return: ^restore}})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, Map.merge(retain, %{phase: "hold", reference_stamp: stamp}))
    )

    assert_reply(view, %{reference_phase: :held, reference_stamp: hold})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, Map.merge(retain, %{phase: "regard", reference_stamp: hold}))
    )

    assert_reply(view, %{reference_read: ^monitor})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, Map.merge(retain, %{target: "finished-table"}))
    )

    assert_reply(view, %{reference_phase: :preview, reference_read: table})
    assert table.from == monitor.from and table.toward != monitor.toward
    assert table.out_reading.effect == :none and table.out_reading.return == restore

    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "return-five"))
    four = Map.take(stage.center, [:point, :corners])
    assert_reply(view, %{returned: ^four})
  end

  defp authenticate(profile) do
    assert {:ok, token} =
             CoStewardingProfile.authenticate(profile.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    %{profile | token: token}
  end

  defp assert_close(left, right), do: assert(norm(sub(left, right)) < @tolerance)

  defp snapshot(profile), do: Repo.get!(Standing, profile.owner)

  defp cartridge_offer(from, toward, acquired) do
    request = %{"pupil" => toward.name, "purpose" => "situation-pathway"}

    assert {:ok, %{prepared: prepared}} =
             Grounding.situation_pathway(
               from.token,
               @holding,
               expected(from),
               "preview",
               Map.put(request, "acquired", acquired)
             )

    assert {:ok, %{invitation: invitation}} =
             Grounding.situation_pathway(
               from.token,
               @holding,
               expected(from),
               "offer",
               Map.put(request, "prepared", prepared)
             )

    invitation
  end

  defp cartridge(profile, action, invitation),
    do:
      Grounding.situation_pathway(profile.token, @holding, expected(profile), action, %{
        "invitation" => invitation
      })

  defp restore(key, {:ok, value}), do: Application.put_env(@app, key, value)
  defp restore(key, :error), do: Application.delete_env(@app, key)

  defp expected(profile) do
    {:ok, state} = Grounding.read(profile.token)
    [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
  end

  defp cards(profile), do: Grounding.diorama_standing(profile.token).cards

  defp prepare(profile, text) do
    native = cards(profile)
    candidate = InauguralComingAboard.successor_candidate(native)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        native,
        Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert {:ok, _} =
             Fixture.event(profile.token, "inaugural_successor", %{
               "lock" => lock,
               "face" => "A",
               "expected_sequence" => native["sequence"],
               "expected_holding" => @holding
             })

    assert {:ok, _, file} =
             Grounding.ordinary_resources(profile.token, @holding, ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(profile.token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    file
  end

  defp save(profile) do
    for locality <- ~w(one two) do
      assert {:ok, read} = Grounding.rooming_fashion(profile.token, @holding, "read", nil)

      assert {:ok, _} =
               operate(profile, read, "save", %{
                 "locality" => locality,
                 "digest" => read["stringRevision"]
               })
    end
  end

  defp acquire(profile) do
    assert {:ok, _} = AtRestRestep.regard(profile.token, cards(profile), @holding, 9)
    save(profile)
    arm(profile)

    assert {:ok, lock} = AtRestRestep.lock(profile.token, cards(profile), @holding)

    assert {:ok, _} =
             AtRestRestep.sweep(profile.token, cards(profile), @holding, lock, %{
               "token" => lock.token,
               "face" => "A",
               "from" => [300, 0],
               "toward" => [300, 54]
             })

    assert %{"index" => 1} = TheatreStanding.current_turn(cards(profile))
    assert {:ok, _} = Fixture.appoint(profile.token, cards(profile))
  end

  defp arm(profile) do
    assert {:ok, read} = Grounding.rooming_fashion(profile.token, @holding, "read", nil)

    assert {:ok, staged} =
             operate(profile, read, "pending", %{
               "locality" => "two",
               "draft" => read["record"]["two"]["id"]
             })

    pending = staged["record"]["pending"]

    assert {:ok, _} =
             operate(profile, staged, "elect", %{
               "pending" => pending["id"],
               "receiver" => pending["preparedReceiver"]
             })
  end

  defp operate(profile, read, action, params) do
    fields = %{
      "action" => action,
      "frame" => read["frame"]["identity"],
      "expected" => read["revision"]
    }

    Grounding.rooming_operation(profile.token, :ft, @holding, nil, Map.merge(fields, params))
  end

  defp offer(a, b, chart) do
    request = %{"kind" => "acquired", "chart" => chart}
    assert {:ok, %{harbor: own}} = exchange(a, "own", request)

    {first, first_meta} = select_range(a, request, own, 3, 1)
    {second, second_meta} = select_range(a, request, first, 4, 1)
    assert first_meta.particular == second_meta.particular
    assert first_meta.extent == [3, 3] and second_meta.extent == [4, 4]
    assert first_meta.reference != second_meta.reference
    assert first.occasion != second.occasion

    assert {:error, :unauthorized_pathway} =
             exchange(
               a,
               "inquire",
               Map.merge(request, %{
                 "binding" => second.source,
                 "occasion" => first.occasion,
                 "bearing" => "provision",
                 "start" => 4,
                 "count" => 1
               })
             )

    {chosen, _} = select_range(a, request, second, 3, 8)

    offer =
      Map.merge(request, %{
        "binding" => chosen.source,
        "occasion" => chosen.occasion,
        "includeSection" => true,
        "pupil" => b.name
      })

    assert {:ok, %{guard: grant}} = exchange(a, "prepare", offer)
    assert {:ok, %{invitation: token}} = exchange(a, "hail", Map.put(offer, "guard", grant))
    %{"invitation" => token}
  end

  defp select_range(profile, request, prior, start, count) do
    selection =
      Map.merge(request, %{
        "binding" => prior.source,
        "occasion" => prior.occasion,
        "bearing" => "provision",
        "start" => start,
        "count" => count
      })

    assert {:ok, %{guard: guard, proposed: proposed}} = exchange(profile, "inquire", selection)

    assert {:ok, %{harbor: chosen}} =
             exchange(profile, "fashion", Map.put(selection, "guard", guard))

    {chosen, proposed}
  end

  defp stage_packet(invitation, receipt, chart) do
    Map.merge(invitation, %{
      "chart" => chart,
      "registration" => receipt.registration,
      "center" => receipt.projected_hailing.charts[chart].own_two
    })
  end

  defp exchange(profile, action, fields),
    do:
      Grounding.harbor_exchange(
        profile.token,
        @holding,
        expected(profile),
        action,
        Map.put(fields, "purpose", "harbor-regard")
      )

  defp center(profile, fields, action),
    do:
      Grounding.harbor_center_read(
        profile.token,
        @holding,
        expected(profile),
        Map.put(fields, "purpose", "harbor-regard"),
        action
      )
end
