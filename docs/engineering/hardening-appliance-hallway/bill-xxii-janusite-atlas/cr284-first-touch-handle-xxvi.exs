defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR284SourcesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBilateralPurchasing,
    AtRestConjoint,
    AtRestFoldSupport,
    AtRestNeedlePurchases,
    AtRestScene,
    AtRestStagePlate,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    HelicalNext,
    ResponsiveApproach,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  test "two filed HALF sources and a finite Monitor comparison each make their own signed Return" do
    first = AtRestStagePlate.first_touch_monitor()
    close(first.eye, [3, 1.63, -3])
    close(first.center, [3, 2.4, -1])
    close(first.centerward, [0, 0.77, 2])

    halves =
      Enum.filter(
        Computatorium.registration().inscriptions,
        &(&1.id in ["half-here", "half-across"])
      )

    assert Enum.map(halves, & &1.id) == ["half-here", "half-across"]
    [%{points: [a, b]}, %{points: [c, d]}] = halves
    close(a, [3, 1, -3])
    close(b, [3, 1, -3.5])
    close(c, b)
    close(d, [3.5, 1, -3.5])
    assert_in_delta norm(sub(d, a)), :math.sqrt(0.5), @epsilon

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      directed = &ClaspedSections.vector(&1, chart)
      [here, across] = Enum.map(halves, fn half -> Enum.map(half.points, sign) end)

      for [from, toward] <- [here, across] do
        assert_in_delta norm(sub(toward, from)), 0.5, @epsilon
        close(add(toward, sub(from, toward)), from)
      end

      refute sub(List.last(here), hd(here)) == sub(List.last(across), hd(across))

      face = first.faces[chart]
      close(face.origin, sign.([3, 2.4, -1.01]))
      [width, height] = first.dimensions
      assert length(face.basis) == 3

      ordered =
        Enum.map(
          [
            [-width / 2, -height / 2, 0],
            [width / 2, -height / 2, 0],
            [width / 2, height / 2, 0],
            [-width / 2, height / 2, 0]
          ],
          &CardThreshold.resolve(&1, face.origin, face.basis)
        )

      direction = directed.(first.centerward)
      aim = add(face.eye, direction)
      hit = AtRestBilateralPurchasing.bounded_cut(ordered, face.eye, aim)
      inverse = AtRestBilateralPurchasing.bounded_cut(ordered, aim, face.eye)
      assert hit.status == :finite_prepared_cut and hit.actual == nil
      assert_in_delta hit.parameter + inverse.parameter, 1, @epsilon
      close(hit.point, inverse.point)
      refute norm(sub(hit.point, sign.(first.center))) < @epsilon

      assert %{status: :behind_origin} =
               AtRestBilateralPurchasing.bounded_cut(ordered, face.eye, sub(face.eye, direction))

      high = add(aim, directed.([0, 3, 0]))

      assert %{status: :outside_face} =
               AtRestBilateralPurchasing.bounded_cut(ordered, face.eye, high)
    end
  end

  test "prepared G-axis sweep retains the cited SIX line, directed C and the existing Handle source" do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    cards = CardMotor.initial()

    context =
      BoundedStageOne.context(
        "cr284-source",
        scene.geometry_revision,
        "personal",
        %{turn: 0},
        cards
      )

    basis = HelicalNext.reference()
    g = [3, 0, -3]
    axis = [0, 1, 0]
    crossing = [3, 1.75, -2.0875]

    for chart <- ~w(A B) do
      read = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)
      handle = read.tupleship.gallery_handle.handle
      assert handle.actual_mount == nil and handle.section == nil
      assert handle.placement.fitted_endpoint_transfer == nil
      assert_in_delta handle.ordered_line.length, 6, @epsilon
      sign = &CardRelationings.point(&1, chart)
      signed_origin = sign.(g)
      signed_axis = ClaspedSections.vector(axis, chart)
      c = sign.(crossing)
      close(handle.placement.origin, c)
      close(handle.ordered_line.from, sign.([3, 2.4, -3]))
      close(handle.ordered_line.toward, sign.([3, 8.4, -3]))
      close(handle.placement.at_1_50, add(c, scale(handle.placement.axis, 1.5)))

      sweep = fn point, degrees ->
        add(
          signed_origin,
          RoomRibbon.rotate(sub(point, signed_origin), signed_axis, degrees * :math.pi() / 180)
        )
      end

      close(sweep.(c, 90), sign.([3.9125, 1.75, -3]))
      close(sweep.(c, -90), sign.([2.0875, 1.75, -3]))
      close(sweep.(c, 0), c)

      for angle <- [-90, -45, 0, 30, 45, 90] do
        close(sweep.(handle.ordered_line.from, angle), handle.ordered_line.from)
        close(sweep.(handle.ordered_line.toward, angle), handle.ordered_line.toward)
        close(sweep.(sweep.(c, angle), -angle), c)

        assert_in_delta norm(cross(sub(sweep.(c, angle), signed_origin), signed_axis)),
                        0.9125,
                        @epsilon
      end
    end

    start = ResponsiveApproach.initial()
    turned = ResponsiveApproach.command(start, "roundabout", %{"delta" => 90})
    assert turned.yaw == 90 and turned.locality == start.locality and turned.lock == start.lock
    plan = ResponsiveApproach.fixed_gallery_plan(turned, g)
    assert length(plan.doors) == 8 and Enum.all?(plan.doors, &(&1.inverse_residual < @epsilon))
    assert ResponsiveApproach.command(turned, "roundabout", %{"delta" => -90}).yaw == start.yaw
  end

  test "H and R re-reference one authored Frame while Interpolation and a successor Frame retain their scopes" do
    assert {:ok, seated} =
             CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{
               "holding" => "synthetic"
             })

    target = %{"action" => "point", "along" => 0, "pivot" => 25, "address" => [0, 0]}
    assert {:ok, prepared} = regard(seated, target)

    assert {:ok, authored} =
             CardMotor.command(prepared, :ft, "ordinary_text", %{"text" => "NN", "turn" => "0"})

    marks = FurnishingSurface.read(authored)["authoredMarks"]["marks"]
    assert [%{"address" => 1, "mark" => "N"}, %{"address" => 2, "mark" => "N"}] = marks
    [mark_one, mark_two] = Enum.map(marks, & &1["identity"])
    refute mark_one == mark_two
    proposal = FurnishingSurface.ordinary_proposal(authored)
    frame = proposal["authoringFrame"]
    center = frame["plane"]["center"]
    basis = frame["plane"]["basis"]

    for chart <- ~w(A B) do
      signed_center = CardRelationings.point(center, chart)
      axes = Enum.map(basis, &ClaspedSections.vector(&1, chart))
      h = CardThreshold.resolve([-0.25, 0.1, 0], signed_center, axes)
      r = CardThreshold.resolve([0.25, 0.1, 0], signed_center, axes)
      tried = CardThreshold.resolve([0.5, 0.1, 0], signed_center, axes)
      refute h == signed_center
      assert_in_delta norm(sub(r, h)), 0.5, @epsilon
      assert_in_delta norm(sub(tried, h)), 0.75, @epsilon
      close(CardThreshold.chart(h, signed_center, axes), [-0.25, 0.1, 0])
      close(CardThreshold.chart(r, signed_center, axes), [0.25, 0.1, 0])
    end

    assert {:ok, half} = regard(authored, %{"action" => "interpolate", "index" => 2})
    at_half = FurnishingSurface.ordinary_proposal(half)
    assert at_half["authoringFrame"] == frame
    assert at_half["ordinaryInterpolation"]["fraction"] == 0.5

    trial =
      FurnishingSurface.ordinary_resolution(at_half, FurnishingSurface.road_registration(at_half))

    refute trial["variance"]["coincident"]
    assert trial["differentiatedAxle"] != nil

    assert {:ok, full} = regard(half, %{"action" => "interpolate", "index" => 4})
    at_full = FurnishingSurface.ordinary_proposal(full)

    returned =
      FurnishingSurface.ordinary_resolution(at_full, FurnishingSurface.road_registration(at_full))

    assert returned["variance"]["coincident"] and returned["differentiatedAxle"] == nil

    assert {:ok, reoriented} = regard(half, %{target | "pivot" => 30})
    successor = FurnishingSurface.ordinary_proposal(reoriented)
    assert successor["ordinaryInterpolation"] == nil
    refute successor["authoringFrame"] == frame
    assert successor["draftDigest"] == proposal["draftDigest"]

    assert {:ok, back} = regard(half, %{"action" => "return"})
    back_draft = FurnishingSurface.ordinary_proposal(back)
    assert back_draft["ordinaryInterpolation"] == nil
    assert back_draft["draftDigest"] == proposal["draftDigest"]
    assert FurnishingSurface.read(back)["authoredMarks"]["marks"] == marks
    assert TheatreStanding.current_turn(back) == TheatreStanding.current_turn(authored)
  end

  test "two finite profiles retain the signed .020 span and its second-face refusal" do
    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)

      faces =
        for {id, z} <- [first: -0.01, second: 0.01] do
          %{
            id: id,
            corners:
              Enum.map(
                [[-0.5, -0.5, z], [0.5, -0.5, z], [0.5, 0.5, z], [-0.5, 0.5, z]],
                sign
              )
          }
        end

      dx = :math.sqrt(3) * 0.02
      from = sign.([-dx / 2, 0, -0.02])
      toward = sign.([dx * 1.5, 0, 0.02])
      pair = AtRestNeedlePurchases.finite_pair(faces, from, toward)
      assert Enum.map(pair.contacts, & &1.face) == [:first, :second]
      assert pair.return_order == [:second, :first]
      assert_in_delta pair.travel, 0.04, @epsilon

      for row <- pair.contacts do
        assert_in_delta row.forward.parameter + row.reverse.parameter, 1, @epsilon
        close(row.forward.point, row.reverse.point)
      end

      shift = ClaspedSections.vector([0.48, 0, 0], chart)
      assert AtRestNeedlePurchases.finite_pair(faces, add(from, shift), add(toward, shift)) == nil
    end

    assert_in_delta AtRestFoldSupport.handover([0, 0.45], [0.55, 1]).gap, 0.10, @epsilon
    assert %{gap: 0, load_transfer: nil} = AtRestFoldSupport.handover([0, 0.45], [0.40, 1])
  end

  defp regard(cards, request) do
    CardMotor.command(
      cards,
      :ft,
      "ordinary_regarding",
      Map.put(request, "occasion", FurnishingSurface.ordinary_occasion(cards))
    )
  end

  defp close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR284OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, AtRestScene, TheatreStanding}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @database "psm_thirtieth_restep_cr284_xxvi"
  @executable "7bd48922ac93611d636b09615a7510672d066179"
  @fixture "test/browser/cr222_staged_harbor_fixture.exs"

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

  test "the recognized first TOUCH seats once and the ordinary reply carries the two prepared HALFs",
       %{conn: conn} do
    owner_id = Ecto.UUID.generate()
    name = "cr284-touch-" <> String.slice(owner_id, 0, 8)
    assert {:ok, _} = Grounding.open_personal(owner_id, :ft)

    assert {:ok, token} =
             CoStewardingProfile.claim(owner_id, name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => @executable,
      "tenth_machine_owner" => token,
      "steward_profile_name" => name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    render_hook(view, "at-rest-context", %{})
    assert_reply(view, %{context: %{native_iii: %{phase: "rest"}} = start})
    before = Grounding.diorama_standing(token).cards
    assert TheatreStanding.current_turn(before) == nil

    packet =
      start
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:action, "touch")

    render_hook(
      view,
      "at-rest-native-iii",
      Map.put(packet, :receiver_revision, ["someone else's revision"])
    )

    assert_reply(view, %{refusal: _})
    assert Grounding.diorama_standing(token).cards == before

    render_hook(view, "at-rest-native-iii", packet)

    assert_reply(view, %{context: %{native_iii: %{phase: "seated", preparation: seats}} = updated})

    halves = seats.half_offices

    assert Enum.map(halves, & &1.office) == [
             "HALF FOR HERE",
             "HALF FOR HERE FROM OVER ACROSS FROM HERE"
           ]

    after_touch = Grounding.diorama_standing(token).cards
    assert TheatreStanding.current_turn(after_touch) == nil

    repeated =
      updated
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:action, "touch")

    render_hook(view, "at-rest-native-iii", repeated)
    assert_reply(view, %{context: %{native_iii: %{phase: "seated"}}, refusal: _})
    assert Grounding.diorama_standing(token).cards == after_touch
  end

  test "both authenticated owners hold an original named reference through TRY and exact FOUR Return",
       %{pairs: pairs, conn: conn} do
    assert Enum.map(pairs, & &1["chart"]) == ~w(B A)

    receipts =
      for pair <- Enum.reverse(pairs) do
        chart = pair["chart"]
        own = auth(pair["pupil"])
        supplying = auth(pair["teacher"])
        invite = %{"invitation" => pair["invitation"]}
        assert {:ok, %{guard: guard}} = exchange(own, "metadata", invite)

        assert {:ok, %{receipt: hailing}} =
                 exchange(
                   own,
                   "respond",
                   Map.merge(invite, %{"answer" => "receive-hailing", "guard" => guard})
                 )

        assert %{bearing: %{degrees: bearing}} =
                 Grounding.here_engaging(own, @holding, expected(own), chart)

        assert {:ok, _} =
                 apply(CR058HarborFixture, :event, [
                   own,
                   "ordinary_square",
                   %{"index" => 3, "bearing" => bearing}
                 ])

        initial = request(invite, hailing, chart)
        assert {:ok, %{stage: _}} = exchange(own, "stage-center", initial)
        assert {:ok, %{ordinary_five: elected}} = center(own, "elect-five", initial)
        assert {:error, :unauthorized_pathway} = center(supplying, "read-five", initial)

        assert {:error, :unauthorized_pathway} =
                 center(auth(pair["foreign"]), "read-five", initial)

        original_cards = Grounding.diorama_standing(own).cards
        assert TheatreStanding.current_turn(original_cards) == nil

        for signed <- [chart, opposite(chart)] do
          renewed = auth(pair["pupil"])
          input = request(invite, hailing, signed)
          assert {:ok, %{stage: stage}} = center(renewed, "read-center", input)
          assert {:ok, %{ordinary_five: five}} = center(renewed, "read-five", input)
          assert five.receipt == elected.receipt and five.screen == elected.screen
          assert stage.path.selected_section.authored_extent == [3, 10]
          assert stage.station_registration.material_point == nil
          assert stage.station_registration.actual_datum.consequence == :held
          verify_try_and_return(conn, renewed, pair["pupil"], input, stage, five)
          assert Grounding.diorama_standing(renewed).cards == original_cards
        end

        assert {:ok, %{withdrawn: true}} =
                 exchange(supplying, "withdraw", %{"outgoing" => pair["outgoing"]})

        assert {:error, :unauthorized_pathway} = center(auth(pair["pupil"]), "read-five", initial)
        elected.receipt
      end

    assert length(Enum.uniq(receipts)) == 2
  end

  defp verify_try_and_return(conn, owner, name, input, stage, five) do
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
      |> Map.merge(input)
      |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{center_clip: ref})

    packet =
      Map.merge(context, %{
        reference: ref,
        chart: stage.chart,
        choice: "center",
        track_regard: true
      })

    stable = Map.merge(packet, %{action: "regard", center_target: "center"})
    render_hook(view, "at-rest-center-clip", stable)
    assert_reply(view, %{clip: %{oag: %{centered_course: prior}}})
    four = stage.center.corners
    before = [prior.held_center]
    assert prior.return == four and prior.material_effect == :none
    joint = prior.ribbon_registration.joint
    assert joint.original_material_point == nil and joint.original_material_datum == nil
    assert joint.authorized_mount == nil and joint.civic.eligible_as_eight_face == false
    assert Enum.map(stage.seventh_bridge.helix.stations, & &1.index) == [0, 2, 4, 8]
    assert Enum.at(stage.seventh_bridge.helix.stations, 1).sample == 72

    anchor = Map.merge(packet, %{action: "reference", target: "finished-table", phase: "preview"})
    render_hook(view, "at-rest-center-clip", anchor)

    assert_reply(view, %{
      reference_read: held_source,
      reference_phase: :preview,
      reference_stamp: original_stamp
    })

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(anchor, %{phase: "hold", reference_stamp: original_stamp})
    )

    assert_reply(view, %{
      reference_read: ^held_source,
      reference_phase: :held,
      reference_stamp: held_stamp
    })

    assert held_source.out_reading.return == before and held_source.out_reading.effect == :none

    other = Map.put(anchor, :target, "monitor-reliable")
    render_hook(view, "at-rest-center-clip", other)
    assert_reply(view, %{reference_read: prospective, reference_phase: :preview})
    refute prospective.toward == held_source.toward
    assert prospective.out_reading.return == before and prospective.out_reading.effect == :none

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(other, %{phase: "hold", reference_stamp: original_stamp})
    )

    assert_reply(view, %{refusal: _, out_reading: %{after: nil, effect: :none, return: ^before}})

    render_hook(view, "at-rest-center-clip", Map.put(stable, :center_target, "upper-right"))
    assert_reply(view, %{clip: %{oag: %{centered_course: trial}}})

    assert trial.regard_pivot.prior.id == "center" and
             trial.regard_pivot.current.id == "upper-right"

    assert trial.regard_pivot.exact_four == four
    assert trial.regard_pivot.out_reading.effect == :none
    assert trial.prepared_head.own_tail == prior.prepared_head.own_tail
    assert trial.ribbon_registration.joint == joint

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(anchor, %{phase: "regard", reference_stamp: held_stamp})
    )

    assert_reply(view, %{reference_read: ^held_source, reference_phase: :regarded})
    render_hook(view, "at-rest-center-clip", Map.put(packet, :action, "return"))
    assert_reply(view, %{exact_four: ^four, returned: true})
    render_hook(view, "at-rest-incoming-five", Map.put(packet, :action, "return-five"))
    receipt = five.receipt
    retained = five.retained_four
    assert_reply(view, %{receipt: ^receipt, returned: ^retained})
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
end
