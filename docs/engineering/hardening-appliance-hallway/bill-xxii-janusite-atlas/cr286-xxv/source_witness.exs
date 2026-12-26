# Run from the pinned Gobbs executable, using the disposable CR-286 test database.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR286OrdinaryWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestStringing,
    AuthoredPlacement,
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
    assert String.starts_with?(database, "psm_thirtieth_restep_cr281_xxv_cr285_cr286")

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
    author_file = prepare(author, "ABNNxxA authored source and ordered marks")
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

    original =
      try do
        Application.put_env(@app, :private_machine, Keyword.put(launch, :synthetic_restep, true))
        acquire(author, author_chart)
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
    assert supplier_turn["reciprocalSuccession"]["authoredPlacement"] == original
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
        verify_receiving(stage, five, elected, author_file, original)
        other_chart = if chart == "A", do: "B", else: "A"

        assert {:error, :unauthorized_pathway} =
                 center(restored, Map.put(packet, "chart", other_chart), "read-five")

        assert {:error, :unauthorized_pathway} =
                 center(restored, Map.put(packet, "term", "superseded term"), "read-five")

        view = mount_receiver(conn, restored)
        request = stage_view(view, packet, stage.registration)
        verify_regard(view, request, stage)
        try_handle(view, request, stage)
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
      "CR-286 ordinary owner direction #{author_chart} to #{start}: #{Enum.join(charts, ", ")} starts, reentry and withdrawal passed"
    )
  end

  defp verify_receiving(stage, five, elected, file, original) do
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
    assert joined.first_missing == "ordered_vertices"
    assert placement.authored_occurrence["identity"] == original["mark"]["identity"]
    assert placement.authored_occurrence["address"] == 7
    assert placement.material_datum.reference == original["datum"]
    assert Enum.sort(Map.keys(placement.material_datum)) == [:chart, :normal, :reference]
    assert_close(placement.material_point, CardRelationings.point(original["point"], stage.chart))
    assert placement.out_reading.effect == :none
    assert placement.out_reading.return == stage.center.corners

    attachment = five.purchase_section.zero_i.purchasing_surface.five_mounting
    assert attachment.receipt == five.receipt and attachment.grant == five.source.reference
    assert attachment.material_point == placement.material_point
    assert attachment.material_datum == placement.material_datum
    assert attachment.material_contract.first_missing == "ordered_vertices"
    assert is_nil(attachment.ordered_vertices) and is_nil(attachment.support)

    station = five.purchase_section.station_registration
    assert station.first_missing == "ordered_vertices"
    assert station.actual_material.knowledge == :known
    assert station.actual_datum.knowledge == :known

    ribbon = joined.ribbon_joint
    assert ribbon.first_missing == "same_occurrence_ordered_carrier_and_face"
    assert is_nil(ribbon.selected_carrier) and is_nil(ribbon.authorized_mount)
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
      "appliance_build" => "cr286-review-fixture",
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

  defp verify_regard(view, request, stage) do
    options = %{action: "regard", choice: "center", center_target: "center", track_regard: true}
    render_hook(view, "at-rest-center-clip", Map.merge(request, options))

    assert_reply(view, %{
      clip: %{groundward_incidence: incidence, oag: %{centered_course: course}}
    })

    assert incidence.chart == stage.chart
    assert Enum.map(incidence.choices, & &1.address) == Enum.to_list(0..15)

    assert incidence.choices |> Enum.frequencies_by(& &1.source) |> Map.values() |> Enum.sort() ==
             [4, 4, 4, 4]

    assert incidence.quadrangling.material_half_endpoints == nil
    assert Enum.all?(incidence.choices, &(&1.inverse <= @tolerance))
    assert course.material_effect == :none and course.restep == :held
    assert course.optical.actual_occupied_passage == nil
    assert course.table.mounted_support == nil
    assert [appointment, wall] = course.down_under
    assert appointment.office == :appointmenting and wall.office == :longhouse_gallery_wall
    assert appointment.receiver != wall.receiver
    assert appointment.actual_incidence == nil and wall.actual_incidence == nil
    assert course.elevation.stanchion.mounted == nil

    wm = stage.station_registration.w_m
    assert wm.ft.role != wm.tf.role
    assert wm.ft.corners != wm.tf.corners
    assert_close(wm.ft.center, wm.tf.center)
    assert wm.mounted_strokes == nil
    assert wm.ft.inverse_residual < @tolerance and wm.tf.inverse_residual < @tolerance

    assert [monitor_near, monitor_far] = course.optical.finite_optics.opaque_monitor
    assert_in_delta abs(monitor_near.native_depth - monitor_far.native_depth), 0.02, @tolerance

    for face <- [
          monitor_near,
          monitor_far,
          course.optical.finite_optics.glass.near,
          course.optical.finite_optics.glass.far
        ] do
      assert Map.keys(face.hits) |> Enum.sort() == [:eye, :light]
    end

    collar = stage.station_registration.collar_sail

    if collar do
      assert collar.mounted_support == nil
      assert length(collar.transport["purchases"]) == 4
      assert collar.transport["inverseResidual"] < @tolerance

      for [from, transported, recovered] <-
            Enum.zip_with(
              [
                collar.transport["purchases"],
                collar.transport["transported"],
                collar.transport["recovered"]
              ],
              & &1
            ) do
        assert_close(from, recovered)

        assert_in_delta norm(sub(from, collar.transport["cup"])),
                        norm(sub(transported, collar.transport["collar"])),
                        @tolerance
      end

      order =
        Map.take(collar.valve_face, ~w(standing parameter localAddress archivedExit direction
                                             planeSeparation signedIncidence))

      IO.puts("CR-286 native Valve exit #{stage.chart} " <> Jason.encode!(order))
    end

    optics =
      for {name, face} <- [
            mn: monitor_near,
            mf: monitor_far,
            gn: course.optical.finite_optics.glass.near,
            gf: course.optical.finite_optics.glass.far
          ] do
        {name,
         Map.new(face.hits, fn {office, hit} ->
           {office, if(hit, do: Map.take(hit, [:parameter, :inside, :uv]))}
         end)}
      end

    IO.puts("CR-286 ordinary finite optics #{stage.chart} " <> Jason.encode!(Map.new(optics)))

    points = stage.center.corners

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, %{action: "return", track_regard: true})
    )

    assert_reply(view, %{returned: true, exact_four: ^points})
  end

  defp try_handle(view, request, stage) do
    send_trial = fn action, fields ->
      args = Map.merge(request, %{action: "trial", trial_action: action})
      render_hook(view, "at-rest-center-clip", Map.merge(args, fields))
    end

    send_trial.("read", %{})
    assert_reply(view, %{trial: %{stamp: stamp, marks: marks}})
    mark = List.last(marks)["identity"]
    fields = %{trial_stamp: stamp, mark: mark}

    send_trial.("hold", fields)
    assert_reply(view, %{trial: %{phase: :held, original: original}})
    assert original.actual_material_point == nil and original.actual_material_datum == nil

    send_trial.("try", Map.merge(fields, %{follows: "free-edge", angle: 91}))
    assert_reply(view, %{refusal: refused})
    assert is_binary(refused)

    send_trial.("try", Map.merge(fields, %{follows: "free-edge", angle: 90}))
    assert_reply(view, %{trial: %{phase: :preview, preview: preview, original: ^original}})
    assert preview.before != preview.point

    send_trial.("back", fields)
    exact = stage.center.corners
    assert_reply(view, %{trial: %{phase: :returned, exact_four: ^exact, original: ^original}})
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

  defp acquire(profile, chart) do
    assert {:ok, _} = AtRestRestep.regard(profile.token, cards(profile), @holding, 9)
    native = cards(profile)
    proposal = FurnishingSurface.ordinary_proposal(native)

    assert %{stamp: stamp, marks: marks, original: nil} =
             AuthoredPlacement.draft(native, proposal)

    [first, elected] = Enum.filter(marks, &(&1["mark"] == "A"))
    assert {first["address"], elected["address"]} == {1, 7}
    refute first["identity"] == elected["identity"]
    local = if chart == "A", do: [0, 0, 0], else: [0.125, -0.1, 0]

    election = %{
      "occasion" => FurnishingSurface.ordinary_occasion(native),
      "placement_stamp" => stamp,
      "mark" => elected["identity"],
      "local" => local
    }

    assert {:error, _} =
             AtRestStringing.elect_original_point(
               profile.token,
               native,
               @holding,
               expected(profile),
               Map.put(election, "local", [40, 0, 0])
             )

    assert {:ok, elected_cards} =
             AtRestStringing.elect_original_point(
               profile.token,
               native,
               @holding,
               expected(profile),
               election
             )

    repeat = Map.put(election, "occasion", FurnishingSurface.ordinary_occasion(elected_cards))

    assert {:ok, ^elected_cards} =
             AtRestStringing.elect_original_point(
               profile.token,
               cards(profile),
               @holding,
               expected(profile),
               repeat
             )

    assert {:error, _} =
             AtRestStringing.elect_original_point(
               profile.token,
               cards(profile),
               @holding,
               expected(profile),
               Map.put(repeat, "mark", first["identity"])
             )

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

    assert %{"index" => 1, "reciprocalSuccession" => %{"authoredPlacement" => original}} =
             TheatreStanding.current_turn(cards(profile))

    assert original["local"] == local
    assert original["mark"]["identity"] == elected["identity"]
    assert {:ok, _} = Fixture.appoint(profile.token, cards(profile))
    original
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
defmodule BillXXVCR286GeometryWitness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    AtRestCenteredCourse,
    AtRestQuadrangling,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, cross: 2, dot: 2, norm: 1, unit: 1]

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  @epsilon 1.0e-12
  @angle :math.pi() / 6
  @composition "docs/architecture/inspectioning/one-working-machine/composition.json"

  test "the directed B seam addresses every finite cell through B, A and the inverse" do
    source = square("constitutional:HERE")
    [ll, lr, ur, ul, ll_again] = source["boundary"]
    assert ll == ll_again
    basis = [source["u"], source["v"], source["normal"]]
    assert basis == CardThreshold.source()["here"]["basis"]
    assert_close(cross(source["u"], source["v"]), source["normal"])
    assert_close(CardThreshold.resolve([4, 0, 0], ll, basis), lr)
    assert_close(CardThreshold.resolve([4, 4, 0], ll, basis), ur)
    assert_close(CardThreshold.resolve([0, 4, 0], ll, basis), ul)

    vertices = for j <- 0..4, i <- 0..4, into: %{}, do: {{i, j}, [i, j, 0]}

    cells =
      for j <- 0..3, i <- 0..3, do: {{i, j}, [{i, j}, {i + 1, j}, {i + 1, j + 1}, {i, j + 1}]}

    edges =
      for {_, [a, b, c, d]} <- cells,
          {from, toward} <- [{a, b}, {b, c}, {c, d}, {d, a}],
          into: MapSet.new(),
          do: Enum.sort([from, toward])

    seam = for i <- 0..4, do: {i, 4 - i}

    assert {map_size(vertices), length(cells), MapSet.size(edges), length(seam)} ==
             {25, 16, 40, 5}

    assert Enum.frequencies_by(cells, fn {{i, j}, _} -> fold_side(i + j - 3) end) ==
             %{fixed: 6, split: 4, moved: 6}

    assert Enum.count(vertices, fn {{i, j}, _} -> i + j <= 4 end) == 15
    assert Enum.count(vertices, fn {{i, j}, _} -> i + j > 4 end) == 10

    results =
      for chart <- ~w(B A), angle <- [0, @angle, -@angle] do
        sign = &CardRelationings.point(&1, chart)
        origin = sign.(ll)
        axes = Enum.map(basis, &ClaspedSections.vector(&1, chart))
        [u, v, n] = axes
        assert_close(cross(u, v), n)
        assert norm(sub(cross(u, v), scale(n, -1))) >= 1.99
        forward = &CardThreshold.resolve(&1, origin, axes)
        inverse = &CardThreshold.chart(&1, origin, axes)
        hinge = forward.([0, 4, 0])
        axis = unit(sub(forward.([4, 0, 0]), hinge))
        wrong = unit(sub(forward.([4, 4, 0]), origin))
        assert abs(dot(axis, wrong)) < @epsilon
        assert turn(@angle + 0.001) == :outside_trial_range
        assert turn(-@angle - 0.001) == :outside_trial_range
        assert {:ok, ^angle} = turn(angle)

        original = Map.new(vertices, fn {id, local} -> {id, forward.(local)} end)

        moved =
          Map.new(original, fn {{i, j} = id, point} ->
            {id, if(i + j > 4, do: rotate(point, hinge, axis, angle), else: point)}
          end)

        assert Enum.all?(seam, &(moved[&1] === original[&1]))

        edge_error =
          edges |> Enum.map(fn [a, b] -> abs(norm(sub(moved[a], moved[b])) - 1) end) |> Enum.max()

        residual =
          for {{i, j} = id, point} <- moved do
            crossed = through_other(point, chart)
            recovered = if i + j > 4, do: rotate(crossed, hinge, axis, -angle), else: crossed
            norm(sub(recovered, original[id]))
          end
          |> Enum.max()

        assert max(edge_error, residual) < @epsilon
        [x, y, z] = inverse.(moved[{4, 4}])

        assert_close([x, y, z], [
          2 + 2 * :math.cos(angle),
          2 + 2 * :math.cos(angle),
          :math.sqrt(8) * :math.sin(angle)
        ])

        for {{i, j}, [a, b, c, d]} <- cells do
          id = [i, j]
          boundary = Enum.map([a, b, c, d], &moved[&1])
          center = forward.([i + 0.5, j + 0.5, 0])
          center = if i + j > 3, do: rotate(center, hinge, axis, angle), else: center
          moved_n = RoomRibbon.rotate(n, axis, angle)

          case fold_side(i + j - 3) do
            :fixed ->
              assert_close(face_normal(boundary), n)

            :moved ->
              assert_close(face_normal(boundary), moved_n)

            :split ->
              [pa, pb, pc, pd] = boundary
              assert_close(face_normal([pa, pb, pd]), n)
              assert_close(face_normal([pb, pc, pd]), moved_n)
              assert_close(center, scale(add(pb, pd), 0.5))
              ray = add(center, n)

              both_hits = [
                triangle_hit([pa, pb, pd], ray, scale(n, -1)),
                triangle_hit([pb, pc, pd], ray, scale(n, -1))
              ]

              for {parameter, hit} <- both_hits do
                assert_in_delta parameter, 1, @epsilon
                assert_close(hit, center)
              end

              assert Enum.uniq_by(Enum.map(both_hits, fn hit -> {id, hit} end), &elem(&1, 0))
                     |> length() == 1
          end

          center_back = if i + j > 3, do: rotate(center, hinge, axis, -angle), else: center
          assert_close(inverse.(center_back), [i + 0.5, j + 0.5, 0])
        end

        if chart == "B" do
          assert norm(sub(sign.(original[{4, 4}]), original[{4, 4}])) > 1
        end

        older = AtRestQuadrangling.comparison(chart)
        assert hd(older.ascending_b).from == hd(older.flat)
        assert List.last(older.ascending_b).toward == Enum.at(older.flat, 2)
        assert hd(older.descending_a).from == Enum.at(older.flat, 3)
        assert List.last(older.descending_a).toward == Enum.at(older.flat, 1)
        assert older.material_half_endpoints == nil
        assert ProjectioningManifold.reliable()["here"]["basis"] != basis

        %{
          chart: chart,
          angle: angle,
          edge_error: edge_error,
          inverse: residual,
          upper_right: [x, y, z]
        }
      end

    IO.puts("CR-286 fold " <> Jason.encode!(results))
  end

  test "B sees the same signed Monitor shift, Groundward remainder and four source corner paths" do
    things = @composition |> File.read!() |> Jason.decode!() |> Map.fetch!("things")
    filed = Map.new(things, &{&1["id"], &1})
    ground = Enum.take(square("grounded-HERE")["boundary"], 4)
    table = filed["table-supports"]
    rp = filed["rp-computer"]["paths"] |> List.flatten() |> Enum.chunk_every(3)
    pp = filed["pp-computer"]["paths"] |> List.flatten() |> Enum.chunk_every(3)
    medium = TraversalingPurchase.medium()
    hips = medium["hips"]
    hip = sub(hips["right"], hips["left"])
    basis = CardThreshold.source()["here"]["basis"]

    assert_close(
      [dot(hip, Enum.at(basis, 1)), dot(hip, Enum.at(basis, 2)), Enum.at(hip, 1)],
      [0.052168564059, 0.031181210702, 0]
    )

    assert_close(medium["seat"], [3, 1, -3])
    assert_close(medium["sacral"], [3, 1.1, -3.175])

    for length <- [0.01, 0.02] do
      # Filed tip comparison uses normalized equal planar components plus the normal half.
      filed_tip = [0, length * (1 / :math.sqrt(2) - 1) / :math.sqrt(2), length / 2]
      [_, up, remainder] = signed_tip = ClaspedSections.vector(filed_tip, "B")
      assert_in_delta up, length / 2, @epsilon
      assert_in_delta remainder, length * (1 / :math.sqrt(2) - 0.5), @epsilon
      assert norm(sub(signed_tip, [0, up, 0])) > 0.002

      assert_in_delta norm(signed_tip),
                      if(length == 0.01, do: 0.005411961001, else: 0.010823922003),
                      @epsilon
    end

    readings =
      for chart <- ~w(B A) do
        signed = &CardRelationings.point(&1, chart)
        source_tip = AtRestCenterThrough.fifth_endpoint_comparison(chart)

        assert_close(
          source_tip.delta,
          ClaspedSections.vector([0, -0.002071067811865475, 0.005], chart)
        )

        assert_close(source_tip.reciprocal, scale(source_tip.delta, -1))

        own_hip = %{points: Enum.map([hips["left"], medium["sacral"], hips["right"]], signed)}

        for {pitch, height} <- [{-45, 0.042975725}, {0, 0}, {45, -0.042975725}] do
          actual = AtRestCenteredCourse.hip_trial(own_hip, pitch, %{owner: "synthetic"}, chart)
          assert actual.physical_turn == nil
          assert_in_delta actual.relative_height, height, 1.0e-8
          assert actual.original_relative_height == 0
          Enum.zip_with(actual.returned, own_hip.points, &assert_close/2)
        end

        steps = Enum.map(0..4, &signed.([3, 2.4, -1.01 + &1 / 100]))

        assert_close(
          Enum.map(steps, &Enum.at(&1, if(chart == "A", do: 2, else: 1))),
          if(chart == "A",
            do: [-1.01, -1, -0.99, -0.98, -0.97],
            else: [4.01, 4.02, 4.03, 4.04, 4.05]
          )
        )

        [face, _, joint, _, _] = steps
        assert_close(sub(joint, face), ClaspedSections.vector([0, 0, 0.02], chart))
        centered_face = signed.([3, 2.4, -1.02])
        assert_close(sub(face, centered_face), ClaspedSections.vector([0, 0, 0.01], chart))
        refute sub(centered_face, face) == sub(face, centered_face)

        for {point, marker} <- Enum.zip(ground, [2, 1, 4, 3]) do
          offset = sub(point, [3, 0, -3])
          real = add([3, 0.12, -3], scale(offset, 0.2))
          pretend = add([6, 0, -2], scale(offset, 0.75))
          assert Enum.any?(rp, &(norm(sub(&1, real)) < @epsilon))
          assert Enum.any?(pp, &(norm(sub(&1, pretend)) < @epsilon))
          expected = table["paths"] |> Enum.at(marker - 1) |> hd()
          radial = add(table["anchor"], scale(unit(offset), 1.5))
          assert_close(signed.(radial), signed.(expected))
          assert_close(through_other(signed.(expected), chart), signed.(expected))

          %{
            ground: signed.(point),
            real: signed.(real),
            pretend: signed.(pretend),
            table: signed.(expected),
            marker: marker,
            radial_residual: norm(sub(signed.(radial), signed.(expected)))
          }
        end
      end

    IO.puts("CR-286 Groundward " <> Jason.encode!(readings))
  end

  test "the original Cup transport radius excludes Valve-before-Cloth from the filed Collar" do
    medium = TraversalingPurchase.medium()
    [[collar, _]] = medium["machinePiece"]["fittings"]["collar"]
    cup = medium["soundCup"]
    valve = ClaspedSections.valve()
    [a, b, _, d] = valve.flap.outline
    u = sub(b, a)
    v = sub(d, a)
    local = fn point -> for e <- [u, v], do: dot(sub(point, a), e) / dot(e, e) end

    closest = fn point ->
      [s, t] = Enum.map(local.(point), &min(max(&1, 0), 1))
      add(a, add(scale(u, s), scale(v, t)))
    end

    nearest = closest.(collar)
    assert_close(nearest, [3.12, 1.19, -3.01])

    rows =
      for chart <- ~w(B A) do
        sign = &CardRelationings.point(&1, chart)
        cloth = CollarRegistration.sail_cloth(chart)
        assert cloth.mounted_screen == nil and length(cloth.purchases) == 4
        radius = cloth.purchases |> Enum.map(&norm(sub(&1, sign.(cup)))) |> Enum.max()
        distance = norm(sub(sign.(nearest), sign.(collar)))
        assert_in_delta radius, 0.564623768539, 1.0e-9
        assert_in_delta distance, 1.810069059455, 1.0e-9
        assert_in_delta distance - radius, 1.245445290916, 1.0e-9
        toward = unit(sub(nearest, collar))
        assert norm(toward) > 0
        forward = ClaspedSections.incidence(valve.flap.outline, collar, toward, chart)
        back = ClaspedSections.incidence(valve.flap.outline, collar, scale(toward, -1), chart)
        assert_in_delta forward["parameter"], distance, @epsilon
        assert_in_delta back["parameter"], -distance, @epsilon
        refute back["forwardInsideSection"]
        origin_ray = ClaspedSections.incidence(valve.flap.outline, collar, [0, 0, 1], chart)
        refute origin_ray["forwardInsideSection"]
        [x, y] = local.(nearest)
        assert Enum.any?([x, y], &(&1 == 0 or &1 == 1))

        native_through =
          ClaspedSections.incidence(
            valve.flap.outline,
            valve.route.origin,
            valve.route.direction,
            chart
          )

        assert native_through["forwardInsideSection"]
        assert is_nil(valve.installed_actuation)

        %{
          chart: chart,
          radius: radius,
          distance: distance,
          gap: distance - radius,
          collar: sign.(collar),
          nearest: sign.(nearest),
          uv: [x, y],
          forward_t: forward["parameter"],
          reverse_t: back["parameter"],
          fallback_t: origin_ray["parameter"],
          native_valve_t: native_through["parameter"]
        }
      end

    IO.puts("CR-286 Valve " <> Jason.encode!(rows))
  end

  defp square(id), do: Enum.find(CardRelationings.source()["squares"], &(&1["id"] == id))
  defp fold_side(s) when s < 0, do: :fixed
  defp fold_side(0), do: :split
  defp fold_side(s) when s > 0, do: :moved

  defp triangle_hit([a, b, c] = vertices, origin, direction) do
    normal = face_normal(vertices)
    parameter = dot(sub(a, origin), normal) / dot(direction, normal)
    hit = add(origin, scale(direction, parameter))
    assert parameter > 0

    assert Enum.all?([{a, b}, {b, c}, {c, a}], fn {from, toward} ->
             dot(cross(sub(toward, from), sub(hit, from)), normal) >= -@epsilon
           end)

    {parameter, hit}
  end

  defp turn(angle) when abs(angle) <= @angle, do: {:ok, angle}
  defp turn(_angle), do: :outside_trial_range

  defp rotate(point, hinge, axis, angle),
    do: add(hinge, RoomRibbon.rotate(sub(point, hinge), axis, angle))

  defp face_normal([a, b, c | _]), do: unit(cross(sub(b, a), sub(c, a)))

  defp through_other(point, "B"),
    do: point |> CardRelationings.native_point("B") |> CardRelationings.point("B")

  defp through_other(point, "A"),
    do: point |> CardRelationings.point("B") |> CardRelationings.native_point("B")

  defp assert_close(a, b),
    do: assert(norm(sub(a, b)) < @epsilon, "expected #{inspect(a)} near #{inspect(b)}")
end
