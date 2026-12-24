defmodule PublicSituationMachineTurnZero.Architecture.AtRestNinthResolution do
  @moduledoc "Read the signed NINTH receiving cut against existing U13 and Crossing references."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCubicalRegarding,
    Bearingings,
    CardRelationings,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @atlas "docs/architecture/inspectioning/one-working-machine/composition.json"
  @atlas_file Path.expand("../../../#{@atlas}", __DIR__)
  @external_resource @atlas_file
  @cubical @atlas_file
           |> File.read!()
           |> Jason.decode!()
           |> Map.fetch!("things")
           |> Enum.find(&(&1["id"] == "quadrangling"))
  @epsilon 1.0e-9

  def read(%{hairpin: %{} = hairpin, chart: chart} = stage, crossing) do
    manifold = ProjectioningManifold.crossing_regard(crossing, chart)
    circuit = AtRestCubicalRegarding.quadrangling(manifold)
    sign = &CardRelationings.point(&1, chart)
    workshop = stage.u13.workshop
    workshop_axis = stage.u13.bearing.direction

    up = stage.u13.tines |> hd() |> Map.fetch!(:endpoints) |> ordered_vector()
    other_up = stage.u13.tines |> List.last() |> Map.fetch!(:endpoints) |> ordered_vector()
    world_zeroeth = Bearingings.zeroeth(chart)
    prepared = hairpin.traversaling
    cuts = if prepared, do: prepared.course.receiving

    %{
      scope: "authorized NINTH CENTER PRETEND",
      registration: stage.registration,
      pathway: stage.path.receipt,
      chart: chart,
      direction: stage.direction,
      zeroeth: %{
        world_guide: Map.put(world_zeroeth, "source", "ProjectioningManifold.reliable/0#/guide"),
        workshop_bearing: stage.u13.bearing,
        up_from_here: up,
        down_under_from_here: scale(up, -1),
        upstanding_tines: stage.u13.tines,
        tine_direction_residual: norm(sub(up, other_up))
      },
      originating: %{
        office: "Workshop U13 · ZERO prepared cut is the appointed reference",
        center: workshop.center,
        source: workshop.source,
        prepared_cut_count: if(prepared, do: length(prepared.course.workshop)),
        historical_cut: workshop.forward,
        historical_reverse: workshop.reverse,
        local_turn: stage.turn,
        mounted_uppointing: nil
      },
      receiving: %{
        screen: stage.center.screen,
        center: stage.center.point,
        ordered_face: stage.center.corners,
        cut_count: if(cuts, do: length(cuts)),
        cut: elected_cut(cuts, prepared, stage.center.corners, up, workshop_axis),
        terminal_arrival:
          if prepared && prepared.terminal_arrival do
            Map.merge(prepared.terminal_arrival, %{
              road: prepared.road,
              screen: stage.center.screen,
              office: "prepared Road arriving AT receiving Screen"
            })
          end,
        appointed_degrees: 45,
        appointed_angle: nil
      },
      crossing: %{
        source: manifold.source,
        center: manifold.center,
        four: manifold.entrances,
        diagonals: diagonal_courses(manifold.diagonals),
        native_squares: manifold.native_squares,
        sixteen: %{
          source: circuit.source,
          positions: circuit.positions,
          intervals: circuit.intervals
        },
        cubical: %{
          id: @cubical["id"],
          source: @atlas <> "#quadrangling",
          native_source: @cubical["source"],
          faces: Enum.map(@cubical["paths"], fn path -> Enum.map(path, sign) end),
          common_mount: nil
        }
      },
      succession: %{
        supplying_turn: stage.oag_station.issuing.turn,
        receiving_turn: stage.turn,
        prepared_next_turn: stage.succession.next_turn,
        prospective_road: if(prepared, do: prepared.road),
        received_source_road: stage.path.road,
        acquired_next_turn: nil
      },
      references: %{
        stanchion: get_in(stage, [:prepared_purchasing, :gallery, :stanchion]),
        pretend_monitor_degrees: stage.incidence_plate.pretend.square_pair.signed_degrees,
        real_monitor_source: stage.incidence_plate.real.source,
        material_incidence: stage.incidence_plate.material_incidence
      },
      first_missing:
        "Same-occurrence signed correspondence from own UPPOINTING to the elected NINTH segment and receiving frame"
    }
  end

  defp diagonal_courses(diagonals) do
    Map.new(diagonals, fn {id, %{halves: [here, across]} = diagonal} ->
      {id,
       Map.merge(diagonal, %{
         from: here.from,
         center: here.toward,
         toward: across.toward,
         reverse: [across.toward, here.toward, here.from],
         current_turn: id == :b
       })}
    end)
  end

  defp elected_cut([%{segment: segment} = cut], prepared, [a, b, _, d], up, axis) do
    [from, toward] = Enum.slice(prepared.forward["path"], segment, 2)
    direction = ordered_vector([from, toward])
    opposite = scale(direction, -1)
    endpoint_margin = min(cut.forward.parameter, cut.reverse.parameter)

    Map.merge(cut, %{
      from: from,
      toward: toward,
      direction: direction,
      reverse_direction: opposite,
      ordered_normal: unit(cross(sub(b, a), sub(d, a))),
      endpoint_margin: endpoint_margin,
      segment_interior_at_tolerance: endpoint_margin > @epsilon,
      workshop_reference: angular_comparison(up, direction, axis),
      reciprocal_workshop_reference: angular_comparison(scale(up, -1), opposite, axis)
    })
  end

  defp elected_cut(_, _, _, _, _), do: nil

  @doc "Measure signed projection and the full angle without qualifying an owner-local mounting."
  def angular_comparison(up, direction, axis) do
    axial = dot(direction, axis)
    planar = sub(direction, scale(axis, axial))

    %{
      signed_degrees:
        if(norm(planar) > @epsilon, do: Bearingings.signed_angle(up, unit(planar), axis)),
      full_degrees:
        :math.atan2(norm(cross(up, direction)), dot(up, direction)) * 180 / :math.pi(),
      axial_component: axial,
      axis: axis
    }
  end

  defp ordered_vector([from, toward]), do: unit(sub(toward, from))
end
