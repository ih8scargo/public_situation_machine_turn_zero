defmodule CR089Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    CardRelationings,
    ClaspedSections,
    SameMaterialSource,
    SameMaterialCourse,
    SameMaterialGeometry,
    CardMotor,
    FurnishingSurface,
    FirstXtLineage,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  defp acquire do
    cmd = fn cards, op, attrs ->
      {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", "test"))
      next
    end

    alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard, ResponsiveApproach}
    door = InauguralComingAboard.prepared()
    [_, pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    seated =
      Enum.reduce(
        [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ],
        CardMotor.initial(),
        fn {op, d}, s -> cmd.(s, op, d) end
      )

    source = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    draft = fn state, text, n ->
      state
      |> cmd.("ordinary_text", %{
        "draft_source" => source,
        "text" => text,
        "turn" => Integer.to_string(n)
      })
      |> cmd.("ordinary_square", %{"index" => 3})
    end

    open = fn state ->
      cmd.(state, "surface_open", %{
        "token" => FurnishingSurface.token(state, FurnishingSurface.ordinary_proposal(state))
      })
    end

    first = seated |> cmd.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

    first =
      cmd.(first, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(first),
        "action" => "point",
        "along" => 0,
        "pivot" => 0
      })
      |> open.()

    next = draft.(first, "R SECOND · synthetic String", 1)
    bearing = TheatreStanding.current_turn(first)["bearing"] - 1.25
    proposal = FurnishingSurface.ordinary_proposal(next, bearing)

    current =
      cmd.(next, "surface_open", %{
        "token" => FurnishingSurface.token(next, proposal),
        "bearing" => bearing
      })

    {seated, first, current}
  end

  defp read(cards, chart, i) do
    %{binding: binding} = SameMaterialSource.read(cards)
    SameMaterialCourse.read(cards, chart, binding.token, i)
  end

  test "the Gauge course admits only the Holding attached to the signed Road" do
    {seated, _, cards} = acquire()
    %{binding: binding} = SameMaterialSource.read(cards)

    assert %{
             source: %{
               holding: "test",
               file: file,
               authored_revision: revision,
               road_revision: road
             }
           } =
             AtRestTableGauge.treadmill_course(cards, "test", "forward")

    assert file == binding.file
    assert revision == binding.term
    assert road == binding.road["registration"]
    assert is_nil(AtRestTableGauge.treadmill_course(cards, "foreign", "forward"))
    assert is_nil(AtRestTableGauge.treadmill_course(seated, "test", "forward"))
  end

  test "effective Gauge travel resolves in the oblique UP and OUT frame" do
    {_, _, cards} = acquire()

    for {direction, sign} <- [{"forward", 1}, {"reverse", -1}] do
      course = AtRestTableGauge.treadmill_course(cards, "test", direction)
      t = course.tick_seconds
      acceleration = sign * course.settings.working

      assert %{
               displacement_components: reading,
               road_point: point,
               realized_pose: pose,
               station_arrival: nil
             } =
               AtRestTableGauge.treadmill_tick(course, %{
                 "distance" => course.drive.distance + acceleration * t * t / 2,
                 "velocity" => acceleration * t,
                 "reverse" => course.drive.reverse
               })

      assert point.a == pose.origin
      assert norm(sub(CardRelationings.native_point(point.b, "B"), point.a)) < 1.0e-9
      assert point.on_segment and point.inverse_residual < 1.0e-9
      assert_in_delta course.road_point.segment_parameter, if(sign > 0, do: 0, else: 1), 1.0e-12
      assert point.segment_parameter > 0 and point.segment_parameter < 1

      %{world: [x, y, z], ordered: ordered, dot_products: diagnostics} = reading
      assert_in_delta ordered.across, x, 1.0e-12
      assert_in_delta ordered.up_by, y - z, 1.0e-12
      assert_in_delta ordered.out_by, :math.sqrt(2) * z, 1.0e-12
      assert_in_delta diagnostics.up, y, 1.0e-12
      assert_in_delta diagnostics.out, (y + z) / :math.sqrt(2), 1.0e-12
      assert sign * ordered.out_by > 0
      assert sign * ordered.up_by < 0
    end
  end

  test "one CUBICAL per ordered File occurrence, including equal marks, apart from the Road" do
    {seated, _, cards} = acquire()
    refute SameMaterialSource.read(seated)
    a = read(cards, "A", 2)
    b = read(cards, "B", 9)
    assert a.occurrence.mark == b.occurrence.mark
    refute a.occurrence.identity == b.occurrence.identity
    assert a.binding == b.binding
    assert a.occurrence.extent == [1, 2]
    assert a.binding.reservation.extent == String.length("R SECOND · synthetic String")
    refute a.binding.road["interval"] == a.occurrence.extent
    assert a.terminal.reservations == %{here: 0.01, over_across: 0.01}
    [p, q] = a.terminal.road_comparison
    assert_in_delta norm(sub(p, q)), 0.01, 1.0e-12
    assert a.terminal.sample_distance > 0
    refute a.sleeve || a.pinning
    for i <- [0, -1, 28, 2.0, "1"], do: refute(read(cards, "A", i))
    refute SameMaterialCourse.read(cards, "A", "stale", 1)
    refute SameMaterialCourse.read(cards, "C", a.binding.token, 1)
  end

  test "J06 retains signed finite order and separates an elected Pointer from the computational pin" do
    {_, _, cards} = acquire()
    alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach

    pose =
      ResponsiveApproach.command(ResponsiveApproach.restore(cards["native"]["A"]), "point", %{
        "x" => 310,
        "y" => 220
      })

    pointed = put_in(cards, ["native", "A"], pose)
    a = read(pointed, "A", 1)
    b = read(pointed, "B", 1)
    assert a.acquisition.pin == TheatreStanding.current_turn(cards)["succession"]["pin"]
    assert a.crossing.inverse < 1.0e-9 and b.crossing.inverse < 1.0e-9
    assert a.pointer.pin_distance > 0
    assert a.pointer.tip == pose.pointer.tip
    assert b.pointer.inverse < 1.0e-9
    [from, toward] = a.pointer.native
    assert_in_delta norm(sub(toward, from)), 0.01, 1.0e-10
    assert_in_delta a.alongside.extent, 0.01, 1.0e-10
    refute SameMaterialCourse.read(cards, "A", a.binding.token, 1)

    changed =
      put_in(
        cards,
        [
          "traversaling_purchase",
          "turns",
          Access.at(1),
          "reciprocalSuccession",
          "conJointing",
          "weave",
          Access.at(1),
          "path"
        ],
        []
      )

    refute read(changed, "A", 1).crossing
    assert read(changed, "A", 1).occurrence == a.occurrence
  end

  test "persisted SIXTH faces preserve custody and refuse a changed corner on reload" do
    {_, _, cards} = acquire()
    persisted = cards |> Jason.encode!() |> Jason.decode!()

    for chart <- ~w(A B) do
      assert read(persisted, chart, 1).presentation.center ==
               read(cards, chart, 1).presentation.center
    end

    path = [
      "traversaling_purchase",
      "turns",
      Access.at(1),
      "reciprocalSuccession",
      "stringingCustody",
      "machineDatum",
      "sixth",
      Access.at(0),
      "B",
      "corners",
      Access.at(0)
    ]

    refute SameMaterialSource.read(put_in(persisted, path, [0, 0, 0]))
  end

  test "stale custody, substituted receiver, shifted Road and misordered marks refuse" do
    {_, _, cards} = acquire()

    for {keys, value} <- [
          {~w(authoredMarks source descriptor revision), "foreign"},
          {~w(authoredMarks cubicalReservation extent), 0},
          {~w(stringingCustody term), "stale"},
          {~w(groundwardCoursing weaving file entries), []},
          {~w(headTail receiving frame center), [0, 0, 0]},
          {~w(road path), []}
        ] do
      changed =
        put_in(
          cards,
          ["traversaling_purchase", "turns", Access.at(1), "reciprocalSuccession" | keys],
          value
        )

      refute SameMaterialSource.read(changed)
    end
  end

  test "RE-SEATING retains SEVENTH, centered Gauge and both directed finite inverses" do
    {_, _, cards} = acquire()
    a = read(cards, "A", 1)
    b = read(cards, "B", 1)
    assert a.staging.phase == "re-seated"
    assert a.seventh == TheatreStanding.current_turn(cards)["deformation"]
    assert a.seventh == b.seventh
    assert a == read(cards, "A", 1)

    for p <- [a, b] do
      assert p.presentation.head["turn"] == 2
      assert p.presentation.tail["turn"] == 1
      assert p.presentation.roll.positive_mark_depth < 0
      assert p.presentation.roll.negative_mark_depth > 0
      assert Enum.all?(p.presentation.center.uv, &(abs(&1 - 0.5) < 1.0e-9))
      assert p.presentation.center.signed < 0
      assert p.presentation.historical.horn_margin < 0
      assert p.presentation.transfer.return_residual < 1.0e-9
    end

    for {x, y} <- Enum.zip(List.flatten(a.presentation.faces), List.flatten(b.presentation.faces)) do
      assert x.inverse_error < 1.0e-9 and y.inverse_error < 1.0e-9
      assert norm(sub(x.native, y.native)) < 1.0e-9
    end

    for {path, value} <- [
          {["predecessor"], 0},
          {["A", "eye"], [0, 0, 0]},
          {["B", "direction"], [0, 1, 0]}
        ] do
      foreign =
        put_in(
          cards,
          [
            "traversaling_purchase",
            "turns",
            Access.at(1),
            "reciprocalSuccession",
            "priorEyeToTail" | path
          ],
          value
        )

      refute read(foreign, "A", 1).presentation
    end
  end

  test "independent Ray and Light, ordered support and directed Collar trials retain their own phases" do
    {seated, _, cards} = acquire()
    a = SameMaterialGeometry.mount(seated, "A")

    %{first_puffing: first, second_xt: second} =
      SameMaterialGeometry.mount(cards, "A").cushion_phases

    assert first.occasion < second.occasion
    assert second.occasion < second.confirmed_occasion
    assert second.door == "ROOMING/01"
    assert first.relation == "FROM WITHIN"
    assert second.relation == "TOWARD ROOMING FROM HERE"
    assert first.fitted_footprint == nil and second.fitted_footprint == nil

    for change <- [
          &Map.put(&1, "operation", "inaugural_rooming_close"),
          &Map.put(&1, "source", "foreign")
        ] do
      changed =
        update_in(cards["events"], fn events ->
          Enum.map(events, fn
            %{"operation" => "inaugural_rooming"} = event -> change.(event)
            event -> event
          end)
        end)

      assert %{first_puffing: ^first, second_xt: nil} = FirstXtLineage.cushion_phases(changed)
    end

    assert a.ray.origin == [3, 1.63, -3] and a.light.origin == [3, 3.63, -1]
    assert a.ray.sacral_line_distance > 0 and a.light.sacral_line_distance > 0
    assert_in_delta a.tongue_miss, 1.310419780, 1.0e-9

    assert a.central_needle.center_appointment == "THE NEEDLE STANDS THROUGH THE CENTER"
    assert is_nil(a.central_needle.fitted_center)

    for {trial, half} <-
          Enum.zip(a.central_needle.trial_spans, [0.106536379, 0.127008858, 0.1362188625]) do
      assert_in_delta trial.half, half, 1.0e-9
      assert_in_delta trial.whole, trial.half * 2, 1.0e-12
    end

    assert a.trial.inside_cushion_face and not a.trial.inside_projected_support

    for {got, expected} <-
          Enum.zip(a.trial.support_edge_margins, [0.113201313, -0.023194740, -0.027539883]),
        do: assert_in_delta(got, expected, 1.0e-9)

    [triangle, rect] = a.faces
    assert rect.contains and not triangle.contains

    for {edge, expected} <- Enum.zip(triangle.edges, [0.107568009, -0.029790189, -0.031351016]),
        do: assert_in_delta(edge.clearance, expected, 1.0e-9)

    [over, around] = a.phases.phases
    assert Enum.all?(over.vertical_control, &(&1 > 0))
    assert Enum.min(over.carried) < 0 and Enum.min(around.carried) < 0
    assert_in_delta a.phases.order_difference, 0.187124161, 1.0e-9
    assert a.phases.inverse < 1.0e-9

    for chart <- ~w(A B) do
      m = SameMaterialGeometry.mount(cards, chart)
      assert m.central_needle.center_appointment == a.central_needle.center_appointment
      assert m.central_needle.fitted_center == nil

      for {signed, native} <- Enum.zip(m.central_needle.trial_spans, a.central_needle.trial_spans) do
        assert signed.half == native.half
        assert signed.endpoints == Enum.map(native.endpoints, &CardRelationings.point(&1, chart))
        assert signed.signed_axis == ClaspedSections.vector(native.signed_axis, chart)

        for {offset, original} <- Enum.zip(signed.signed_half_offsets, native.signed_half_offsets) do
          assert norm(sub(offset, ClaspedSections.vector(original, chart))) < 1.0e-12
        end
      end

      assert m.collar.opening == 2
      assert abs(dot(m.collar.axis, m.collar.normal)) < 1.0e-9
      assert abs(dot(m.collar.axis, m.collar.across)) < 1.0e-9

      for line <- [m.collar.here, m.collar.there] do
        assert line.axis_error < 1.0e-9 and line.inverse_error < 1.0e-9
        refute line.contact || line.trial_segment_hit

        stock = line.prepared_stock
        assert stock.cushion.forward == line.forward_trial
        assert stock.cushion.reverse == line.reverse_trial
        refute stock.interval

        for face <- [stock.cushion, stock.pan_interface] do
          assert_in_delta face.forward.parameter + face.reverse.parameter, 1.0, 1.0e-9
          assert face.inverse_error < 1.0e-9
          refute face.segment_hit
        end

        refute stock.cushion.forward.parameter == stock.pan_interface.forward.parameter
      end

      refute m.mounted
    end
  end
end
