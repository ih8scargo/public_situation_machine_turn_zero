# Run from the pinned Gobbs executable, using the disposable CR-281 test database.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR281SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestBilateralPurchasing,
    AtRestBodilySection,
    AtRestCenterThrough,
    AtRestFramingRead,
    AtRestNeedlePurchases,
    AtRestReceivingCourse,
    AtRestRestep,
    AtRestScene,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    InauguralComingAboard,
    ProjectioningManifold,
    ResoundingReadiness,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr281_xxv_")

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
        assert %{remaining: reading, index: ^n} = event["reading"]["after"]
        assert_in_delta reading, total - n * half, @tolerance
        assert event["reading"]["before"] == event["reading"]["return"]
        assert event["reading"]["out_reading"].effect == :none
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
    IO.inspect(remaining, label: "B HALF native source remainders")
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

  test "B-first directed quarter samples close THREE and FOUR before rounding" do
    [medium, little, _] = CardThreshold.source()["paths"]["c-seam-quarter"]
    w = hd(medium)
    p = List.last(medium)
    n = List.last(little)
    assert hd(little) == w
    a = Enum.reverse(medium) ++ tl(little)
    b = Enum.map(Enum.reverse(a), &CardRelationings.point(&1, "B"))
    assert length(a) == 65
    assert_inverse(hd(b), n)
    assert_inverse(List.last(b), p)
    assert_inverse(Enum.at(b, 32), w)
    d = sampled(b)
    c = norm(sub(hd(b), List.last(b)))
    analytic = :math.pi() * (norm(sub(p, w)) + norm(sub(n, w))) / (2 * :math.sqrt(2))

    assert_in_delta sampled(medium), 2.8141674041764047, @tolerance
    assert_in_delta sampled(little), 0.400676424281020, @tolerance
    assert_in_delta d, sampled(a), @tolerance
    assert_in_delta d, 3.214843828457425, @tolerance
    assert_in_delta c, 2.6608563001409902, @tolerance
    assert_in_delta analytic, 3.2151666176302363, @tolerance
    assert Float.round(d, 2) == 3.21
    assert Float.round(analytic, 2) == 3.22

    f = 0.5
    v = AnchoredProjectioning.variance(d, c, f)
    three = c + f * (d - c)
    four = d - (1 - f) * (d - c)
    assert_in_delta three, v["three"]["projected"], @tolerance
    assert_in_delta four, v["four"]["return"], @tolerance
    assert_in_delta three, four, @tolerance
    early = Float.round(c, 2) + Float.round(f * (Float.round(d, 2) - Float.round(c, 2)), 2)
    refute early == Float.round(three, 2)
    assert AnchoredProjectioning.variance(d, c, nil)["particular"] == nil

    IO.inspect(
      %{developed: d, direct: c, analytic: analytic, three: three, four: four, early: early},
      label: "Directed B historical comparison"
    )
  end

  test "centered Table, ordered inverse fold and paired Needle retain their own addresses" do
    center = Computatorium.registration().optics.structural_table
    assert center == [6, 3, -2]

    composition =
      "docs/architecture/inspectioning/one-working-machine/composition.json"
      |> File.read!()
      |> Jason.decode!()

    table = Enum.find(composition["things"], &(&1["id"] == "table"))
    assert table["frame"]["origin"] == center
    bottom_rim = Enum.at(table["paths"], 2)
    rim = Enum.map([4, 12, 20, 28], &Enum.at(bottom_rim, &1))

    square =
      for item <- composition["things"],
          item["id"] in ~w(table-corner-1 table-corner-2 table-corner-3 table-corner-4),
          do: item["anchor"]

    assert length(Enum.uniq(rim)) == 4
    assert length(Enum.uniq(square)) == 4
    body = AtRestBodilySection.read()
    assert body.chord == [[6, 3, -2], [6, 4, -2]]

    for signed <- ~w(B A) do
      signed_center = CardRelationings.point(center, signed)

      for [x, y, z] <- rim do
        assert y == 2.98
        signed_rim = CardRelationings.point([x, 3, z], signed)
        assert_in_delta norm(sub(signed_rim, signed_center)), 1.5, @tolerance
      end

      for corner <- square do
        assert_in_delta norm(sub(CardRelationings.point(corner, signed), signed_center)),
                        1.5 * :math.sqrt(2),
                        @tolerance
      end

      frame = AtRestFramingRead.read(CardMotor.initial(), @holding, %{}, center)
      assert frame.story.transition["angle"] == -90
      assert frame.story.charts[signed].axis == ClaspedSections.vector([0, 1, 0], signed)

      assert norm(
               sub(
                 sub(frame.story.toward[signed].origin, frame.story.from[signed].origin),
                 ClaspedSections.vector([0, 1, 1], signed)
               )
             ) < @tolerance

      assert frame.fold.developed == 0.20 and frame.fold.reverse_extent == 0.20
      assert frame.fold.support_handover.reverse_order == ~w(UP OUT)
      assert frame.fold.support_handover.actual == nil
      assert frame.fold.chord == nil
      assert_in_delta frame.fold.comparison_chords.perpendicular, :math.sqrt(0.02), @tolerance

      structural = AtRestCenterThrough.fifth_endpoint_comparison(signed)
      assert structural.extent == 0.01
      assert_in_delta structural.magnitude, 0.005411961001, @tolerance
      needle = AtRestNeedlePurchases.profile(CardMotor.initial(), signed)
      assert needle.actual_purchases == nil
      [first, second] = needle.finite_pair.contacts
      assert [second.face, first.face] == needle.finite_pair.return_order
      assert_in_delta needle.separation, 0.02, @tolerance
      assert_in_delta norm(add(structural.delta, structural.reciprocal)), 0, @tolerance

      assert AtRestNeedlePurchases.finite_pair(
               [hd(needle.faces), hd(needle.faces)],
               needle.line.from,
               needle.line.toward
             ) == nil

      out = ClaspedSections.vector([0, 0, 1], signed)
      up = ClaspedSections.vector([0, 1, 0], signed)
      joint = add(signed_center, scale(out, 0.10))
      target = add(joint, scale(up, 0.10))
      assert norm(sub(joint, sub(target, scale(up, 0.10)))) < @tolerance
      assert norm(sub(signed_center, sub(joint, scale(out, 0.10)))) < @tolerance
      if signed == "B", do: assert(up == [0, 0, -1])
    end
  end

  defp sampled(points) do
    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] -> norm(sub(a, b)) end)
    |> Enum.sum()
  end

  test "authenticated B first with exact inverse, own signed Hip, ordinary references and exact FOUR Return",
       %{conn: conn} do
    b = Fixture.profile()
    a = Fixture.profile()
    other = Fixture.profile()
    b_file = prepare(b, "Own B reciprocal signed B58")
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
        {chart, {r, stage}}
      end

    {rb, sb} = reads["B"]
    {ra, sa} = reads["A"]
    assert rb.scope == ra.scope
    assert rb.actual_material.knowledge == :unknown
    assert rb.actual_datum.knowledge == :unknown
    assert rb.head_tail.common_supported_pin == nil

    for face <- [:ft, :tf] do
      assert_inverse(rb.w_m[face].center, ra.w_m[face].center)
      assert rb.w_m[face].address == ra.w_m[face].address

      for {b_corner, a_corner} <- Enum.zip(rb.w_m[face].corners, ra.w_m[face].corners),
          do: assert_inverse(b_corner, a_corner)
    end

    assert rb.w_m.ft.address != rb.w_m.tf.address
    assert rb.w_m.ft.center == rb.w_m.tf.center
    assert rb.w_m.ft.corners != rb.w_m.tf.corners
    verify_registered_bilateral(sb, sa)
    hip = rb.bodies.hip.up_over
    assert_in_delta hip.groundward_up, 0, @tolerance
    assert_in_delta hip.along_reliable_v, 0.052168564059, @tolerance
    assert_in_delta hip.along_inclined_normal, 0.031181210702, @tolerance
    assert_in_delta hip.reciprocal_along_reliable_v, -hip.along_reliable_v, @tolerance
    assert_in_delta hip.filed_axis_residual, 0, @tolerance

    assert norm(
             sub(
               hip.xt_to_yt.vector,
               ClaspedSections.vector(ra.bodies.hip.up_over.xt_to_yt.vector, "B")
             )
           ) < @tolerance

    refute abs(dot(hip.xt_to_yt.vector, [0, 1, 0])) < @tolerance

    assert ResoundingReadiness.twist(cards(b)).degrees == 180
    refute ResoundingReadiness.twist(cards(b)).applied
    head = rb.head_tail.tf_prepared.interim_head
    tail = rb.head_tail.tf_prepared.interim_interim_tail
    assert head.toward == tail.point
    assert tail.confirmation == nil
    assert_inverse(head.point, ra.head_tail.tf_prepared.interim_head.point)
    assert_inverse(tail.point, ra.head_tail.tf_prepared.interim_interim_tail.point)

    IO.inspect(%{b_ft: rb.w_m.ft.center, b_tf: rb.w_m.tf.center, head: head, tail: tail},
      label: "B own prepared Head/Tail and ordered W/M centers",
      limit: 11
    )

    assert rb.out_readings.landinging.after == nil
    assert rb.out_readings.landinging.return == rb.local_four.corners

    assert {:error, :unauthorized_pathway} = center(other, packet_b, "read-five")

    assert {:error, :unauthorized_pathway} =
             center(b, Map.put(packet_b, "term", "different term"), "read-center")

    connected_return(conn, b, packet_b, elected, sb)
    connected_return(conn, b, packet_a, elected, sa)
    assert Enum.map([b, a, other], &snapshot/1) == before
    assert TheatreStanding.current_turn(cards(b)) == nil
  end

  defp verify_registered_bilateral(b, a) do
    reads =
      for stage <- [b, a] do
        body = %{
          seat: stage.station_registration.station_24.seat,
          hip_three: stage.station_registration.bodies.hip.points
        }

        result = AtRestBilateralPurchasing.read(%{body: body}, stage.center.native, stage.chart)
        trial = result.un_vanishing
        refute trial.within.source == trial.across.source
        assert trial.within.frame.origin != trial.across.frame.origin
        assert trial.reciprocal_residual < @tolerance
        assert trial.outward_residual < @tolerance
        assert trial.bodily_origin == nil and trial.mounted_transfer == nil
        refute result.rays.regarding.from == result.rays.projectioning.from

        %{normal: normal} = ProjectioningManifold.finite_basis(trial.opening)

        IO.inspect(
          %{
            chart: stage.chart,
            within: trial.within.frame.origin,
            across: trial.across.frame.origin,
            finite_normal: normal,
            ordered_opening: trial.opening,
            rays:
              Map.new(result.rays, fn {role, ray} ->
                cut =
                  ProjectioningManifold.finite_incidence(trial.opening, ray.from, ray.direction)

                assert %{inside: false, parameter: t} = cut
                assert t < 0
                {role, %{origin: ray.from, direction: ray.direction, cut: cut}}
              end)
          },
          label: "Prepared Voice/Cage and separate original optical rays"
        )

        trial
      end

    [signed, original] = reads
    assert_inverse(signed.within.frame.origin, original.within.frame.origin)
    assert_inverse(signed.across.frame.origin, original.across.frame.origin)
  end

  defp connected_return(conn, b, packet, elected, stage) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr281-review-fixture",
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

    reference = stage.station_registration.scope.reference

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

    request = Map.merge(context, %{chart: stage.chart, reference: ref})

    chart = stage.chart

    for target <-
          ~w(table finished-table monitor monitor-reliable seam-perch glass/c-pane-near glass/c-pane-far) do
      datum = AtRestReceivingCourse.signed_reference(stage, target)

      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(request, %{action: "reference", target: target})
      )

      assert_reply(view, %{reference_read: ^datum})
      assert datum.out_reading.effect == :none
      assert datum.out_reading.return == datum.out_reading.before
    end

    centers =
      for target <- ~w(center lower-left lower-right upper-right upper-left) do
        render_hook(
          view,
          "at-rest-center-clip",
          Map.merge(request, %{action: "regard", choice: "center", center_target: target})
        )

        assert_reply(view, %{
          clip: %{groundward_incidence: %{physical_place: nil}, oag: %{center_through: optical}}
        })

        assert optical.selected.id == target
        assert optical.out_reading.before == optical.out_reading.return
        assert optical.out_reading.effect == :none
        assert optical.cob.comparison == nil and optical.cob.parameter == nil
        assert optical.particular.acquired_pinning == nil
        offices = optical.cob.elevation_offices
        assert offices.near_prepared.qualification == :prepared
        assert offices.near_actual.actual == nil
        assert offices.down_under_originating_actual.actual == nil
        assert offices.down_under_upstanding_actual.actual == nil

        %{near: near, far: far} = optical.selected.five

        for %{forward: %{parameter: t, point: p}, reciprocal: %{parameter: r, point: q}} <- [
              near,
              far
            ] do
          assert_in_delta t + r, 1, @tolerance
          assert norm(sub(p, q)) < @tolerance
        end

        if target == "center" do
          assert near.forward.domain == "behind origin"
          refute near.forward.finite
          refute near.reciprocal.finite
          assert far.forward.finite and far.reciprocal.finite
          toward_receiver = optical.reference_six
          toward_wall = optical.yt_to_xt
          assert toward_receiver.source != toward_wall.source
          assert hd(toward_receiver.path) != hd(toward_wall.path)
          assert Enum.reverse(toward_receiver.path) == toward_receiver.reciprocal_path
          assert Enum.reverse(toward_wall.path) == toward_wall.reciprocal_path
          assert far.forward.domain == "at endpoint"
          assert far.reciprocal.domain == "at origin"
          assert offices.near_actual.origin == hd(offices.near_prepared.reference.endpoints)

          assert norm(
                   sub(
                     offices.down_under_originating_actual.origin,
                     offices.down_under_upstanding_actual.prepared_origin
                   )
                 ) > @tolerance

          IO.inspect(%{chart: chart, offices: offices, finite: optical.selected.five},
            label: "Ordinary distinct prepared and actual offices"
          )
        end

        optical.selected.five.ray.endpoints
      end

    assert Enum.uniq(centers) == centers
    other = if chart == "B", do: "A", else: "B"

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, %{action: "regard", choice: "center", chart: other})
    )

    assert_reply(view, %{
      refusal: "Recover this owner's current signed Harbor CENTER, accepted Hailing and chart."
    })

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, %{action: "regard", choice: "center", center_target: "free-point"})
    )

    assert_reply(view, %{refusal: refusal})
    assert refusal =~ "filed CENTER or corner"
    render_hook(view, "at-rest-center-clip", Map.put(request, :action, "return"))
    registration = stage.registration
    assert_reply(view, %{returned: true, registration: ^registration, chart: ^chart})
    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "return-five"))
    receipt = elected.receipt
    four = Map.take(stage.center, [:point, :corners])
    if chart == "B", do: assert(four == elected.retained_four)
    assert_reply(view, %{returned: ^four, receipt: ^receipt, chart: ^chart})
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
