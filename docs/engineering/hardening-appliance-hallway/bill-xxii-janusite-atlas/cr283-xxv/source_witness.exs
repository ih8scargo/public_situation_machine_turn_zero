defmodule BillXXVCR283Witness do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    AtRestInscriptioning,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    CubicalFaceRegistration,
    HelicalNext,
    InscriptionResolution,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @operating "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @lawful "priv/grounding/twentieth/lawful-relationings.json"

  # These assertions observe the exact already authenticated and elected production stage.
  def check_five(five, stage) do
    station = stage.station_registration
    registered = station.ribbon_registration
    assert registered.scope == station.scope
    assert registered.floor.own_working_four.corners == stage.center.corners
    assert registered.passage.scope.road == stage.hairpin.traversaling.road
    assert registered.passage.scope.offering_road == stage.path.road
    refute registered.passage.scope.road == registered.passage.scope.offering_road
    assert registered.passage.original_point == nil
    assert registered.passage.original_datum == nil
    assert registered.passage.receiving_face.actual == nil
    assert registered.passage.pin.original == nil and registered.passage.pin.next_pin == nil
    assert registered.passage.out_reading.return == registered.passage.forward
    assert registered.joint.original_material_point == nil
    assert registered.joint.original_material_datum == nil
    assert registered.joint.acquired_helix_to_toe == nil
    assert registered.joint.out_reading.after == nil
    assert registered.joint.out_reading.return == [registered.joint.civic.toe.point]
    assert registered.diagonal.a.reciprocal == Enum.reverse(registered.diagonal.a.forward)
    assert registered.crossing.illumination == :dark
    assert five.purchase_section.engaging_menting.material_point == nil
    assert station.actual_datum.knowledge == :unknown
    assert stage.turn == 0
  end

  def check_reference(view, request, stage) do
    params = Map.merge(request, %{action: "reference", target: "one-for-tail", phase: "preview"})
    render_hook(view, "at-rest-center-clip", params)

    assert_reply(view, %{
      reference_phase: :preview,
      reference_stamp: preview,
      reference_read: read
    })

    assert read.out_reading.scope.re_reference == "string-tail"
    assert read.out_reading.scope.passage == "ribbon-passageway"
    assert read.out_reading.scope.ribbon_occurrence.road == stage.hairpin.traversaling.road

    hold = Map.merge(params, %{phase: "hold", reference_stamp: preview})
    render_hook(view, "at-rest-center-clip", Map.put(hold, :target, "string-tail"))
    assert_reply(view, %{out_reading: %{after: nil, return: before}})
    assert before == [stage.center.point]

    render_hook(view, "at-rest-center-clip", Map.put(params, :target, "1"))
    assert_reply(view, %{out_reading: %{after: nil, return: ^before}})

    render_hook(view, "at-rest-center-clip", hold)
    assert_reply(view, %{reference_phase: :held, reference_stamp: held})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(params, %{phase: "regard", reference_stamp: held})
    )

    assert_reply(view, %{reference_phase: :regarded, reference_read: ^read})
    assert read.out_reading.return == before and read.out_reading.effect == :none
  end

  def check_centered(clip, stage) do
    course = clip.oag.centered_course
    registered = course.ribbon_registration
    assert registered.passage.bend.ordered == Enum.take(registered.passage.forward, -3)
    assert registered.passage.original_point == nil and registered.passage.original_datum == nil
    assert registered.passage.reciprocal == Enum.reverse(registered.passage.forward)
    assert registered.passage.scope.offering_road == stage.path.road
    assert course.return == stage.center.corners
    assert course.material_effect == :none and stage.turn == 0

    assert [appointment, wall] = course.down_under
    assert appointment.office == :appointmenting and wall.office == :longhouse_gallery_wall
    assert appointment.source != wall.source and appointment.receiver != wall.receiver
    assert appointment.actual_incidence == nil and wall.actual_incidence == nil
    assert appointment.out_reading.return == appointment.out_reading.before
    assert wall.out_reading.return == wall.out_reading.before

    # A local LEFT direction is the negative of the ordered face edge,
    # through the existing chart vector map; translation applies to points only.
    [a, b | _] = stage.center.corners
    left = unit(sub(a, b))
    [native_a, native_b] = Enum.map([a, b], &CardRelationings.native_point(&1, stage.chart))
    assert_close(left, ClaspedSections.vector(unit(sub(native_a, native_b)), stage.chart))
  end

  test "B first Fore Edge stays on the filed +Z face and raising returns the same fixed edge" do
    stock = Computatorium.native_world()["stock"]["cb:square-axle"]

    assert stock["revision"] ==
             "8fafe992bf9f7abd76c28dc3227d74f3058b50c5cb57d2ab4bc588c503cdcc2a"

    [[x, low, near], [xx, high, far]] = stock["bounds"]
    [p, q, _, _] = fore_face = [[x, low, far], [xx, low, far], [xx, high, far], [x, high, far]]
    side = [[xx, low, near], [xx, high, near], [xx, high, far], [xx, low, far]]
    cap = [[x, high, far], [xx, high, far], [xx, high, near], [x, high, near]]

    refute fore_face == side or fore_face == cap
    flat = [p, q, add(q, [0, 0, -1]), add(p, [0, 0, -1])]
    raised = [p, q, add(q, [0, 1, 0]), add(p, [0, 1, 0])]

    for chart <- ~w(B A) do
      sign = &CardRelationings.point(&1, chart)
      [from, toward, _, _] = finite = Enum.map(fore_face, sign)
      %{normal: normal} = ProjectioningManifold.finite_basis(finite)
      assert_close(normal, ClaspedSections.vector([0, 0, 1], chart))
      assert_close(unit(sub(toward, from)), [1, 0, 0])
      assert_close(CardRelationings.native_point(from, chart), p)
      assert_close(CardRelationings.native_point(toward, chart), q)
      if chart == "B", do: assert_close(from, [5.94, 2.08, 0.4])

      rotation = fn point, axis, degrees ->
        add(from, RoomRibbon.rotate(sub(point, from), axis, degrees * :math.pi() / 180))
      end

      axis = unit(sub(toward, from))
      expected = Enum.map(raised, sign)
      signed_flat = Enum.map(flat, sign)
      signed_raised = Enum.map(signed_flat, &rotation.(&1, axis, 90))
      Enum.zip_with(signed_raised, expected, &assert_close/2)

      Enum.zip_with(signed_raised, signed_flat, fn a, b ->
        assert_close(rotation.(a, axis, -90), b)
      end)

      [_, _, top_right, _] = signed_raised
      [_, _, flat_right, _] = signed_flat
      assert norm(sub(rotation.(flat_right, axis, -90), top_right)) > 1.99
      assert norm(sub(rotation.(flat_right, normal, 90), top_right)) > 1

      assert_close(
        add(toward, scale(ClaspedSections.vector([0, 1, 0], chart), 0.94)),
        Enum.at(finite, 2)
      )

      # The original XT TO XT segment reaches the ordered Groundward edge.
      [xt, seat] = Enum.map([[3, 0, -2], [3, 0, -3]], sign)
      forward = ProjectioningManifold.incidence(finite, xt, sub(seat, xt))
      returning = ProjectioningManifold.incidence(finite, seat, sub(xt, seat))
      assert_in_delta forward.parameter, 0.94, @epsilon
      assert_in_delta forward.parameter + returning.parameter, 1, @epsilon
      assert_close(forward.point, scale(add(from, toward), 0.5))
      assert_close(returning.point, forward.point)

      yt = AtRestAxleRegarding.yt_to_xt(chart)
      assert_in_delta yt.axial_gap, 1.46, @epsilon
      assert yt.axle_intersections == [] and yt.developed_same_source == nil
      assert yt.inverse == Enum.reverse(yt.course)
      assert_close(yt.straight_trial.endpoint, sign.([3, 0.90, -3]))
      assert [%{point: hit}] = yt.straight_trial.occupied_hits
      assert_close(hit, sign.([3, 0.94, -3]))
      assert_in_delta yt.bore.side_clearance, 0.04, @epsilon
    end
  end

  test "axial and transverse clearances re-read the recorded R58 rail and held Pan" do
    source = File.read!(@operating) |> Jason.decode!()
    route = source["route"]
    [onward, valve, upstanding] = Enum.slice(route["ribbon"], 15, 3)

    assert Enum.map([onward, valve, upstanding], & &1["id"]) ==
             ["Mixing · ONWARD", "Groundward Selectioning Valve", "Mixing · UPSTANDING"]

    assert Enum.at(onward["point"], 1) < 0.94
    [_, [stock_right, _, _]] = route["stock"]["cb:square-axle"]["bounds"]
    assert_in_delta Enum.min(Enum.map(onward["vertices"], &hd/1)) - stock_right, 0.06, @epsilon

    for chart <- ~w(B A) do
      sign = &CardRelationings.point(&1, chart)
      layered = ClaspedSections.landing_section(chart)

      Enum.zip_with(layered.intervals, [0.06, 0.04, 0.06], fn interval, n ->
        assert_in_delta interval.extent, n, @epsilon

        assert_close(
          sub(interval.toward, interval.from),
          scale(ClaspedSections.vector([0, 1, 0], chart), n)
        )
      end)

      assert_in_delta layered.total_extent, 0.16, @epsilon
      assert layered.boundary["nativeStation24"]["occupiedPassageAvailable"] == false
      assert_in_delta layered.boundary["nativeStation24"]["margin"], -0.15, @epsilon

      assert_in_delta layered.boundary["independentRelief"]["margin"],
                      0.0423678656958586,
                      @epsilon

      assert layered.mounted_opening == nil

      compare = ClaspedSections.valve_partition(ClaspedSections.valve(), [-0.06, 0, 0.04])
      assert compare.source == ["/route/ribbon/15", "/route/ribbon/16"]
      assert compare.endpoints == Enum.map([onward, valve], & &1["point"])
      [a, b] = Enum.map(compare.endpoints, sign)

      Enum.zip_with(compare.cuts, [{2 / 27, 0.94}, {8 / 27, 1.0}, {4 / 9, 1.04}], fn cut,
                                                                                     {t, height} ->
        assert_in_delta cut.forward, t, @epsilon
        assert_in_delta cut.forward + cut.returning, 1, @epsilon
        expected = sign.([3.18, height, -3.02])
        assert_close(sign.(cut.point), expected)
        assert_close(add(b, scale(sub(a, b), cut.returning)), expected)
      end)
    end
  end

  test "TWELVE retains its source and the projected offset rather than an installed station" do
    foot = File.read!(@lawful) |> Jason.decode!() |> Map.fetch!("foot")
    [from, toward] = foot["comparison"]
    assert_in_delta norm(sub(toward, from)), 1, @epsilon
    gap = 1 - :math.sqrt(0.5)
    assert_in_delta Enum.at(toward, 2), -gap, @epsilon
    [_, offset_b, _] = ClaspedSections.vector([0, 0, -gap], "B")
    assert_in_delta offset_b, -gap, @epsilon
    assert foot["coil"]["station"] == 12
    assert foot["coil"]["section"] == "snail:coil/12"
    assert foot["coil"]["index"] == 1 and foot["coil"]["phase"] == -45
    ninety = add(from, scale(sub(toward, from), 0.9))
    assert_in_delta norm(sub(foot["coil"]["contact"], ninety)), 2.856211724426, @epsilon
    read = ProjectioningManifold.one_tenth()
    Enum.zip_with(read["mapped"], [[3, 0.94, -3], [3, 1.04, -3]], &assert_close/2)
    [a, b] = read["mapped"]
    assert_close(add(a, scale(sub(b, a), 0.6)), [3, 1, -3])
  end

  test "civic N18 and transported N18 retain ordered Toe identity across both charts" do
    id = "inscription-letter-18"
    civic = InscriptionResolution.curved_cage(id)
    source = HelicalNext.reference().roundabout

    for chart <- ~w(B A) do
      local = CubicalFaceRegistration.read(civic, chart)
      transported = Enum.find(AtRestInscriptioning.cages(source, chart), &(&1["id"] == id))
      assert transported.carrier == "operating-witness.json#/assembly/coil"
      assert transported["interval"] == [0.68, 0.72]
      other = transported.face_registration
      assert local.toes.leading.face == other.toes.leading.face
      refute local.toes.leading.point == other.toes.leading.point

      Enum.each([local, other], fn read ->
        [leading, trailing | _] = read.faces
        assert leading.id == read.toes.leading.face
        assert trailing.id == read.toes.trailing.face
        [_, _, right, left] = leading.ordered_four
        assert_close(scale(add(right, left), 0.5), read.toes.leading.point)
        refute leading.center == read.toes.leading.point
        assert leading.inverse_residual < @epsilon and trailing.inverse_residual < @epsilon

        assert Enum.all?(read.faces, fn
                 %{inverse_residual: residual} -> residual < @epsilon
                 %{refusal: "finite planar convex FOUR unavailable"} -> true
               end)
      end)

      IO.inspect(
        %{
          chart: chart,
          civic: local.toes,
          transported: other.toes,
          civic_face_counts: counts(local),
          transported_face_counts: counts(other)
        },
        label: "CR-283 ordered original civic and transported Toe references"
      )
    end
  end

  defp counts(read),
    do:
      Enum.frequencies_by(
        read.faces,
        &if(Map.has_key?(&1, :refusal), do: :refused, else: :registered)
      )

  defp assert_close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end
