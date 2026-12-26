# Bill Green XXV CR-287 at 12d179257. See entering-worked.md for the disposable database.
defmodule BillXXVCR287Connected do
  import ExUnit.Assertions
  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.Architecture.{
    AuthoredPlacement,
    CardRelationings,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @epsilon 1.0e-9

  def read(view, context, stage, five, nil) do
    request = access(view, context)
    placement = five.purchase_section.engaging_menting.authored_placement
    assert placement.material_point == nil and placement.material_datum == nil
    other = if stage.chart == "B", do: "A", else: "B"

    for chart <- [stage.chart, other, stage.chart] do
      read = pocket(view, request, chart)
      assert read.b58.receipt == five.receipt
      assert read.b58.material_point == nil
      assert request.diorama["conjoint_local"][chart]["purchasing"]["material_datum"] == nil
    end
  end

  def read(view, context, stage, five, original) do
    first = stage.chart
    second = if first == "B", do: "A", else: "B"
    request = access(view, context)
    placement = five.purchase_section.engaging_menting.authored_placement
    receipt = five.receipt

    assert request.diorama["conjoint_local"][first]["purchasing"]["receipt"] == receipt
    assert request.diorama["conjoint_local"][second]["purchasing"]["receipt"] == receipt
    before = pocket(view, request, first)
    opposite = pocket(view, request, second)
    after_read = pocket(view, request, first)
    assert before == after_read
    assert before.status == :ready and opposite.status == :ready
    assert before.binding == opposite.binding and before.pocket == opposite.pocket

    for {destination, read} <- [{first, before}, {second, opposite}] do
      assert read.b58.receipt == receipt
      owners = request.diorama["conjoint_local"][destination]["purchasing"]
      assert owners["grant"] == five.source.reference
      assert owners["extent"] == five.source.extent
      assert read.b58.material_point == placement.material_point
      refute Map.has_key?(read.b58, :material_datum)
      assert owners["material_point"] == placement.material_point
      assert owners["material_datum"]["reference"] == placement.material_datum.reference
      assert owners["material_datum"]["chart"] == first
      assert owners["material_datum"]["normal"] == placement.material_datum.normal
      assert read.b58.ordered_vertices == nil and read.b58.support == nil

      expected =
        AuthoredPlacement.reference(
          original,
          AuthoredPlacement.original_reference(original),
          destination
        )

      assert_close(read.b58.center, sign(five.retained_four.point, first, destination))
      assert length(read.b58.corners) == 4

      Enum.zip_with(five.retained_four.corners, read.b58.corners, fn original_corner, signed ->
        assert_close(signed, sign(original_corner, first, destination))
      end)

      assert_close(sign(placement.material_point, first, destination), expected.point)
      assert expected.occurrence == placement.authored_occurrence
      assert expected.datum.chart == destination
      assert expected.datum.reference == placement.material_datum.reference

      assert_close(
        expected.datum.normal,
        vector(placement.material_datum.normal, first, destination)
      )

      if first != destination do
        delta = norm(sub(owners["material_point"], expected.point))
        assert delta > 1.0
        normal_delta = norm(sub(owners["material_datum"]["normal"], expected.datum.normal))
        assert normal_delta > @epsilon

        IO.puts(
          "CR-287 chart mismatch #{first}->#{destination}, point-distance=#{delta}, normal-distance=#{normal_delta}"
        )
      end
    end

    render_hook(
      view,
      "ninth-pivot-reference",
      parameters(request, second)
      |> Map.merge(%{
        "election" => "twist",
        "binding" => opposite.binding,
        "point" => "center",
        "here" => 0.5,
        "across" => 0.5
      })
    )

    assert_reply(view, %{five_pocketing: %{twist: twist}})
    assert twist.status == :pretend and twist.material_attachment == nil
    assert twist.determinant == 1 and twist.inverse_error < @epsilon
    assert twist.ordered_four == opposite.b58.corners
    Enum.zip_with(twist.returned_four, twist.ordered_four, &assert_close/2)

    render_hook(
      view,
      "ninth-pivot-reference",
      Map.put(parameters(request, second), "revision", "stale")
    )

    assert_reply(view, %{five_pocketing: %{status: :source_held}})
  end

  def issued(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)

    outputs =
      for chart <- ~w(B A) do
        prepared =
          CollarRegistration.prospective(
            proposal,
            ConstitutionalAlignment.read(cards, chart),
            chart
          )

        assert [terminal, tip] = prepared["ytTowardYt"]
        assert [pin, in_tip] = prepared["xtTowardYt"]
        assert prepared["ytToXt"] == [in_tip, pin]
        assert terminal == prepared["pinning"]["terminal"]
        assert_in_delta norm(sub(tip, terminal)), 6, @epsilon
        assert_close(sub(tip, terminal), sub(in_tip, pin))
        assert_close(sub(terminal, tip), sub(pin, in_tip))
        proposed_joint = CardRelationings.point([3, 2.4, -0.99], chart)
        assert norm(sub(terminal, proposed_joint)) > 0.01

        %{
          chart: chart,
          from: terminal,
          toward: tip,
          joint_distance: norm(sub(terminal, proposed_joint))
        }
      end

    [b, a] = outputs
    assert_close(CardRelationings.native_point(b.from, "B"), a.from)
    assert_close(CardRelationings.native_point(b.toward, "B"), a.toward)
    IO.puts("CR-287 issued Line " <> Jason.encode!(outputs))
  end

  def reopened(view, context, chart, receipt) do
    request = access(view, context)
    assert pocket(view, request, chart).b58.receipt == receipt
  end

  def withdrawn(view, context, chart) do
    request = access(view, context)
    read = pocket(view, request, chart)
    assert read[:b58] == nil
  end

  defp access(view, context) do
    render_hook(view, "regard-ninth-diorama", %{
      source: context.source,
      generation: to_string(context.generation)
    })

    assert [json] =
             view
             |> render()
             |> LazyHTML.from_fragment()
             |> LazyHTML.query_by_id("diorama-dimensional")
             |> LazyHTML.attribute("data-dimensional")

    diorama = Jason.decode!(json)
    %{diorama: diorama, access: diorama["access"], revision: diorama["digest"]}
  end

  defp parameters(request, chart) do
    Map.merge(request.access, %{
      "action" => "five-pocketing",
      "election" => "regard",
      "visibility" => "own",
      "revision" => request.revision,
      "chart" => chart
    })
  end

  defp pocket(view, request, chart) do
    render_hook(view, "ninth-pivot-reference", parameters(request, chart))
    assert_reply(view, %{five_pocketing: pocket})
    pocket
  end

  defp sign(point, first, second) do
    point |> CardRelationings.native_point(first) |> CardRelationings.point(second)
  end

  defp vector(direction, first, second) do
    second_origin = sign([0, 0, 0], first, second)
    sub(sign(direction, first, second), second_origin)
  end

  defp assert_close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end

defmodule BillXXVCR287Geometry do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    AtRestCenterThrough,
    AtRestGalleryHandle,
    AtRestNeedlePurchases,
    CardRelationings,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    ProjectioningManifold,
    RoundaboutRegarding,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, dot: 2, cross: 2, norm: 1, scale: 2, unit: 1]

  @tol 1.0e-9
  @eight :math.pi() / 8

  test "both signed tip directions and four .02 section comparisons leave independent lateral and mounting inputs" do
    world = Computatorium.native_world()["stock"]

    for {id, thickness} <- [{"cb:monitor", 0.020}, {"cb:glass", 0.009}] do
      [[_, _, lower], [_, _, upper]] = world[id]["bounds"]
      assert_in_delta upper - lower, thickness, @tol
    end

    for chart <- ~w(B A) do
      sign = &CardRelationings.point(&1, chart)
      vector = &ClaspedSections.vector(&1, chart)
      depths = [-1.01, -0.99, -0.97]

      # Each comparison stays on a named depth station. Lateral/own mounting is
      # open independently for XT and YT. The known test probe has one transverse zero.
      entries =
        for course <- ~w(XT YT), {a, b} <- Enum.zip(depths, tl(depths)) do
          leading = sign.([3, 2.4, a])
          trailing = sign.([3, 2.4, b])
          assert_in_delta norm(sub(trailing, leading)), 0.02, @tol
          assert_close(sub(trailing, leading), vector.([0, 0, 0.02]))
          assert_close(sub(leading, trailing), vector.([0, 0, -0.02]))
          {course, leading, trailing}
        end

      assert length(entries) == 4
      control = AtRestCenterThrough.fifth_endpoint_comparison(chart)
      delta = unit(control.delta)
      assert_close(delta, vector.([0, -:math.sin(@eight), :math.cos(@eight)]))
      assert_close(unit(control.reciprocal), scale(delta, -1))
      assert_close(scale(control.delta, 2), vector.([0, -0.00414213562373, 0.01]))

      axis = vector.([1, 0, 0])
      original = vector.([1, 0, 1])
      lifted = RoomRibbon.rotate(original, axis, :math.pi() / 2)
      assert_close(lifted, vector.([1, -1, 0]))
      assert_in_delta norm(lifted), :math.sqrt(2), @tol
      assert abs(dot(lifted, vector.([0, 0, 1]))) < @tol
      assert_close(RoomRibbon.rotate(lifted, axis, -:math.pi() / 2), original)

      faces = AtRestNeedlePurchases.prepared_section(chart)
      assert [near, far] = faces.adverse.cuts
      assert near.forward.inside and not far.forward.inside
      assert_in_delta near.forward.parameter + near.reverse.parameter, 1, @tol
      assert faces.adverse.pair == nil and faces.mounted_receiver == nil
    end
  end

  test "folded CENTER, free Groundward sweep and nested transforms return B through A" do
    comparison =
      "priv/floatationing/corrective-inspection-sources.json" |> File.read!() |> Jason.decode!()

    hinge = comparison["flat_to_gallery"]
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    source = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "constitutional:HERE"))
    [ll, lr, ur, ul, _] = source["boundary"]
    normal = source["normal"]
    n = :math.pi() / 6

    results =
      for chart <- ~w(B A) do
        sign = &CardRelationings.point(&1, chart)
        vector = &ClaspedSections.vector(&1, chart)
        stock = AtRestAxleRegarding.foot_restinging(chart)
        ground = AtRestGalleryHandle.axial_sweep(stock, chart, 0)
        [lo, hi, high_right, high_left] = Enum.map([ll, lr, ur, ul], sign)
        crease = unit(sub(hi, high_left))
        center = sign.(source["center"])

        fold = fn point, radians ->
          add(high_left, RoomRibbon.rotate(sub(point, high_left), crease, radians))
        end

        assert_close(fold.(center, n), center)
        assert_close(fold.(high_left, n), high_left)
        upper = fold.(high_right, n)
        assert_close(fold.(upper, -n), high_right)

        miss = line_distance(center, lo, upper)
        assert_in_delta miss, 0.732050807569, @tol
        assert_in_delta norm(sub(center, lo)), :math.sqrt(8), @tol
        assert_in_delta norm(sub(upper, center)), :math.sqrt(8), @tol
        assert norm(sub(unit(sub(center, lo)), unit(sub(upper, center)))) > 0.5

        assert_close(
          RoomRibbon.rotate(vector.(normal), crease, n),
          unit(cross(sub(upper, hi), sub(high_left, hi)))
        )

        reflected = scale(vector.(normal), -1)
        assert dot(reflected, vector.(normal)) < -0.999999

        sweeps =
          for degrees <- [-90, -22.6, -22.5, -22.4, 0, 22.4, 22.5, 22.6, 90] do
            sweep = AtRestGalleryHandle.axial_sweep(stock, chart, degrees)
            assert sweep.return == sweep.before and sweep.inverse_residual < @tol
            assert sweep.material_effect == :none and sweep.mounted_coupling == nil
            sweep
          end

        assert AtRestGalleryHandle.axial_sweep(stock, chart, 91) == nil
        [m1, mid, m2] = Enum.slice(sweeps, 5, 3)
        assert norm(sub(m1.current_center, mid.current_center)) > 0.001
        assert norm(sub(m2.current_center, mid.current_center)) > 0.001
        assert_close(List.last(sweeps).current_center, sign.([3.9125, 1.75, -3]))

        pivots = [
          {sign.(hinge["origin"]), vector.(hinge["axis"]), :math.pi() / 4},
          {ground.origin, ground.axis, :math.pi() / 2},
          {sign.(body["sacral"]), vector.(body["axis"]), @eight},
          {high_left, crease, n}
        ]

        assert pivots |> Enum.map(&elem(&1, 0)) |> Enum.uniq() |> length() == 4
        assert abs(dot(vector.(hinge["axis"]), ground.axis)) < @tol
        assert_close(vector.(body["axis"]), scale(ground.axis, -1))
        assert norm(sub(sign.(body["sacral"]), ground.origin)) > 1

        forward = Enum.reduce(pivots, center, &turn/2)
        inverse = pivots |> Enum.reverse() |> Enum.map(fn {o, a, r} -> {o, a, -r} end)
        recovered = Enum.reduce(inverse, forward, &turn/2)
        wrong_order = Enum.reduce(Enum.reverse(inverse), forward, &turn/2)
        assert_close(recovered, center)
        assert norm(sub(wrong_order, center)) > 0.1
        cross_chart = CardRelationings.native_point(forward, chart)
        assert_close(sign.(cross_chart), forward)

        %{
          chart: chart,
          crease_center: center,
          chord_miss: miss,
          pivots:
            Enum.map(pivots, fn {origin, axis, angle} ->
              %{origin: origin, axis: axis, angle: angle}
            end),
          wrong_inverse: norm(sub(wrong_order, center)),
          composed_a: cross_chart
        }
      end

    [b, a] = results
    assert_close(b.composed_a, a.composed_a)
    IO.puts("CR-287 folded CENTER and transforms " <> Jason.encode!(results))
  end

  test "grounded cylinder, standing circle, competing SIX and specific Table bore remain separate" do
    source = VolumetricStanding.registration()
    ground = source["landinging"]
    bore = source["axial"]
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    [left, right] = Computatorium.reference().seam
    monitor_n = CivicInstrument.source()["registration"]["monitor"]["normal"]
    seam_mid = scale(add(left, right), 0.5)
    sacral = body["sacral"]
    circle_center = add(sacral, scale(monitor_n, dot(sub(seam_mid, sacral), monitor_n)))
    assert_close(circle_center, [3, 1.1, -1])
    assert_in_delta norm(sub(right, left)) / 2, 2, @tol
    assert ground["diameter"] == 6
    assert ground["height"] == 6
    assert ground["mountedGroundwardBinding"] == nil
    assert norm(sub(ground["base"], circle_center)) > 1
    assert ground["inverseResidual"] < @tol

    assert true == bore["referenceRayThroughBore"]
    assert false == bore["reverseControl"]
    assert false == bore["exteriorControl"]
    assert bore["commonMount"] == nil
    assert bore["boreRadius"] == 0.32
    assert_in_delta bore["referenceSpan"], 1.0, @tol
    assert_in_delta bore["reverseParameter"], -1.0, @tol

    for chart <- ~w(B A) do
      stock = AtRestAxleRegarding.foot_restinging(chart)
      [o, top] = stock.fixed_six_post
      axis = unit(sub(top, o))
      [from, toward] = stock.yt_to_xt.course
      [from_level, toward_level] = Enum.map([from, toward], &dot(sub(&1, o), axis))
      assert_in_delta from_level, 8.4, @tol
      assert_in_delta toward_level, 2.4, @tol
      assert_in_delta norm(sub(toward, from)), 6, @tol
      assert stock.yt_to_xt.inverse == [toward, from]
      assert_in_delta 6 - min(from_level, toward_level), 3.6, @tol
      assert_in_delta max(from_level, toward_level), 8.4, @tol
      assert_close(sub(toward, from), scale(sub(top, o), -1))

      seat = AtRestAxleRegarding.seated_reference(chart)
      assert seat.actual_loaded_pose == nil
      assert Enum.all?(seat.offices, &(&1.inverse_residual < @tol))

      assert Enum.find(seat.offices, &(&1.id == "seat")).point !=
               Enum.find(seat.offices, &(&1.id == "sacral")).point

      rail = RoundaboutRegarding.archived_remainder(chart)
      assert rail.developed > norm(sub(rail.toward, rail.from))
      assert length(RoundaboutRegarding.rail_path(chart)) > 5
      assert norm(RoundaboutRegarding.rail_destination(chart).tangent) > 0.9
    end

    screen = ProjectioningManifold.reliable()["monitor"]
    [crossing, table_top] = bore["ray"]
    assert_close(crossing, [6, 4.02, -2])
    assert_close(table_top, [6, 3.02, -2])
    refute CardRelationings.point(screen["center"], "B") == table_top

    IO.puts(
      "CR-287 independent openings " <>
        Jason.encode!(%{
          circle: circle_center,
          cylinder: Map.take(ground, ~w(base top postOffset)),
          bore:
            Map.take(bore, ~w(boreRadius reverseParameter referenceSpan conditionalCornerMargin))
        })
    )
  end

  defp turn({origin, axis, angle}, point) do
    add(origin, RoomRibbon.rotate(sub(point, origin), axis, angle))
  end

  defp line_distance(point, origin, endpoint) do
    axis = unit(sub(endpoint, origin))
    delta = sub(point, origin)
    norm(sub(delta, scale(axis, dot(delta, axis))))
  end

  defp assert_close(a, b), do: assert(norm(sub(a, b)) < @tol, "#{inspect(a)} vs #{inspect(b)}")
