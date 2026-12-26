defmodule PublicSituationMachineTurnZero.Architecture.AtRestTransverseRegarding do
  @moduledoc "The appointed transverse radius and finite assembly Ribbon in ordinary Regard."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    ReciprocalRegistration,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "65b20877de4533b0740b3724b62f1b48733bf5e0"
  @source "priv/grounding/nineteenth-registration.json#/seam"
  @table "ROOMING/01"
  @monitor "cb:monitor"
  @archive "docs/engineering/hardening-appliance-hallway/gobbs-camera-monitor-incidence/hip-sacral-verification.json"
  @archive_path Path.expand("../../../" <> @archive, __DIR__)
  @external_resource @archive_path
  @historical @archive_path |> File.read!() |> Jason.decode!() |> Map.fetch!("acquired")

  def read(reading, tuple) do
    chart = tuple.chart
    sign = &CardRelationings.point(&1, chart)
    direction = &ClaspedSections.vector(&1, chart)
    [left, right] = ReciprocalRegistration.source()["seam"]
    center = scale(add(left, right), 0.5)
    axis = unit(sub(right, left))
    monitor = Computatorium.native_world()["stock"][@monitor]
    [a, b] = monitor["bounds"]
    signed = sign.(center)
    sections = ribbon_sections(tuple.ribbon.sections)
    oag = Enum.find(reading.oag_regarding.studies, &(&1.id == "C")).evidence

    %{
      authority: @authority,
      chart: chart,
      units: "EX-TENT",
      across: %{
        source: @source,
        center: signed,
        center_in_groundward: relative(signed, tuple.center.frames.machine),
        center_in_eye_comparator: relative(signed, tuple.center.frames.seated),
        center_in_hip_comparator:
          relative(signed, %{
            origin: tuple.akimbo.body.origin,
            axes: tuple.akimbo.body.basis
          }),
        axis: direction.(axis),
        span: norm(sub(right, left)),
        outward: %{
          office: "XT TOWARD YT · LEFT toward RIGHT",
          points: Enum.map([left, center, right], sign)
        },
        reciprocal: %{
          office: "YT TOWARD XT · RIGHT toward LEFT",
          points: Enum.map([right, center, left], sign)
        },
        elected_half: %{from: signed, toward: sign.(right), radius: norm(sub(right, center))},
        opposite_half: %{from: signed, toward: sign.(left), radius: norm(sub(left, center))},
        monitor: %{
          source: monitor["revision"],
          native_bounds: monitor["bounds"],
          extents: sub(b, a)
        },
        oag: %{bar: oag.bar.course, directed_candidates: oag.courses},
        same_occurrence_material_interface: nil
      },
      rotary: rotations(chart),
      through: %{
        source: tuple.ribbon.source,
        sections: sections,
        forward: Enum.map(sections, & &1.id),
        reciprocal: sections |> Enum.reverse() |> Enum.map(& &1.id),
        developed_centerline: sections |> List.last() |> Map.fetch!(:developed),
        archived_opening: tuple.cubical.stock.open_axial,
        compared_stock_thickness: tuple.cubical.stock.ribbon_thickness,
        shortfall: tuple.cubical.stock.ribbon_thickness - tuple.cubical.stock.open_axial,
        eighth_half_sections: eighth_half_sections(sign),
        historical_seventh_cut: historical_cut(left, right, monitor["bounds"], sign),
        seventh_receiver: nil,
        mounted_stock_thickness: nil,
        occupied_sweep: nil,
        required:
          "Measure the signed SEVENTH opening and installed Ribbon section at the same TERM, TURN and support, with each rotary pivot, entering/receiving bounds and the swept volume."
      },
      upstanding: %{
        cage_source: tuple.caging.source,
        bunting_source: tuple.center.bunting.placed_source,
        cubical_edge: tuple.cubical.cubical.edge,
        coil_plan_return: tuple.planes.interpolation.repeated_plan,
        separate_ground_corner_gap: tuple.planes.interpolation.corner_radius - 2,
        fitted_rail_sweep: nil
      },
      motor_advanced: false
    }
  end

  defp historical_cut(left, right, [minimum, maximum], sign) do
    corners = @historical["seventh"]["carried_corners"]
    forward = ProjectioningManifold.incidence(corners, left, sub(right, left))
    reciprocal = ProjectioningManifold.incidence(corners, right, sub(left, right))

    %{
      source: @archive <> "#/acquired/seventh/carried_corners",
      occurrence: Map.take(@historical["binding"], ~w(turn bearing pocketing address)),
      ordered_corners: Enum.map(corners, sign),
      forward: %{forward | point: sign.(forward.point)},
      reciprocal: %{reciprocal | point: sign.(reciprocal.point)},
      stock_margin:
        Enum.zip_with([forward.point, minimum, maximum], fn [x, lo, hi] ->
          min(x - lo, hi - x)
        end),
      supported_passage: nil
    }
  end

  defp eighth_half_sections(sign) do
    CardThreshold.source()["seam"]["halfSections"]
    |> Enum.with_index()
    |> Enum.map(fn {section, index} ->
      %{
        source: "CardThreshold.source/0#/seam/halfSections/#{index}",
        extent: section["extent"],
        boundary: Enum.map(section["path"], sign)
      }
    end)
  end

  defp rotations(chart) do
    registration = ResponsiveApproach.initial()
    state = ResponsiveApproach.command(registration, "arrive", %{"id" => @table})
    room = ResponsiveApproach.rooming_section(state)
    sign = &CardRelationings.point(&1, chart)
    neutral = ResponsiveApproach.table_section(state, room)

    pairs =
      for {key, alias_name} <- [left: "regard-toward-xt", right: "regard-toward-yt"], into: %{} do
        {"roundabout", %{"delta" => degrees}} = ResponsiveApproach.control(alias_name, %{})
        prepared = ResponsiveApproach.table_boundaries(%{state | table_tilt: degrees}, room)
        neutral_rim = ResponsiveApproach.table_boundaries(state, room).upper.outer
        posed = prepared.upper.outer

        restored =
          Enum.map(posed, fn point ->
            add(
              neutral.point,
              RoomRibbon.rotate(
                sub(point, neutral.point),
                neutral.axis,
                -degrees * :math.pi() / 180
              )
            )
          end)

        {key,
         %{
           regard_alias: alias_name,
           angle: degrees,
           pivot: sign.(neutral.point),
           axis: ClaspedSections.vector(neutral.axis, chart),
           entering: Enum.map(neutral_rim, sign),
           rim: Enum.map(posed, sign),
           bounds:
             for(
               level <- [:upper, :lower],
               wall <- [:outer, :inner],
               do: %{level: level, wall: wall, points: Enum.map(prepared[level][wall], sign)}
             ),
           return: Enum.map(restored, sign),
           inverse_residual:
             Enum.zip_with(neutral_rim, restored, &norm(sub(&1, &2))) |> Enum.max()
         }}
      end

    %{
      source: "ResponsiveApproach.control/2 · rooming_section/1 · table_boundaries/2",
      rooming: @table,
      sides: pairs,
      order: "Each prepared rotation runs from neutral and returns by its own inverse.",
      simultaneous_rotation: nil,
      mounted_axes_and_degrees_of_freedom: nil
    }
  end

  @doc "Resolve the independent filed Bellows working slices by their full assembly addresses."
  def bellows_slices(sections) do
    sections
    |> ribbon_sections()
    |> Enum.filter(&(&1.id in ["snail:coil/27", "snail:coil/28"]))
  end

  defp ribbon_sections(sections) do
    {rows, _} =
      Enum.map_reduce(sections, {nil, 0.0}, fn row, {previous, length} ->
        [a, b, _, d] = row.vertices
        strip = row.open_strip
        developed = if previous, do: length + norm(sub(row.center, previous)), else: length

        {%{
           id: row.id,
           center: row.center,
           ordered_section: row.vertices,
           width: norm(sub(b, a)),
           prepared_section_depth: norm(sub(d, a)),
           developed: developed,
           section_limits: strip.along,
           outside: %{corners: strip.vertices, normal: strip.normal},
           inside: %{corners: Enum.reverse(strip.vertices), normal: strip.inverse_normal}
         }, {row.center, developed}}
      end)

    rows
  end

  defp relative(point, frame), do: Enum.map(frame.axes, &dot(sub(point, frame.origin), &1))
end
