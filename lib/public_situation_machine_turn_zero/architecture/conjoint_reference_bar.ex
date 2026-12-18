defmodule PublicSituationMachineTurnZero.Architecture.ConjointReferenceBar do
  @moduledoc "Owner-local readings and the held conjoint Reference Bar through the existing Harbor."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    Computatorium,
    HelicalNext,
    ProjectioningManifold,
    TransverseCircuit
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @appointment "aec777ce233c592400fd166e21e23a73f6764f34 · THREE and FOUR"

  def proposal do
    %{
      source: @appointment,
      here_extent: 6,
      over_across_extent: 6,
      conjoint_extent: 12,
      junction: nil,
      mounted: nil,
      required: "Independently signed endpoints, straight common junction and finite support."
    }
  end

  def read(a, b, issuing, receiving) do
    collar = Enum.find(Computatorium.registration().inscriptions, &(&1.id == "yt-to-xt"))
    center_a = a.plane["center"]
    center_b = b.plane["center"]
    directed = sub(center_b, center_a)

    %{
      proposal: proposal(),
      reference: %{
        source: collar.source,
        chord: norm(sub(List.last(collar.points), hd(collar.points))),
        here: signed(collar.points, "A"),
        over_across: signed(collar.points, "B"),
        independent_partial_sources: nil
      },
      here: locality(a, issuing, center_b),
      over_across: locality(b, receiving, center_a),
      center_relation: %{
        source: "ReceivedHailing · same address, two independently authenticated screens",
        chord: norm(directed),
        direction: if(norm(directed) > @epsilon, do: directed),
        transverse_dot: dot(hd(a.plane["basis"]), hd(b.plane["basis"])),
        normal_dot: dot(List.last(a.plane["basis"]), List.last(b.plane["basis"])),
        bodily_180_degrees: nil,
        inverse_residual: inverse_residual([center_a, center_b | collar.points], "B")
      }
    }
  end

  defp locality(side, visible, target) do
    chart = side.chart
    near = visible.seams && visible.seams.near_aperture
    here = visible.here
    target = CardRelationings.point(target, chart)
    eye = visible.rays["eye"]

    %{
      chart: chart,
      turn: visible.turn,
      phase: visible.phase.office,
      provenance: visible.provenance,
      here: here,
      screen: %{
        center: CardRelationings.point(side.plane["center"], chart),
        corners: visible.screen,
        eye_to_other_center:
          ProjectioningManifold.incidence(visible.screen, eye.origin, sub(target, eye.origin)),
        target_local:
          CardThreshold.chart(
            CardRelationings.native_point(target, chart),
            side.plane["center"],
            side.plane["basis"]
          )
      },
      near: aperture(near, here, eye, target),
      physical_monitor_stock: face_center(visible.seams && visible.seams.monitor_stock_near),
      projected_four: face_center(visible.seams && visible.seams.projected_four),
      upper_seam:
        if(visible.seams,
          do: %{
            source: visible.seams.projected_two.source,
            center: mean(visible.seams.projected_two.seam)
          }
        ),
      gallery: gallery(chart),
      rays: visible.rays,
      own_archways: (visible.seams && visible.seams.archways) || []
    }
  end

  defp aperture(%{corners: [lower, right, upper, left] = corners} = near, here, eye, target) do
    trial = add(add(lower, unit(sub(right, lower))), unit(sub(left, lower)))

    %{
      source: near.source,
      center: mean(corners),
      corners: corners,
      width: near.width,
      height: near.height,
      diagonal: [lower, upper],
      diagonal_extent: norm(sub(upper, lower)),
      unit_corner_comparison: %{
        line: [lower, trial],
        extent: norm(sub(trial, lower)),
        finite: ProjectioningManifold.incidence(corners, eye.origin, sub(trial, eye.origin)),
        corner_control:
          ProjectioningManifold.incidence(corners, eye.origin, sub(lower, eye.origin))
      },
      here_to_other_center: ProjectioningManifold.incidence(corners, here, sub(target, here)),
      eye_to_other_center:
        ProjectioningManifold.incidence(corners, eye.origin, sub(target, eye.origin)),
      retained: near.hits
    }
  end

  defp aperture(_, _, _, _), do: nil

  defp face_center(%{source: source, corners: corners}),
    do: %{source: source, center: mean(corners)}

  defp face_center(_), do: nil

  defp gallery(chart) do
    %{source: source, face: %{"center" => center, "corners" => [lower, _, _, upper]}} =
      TransverseCircuit.longhouse_wall()

    %{
      source: source,
      center: CardRelationings.point(center, chart),
      left_midpoint: CardRelationings.point(scale(add(lower, upper), 0.5), chart)
    }
  end

  def coiling(chart) do
    reference = HelicalNext.reference()
    %{station: first} = HelicalNext.regarding_station(reference, chart, 0)
    %{station: following} = HelicalNext.regarding_station(reference, chart, 1)
    %{station: winding} = HelicalNext.regarding_station(reference, chart, 8)
    delta = sub(following.point.regarded, first.point.regarded)
    pitch = sub(winding.point.regarded, first.point.regarded)
    axis = scale(pitch, 1 / norm(pitch))
    up = dot(delta, axis)
    radial = sub(delta, scale(axis, up))

    %{
      source: reference.source,
      phase: "prepared stations and winding",
      from: Map.take(first, [:index, :sample, :degrees, :point]),
      next: Map.take(following, [:index, :sample, :degrees, :point]),
      winding: Map.take(winding, [:index, :sample, :degrees, :point]),
      signed_step: delta,
      reverse_step: scale(delta, -1),
      pitch: pitch,
      up_from_here: up,
      down_from_here: -up,
      out_in_radial_plane: radial,
      radial_chord: norm(radial),
      acquired_yt_to_yt: nil,
      maximum: %{
        source: @appointment,
        lanterning_bugs: 12,
        upshift_extents: 8,
        elected: nil,
        extended_measures: %{
          eight_root_two: 8 * :math.sqrt(2),
          ten_root_two: 10 * :math.sqrt(2)
        }
      }
    }
  end

  defp inverse_residual(points, chart) do
    points
    |> Enum.map(fn point ->
      norm(sub(point, CardRelationings.native_point(CardRelationings.point(point, chart), chart)))
    end)
    |> Enum.max()
  end

  defp mean(points), do: scale(Enum.reduce(points, &add/2), 1 / length(points))
  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
