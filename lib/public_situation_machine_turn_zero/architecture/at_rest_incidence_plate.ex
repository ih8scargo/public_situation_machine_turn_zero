defmodule PublicSituationMachineTurnZero.Architecture.AtRestIncidencePlate do
  @moduledoc "Finite Monitor stock and the signed reliable perpendicularizing comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ConjointZero,
    ProjectioningManifold,
    ReciprocalOptics,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @source "priv/grounding/eighteenth/direct-arrival.json"
  @source_file Path.expand("../../../#{@source}", __DIR__)
  @external_resource @source_file
  @arrival @source_file |> File.read!() |> Jason.decode!()

  def read(cards, chart) when chart in ~w(A B) do
    native = ProjectioningManifold.reliable()
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    rays = ReciprocalOptics.posed_rays(pose)
    [eye, light] = Enum.map(~w(eye light), &native_ray(rays, &1))
    apertures = ProjectioningManifold.aperture_widths(eye, light, chart)
    sign = &CardRelationings.point(&1, chart)

    %{
      chart: chart,
      pretend: %{
        office: "PRETEND incidence · reliable HERE to Monitor",
        square_pair: square_pair(native, chart),
        monitor: face(apertures.faces.reliable_four, apertures.rays, chart)
      },
      real: %{
        office: "REAL incidence · optical comparison against finite surveyed Monitor stock",
        near: face(apertures.faces.monitor_near, apertures.rays, chart),
        far: face(apertures.faces.monitor_far, apertures.rays, chart),
        source: @source <> "#/monitor",
        measured_support: nil
      },
      origins: %{
        seat: sign.(@arrival["seat"]),
        ninth: sign.(@arrival["perch"]),
        cob: sign.(get_in(@arrival, ["cob", "point"])),
        rays: apertures.rays
      },
      folds: folds(sign),
      material_incidence: nil
    }
  end

  defp native_ray(rays, office) do
    %{"origin" => origin, "direction" => direction} = rays[office]
    %{origin: origin, direction: direction, source: "ReciprocalOptics.posed_rays/1 · " <> office}
  end

  defp square_pair(native, chart) do
    [h, u, n] = native["here"]["basis"]
    [_, v, m] = native["monitor"]["basis"]
    [origin, _] = seam = native["seam"]
    angle = :math.atan2(dot(h, cross(u, v)), dot(u, v))
    sign = &CardRelationings.point(&1, chart)
    spin = fn point, amount -> add(origin, RoomRibbon.rotate(sub(point, origin), h, amount)) end
    original = native["here"]["corners"]
    target = native["monitor"]["corners"]
    rotated = Enum.map(original, &spin.(&1, angle))
    restored = Enum.map(rotated, &spin.(&1, -angle))
    chart_origin = sign.([0, 0, 0])

    %{
      source: "ProjectioningManifold.reliable/0",
      seam: Enum.map(seam, sign),
      axis: sub(sign.(h), chart_origin),
      signed_degrees: angle * 180 / :math.pi(),
      normals_dot: dot(n, m),
      here: signed_square(native["here"], sign, chart_origin),
      monitor: signed_square(native["monitor"], sign, chart_origin),
      rotated: Enum.map(rotated, sign),
      restored: Enum.map(restored, sign),
      corner_residual: Enum.max(Enum.zip_with(rotated, target, &norm(sub(&1, &2)))),
      inverse_residual: Enum.max(Enum.zip_with(original, restored, &norm(sub(&1, &2))))
    }
  end

  defp signed_square(square, sign, zero) do
    %{
      center: sign.(square["center"]),
      corners: Enum.map(square["corners"], sign),
      basis: Enum.map(square["basis"], &sub(sign.(&1), zero))
    }
  end

  defp face(face, rays, chart) do
    [a, b, _, d] = face.corners
    normal = cross(sub(b, a), sub(d, a))
    base = Map.take(face, [:source, :native_depth, :corners, :width, :height])

    Map.merge(base, %{
      normal: scale(normal, 1 / norm(normal)),
      rays:
        Map.new(rays, fn {id, ray} ->
          reverse =
            ProjectioningManifold.incidence(face.corners, ray.origin, scale(ray.direction, -1))

          {id,
           %{forward: directed_cut(face.hits[id], chart), reverse: directed_cut(reverse, chart)}}
        end)
    })
  end

  defp directed_cut(nil, _chart), do: %{status: "parallel or coplanar"}

  defp directed_cut(%{parameter: t, inside: inside, point: point} = hit, chart) do
    status =
      cond do
        t < 0 -> "behind"
        inside -> "forward finite interior"
        true -> "outer or boundary"
      end

    native = CardRelationings.native_point(point, chart)

    Map.merge(hit, %{
      status: status,
      native_return: native,
      inverse_residual: norm(sub(point, CardRelationings.point(native, chart)))
    })
  end

  defp folds(sign) do
    left = @arrival["hips"]["left"]
    right = @arrival["hips"]["right"]
    sacral = @arrival["sacral"]

    %{
      source: @source <> "#/hips and /sacral",
      points: %{left: sign.(left), right: sign.(right), sacral: sign.(sacral)},
      left_rise: Enum.at(left, 1) - Enum.at(sacral, 1),
      right_rise: Enum.at(right, 1) - Enum.at(sacral, 1),
      offices: [
        %{office: "first FOLDING", extent: 0.04},
        %{office: "second FOLDING", extent: 0.04}
      ],
      two_zero_comparison: ConjointZero.signed_resolution(),
      supported_axes: nil,
      contact: nil
    }
  end
end
