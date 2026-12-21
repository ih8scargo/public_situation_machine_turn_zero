defmodule PublicSituationMachineTurnZero.Architecture.AtRestCenterRegarding do
  @moduledoc "The held seated and grounded origins, reciprocal OAG and ordered Bunting comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedSections,
    InscriptionResolution,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, SnailBody}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @authority "a20179730729b009103d920d56ccb57e2c19218a"
  @bunting InscriptionResolution.model()
  @underfold GeometryExploration.interference(
               GeometryExploration.coil(1),
               GeometryExploration.coil(2)
             )

  def read(reading, basis, tuple) do
    chart = reading.chart
    paired = reading.conjoint_zero.paired_extent
    ground = basis.groundward
    eye = paired.ray_origin
    center = CardRelationings.point(ground["center"], chart)
    ground_axes = Enum.map(~w(u v normal), &ClaspedSections.vector(ground[&1], chart))
    plane = Enum.map(Enum.take(ground["boundary"], 4), &CardRelationings.point(&1, chart))
    [east, _, up] = ground_axes
    span = norm(sub(Enum.at(plane, 0), Enum.at(plane, 2)))
    shift = scale(east, span)
    software_vector = sub(center, eye)

    origin_controls = %{
      center: incidence(plane, eye, software_vector),
      off_center: incidence(plane, add(eye, shift), software_vector),
      eye: incidence(plane, tuple.zeros.eye.origin, tuple.zeros.eye.direction),
      light: incidence(plane, tuple.zeros.light.origin, tuple.zeros.light.direction),
      voicing: incidence(plane, tuple.zeros.voicing.origin, tuple.zeros.voicing.direction)
    }

    frame = %{
      machine: %{
        id: ground["id"],
        source: "HelicalNext.reference/0 · ReciprocalRegistration.source/0#/planes/grounded-HERE",
        origin: center,
        local_zero: [0, 0],
        axes: ground_axes,
        boundary: plane
      },
      seated: %{
        id: "seated-eye-comparison",
        source: "NinthPerch.read/0 · ConjointZero.regard/6",
        origin: eye,
        local_zero: [0, 0],
        axes: ground_axes,
        axis_qualification:
          "Grounded HERE axes parallel-transported to the seated Eye for digital comparison",
        human_appointed_frame: nil
      },
      units: "EX-TENT",
      seated_in_machine: local(eye, center, ground_axes),
      machine_in_seated: local(center, eye, ground_axes),
      toward_machine: software_vector,
      toward_seated: scale(software_vector, -1),
      inverse_residual: norm(sub(add(center, scale(software_vector, -1)), eye)),
      seated_height: dot(sub(eye, center), up),
      actual_mounted_center: nil
    }

    stations =
      for row <- paired.stations do
        target = row.ray_target

        %{
          index: row.index,
          native_sample: row.native_sample,
          degrees: row.degrees,
          target: target,
          eye_path: [eye, target],
          reciprocal_eye_path: [target, eye],
          over: [center, eye, target],
          under: [target, eye, center],
          signed_direction: sub(target, eye),
          inverse_direction: sub(eye, target),
          offset_path: [paired.lantern_reference_origin, row.offset_target],
          target_in_machine: local(target, center, ground_axes),
          target_in_seated: local(target, eye, ground_axes),
          regard_extent: row.regarding_extent,
          offset_extent: row.offset_extent,
          section_incidence: incidence(plane, eye, sub(target, eye))
        }
      end

    a_points = Enum.map(tuple.elevator.stations, & &1.a)
    points = Enum.map(tuple.elevator.stations, & &1.regarded)
    placed_length = length_along(points)
    [pre, at, next] = Enum.slice(points, 95, 3)
    projected = Enum.map([pre, at, next], &project(&1, center, up))
    [projected_pre, projected_at, projected_next] = projected
    {prefix, tail} = Enum.split(points, 96)
    [middle | _] = tail
    split_lengths = [length_along(prefix ++ [middle]), length_along(tail)]

    %{
      authority: @authority,
      chart: chart,
      frames: frame,
      controls: origin_controls,
      paired: %{
        source: paired.source,
        rate_residual: paired.max_rate_residual,
        stations: stations,
        actual_lanterning: nil
      },
      coil: %{
        source: tuple.elevator.source,
        native_source: SnailBody.reference_arc().version,
        native_analytic_length: SnailBody.arc_length(),
        placed_chord_sum: placed_length,
        station_count: length(points),
        shared_split: 96,
        split_lengths: split_lengths,
        split_residual: Enum.sum(split_lengths) - placed_length,
        placed_curvature: curvature(pre, at, next),
        projected_curvature: curvature(projected_pre, projected_at, projected_next),
        projected_points: projected,
        inverse_residual:
          Enum.zip_with(a_points, points, fn a, signed ->
            norm(sub(a, CardRelationings.native_point(signed, chart)))
          end)
          |> Enum.max(),
        safe_through_passage: nil,
        underfold_control: @underfold
      },
      bunting: bunting(a_points, placed_length, chart, frame),
      bound_door: tuple.elevator.paired_door,
      motor_advanced: false
    }
  end

  defp bunting(points, length, chart, %{seated: frame}) do
    original = @bunting["letters"]
    transported = InscriptionResolution.transport(points, length, 8)

    letters =
      Enum.zip_with(original, transported, fn historical, placed ->
        %{
          id: placed["id"],
          index: placed["index"],
          letter: placed["letter"],
          word: placed["word"],
          interval: placed["interval"],
          trial_samples: historical["samples"],
          samples:
            Enum.map(placed["samples"], fn sample ->
              signed = CardRelationings.point(sample["point"], chart)

              %{
                address: sample["address"],
                native: sample["point"],
                signed: signed,
                point: local(signed, frame.origin, frame.axes),
                returned: CardRelationings.native_point(signed, chart)
              }
            end)
        }
      end)

    [n, m] = Enum.slice(letters, 17, 2)
    n_end = List.last(n.samples)
    m_start = hd(m.samples)

    %{
      historical_source: @bunting["version"],
      placed_source: "InscriptionResolution.transport/3 · held operating-witness coil",
      frame: frame.id,
      letters: letters,
      upward: 13,
      return: [18, 19],
      shared_endpoint: n_end.signed,
      seam_residual: norm(sub(n_end.signed, m_start.signed)),
      trial_shared_endpoint: List.last(n.trial_samples)["point"],
      authored_file_binding: nil,
      world_mount: nil,
      actual_twist: nil
    }
  end

  defp local(point, origin, axes), do: Enum.map(axes, &dot(sub(point, origin), &1))

  defp project(point, origin, normal),
    do: sub(point, scale(normal, dot(sub(point, origin), normal)))

  defp incidence(plane, origin, direction) do
    if hit = ProjectioningManifold.incidence(plane, origin, direction) do
      reverse = ProjectioningManifold.incidence(plane, origin, scale(direction, -1))

      Map.merge(hit, %{
        forward_finite: hit.inside and hit.parameter > 0,
        reverse_parameter: reverse.parameter,
        inverse_residual: norm(sub(hit.point, reverse.point))
      })
    end
  end

  defp length_along(points) do
    points |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)
  end

  defp curvature(a, b, c) do
    first = sub(b, a)
    second = sub(c, b)
    2 * norm(cross(first, second)) / (norm(first) * norm(second) * norm(sub(c, a)))
  end
end