end

# Run from the pinned Gobbs executable, using the disposable CR-286 test database.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR287OrdinaryWitness do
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
    assert String.starts_with?(database, "psm_thirtieth_restep_xxv_cr287")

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

  test("B author starts in chart B", %{conn: conn}, do: exercise(conn, "B", ["B", "A"]))
  test("A author starts in chart A", %{conn: conn}, do: exercise(conn, "A", ["A", "B"]))

  test "an absent original stays absent in both charts", %{conn: conn} do
    exercise(conn, "B", ["B", "A"], false)
  end

  defp exercise(conn, author_chart, charts), do: exercise(conn, author_chart, charts, true)

  defp exercise(conn, author_chart, charts, elected?) do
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
        acquire(author, author_chart, elected?)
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
        BillXXVCR287Connected.read(view, request, stage, five, original)
        if chart == start, do: BillXXVCR287Connected.issued(cards(restored))
        try_return(view, request, stage)
        # A new live mount restores the elected receipt from the authorized source.
        reloaded = mount_receiver(conn, authenticate(recipient))
        renewed = stage_view(reloaded, packet, stage.registration)
        render_hook(reloaded, "at-rest-incoming-five", Map.put(renewed, :action, "read-five"))
        assert_reply(reloaded, %{ordinary_five: ^five})
        BillXXVCR287Connected.reopened(reloaded, renewed, chart, five.receipt)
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
      BillXXVCR287Connected.withdrawn(after_reload, context, chart)
    end

    assert snapshot(recipient) == before
    assert TheatreStanding.current_turn(cards(recipient)) == nil
    assert TheatreStanding.current_turn(cards(author)) == supplier_turn

    IO.puts(
      "CR-287 ordinary author chart #{author_chart}, receiving start #{start}: #{Enum.join(charts, ", ")} starts, reentry and withdrawal passed"
    )
  end

  defp verify_receiving(stage, five, elected, file, nil) do
    assert stage.turn == 0 and stage.acquisition == nil
    assert five.receipt == elected.receipt and five.screen == elected.screen
    assert five.source.file["id"] == file["id"]
    assert five.retained_four == Map.take(stage.center, [:point, :corners])
    placement = five.purchase_section.engaging_menting.authored_placement
    assert placement.first_missing == ["material_point", "material_datum"]
    assert placement.material_point == nil and placement.material_datum == nil
    refute AuthoredPlacement.reference(nil, nil, stage.chart)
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
      "appliance_build" => "cr287-review-fixture",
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
    |> Map.take([:scope, :geometry_revision, :receiver_revision, :generation])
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

  defp acquire(profile, _chart, false) do
    assert {:ok, _} = AtRestRestep.regard(profile.token, cards(profile), @holding, 9)
    commit_supplier(profile)
    nil
  end

  defp acquire(profile, chart, true) do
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

    supplied = commit_supplier(profile)
    original = get_in(supplied, ["reciprocalSuccession", "authoredPlacement"])
    assert original["local"] == local
    assert original["mark"]["identity"] == elected["identity"]
    original
  end

  defp commit_supplier(profile) do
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

    assert %{"index" => 1} = supplied = TheatreStanding.current_turn(cards(profile))
    assert {:ok, _} = Fixture.appoint(profile.token, cards(profile))
    supplied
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
