defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR283SourcesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestAxleRegarding,
    AtRestBilateralPurchasing,
    AtRestConjoint,
    AtRestInscriptioning,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    CubicalFaceRegistration,
    HelicalNext,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9
  @native "priv/grounding/twentieth/lawful-relationings.json"
  @continuing "priv/grounding/twentieth/continuing-relationings.json"

  test "the original fore edge, proper raising and occupied reference each retain their signed source" do
    stock = Computatorium.native_world()["stock"]["cb:square-axle"]
    assert stock["revision"] == "8fafe992bf9f7abd76c28dc3227d74f3058b50c5cb57d2ab4bc588c503cdcc2a"
    [[left, bottom, near], [right, top, far]] = stock["bounds"]
    assert stock["bounds"] == [[2.94, 0, -3.06], [3.06, 0.94, -2.94]]
    face = [[left, bottom, far], [right, bottom, far], [right, top, far], [left, top, far]]
    [origin, finish | _] = face
    axis = scale(sub(finish, origin), 1 / (right - left))

    [from, toward] =
      Enum.find(Computatorium.registration().inscriptions, &(&1.id == "xt-to-xt")).points

    assert [from, toward] == [[3, 0, -2], [3, 0, -3]]

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      signed_face = Enum.map(face, sign)
      [a, b, _, d] = signed_face
      signed_up = ClaspedSections.vector([0, 1, 0], chart)
      signed_axis = ClaspedSections.vector(axis, chart)
      normal = ClaspedSections.vector([0, 0, 1], chart)
      assert dot(cross(sub(b, a), sub(d, a)), normal) > 0
      close(b, add(a, scale(signed_axis, 0.12)))
      close(a, add(b, scale(signed_axis, -0.12)))

      if chart == "B" do
        close(a, [5.94, 2.08, 0.4])
        close(b, [6.06, 2.08, 0.4])
      end

      hit = AtRestBilateralPurchasing.bounded_cut(signed_face, sign.(from), sign.(toward))
      reverse = AtRestBilateralPurchasing.bounded_cut(signed_face, sign.(toward), sign.(from))
      assert hit.status == :outside_face and reverse.status == :outside_face
      assert hit.actual == nil and reverse.actual == nil
      close(hit.uv, [0.5, 0])
      inset = ClaspedSections.vector([0, 0.01, 0], chart)

      assert %{status: :finite_prepared_cut, actual: nil} =
               AtRestBilateralPurchasing.bounded_cut(
                 signed_face,
                 add(sign.(from), inset),
                 add(sign.(toward), inset)
               )

      assert %{status: :outside_face} =
               AtRestBilateralPurchasing.bounded_cut(
                 signed_face,
                 sub(sign.(from), inset),
                 sub(sign.(toward), inset)
               )

      assert_in_delta hit.parameter, 0.94, @epsilon
      assert_in_delta reverse.parameter, 0.06, @epsilon
      close(hit.point, sign.([3, 0, far]))
      close(hit.point, reverse.point)

      rotate = fn hinge, point, angle ->
        add(hinge, RoomRibbon.rotate(sub(point, hinge), signed_axis, angle))
      end

      for x <- [left, right], s <- [0, 0.94, 1] do
        flat = sign.([x, 0, far - s])
        raised = rotate.(a, flat, :math.pi() / 2)
        close(raised, sign.([x, s, far]))
        close(rotate.(a, raised, -:math.pi() / 2), flat)
        assert_in_delta dot(sub(raised, a), signed_up), s, @epsilon

        if s > 0 do
          refute norm(sub(rotate.(a, flat, -:math.pi() / 2), raised)) < @epsilon

          refute norm(sub(rotate.(sign.([left, bottom, near]), flat, :math.pi() / 2), raised)) <
                   @epsilon
        end
      end

      ytxt = AtRestAxleRegarding.yt_to_xt(chart)
      assert ytxt.axle_intersections == [] and ytxt.developed_same_source == nil
      assert_in_delta ytxt.axial_gap, 1.46, @epsilon
      assert ytxt.straight_trial.occupied_hits != []
      close(ytxt.straight_trial.endpoint, sign.([3, 0.9, -3]))
      assert_in_delta ytxt.bore.side_clearance, 0.04, @epsilon
    end
  end

  test "the native /15 to /16 comparison and the unit projection and /12 keep their different offsets" do
    valve = ClaspedSections.valve()
    section = ClaspedSections.valve_partition(valve, [-0.06, 0, 0.04])
    [first, last] = section.endpoints
    close(first, [3.18, 0.92, -3.02])
    close(last, [3.18, 1.19, -3.02])

    for {cut, {parameter, height}} <-
          Enum.zip(section.cuts, [{2 / 27, 0.94}, {8 / 27, 1}, {4 / 9, 1.04}]) do
      assert_in_delta cut.forward, parameter, @epsilon
      assert_in_delta cut.forward + cut.returning, 1, @epsilon
      close(cut.point, [3.18, height, -3.02])
      close(add(last, scale(sub(first, last), cut.returning)), cut.point)
    end

    assert_in_delta 3.12 - 3.06, 0.06, @epsilon
    assert_in_delta valve.native_margin, -0.15, @epsilon
    assert_in_delta valve.relieved_margin, 0.0423678656958586, @epsilon

    for chart <- ~w(A B) do
      read = ClaspedSections.landing_section(chart)
      assert read.mounted_opening == nil
      refute read.boundary["nativeStation24"]["occupiedPassageAvailable"]

      for {interval, extent} <- Enum.zip(read.intervals, [0.06, 0.04, 0.06]) do
        assert_in_delta interval.extent, extent, @epsilon
        close(sub(interval.toward, interval.from), ClaspedSections.vector([0, extent, 0], chart))
      end
    end

    %{"foot" => foot} = @native |> File.read!() |> Jason.decode!()
    [a, b] = foot["comparison"]
    close(a, [3, 3.3, -1])
    assert_in_delta norm(sub(b, a)), 1, @epsilon
    assert_in_delta -List.last(b), 1 - 1 / :math.sqrt(2), @epsilon
    [original, closed] = ProjectioningManifold.one_tenth()["mapped"]
    close(original, [3, 0.94, -3])
    close(closed, [3, 1.04, -3])
    close(add(original, scale(sub(closed, original), 0.6)), [3, 1, -3])

    coil = foot["coil"]
    assert coil["station"] == 12 and coil["index"] == 1 and coil["phase"] == -45
    contact = coil["contact"]
    close(contact, [4.280330085890, 1.529359551290, -1.215])
    assert_in_delta norm(sub(contact, List.last(foot["native"]))), 2.856211724426, @epsilon
    assert (@continuing |> File.read!() |> Jason.decode!())["foot"] != nil
  end

  test "the same visible N18 rim identifies two prepared embeddings and each Toe sits on the ordered rim edge" do
    letter = "inscription-letter-18"
    native = InscriptionResolution.curved_cage(letter)
    helix = HelicalNext.reference()

    [a, b] =
      for chart <- ~w(A B) do
        civic = CubicalFaceRegistration.read(native, chart)

        transported =
          helix.roundabout
          |> AtRestInscriptioning.cages(chart)
          |> Enum.find(&(&1["id"] == letter))

        unrolled = transported.face_registration
        assert transported["interval"] == [0.68, 0.72]
        assert civic.toes.leading.face == unrolled.toes.leading.face
        assert norm(sub(civic.toes.leading.point, unrolled.toes.leading.point)) > 1
        assert civic.occurrence == unrolled.occurrence

        for {cage, native_direction} <- [
              {civic, [-1, 0, 0]},
              {unrolled, [-0.353908571, -0.921071019, -0.162409672]}
            ] do
          rim = Enum.find(cage.faces, &(&1.id == cage.toes.leading.face))
          center = scale(Enum.reduce(rim.ordered_four, &add/2), 0.25)
          delta = sub(cage.toes.leading.point, center)
          assert_in_delta norm(delta), 0.5, @epsilon
          close(scale(delta, 2), ClaspedSections.vector(native_direction, chart))
        end

        for cage <- [civic, unrolled], side <- [:leading, :trailing] do
          toe = cage.toes[side]
          rim = Enum.find(cage.faces, &(&1.id == toe.face))
          [p, q, r, s] = rim.ordered_four
          [start, finish] = if side == :leading, do: [r, s], else: [q, r]
          edge_middle = scale(add(start, finish), 0.5)
          close(toe.point, edge_middle)
          refute norm(sub(toe.point, scale(add(add(p, q), add(r, s)), 0.25))) < @epsilon
        end

        {civic.toes.leading.point, unrolled.toes.leading.point}
      end

    close(elem(a, 0), [1.1, 1.322163, 3.175692], 1.0e-6)
    close(elem(a, 1), [4.310983, -1.480536, -2.893230], 1.0e-6)
    close(CardRelationings.native_point(elem(b, 0), "B"), elem(a, 0))
    close(CardRelationings.native_point(elem(b, 1), "B"), elem(a, 1))
  end

  test "dense U13 .50 and the existing Bunting center meet prepared TWO while N18 and M19 keep their own brackets" do
    operating = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
    placed = get_in(operating |> File.read!() |> Jason.decode!(), ["assembly", "coil"])
    lengths = Enum.zip_with(placed, tl(placed), &norm(sub(&2, &1)))
    developed = Enum.sum(lengths)
    {shortest, longest} = Enum.min_max(lengths)
    assert length(placed) == 145 and length(lengths) == 144
    assert_in_delta developed, 14.214012619927, @epsilon
    assert longest - shortest < 1.0e-13

    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    assert law.u13.normalized_center == 0.5
    assert law.u13.actual_return.finite_line == nil
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    cards = CardMotor.initial()

    context =
      BoundedStageOne.context(
        "cr283-source",
        scene.geometry_revision,
        "personal",
        %{turn: 0},
        cards
      )

    basis = HelicalNext.reference()
    assert length(basis.stations) == 17

    for chart <- ~w(A B) do
      native =
        AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)

      read = native.tupleship.center
      assert read.bunting.authored_file_binding == nil and read.bunting.world_mount == nil
      assert read.bunting.actual_twist == nil and read.motor_advanced == false
      assert read.frames.machine.local_zero == [0, 0] and read.frames.seated.local_zero == [0, 0]
      [u, n, m] = Enum.map([12, 17, 18], &Enum.at(read.bunting.letters, &1))
      assert u.id == "inscription-letter-13" and u.interval == [0.48, 0.52]
      assert length(u.samples) == 9
      half = Enum.at(u.samples, 4)
      assert half.address == 0.5
      two = HelicalNext.regarding_station(basis, chart, 2).station
      assert two.sample == 72 and two.degrees == 90
      close(two.point.a, [3, -0.75, -4.5])
      close(two.point.a, Enum.at(placed, 72))
      close(half.signed, two.point.regarded)
      close(half.returned, two.point.a)
      thirteen = HelicalNext.regarding_station(basis, chart, 13).station
      refute norm(sub(thirteen.point.regarded, half.signed)) < @epsilon

      assert n.interval == [0.68, 0.72] and m.interval == [0.72, 0.76]
      beginning = hd(n.samples)
      ending = List.last(n.samples)
      close(beginning.native, interpolate(placed, 97, 0.92))
      close(ending.native, interpolate(placed, 103, 0.68))
      close(ending.signed, hd(m.samples).signed)
      close(ending.returned, hd(m.samples).native)
      assert read.bunting.seam_residual < @epsilon
      close(sub(beginning.native, hd(basis.stations).point), [-0.012063021, -0.02, 0.187974521])
    end

    original = Enum.at(placed, 72)
    unit = AnchoredProjectioning.lettering_chart(placed, 1)
    flat = AnchoredProjectioning.lettering_chart(placed, 0)
    assert unit["weight"] == 1 and flat["weight"] == 0
    close(AnchoredProjectioning.lettering_point(original, 0.5, unit), original)
    projected = AnchoredProjectioning.lettering_point(original, 0.5, flat)
    refute norm(sub(projected, original)) < @epsilon
    shifted = add(original, [0.04, 0, 0])
    close(AnchoredProjectioning.lettering_point(shifted, 0.5, flat), projected)
  end

  defp interpolate(points, index, amount) do
    [a, b] = Enum.slice(points, index, 2)
    add(a, scale(sub(b, a), amount))
  end

  defp close(a, b, epsilon \\ @epsilon), do: assert(norm(sub(a, b)) < epsilon)
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR283OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, AtRestScene, TheatreStanding}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @database "psm_thirtieth_restep_cr283_xxvi"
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

  test "each authenticated CENTER and FIVE preserves the exact prior FOUR and refuses an unbound authored joint",
       %{pairs: pairs, conn: conn} do
    assert Enum.map(pairs, & &1["chart"]) == ~w(B A)

    receipts =
      for pair <- Enum.reverse(pairs) do
        start = pair["chart"]
        owner = auth(pair["pupil"])
        supplier = auth(pair["teacher"])
        invite = %{"invitation" => pair["invitation"]}
        assert {:ok, %{guard: guard}} = exchange(owner, "metadata", invite)

        assert {:ok, %{receipt: hailing}} =
                 exchange(
                   owner,
                   "respond",
                   Map.merge(invite, %{"answer" => "receive-hailing", "guard" => guard})
                 )

        assert %{bearing: %{degrees: bearing}} =
                 Grounding.here_engaging(owner, @holding, expected(owner), start)

        assert {:ok, _} =
                 apply(CR058HarborFixture, :event, [
                   owner,
                   "ordinary_square",
                   %{"index" => 3, "bearing" => bearing}
                 ])

        original = request(invite, hailing, start)
        assert {:ok, %{stage: _}} = exchange(owner, "stage-center", original)
        assert {:ok, %{ordinary_five: elected}} = center(owner, "elect-five", original)
        assert {:error, :unauthorized_pathway} = center(supplier, "read-five", original)

        assert {:error, :unauthorized_pathway} =
                 center(auth(pair["foreign"]), "read-five", original)

        cards = Grounding.diorama_standing(owner).cards
        assert TheatreStanding.current_turn(cards) == nil

        for chart <- [start, opposite(start)] do
          fresh = auth(pair["pupil"])
          input = request(invite, hailing, chart)
          assert {:ok, %{stage: stage}} = center(fresh, "read-center", input)
          assert {:ok, %{ordinary_five: five}} = center(fresh, "read-five", input)
          assert five.receipt == elected.receipt and five.screen == elected.screen
          assert stage.path.selected_section.authored_extent == [3, 10]
          stations = stage.seventh_bridge.helix.stations
          assert Enum.map(stations, & &1.index) == [0, 2, 4, 8]
          assert Enum.at(stations, 1).sample == 72
          assert stage.seventh_bridge.helix.common_caging_point == nil
          assert stage.station_registration.material_point == nil
          assert stage.station_registration.actual_datum.consequence == :held
          verify_course(conn, fresh, pair["pupil"], input, stage, five)
          assert Grounding.diorama_standing(fresh).cards == cards
        end

        assert {:ok, %{withdrawn: true}} =
                 exchange(supplier, "withdraw", %{"outgoing" => pair["outgoing"]})

        assert {:error, :unauthorized_pathway} =
                 center(auth(pair["pupil"]), "read-five", original)

        elected.receipt
      end

    assert length(Enum.uniq(receipts)) == 2
  end

  defp verify_course(conn, owner, name, input, stage, five) do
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
      ctx |> Map.merge(input) |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{center_clip: ref})

    packet =
      Map.merge(ctx, %{reference: ref, chart: stage.chart, choice: "center", track_regard: true})

    baseline = Map.merge(packet, %{action: "regard", center_target: "center"})
    render_hook(view, "at-rest-center-clip", baseline)
    assert_reply(view, %{clip: %{oag: %{centered_course: course}}})
    four = stage.center.corners

    assert course.return == four and course.material_effect == :none
    assert course.table.mounted_support == nil
    assert course.elevation.offices.near_prepared.qualification == :prepared

    for id <- [:near_actual, :down_under_originating_actual, :down_under_upstanding_actual] do
      assert course.elevation.offices[id].actual == nil
    end

    [_, across] = course.sides.sides
    assert across.original_through_alongs.regarding.forward.status == :behind_origin
    assert across.original_through_alongs.projectioning.forward.status == :behind_origin
    read = course.ribbon_registration
    joint = read.joint
    assert joint.original_material_point == nil and joint.original_material_datum == nil
    assert joint.acquired_helix_to_toe == nil and joint.authorized_mount == nil
    assert joint.out_reading.after == nil and joint.out_reading.effect == :none
    assert joint.out_reading.return == [joint.civic.toe.point]
    assert joint.civic.eligible_as_eight_face == false
    assert read.passage.original_point == nil and read.passage.original_datum == nil
    assert read.passage.receiving_face.actual == nil and read.passage.pin.original == nil

    named =
      Map.merge(packet, %{action: "reference", target: joint.civic.toe.face, phase: "preview"})

    render_hook(view, "at-rest-center-clip", named)
    assert_reply(view, %{reference_read: civic, reference_stamp: stamp})
    assert civic.source == joint.civic.source and civic.toward == joint.civic.toe.point
    assert civic.out_reading.return == [course.held_center]

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(named, %{target: "projectioning-crossing", phase: "hold", reference_stamp: stamp})
    )

    assert_reply(view, %{refusal: _, out_reading: %{after: nil, effect: :none}})

    render_hook(view, "at-rest-center-clip", Map.put(baseline, :center_target, "upper-left"))
    assert_reply(view, %{clip: %{oag: %{centered_course: moved}}})
    assert moved.regard_pivot.current.id == "upper-left"
    assert moved.regard_pivot.exact_four == four
    assert moved.regard_pivot.out_reading.effect == :none

    # A source-local presentation probe uses the accepted Screen basis and the held CENTER.
    [east, north, normal] = moved.regard_pivot.basis
    original_offset = scale(north, 0.25)
    left_offset = RoomRibbon.rotate(original_offset, normal, :math.pi() / 2)
    assert norm(sub(left_offset, scale(east, -0.25))) < 1.0e-9
    back = RoomRibbon.rotate(left_offset, normal, -:math.pi() / 2)

    assert norm(sub(add(course.held_center, back), add(course.held_center, original_offset))) <
             1.0e-9

    assert moved.ribbon_registration.joint.original_material_point == nil
    assert moved.ribbon_registration.joint.original_material_datum == nil
    assert moved.prepared_head.own_tail == course.prepared_head.own_tail

    render_hook(
      view,
      "at-rest-center-clip",
      Map.put(baseline, :reference, "another owner occurrence")
    )

    assert_reply(view, %{refusal: _})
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
