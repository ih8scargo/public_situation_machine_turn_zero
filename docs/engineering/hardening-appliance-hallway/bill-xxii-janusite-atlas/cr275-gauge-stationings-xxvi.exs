defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR275Witness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestGlass,
    AtRestScene,
    AtRestTableGauge,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    HelicalNext,
    NeedleMixingRegarding,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @tolerance 1.0e-9
  @inspection Path.expand("../../../architecture/inspectioning", __DIR__)
  @operating @inspection
             |> Path.join("one-working-machine/operating-witness.json")
             |> File.read!()
             |> Jason.decode!()
  @gates @inspection
         |> Path.join("mixing-chamber-witness.json")
         |> File.read!()
         |> Jason.decode!()
         |> Map.fetch!("seventh_sixth")

  setup_all do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    cards = CardMotor.initial()

    context =
      BoundedStageOne.context(
        String.duplicate("0", 40),
        scene.geometry_revision,
        "test",
        %{turn: 0},
        cards
      )

    groundward = %{folder: nil, file: nil, acquired_file: nil}

    Map.new(~w(A B), fn chart ->
      {chart,
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context)}
    end)
  end

  test "distinguishes terminal axial distance, occupied stock, and registered Footing", reads do
    footing = ClaspedSections.footing()
    [foot, tongue] = footing.here
    [diagonal_from, diagonal_toward] = footing.projection
    assert foot == [3, 0.94, -3]
    assert_close(tongue, [3, 1.04, -3])
    assert_close(diagonal_from, [3, 3.936396103067893, -0.3636038969321074])
    assert_close(diagonal_toward, [3, 4.007106781186548, -0.29289321881345265])
    assert_delta(norm(sub(tongue, foot)), 0.10)
    assert footing.residual < @tolerance

    for chart <- ~w(A B) do
      reading = reads[chart]
      axle = evidence(reading.axle_regarding.studies, "02")
      [[x, floor, z], [xx, top, zz]] = axle.axle.a_bounds
      assert floor == 0 and top == 0.94
      assert_delta(xx - x, 0.12)
      assert_delta(zz - z, 0.12)
      [post_from, post_toward] = axle.fixed_post
      assert_delta(norm(sub(post_toward, post_from)), 6.0)
      assert_delta(axle.retained_bore.width, 0.20)
      assert_delta(axle.retained_bore.clearance_per_side, 0.04)
      assert axle.retained_bore.interval_a == [0.12, 0.16]

      yt = axle.yt_to_xt
      [from, terminal] = yt.course
      assert_close(CardRelationings.native_point(from, chart), [3, 8.4, -3])
      assert_close(CardRelationings.native_point(terminal, chart), [3, 2.4, -3])
      assert yt.inverse == Enum.reverse(yt.course)
      assert_delta(norm(sub(terminal, from)), 6.0)
      assert_delta(yt.axial_gap, 1.46)
      assert yt.axle_intersections == []
      refute axle.same_occurrence_support
      refute axle.mounted_passage

      landing = ClaspedSections.landing_section(chart)

      for {interval, extent} <- Enum.zip(landing.intervals, [0.06, 0.04, 0.06]) do
        assert_delta(interval.extent, extent)

        assert_delta(
          dot(sub(interval.toward, interval.from), ClaspedSections.vector([0, 1, 0], chart)),
          extent
        )
      end

      assert_delta(yt.axial_gap - landing.total_extent, 1.30)
      refute landing.mounted_opening

      top_face =
        Enum.map(
          [[x, top, z], [x, top, zz], [xx, top, zz], [xx, top, z]],
          &CardRelationings.point(&1, chart)
        )

      down = ClaspedSections.vector([0, -1.50, 0], chart)
      entry = ProjectioningManifold.finite_incidence(top_face, terminal, down)

      inverse =
        ProjectioningManifold.finite_incidence(top_face, add(terminal, down), scale(down, -1))

      assert entry.inside and inverse.inside
      assert_delta(entry.signed, -1.50)
      assert_delta(inverse.signed, 1.50)
      assert_delta(entry.parameter, 1.46 / 1.50)
      assert_delta(inverse.parameter, 1 - entry.parameter)
      assert_close(entry.point, inverse.point)

      assert_delta(
        top - Enum.at(CardRelationings.native_point(add(terminal, down), chart), 1),
        0.04
      )

      for parameter <- [0.0, 0.5, 1.0] do
        [mapped_from, mapped_toward] = footing.mapped
        groundward = add(foot, scale(sub(tongue, foot), parameter))
        mapped = add(mapped_from, scale(sub(mapped_toward, mapped_from), parameter))

        assert_close(
          CardRelationings.point(mapped, chart),
          CardRelationings.point(groundward, chart)
        )
      end

      doll = reading.tupleship.airiness_doll
      assert_delta(doll.up.vertical, 1.161396103067893)
      assert doll.up.direct_cut.between
      refute doll.up.direct_cut.finite
      assert doll.up.direct_cut.margin < -3
      refute doll.up.mounted_transform
      assert Enum.map(doll.gauge.a04.addresses, & &1.address) == Enum.to_list(0..24)
      refute doll.gauge.road_binding
      assert Enum.all?(doll.five.cuts, &(&1.result == :miss))
    end
  end

  test "keeps signed material sections and station identities separate from the fixed Gauge",
       reads do
    route = ClaspedSections.course("A").sections
    native_poses = @operating["nativePoses"]
    [from, toward] = Enum.slice(route, 27, 2)
    assert [from.id, toward.id] == ["Above native Pan", "Far approach"]
    assert Enum.map(Enum.slice(native_poses, 35, 2), & &1["id"]) == [from.id, toward.id]

    assert Enum.map(Enum.slice(native_poses, 27, 2), & &1["id"]) ==
             ["flick-to-approach-v2/000", "flick-to-approach-v2/001"]

    assert_close(from.center, [4.35, 1.5853524444579263, -2.7125325856433222])
    assert_close(toward.center, [4.35, 1.47, -1.50])

    for chart <- ~w(A B) do
      signed_route = ClaspedSections.course(chart).sections
      [mix_from, valve, mix_toward] = Enum.slice(signed_route, 15, 3)

      assert [mix_from.id, valve.id, mix_toward.id] ==
               ["Mixing · ONWARD", "Groundward Selectioning Valve", "Mixing · UPSTANDING"]

      assert_delta(norm(sub(valve.center, mix_from.center)), 0.27)
      assert_delta(norm(sub(mix_toward.center, valve.center)), 0.28)
      mixing = NeedleMixingRegarding.read(CardMotor.initial(), chart)
      assert_delta(mixing.chains.developed_mixing, 0.55)
      refute mixing.valve.installed_actuation

      [signed_from, signed_toward] = Enum.slice(signed_route, 27, 2)
      assert_signed_section(from, signed_from, chart)
      assert_signed_section(toward, signed_toward, chart)
      axis = sub(signed_toward.center, signed_from.center)
      up = ClaspedSections.vector([0, 1, 0], chart)
      elevation = dot(axis, up)
      assert_delta(norm(axis), 1.218007167)
      assert_delta(elevation, -0.1153524444579263)
      assert_delta(inclination(axis, up), -5.434391838)
      assert_delta(inclination(scale(axis, -1), up), 5.434391838)

      entry =
        ProjectioningManifold.finite_incidence(signed_toward.vertices, signed_from.center, axis)

      assert entry.inside
      assert_delta(entry.parameter, 1.0)
      assert_delta(entry.signed, dot(signed_toward.onward, axis))

      inverse =
        ProjectioningManifold.finite_incidence(
          signed_from.vertices,
          signed_toward.center,
          scale(axis, -1)
        )

      assert inverse.inside
      assert_delta(inverse.parameter, 1.0)
      assert_delta(inverse.signed, -dot(signed_from.onward, axis))

      through = reads[chart].tupleship.transverse.through
      bellows = Enum.slice(through.sections, 27, 2)
      assert Enum.map(bellows, & &1.id) == ["snail:coil/27", "snail:coil/28"]
      [cut_from, cut_toward] = bellows

      assert_delta(
        cut_toward.developed - cut_from.developed,
        norm(sub(cut_toward.center, cut_from.center))
      )

      refute through.seventh_receiver
      refute through.occupied_sweep

      for cut <- bellows do
        assert length(cut.ordered_section) == 4
        assert cut.width > 0 and cut.prepared_section_depth > 0
        assert length(cut.section_limits) == 2
        assert cut.outside.corners == Enum.reverse(cut.inside.corners)
        assert_close(cut.outside.normal, scale(cut.inside.normal, -1))
      end

      for section <- [signed_from, signed_toward] ++ bellows do
        gauge = AtRestTableGauge.station_reference(section.center, chart)
        assert gauge.inverse_residual < @tolerance
        assert_delta(gauge.control.parameter + gauge.control.reciprocal_parameter, 1.0)
        assert gauge.distance > 0
        refute gauge.station_binding
        refute gauge.station_arrival

        report(
          {chart, section.id, gauge.control.parameter, gauge.control.finite_parameter,
           gauge.distance}
        )
      end

      [fixed_end, _] = AtRestTableGauge.gauge().section
      zero = AtRestTableGauge.station_reference(CardRelationings.point(fixed_end, chart), chart)
      assert zero.distance < @tolerance
      refute zero.station_binding
      refute zero.station_arrival

      [wall_from, wall_toward] = zero.control.endpoints
      [wall_near, wall_far] = wall_faces(chart)

      for {face, parameter} <- [{wall_near, 9 / 49}, {wall_far, 15 / 49}] do
        hit = ProjectioningManifold.finite_incidence(face, wall_from, sub(wall_toward, wall_from))

        reverse =
          ProjectioningManifold.finite_incidence(face, wall_toward, sub(wall_from, wall_toward))

        assert hit.inside and reverse.inside
        assert_delta(hit.parameter, parameter)
        assert_delta(reverse.parameter, 1 - parameter)
        assert_delta(hit.signed, 0.49)
        assert_delta(reverse.signed, -0.49)
        assert_close(hit.point, reverse.point)

        unrelated = ProjectioningManifold.finite_incidence(face, signed_from.center, axis)
        refute unrelated.inside
        assert unrelated.parameter < 0
      end

      wall_center = CardRelationings.point([5.498361316135508, 1.63, -0.9558861958891294], chart)

      wall =
        wall_center
        |> AtRestTableGauge.station_reference(chart)
        |> AtRestTableGauge.pretend_three(chart)

      assert_delta(wall.false_lock.separation, 2.783022613365598)
      refute wall.false_lock.mounted
      refute wall.arrival
      report({chart, :course, axis, entry.signed, inverse.signed})
      report({chart, :fixed_gauge, zero.source, zero.control.endpoints})
    end
  end

  test "preserves the independent Gate, finite E and opaque Monitor refusals", reads do
    assert_close(@gates["anchor"], [2.0807611844574883, 3.6, -2.0807611844574883])
    assert_delta(@gates["chord_difference_degrees"], 13.990376758)
    assert Enum.map(@gates["gates"], & &1["step"]) == [-0.06, 0.06]

    for {gate, reverse} <- Enum.zip(@gates["gates"], @gates["reversed_incidence"]) do
      assert gate["signed_incidence"] > 0
      assert_delta(reverse, -gate["signed_incidence"])
      assert Enum.min(gate["margins"]) > 0
    end

    assert Enum.all?(@gates["narrow_gates"], &(Enum.max(&1["margins"]) < 0))

    for chart <- ~w(A B) do
      reading = reads[chart]
      pane = evidence(reading.axle_regarding.studies, "03")
      e = evidence(reading.oag_regarding.studies, "E")
      refute e.mounted_clearance
      [cube, _] = evidence(reading.seam_regarding.plates, 7).cubes
      assert_delta(cube.edge, 0.04)
      assert_delta(cube.depth.signed_gap, 0.005)
      assert_delta(cube.depth.axial_overlap, 0.0)
      refute cube.depth.mounted_clearance

      {low, high} =
        cube.vertices
        |> Enum.map(&(CardRelationings.native_point(&1, chart) |> List.last()))
        |> Enum.min_max()

      [[_, _, monitor_low], [_, _, monitor_high]] = pane.monitor.a_bounds
      assert_delta(min(high, monitor_high) - max(low, monitor_low), 0.020)
      assert pane.incidence.monitor.eye.forward_finite
      refute pane.incidence.candidate.eye.forward_finite
      refute pane.actual_fitted_pane
      refute pane.supported_passage

      glass = AtRestGlass.engagingmenting(CardMotor.initial(), chart)
      refute glass.archive.mounted
      refute glass.mounted_e3_transform
      refute glass.mounted_independent_receiver
      assert glass.current.eye.origin != glass.current.light.origin
      assert Enum.all?(glass.current.samples, &(!&1.material_passage))
      assert_delta(glass.current.stock_depth, 0.009)
      assert_delta(glass.archive.intervening, 0.65)
      trace = glass.archive.through
      assert trace.beyond.near.inside and trace.beyond.far.inside
      assert 0 < trace.beyond.near.parameter and trace.beyond.far.parameter < 1
      assert trace.between.near.parameter < 1 and trace.between.far.parameter > 1
      refute trace.outside.near.inside or trace.outside.far.inside
      assert trace.reverse.near.signed < 0 and trace.reverse.far.signed < 0
      refute trace.reverse.near.forward or trace.reverse.far.forward

      report(
        {chart, :optics,
         Map.new(pane.incidence, fn {part, rays} ->
           {part, Map.new(rays, fn {ray, hit} -> {ray, {hit.forward_finite, hit.signed}} end)}
         end)}
      )
    end
  end

  defp evidence(rows, id), do: Enum.find(rows, &(&1.id == id)).evidence

  defp wall_faces(chart) do
    %{"bounds" => [[left, low, near], [right, high, far]]} = AtRestTableGauge.gauge().stock

    for z <- [near, far] do
      Enum.map(
        [[left, low, z], [right, low, z], [right, high, z], [left, high, z]],
        &CardRelationings.point(&1, chart)
      )
    end
  end

  defp inclination(axis, up) do
    rise = dot(axis, up)
    :math.atan2(rise, norm(sub(axis, scale(up, rise)))) * 180 / :math.pi()
  end

  defp assert_signed_section(native, signed, chart) do
    assert native.id == signed.id
    assert_close(CardRelationings.point(native.center, chart), signed.center)
    assert_close(ClaspedSections.vector(native.up, chart), signed.up)
    assert_close(ClaspedSections.vector(native.onward, chart), signed.onward)
    assert length(signed.vertices) == 4

    for {corner, reciprocal} <- Enum.zip(native.vertices, signed.vertices) do
      assert_close(corner, CardRelationings.native_point(reciprocal, chart))
    end
  end

  defp assert_close(actual, expected), do: assert(norm(sub(actual, expected)) < @tolerance)
  defp assert_delta(actual, expected), do: assert_in_delta(actual, expected, @tolerance)

  defp report(value) do
    if System.get_env("PSM_CR275_REPORT") == "1", do: IO.inspect(value, label: "CR-275")
  end
end
