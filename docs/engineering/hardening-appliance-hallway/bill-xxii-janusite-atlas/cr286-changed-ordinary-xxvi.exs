defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR286OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjointDiorama,
    AtRestFivePocketing,
    AtRestRestep,
    AtRestScene,
    CardRelationings,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @database "psm_thirtieth_restep_cr286_xxvi"
  @executable "12d1792574e6f1b92dbde1c5b0dee2c713b4da48"
  @fixture "test/browser/cr285_original_point_fixture.exs"

  setup %{tmp_dir: cabinet} do
    assert Repo.config()[:database] == @database
    File.chmod!(cabinet, 0o700)
    file = Path.join(cabinet, "paired-harbor.json")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => @database,
      "PSM_DEV_DATABASE" => @database,
      "PSM_CR285_FIXTURE_FILE" => file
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
    old_db = ~s|"psm_thirtieth_restep_cr285" = database = Repo.config()[:database]|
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

  test "the original pair and exact FOUR return through four authenticated starts",
       %{conn: conn, pairs: pairs} do
    assert Enum.map(pairs, & &1["supplier"]) == ~w(A B)

    receipts =
      for pair <- pairs do
        chart = pair["chart"]
        owner = auth(pair["pupil"])
        supplier = auth(pair["teacher"])
        original = pair["original"]
        local = if pair["supplier"] == "A", do: [0, 0, 0], else: [0.125, -0.1, 0]
        assert original["local"] == local and original["mark"]["address"] == 7

        supplier_before = Grounding.diorama_standing(supplier).cards
        supplier_turn = TheatreStanding.current_turn(supplier_before)
        assert supplier_turn["index"] == 1
        accepted = supplier_turn["reciprocalSuccession"]["authoredPlacement"]
        assert Map.take(accepted, ~w(local point datum mark)) == original

        assert hd(supplier_turn["reciprocalSuccession"]["authoredMarks"]["marks"])["identity"] !=
                 original["mark"]["identity"]

        invite = %{"invitation" => pair["invitation"]}
        assert {:ok, %{metadata: meta, guard: guard}} = exchange(owner, "metadata", invite)
        assert meta.extent == [1, 11] and meta.turn == 1
        refute Map.has_key?(meta, :datum)

        assert {:ok, %{receipt: hailing}} =
                 exchange(
                   owner,
                   "respond",
                   Map.merge(invite, %{"answer" => "receive-hailing", "guard" => guard})
                 )

        assert %{bearing: %{degrees: angle}} =
                 Grounding.here_engaging(owner, @holding, expected(owner), chart)

        assert {:ok, _} =
                 apply(CR058HarborFixture, :event, [
                   owner,
                   "ordinary_square",
                   %{"index" => 3, "bearing" => angle}
                 ])

        before = Grounding.diorama_standing(owner).cards
        assert TheatreStanding.current_turn(before) == nil
        initial = request(invite, hailing, chart)
        {view, packet, _stage, _current} = stage(conn, owner, pair["pupil"], initial)
        assert %{ordinary_five: initial_five} = five(view, packet, "elect-five")
        assert %{refusal: _} = five(view, packet, "elect-five")
        assert {:error, :unauthorized_pathway} = center(supplier, "read-five", initial)

        assert {:error, :unauthorized_pathway} =
                 center(auth(pair["foreign"]), "read-five", initial)

        assert {:error, :unauthorized_pathway} =
                 center(owner, "read-five", Map.put(initial, "registration", "stale"))

        for signed <- ~w(A B) do
          reentry = auth(pair["pupil"])
          input = request(invite, hailing, signed)
          {view, packet, raw_stage, current} = stage(conn, reentry, pair["pupil"], input)

          assert %{refusal: _} =
                   five(view, Map.put(packet, :reference, "different receipt"), "read-five")

          assert %{refusal: _} =
                   five(view, Map.put(packet, :chart, opposite(signed)), "read-five")

          assert %{ordinary_five: read} = five(view, packet, "read-five")
          assert read.receipt == initial_five.receipt and read.screen == initial_five.screen
          assert read.source == initial_five.source and read.receiving_turn == 0
          assert read.retained_four == Map.take(raw_stage.center, [:point, :corners])
          verify_material_read(read, original, signed)
          verify_pocketing(reentry, before, current, read, signed)
          verify_references(view, packet, read)

          assert five(view, packet, "return-five") ==
                   %{receipt: read.receipt, returned: read.retained_four, chart: signed}

          assert %{ordinary_five: ^read} = five(view, packet, "read-five")
          assert Grounding.diorama_standing(reentry).cards == before
          assert Grounding.diorama_standing(supplier).cards == supplier_before
        end

        {trial_view, trial_packet} = verify_handle_choice(conn, pair["pupil"], initial)

        assert {:ok, %{withdrawn: true}} =
                 exchange(supplier, "withdraw", %{"outgoing" => pair["outgoing"]})

        assert %{refusal: _} = try_handle(trial_view, trial_packet, "reopen")
        assert %{refusal: _} = five(trial_view, trial_packet, "read-five")
        reopened = auth(pair["pupil"])
        assert {:error, :unauthorized_pathway} = center(reopened, "read-five", initial)
        assert Grounding.diorama_standing(reopened).cards == before
        initial_five.receipt
      end

    assert length(Enum.uniq(receipts)) == 2
  end

  defp verify_material_read(read, original, chart) do
    purchase = read.purchase_section
    course = purchase.engaging_menting
    placement = course.authored_placement
    assert placement.authored_occurrence == Map.take(original["mark"], ~w(address identity))
    assert placement.material_datum.reference == original["datum"]
    assert placement.material_datum.chart == chart
    assert Enum.sort(Map.keys(placement.material_datum)) == [:chart, :normal, :reference]
    assert_in_delta MaterialRibbon.norm(placement.material_datum.normal), 1, 1.0e-12

    canonical = CardRelationings.native_point(placement.material_point, chart)
    assert MaterialRibbon.norm(MaterialRibbon.sub(canonical, original["point"])) < 1.0e-12
    assert placement.out_reading.return == read.retained_four.corners

    assert placement.out_reading.after == read.retained_four.corners and
             placement.out_reading.effect == :none

    assert course.first_missing == "ordered_vertices" and
             placement.first_missing == ["ordered_vertices"]

    attachment = purchase.zero_i.purchasing_surface.five_mounting
    assert attachment.material_point == placement.material_point
    assert attachment.material_datum == placement.material_datum

    assert attachment.ordered_vertices == nil and attachment.seat_transform == nil and
             attachment.support == nil

    assert purchase.station_registration.first_missing == "ordered_vertices"
    assert course.ribbon_joint.first_missing == "same_occurrence_ordered_carrier_and_face"

    assert course.ribbon_joint.selected_carrier == nil and
             course.ribbon_joint.authorized_mount == nil
  end

  defp verify_pocketing(owner, cards, current, read, chart) do
    registration = Grounding.groundward_registration(owner, @holding, expected(owner))

    data =
      AtRestConjointDiorama.authenticated(
        cards,
        %{owner: owner, holding: @holding, context: current},
        read
      )

    purchasing = data[chart].purchasing
    across = data[opposite(chart)].purchasing
    assert purchasing.receipt == read.receipt
    assert purchasing.material_datum == read.purchase_section.engaging_menting.material_datum
    assert across.material_datum.chart == chart
    assert across.material_point == purchasing.material_point
    refute across.center == purchasing.center

    pocket = AtRestFivePocketing.own(cards, @holding, registration, purchasing, chart)
    assert pocket.status == :ready and pocket.b58.receipt == read.receipt
    assert pocket.b58.material_point == purchasing.material_point
    refute Map.has_key?(pocket.b58, :material_datum)

    without_pair = Map.drop(purchasing, [:material_point, :material_datum])
    reduced = AtRestFivePocketing.own(cards, @holding, registration, without_pair, chart)
    assert update_in(pocket.b58, &Map.delete(&1, :material_point)) == reduced

    comparison = AtRestFivePocketing.comparison(chart, "center", 0.375, 0.375)
    preview = AtRestFivePocketing.place(pocket, comparison, chart)
    reduced_preview = AtRestFivePocketing.place(reduced, comparison, chart)
    assert preview.within == reduced_preview.within and preview.within.actual_transform == nil
    first = AtRestFivePocketing.twist(preview, chart)
    second = AtRestFivePocketing.twist(reduced_preview, chart)
    assert first.twist == second.twist and first.twist.status == :pretend
    assert first.twist.inverse_error < 1.0e-12
    assert first.twist.ordered_four == pocket.b58.corners
  end

  defp verify_references(view, packet, read) do
    packet = Map.put(packet, :track_regard, true)
    regard = Map.merge(packet, %{action: "regard", center_target: "center"})
    render_hook(view, "at-rest-center-clip", regard)
    assert_reply(view, %{clip: %{oag: %{centered_course: prior}}})
    corners = read.retained_four.corners
    assert prior.return == corners
    render_hook(view, "at-rest-center-clip", Map.put(regard, :center_target, "upper-right"))
    assert_reply(view, %{clip: %{oag: %{centered_course: changed}}})
    assert changed.regard_pivot.exact_four == corners
    assert changed.regard_pivot.out_reading.effect == :none

    anchor = Map.merge(packet, %{action: "reference", target: "finished-table", phase: "preview"})
    render_hook(view, "at-rest-center-clip", anchor)

    assert_reply(view, %{reference_phase: :preview, reference_stamp: stamp, reference_read: first})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(anchor, %{phase: "hold", reference_stamp: stamp})
    )

    assert_reply(view, %{reference_phase: :held, reference_read: ^first})
    other = Map.put(anchor, :target, "monitor-reliable")
    render_hook(view, "at-rest-center-clip", other)
    assert_reply(view, %{reference_phase: :preview, reference_read: second})
    refute first.toward == second.toward
    previous = [read.retained_four.point]

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(other, %{phase: "hold", reference_stamp: stamp})
    )

    assert_reply(view, %{refusal: _, out_reading: %{after: nil, effect: :none, return: ^previous}})

    render_hook(view, "at-rest-center-clip", Map.put(packet, :action, "return"))
    assert_reply(view, %{exact_four: ^corners, returned: true})
  end

  defp verify_handle_choice(conn, name, input) do
    owner = auth(name)
    {view, packet, _stage, _current} = stage(conn, owner, name, input)
    assert %{trial: %{stamp: stamp, marks: marks}} = try_handle(view, packet, "read")
    mark = List.last(marks)

    assert %{trial: _} =
             try_handle(view, packet, "hold", %{trial_stamp: stamp, mark: mark["identity"]})

    assert %{trial: %{preview: edge}} =
             try_handle(view, packet, "try", %{
               trial_stamp: stamp,
               follows: "free-edge",
               angle: 90
             })

    assert %{refusal: _} =
             try_handle(view, packet, "try", %{
               trial_stamp: stamp,
               follows: "free-edge",
               angle: 91
             })

    assert %{saved: true} = try_handle(view, packet, "save", %{trial_stamp: stamp})
    assert %{trial: %{phase: :returned}} = try_handle(view, packet, "back", %{trial_stamp: stamp})

    reentered = auth(name)
    {view, packet, _stage, _current} = stage(conn, reentered, name, input)
    assert %{trial: %{preview: ^edge, stamp: reopened}} = try_handle(view, packet, "reopen")

    assert %{trial: %{preview: fixed}} =
             try_handle(view, packet, "try", %{
               trial_stamp: reopened,
               follows: "fixed-post",
               angle: -90
             })

    assert fixed.point == fixed.before

    assert %{trial: %{phase: :returned}} =
             try_handle(view, packet, "back", %{trial_stamp: reopened})

    {view, packet}
  end

  defp try_handle(view, packet, action, fields \\ %{}) do
    render_hook(
      view,
      "at-rest-center-clip",
      packet |> Map.merge(fields) |> Map.merge(%{action: "trial", trial_action: action})
    )

    assert_reply(view, result)
    result
  end

  defp stage(conn, owner, name, input) do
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
      Map.merge(context, input) |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{center_clip: reference, stage: stage})
    packet = Map.merge(context, %{chart: input["chart"], reference: reference, choice: "center"})
    {view, packet, stage, current}
  end

  defp five(view, packet, action) do
    render_hook(view, "at-rest-incoming-five", Map.put(packet, :action, action))
    assert_reply(view, result)
    result
  end

  defp auth(name) do
    assert {:ok, token} =
             CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    token
  end

  defp request(invite, hailing, chart) do
    Map.merge(invite, %{
      "chart" => chart,
      "registration" => hailing.registration,
      "center" => hailing.projected_hailing.charts[chart].own_two
    })
  end

  defp expected(token) do
    assert {:ok, state} = Grounding.read(token)
    [state["scope"], state["revision"], get_in(state, ["cardMotor", "sequence"])]
  end

  defp exchange(owner, action, input) do
    Grounding.harbor_exchange(
      owner,
      @holding,
      expected(owner),
      action,
      Map.put(input, "purpose", "harbor-regard")
    )
  end

  defp center(owner, action, input) do
    Grounding.harbor_center_read(
      owner,
      @holding,
      expected(owner),
      Map.put(input, "purpose", "harbor-regard"),
      action
    )
  end

  defp opposite("A"), do: "B"
  defp opposite("B"), do: "A"
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR286SectionsTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

  test "filed Glass and Monitor obey the two finite signed ray orders independently of the PRETEND joint" do
    stock = Computatorium.native_world()["stock"]
    glass = stock["cb:glass"]["bounds"]
    monitor = stock["cb:monitor"]["bounds"]
    [first, second, joint, fourth, last] = [-1.010, -1.000, -0.990, -0.980, -0.970]

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      forward = ClaspedSections.vector([0, 0, 1], chart)
      reverse = ClaspedSections.vector([0, 0, -1], chart)

      for x <- [3.0, 3.2] do
        eye = sign.([x, 2.4, -2])
        [glass_near, glass_far] = incidence(glass, sign, eye, forward)
        [monitor_near, monitor_far] = incidence(monitor, sign, eye, forward)
        assert Enum.all?([glass_near, glass_far, monitor_near, monitor_far], & &1.admitted)
        assert glass_near.parameter < glass_far.parameter
        assert glass_far.parameter < monitor_near.parameter
        assert monitor_near.parameter < monitor_far.parameter
        assert_in_delta glass_far.parameter - glass_near.parameter, 0.009, 1.0e-12
        assert_in_delta monitor_far.parameter - monitor_near.parameter, 0.020, 1.0e-12
        assert Vector.norm(Vector.sub(monitor_far.point, sign.([x, 2.4, joint]))) < 1.0e-12
        assert Vector.norm(Vector.sub(monitor_near.point, sign.([x, 2.4, first]))) < 1.0e-12

        assert [a, b, c, d, e] =
                 Enum.map([first, second, joint, fourth, last], fn z -> sign.([x, 2.4, z]) end)

        assert_in_delta Vector.norm(Vector.sub(a, e)), 0.04, 1.0e-12
        assert_in_delta Vector.norm(Vector.sub(b, c)), 0.01, 1.0e-12
        assert_in_delta Vector.norm(Vector.sub(c, d)), 0.01, 1.0e-12

        [reverse_near, reverse_far] = incidence(monitor, sign, sign.([x, 2.4, -0.5]), reverse)
        assert reverse_far.parameter < reverse_near.parameter
        assert Vector.norm(Vector.sub(reverse_far.point, monitor_far.point)) < 1.0e-12
        refute Enum.any?(incidence(monitor, sign, eye, reverse), & &1.admitted)
      end

      assert Enum.all?(incidence(monitor, sign, sign.([4.1, 2.4, -2]), forward), & &1.admitted)
      refute Enum.any?(incidence(glass, sign, sign.([4.1, 2.4, -2]), forward), & &1.admitted)
      refute Enum.any?(incidence(monitor, sign, sign.([4.3, 2.4, -2]), forward), & &1.admitted)
    end
  end

  test "the filed Valve lies beyond the invariant Cloth reach from the Collar in both charts" do
    medium = TraversalingPurchase.medium()
    fittings = medium["machinePiece"]["fittings"]
    [[collar, _]] = fittings["collar"]
    cup = medium["soundCup"]
    [sail] = fittings["sail"]
    cloth = Enum.take(sail, 4)
    flap = ClaspedSections.valve().flap.outline

    for chart <- ~w(A B) do
      point = &CardRelationings.point(&1, chart)
      signed_cup = point.(cup)
      signed_collar = point.(collar)
      radius = Enum.max(Enum.map(cloth, &Vector.norm(Vector.sub(point.(&1), signed_cup))))
      axes = flap |> Enum.map(point) |> Enum.zip_with(& &1)

      nearest =
        Enum.zip_with(signed_collar, axes, fn coordinate, extent ->
          {low, high} = Enum.min_max(extent)
          max(low, min(coordinate, high))
        end)

      least = Vector.norm(Vector.sub(signed_collar, nearest))
      assert_in_delta radius, 0.564623769, 1.0e-9
      assert_in_delta least, 1.810069059, 1.0e-9
      assert_in_delta least - radius, 1.245445291, 1.0e-9
    end
  end

  defp incidence([[left, low, near], [right, high, far]], sign, from, ray) do
    for z <- [near, far] do
      face = Enum.map([[left, low, z], [right, low, z], [right, high, z], [left, high, z]], sign)
      hit = ProjectioningManifold.finite_incidence(face, from, ray)
      Map.put(hit, :admitted, hit.inside and hit.parameter > 1.0e-9)
    end
  end
end
