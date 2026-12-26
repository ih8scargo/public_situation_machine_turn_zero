# Run from the pinned Gobbs executable, using the disposable CR-280 test database.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR280SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestReceivingCourse,
    AtRestRestep,
    AtRestScene,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface,
    GroundwardUpstanding,
    InauguralComingAboard,
    ProjectioningLaw,
    ProjectioningManifold,
    ReciprocalRegistration,
    SeamContacts,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr280_xxv_")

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

  test "the existing authorized B HALF event exhausts five whole halves and returns exactly" do
    b = Fixture.profile()
    a = Fixture.profile()
    before_a = snapshot(a)
    assert {:ok, start} = Fixture.event(b.token, "card", %{"ordinal" => 3})
    seam = CardThreshold.source()["seam"]
    half = seam["half"]
    total = seam["totalSampleLength"]

    {last, remaining} =
      Enum.reduce(1..5, {start, [total]}, fn n, {prior, values} ->
        assert {:ok, next} = half_event(b, prior, 1)
        event = hd(next["events"])
        assert event["side"] == "B" and event["operation"] == "seam_half"
        assert event["consequential"] == false
        assert event["reading"]["from"] == (n - 1) * half
        assert event["reading"]["toward"] == n * half
        assert event["reading"]["extent"] == half
        refute Map.has_key?(event["reading"], "remaining")
        assert CardMotor.view(next, "B").threshold_c.seam_half == n
        assert CardMotor.view(next, "A").threshold_c.seam_half == 0

        assert CardMotor.geometry(CardMotor.view(next, "B")) ==
                 CardMotor.geometry(CardMotor.view(cards(b), "B"))

        {next, values ++ [total - n * half]}
      end)

    assert hd(remaining) == total
    assert_in_delta List.last(remaining), 0.31416740417640465, @tolerance
    stable = snapshot(b)

    assert {:error,
            "The inherited quarter trace has reached its last complete half extent in this comparison."} =
             half_event(b, last, 1)

    assert snapshot(b) == stable

    returned =
      Enum.reduce(5..1//-1, last, fn n, prior ->
        assert {:ok, next} = half_event(b, prior, -1)
        reading = hd(next["events"])["reading"]
        assert reading["from"] == n * half and reading["toward"] == (n - 1) * half
        next
      end)

    assert CardMotor.geometry(CardMotor.view(returned, "B")) ==
             CardMotor.geometry(CardMotor.view(start, "B"))

    assert CardMotor.view(returned, "B").threshold_c.seam_half == 0
    assert TheatreStanding.current_turn(returned) == nil
    assert seam["tenthCorner"] == nil and snapshot(a) == before_a
    IO.inspect(remaining, label: "B HALF remainders from admitted source (derived)")
  end

  defp half_event(profile, cards, delta) do
    Grounding.card_event(
      profile.token,
      :tf,
      "seam_half",
      %{
        "delta" => delta,
        "expected_sequence" => cards["sequence"],
        "expected_holding" => @holding
      },
      CardMotor.initial()
    )
  end

  test "historical P–W–N, explicit fractions and bounded Monitor alternatives stay in distinct ledgers" do
    [medium, little, _] = CardThreshold.source()["paths"]["c-seam-quarter"]
    w = hd(medium)
    p = List.last(medium)
    n = List.last(little)
    assert hd(little) == w
    assert_inverse(CardRelationings.point(p, "B"), p)
    assert_inverse(CardRelationings.point(w, "B"), w)
    assert_inverse(CardRelationings.point(n, "B"), n)

    reciprocal = Enum.reverse(medium) ++ tl(little)
    forward = Enum.reverse(reciprocal)
    a = quarters(reciprocal, medium, little, [1, 0, 0])

    b =
      quarters(
        Enum.map(forward, &CardRelationings.point(&1, "B")),
        Enum.map(medium, &CardRelationings.point(&1, "B")),
        Enum.map(little, &CardRelationings.point(&1, "B")),
        [1, 0, 0]
      )

    assert_in_delta a.medium_sample,
                    CardThreshold.source()["seam"]["totalSampleLength"],
                    @tolerance

    assert_in_delta a.analytic, 3.2151666176302363, @tolerance
    assert_in_delta a.local_excess, 0.32049965261407887, @tolerance
    assert_in_delta a.direct_excess, 0.5543103174892461, @tolerance
    assert_in_delta a.bend_degrees, 16.830565983, @tolerance

    for key <- Map.keys(a),
        do: assert_in_delta(Map.fetch!(a, key), Map.fetch!(b, key), @tolerance)

    for {fraction, particular, left} <- [
          {nil, nil, 0.39},
          {0, 0, 0.39},
          {0.125, 0.04875, 0.34125},
          {1, 0.39, 0}
        ] do
      v = AnchoredProjectioning.variance(3.02, 2.63, fraction)
      assert v["humanFraction"] == fraction

      if is_nil(particular),
        do: assert(is_nil(v["particular"])),
        else: assert_in_delta(v["particular"], particular, @tolerance)

      assert_in_delta v["remaining"], left, @tolerance
      assert_in_delta v["three"]["projected"], v["four"]["return"], @tolerance
    end

    check_monitor_offsets(p)
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})

    for chart <- ["B", "A"] do
      result = ProjectioningLaw.requirement_status(law, chart)
      assert result.catalogue == :registered
      assert length(result.obligations) == 5
      assert Enum.all?(result.obligations, &(&1.installed == :unbound))
      assert {:error, refusals} = ProjectioningLaw.require_integrated(law)
      assert length(refusals) == 5
    end
  end

  defp quarters(path, medium, little, axis) do
    medium_chord = norm(sub(List.last(medium), hd(medium)))
    little_chord = norm(sub(List.last(little), hd(little)))
    analytic = :math.pi() * (medium_chord + little_chord) / (2 * :math.sqrt(2))
    bend = dot(scale(initial_tangent(medium, axis), -1), initial_tangent(little, axis))

    %{
      medium_sample: sampled(medium),
      little_sample: sampled(little),
      analytic: analytic,
      local_excess: analytic - medium_chord - little_chord,
      direct_excess: analytic - norm(sub(List.last(path), hd(path))),
      bend_degrees: :math.acos(bend) * 180 / :math.pi()
    }
  end

  defp sampled(points) do
    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)
    |> Enum.sum()
  end

  defp initial_tangent([start, adjacent | _] = points, axis) do
    chord = sub(List.last(points), start)
    handed = dot(cross(chord, sub(adjacent, start)), axis)

    RoomRibbon.rotate(
      unit(chord),
      axis,
      if(handed > 0, do: :math.pi() / 4, else: -:math.pi() / 4)
    )
  end

  defp check_monitor_offsets(sacral) do
    medium = TraversalingPurchase.medium()
    monitor = ProjectioningManifold.reliable()["monitor"]
    eye = medium["eye"]
    up_b = ClaspedSections.vector([0, 1, 0], "B")
    assert up_b == [0, 0, -1]
    assert_in_delta Enum.at(sacral, 1), 1.10, @tolerance
    normal_a = List.last(monitor["basis"])
    monitor_to_p = sub(sacral, monitor["center"])
    assert_in_delta dot(monitor_to_p, normal_a), 2.175, @tolerance

    assert_in_delta dot(
                      ClaspedSections.vector(monitor_to_p, "B"),
                      ClaspedSections.vector(normal_a, "B")
                    ),
                    2.175,
                    @tolerance

    eye_offset = sub(eye, medium["seat"])
    assert_in_delta dot(ClaspedSections.vector(eye_offset, "B"), up_b), 0.63, @tolerance
    assert_in_delta 1.10 * (1 - 1 / :math.sqrt(2)), 0.3221825406947978, @tolerance

    data =
      Jason.decode!(
        File.read!(
          "docs/engineering/hardening-appliance-hallway/gobbs-j06-elevation/verification.json"
        )
      )

    light = get_in(data, ["owner_local", "B", "screen_rays", "light", "direction"])
    assert_in_delta norm(light), 1, @tolerance
    assert_in_delta hd(light), -0.3210368735204261, @tolerance

    IO.inspect(
      %{
        monitor_four: monitor["center"],
        signed_delta_b: ClaspedSections.vector(monitor_to_p, "B"),
        normal_projection: dot(monitor_to_p, normal_a),
        light_unit_x: hd(light)
      },
      label: "Monitor-to-P registered model reference and contrary .321 direction component"
    )
  end

  test "current B authorized CENTER joins its own W and Collar plus ordinary Monitor and Glass read",
       %{conn: conn} do
    b = Fixture.profile()
    a = Fixture.profile()
    other = Fixture.profile()
    b_file = prepare(b, "Own B W M and Collar draft")
    prepare(a, "A independent supplied signed section")
    save(b)
    launch = Application.fetch_env!(@app, :private_machine)

    try do
      Application.put_env(@app, :private_machine, Keyword.put(launch, :synthetic_restep, true))
      acquire(a)
    after
      Application.put_env(@app, :private_machine, launch)
    end

    refute AtRestRestep.synthetic?()
    invitation = offer(a, b)
    assert {:ok, %{received: content}} = cartridge(b, "receive", cartridge_offer(a, b, true))
    assert {:ok, %{guard: guard}} = exchange(b, "metadata", invitation)

    assert {:ok, %{receipt: hailing}} =
             exchange(
               b,
               "respond",
               Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert %{bearing: %{degrees: bearing}} =
             Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert {:ok, _} =
             Fixture.event(b.token, "ordinary_square", %{"index" => 3, "bearing" => bearing})

    packet_b = stage_packet(invitation, hailing, "B")
    packet_a = stage_packet(invitation, hailing, "A")
    assert {:ok, %{stage: _}} = exchange(b, "stage-center", packet_b)
    assert {:ok, %{ordinary_five: elected}} = center(b, packet_b, "elect-five")
    before = Enum.map([b, a, other], &snapshot/1)

    assert {:ok, token} =
             CoStewardingProfile.authenticate(b.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    b = %{b | token: token}

    reads =
      for {chart, packet} <- [{"B", packet_b}, {"A", packet_a}], into: %{} do
        assert {:ok, %{stage: stage}} = center(b, packet, "read-center")
        assert {:ok, %{ordinary_five: five}} = center(b, packet, "read-five")
        assert five.receipt == elected.receipt and five.screen == elected.screen
        assert stage.registration == hailing.registration
        assert stage.path.receipt == content["id"] and stage.path.term == content["digest"]
        assert stage.path.selected_section.authored_extent == [3, 10]
        assert stage.turn == 0 and stage.acquisition == nil
        r = stage.station_registration
        assert r.scope.screen == elected.screen and r.w_m.mounted_strokes == nil
        assert five.purchase_section.engaging_menting.material_point == nil

        assert five.purchase_section.zero_i.purchasing_surface.five_mounting.recipient.file ==
                 b_file["id"]

        assert r.head_tail.ft_disclosed_tail.turn == 1 and r.head_tail.tf_acquired_tail == nil
        {chart, {r, monitor_read(stage), stage}}
      end

    {rb, mb, sb} = reads["B"]
    {ra, ma, _} = reads["A"]
    assert rb.scope == ra.scope
    check_sacral_and_collar(ra, rb, cards(b))
    assert_inverse(mb.toward, ma.toward)
    assert norm(sub(mb.vector, ClaspedSections.vector(ma.vector, "B"))) < @tolerance
    assert mb.out_reading.return == mb.out_reading.before
    assert mb.out_reading.effect == :none
    assert sb.seventh_bridge.seventh.variance["available"] != 0.39
    assert sb.seventh_bridge.seventh.variance["humanFraction"] == 0
    assert sb.seventh_bridge.caging.selected_addresses == Enum.to_list(3..10)
    assert sb.seventh_bridge.helix.common_caging_point == nil
    assert sb.seventh_bridge.caging.mounted_toes == nil
    assert Enum.map(sb.staged_advance.stages, & &1.reference_height) == [2.63, 2.76, 2.89, 3.02]

    assert rb.out_readings.landinging.after == nil and
             rb.out_readings.landinging.return == rb.local_four.corners

    assert {:error, :unauthorized_pathway} = center(other, packet_b, "read-five")

    assert {:error, :unauthorized_pathway} =
             center(b, Map.put(packet_b, "term", "different term"), "read-center")

    connected_monitor_return(conn, b, packet_b, elected, rb.scope.reference, mb)
    assert Enum.map([b, a, other], &snapshot/1) == before
    assert TheatreStanding.current_turn(cards(b)) == nil

    IO.inspect(%{b_monitor_stock: mb.toward, b_center_to_monitor: mb.vector, extent: mb.chord},
      label: "Authorized B center-to-stock Monitor datum"
    )
  end

  defp monitor_read(stage) do
    read = AtRestReceivingCourse.signed_reference(stage, "monitor")
    assert read.from == stage.center.point
    assert read.out_reading.scope.screen == stage.center.screen
    assert read.out_reading.scope.term == stage.path.term
    assert read.inverse < @tolerance
    read
  end

  defp check_sacral_and_collar(a, b, cards) do
    here =
      Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

    vec = b.w_m.from_sacral_to_reliable_w.vector
    assert b.w_m.ft.office == "W FROM HERE" and b.w_m.tf.office == "M FROM approaching Standing"
    assert b.w_m.reliable_w != b.w_m.prepared_waistband
    assert norm(sub(unit(vec), ClaspedSections.vector(here["v"], "B"))) < @tolerance

    assert norm(sub(vec, ClaspedSections.vector(a.w_m.from_sacral_to_reliable_w.vector, "B"))) <
             @tolerance

    [xt, _, yt] = b.bodies.hip.points
    hip_delta = sub(yt, xt)
    assert_in_delta dot(hip_delta, [0, 0, -1]), 0, @tolerance
    assert_in_delta dot(hip_delta, unit(vec)), 0.052168564059330916, @tolerance

    assert_in_delta dot(hip_delta, ClaspedSections.vector(here["normal"], "B")),
                    0.031181210702128828,
                    @tolerance

    assert b.collar_sail.term == b.scope.local_term
    assert b.collar_sail.transport["cupSource"] == "/tongue/cup/center"
    assert b.collar_sail.transport["collarSource"] == "/piece/fittings/collar/0"
    assert b.collar_sail.transport["sailclothSource"] == "/piece/fittings/sail/0/0–3"
    assert b.collar_sail.native_through["valve"]["forwardInsideSection"]
    assert_in_delta b.collar_sail.native_through["valve"]["parameter"], 0.27, @tolerance
    assert b.collar_sail.valve_face["standing"] == "parallel-miss"
    assert b.collar_sail.valve_face["support"] == nil
    assert_in_delta b.collar_sail.valve_face["planeSeparation"], -0.490233987201, @tolerance

    for {bp, ap} <-
          Enum.zip(b.collar_sail.transport["transported"], a.collar_sail.transport["transported"]),
        do: assert_inverse(bp, ap)

    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    assert road["registration"] == b.head_tail.tf_prepared.road

    collar =
      CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "B"), "B")

    contacts =
      for {office, key} <- [{:medium, "xtTowardYt"}, {:little, "ytTowardYt"}] do
        line = Enum.map(collar[key], &CardRelationings.native_point(&1, "B"))
        hit = SeamContacts.finite_course(line, road["path"], "B")
        assert hit["distinctContacts"] == 1
        [contact] = hit["contacts"]
        assert contact.residual < @tolerance
        native = CardRelationings.native_point(contact.point, "B")

        addresses =
          Enum.with_index(road["path"])
          |> Enum.filter(fn {p, _} -> norm(sub(p, native)) < @tolerance end)

        {office,
         %{
           address: contact.address,
           b_point: contact.point,
           parameter: contact.parameter,
           exact_ordered_endpoint: addresses
         }}
      end

    assert GroundwardUpstanding.calibration().boundaries == [0.5, 2, 2.5]

    IO.inspect(
      %{
        b_p_to_w: vec,
        distinct_road_contacts: contacts,
        collar_plane: b.collar_sail.valve_face["standing"]
      },
      label: "B named directed references"
    )
  end

  defp connected_monitor_return(conn, b, packet, elected, reference, monitor) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr280-review-fixture",
      "tenth_machine_owner" => b.token,
      "steward_profile_name" => b.name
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

    assert_reply(view, %{
      stage: %{station_registration: %{scope: %{reference: ^reference}}},
      center_clip: ref
    })

    request = Map.merge(context, %{chart: "B", reference: ref})

    for _ <- 1..2 do
      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(request, %{action: "reference", target: "monitor"})
      )

      assert_reply(view, %{reference_read: ^monitor})
    end

    for target <- ~w(glass/c-pane-near glass/c-pane-far) do
      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(request, %{action: "reference", target: target})
      )

      assert_reply(view, %{reference_read: %{target: ^target, out_reading: %{effect: :none}}})
    end

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, %{action: "regard", choice: "center"})
    )

    assert_reply(view, %{
      clip: %{groundward_incidence: %{physical_place: nil}, oag: %{center_through: optical}}
    })

    assert optical.cob.comparison == nil
    assert optical.cob.parameter == nil
    assert optical.out_reading.before == optical.out_reading.return
    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "return-five"))
    receipt = elected.receipt
    four = elected.retained_four
    assert_reply(view, %{returned: ^four, receipt: ^receipt, chart: "B"})
  end

  defp assert_inverse(b, a),
    do: assert(norm(sub(CardRelationings.native_point(b, "B"), a)) < @tolerance)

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

  defp offer(a, b) do
    request = %{"kind" => "acquired", "chart" => "A"}
    assert {:ok, %{harbor: own}} = exchange(a, "own", request)

    selection =
      Map.merge(request, %{
        "binding" => own.source,
        "occasion" => nil,
        "bearing" => "provision",
        "start" => 3,
        "count" => 8
      })

    assert {:ok, %{guard: guard}} = exchange(a, "inquire", selection)
    assert {:ok, %{harbor: chosen}} = exchange(a, "fashion", Map.put(selection, "guard", guard))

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
