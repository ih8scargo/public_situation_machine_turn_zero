defmodule PublicSituationMachineTurnZero.Architecture.HelicalNext do
  @moduledoc "Signed prepared station recurrence from one fixed seated Eye."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    EmbodiedRegarding,
    ProjectioningManifold,
    ReciprocalRegistration
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, cross: 2, unit: 1]

  @source "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @path Path.expand("../../../" <> @source, __DIR__)
  @external_resource @path
  @native @path |> File.read!() |> Jason.decode!()
  @samples_per_winding 96
  @stations_per_winding 8

  def reference do
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    eye = body["eye"]["origin"]
    light = body["light"]["origin"]
    seat = @native["datum"]["seat"]
    placed = @native["assembly"]["coil"]
    native = SnailBody.reference_arc()
    origin = Enum.at(placed, @samples_per_winding)
    pitch = sub(hd(placed), origin)

    radius_scale =
      abs((hd(hd(placed)) - hd(@native["datum"]["axleFoot"])) / hd(hd(native.samples).point))

    reliable = ProjectioningManifold.reliable()
    ground = Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))

    %{
      source: @source <> "#/assembly/coil",
      groundward: Map.take(ground, ~w(id center u v normal boundary)),
      seam: reliable["seam"],
      monitor: Map.take(reliable["monitor"], ~w(center basis corners)),
      ground_to_seam: sub(reliable["here"]["center"], ground["center"]),
      seat: seat,
      eye: eye,
      light: light,
      station_step: %{degrees: 45, up: scale(pitch, 1 / @stations_per_winding)},
      next_pitch: pitch,
      opening: %{
        mechanism_degrees: 180,
        seated_extent_degrees: 90,
        for_passage_degrees: 270,
        mounted_boundary: nil
      },
      stations:
        for(index <- 0..16, do: station(index, placed, native.samples, pitch, radius_scale, eye)),
      mounted_wheel: nil,
      gauge_station_binding: nil
    }
  end

  def regarding(reference, chart) when chart in ["A", "B"] do
    reference
    |> Map.take([
      :source,
      :groundward,
      :monitor,
      :seam,
      :ground_to_seam,
      :station_step,
      :opening,
      :mounted_wheel,
      :gauge_station_binding
    ])
    |> Map.merge(%{
      chart: chart,
      fixed_seat: signed(reference.seat, chart),
      fixed_eye: signed(reference.eye, chart),
      independent_light: signed(reference.light, chart),
      next_pitch: direction(reference.next_pitch, chart),
      stations:
        Enum.map(reference.stations, fn station ->
          %{
            station
            | point: signed(station.point, chart),
              basis: Enum.map(station.basis, &direction(&1, chart)),
              ray: direction(station.ray, chart)
          }
        end)
    })
  end

  defp station(index, placed, samples, pitch, radius_scale, eye) do
    ordinal = rem(index, @stations_per_winding)
    level = div(index, @stations_per_winding)
    sample = @samples_per_winding - div(@samples_per_winding, @stations_per_winding) * ordinal
    point = add(Enum.at(placed, sample), scale(pitch, level))
    native = Enum.at(samples, sample)
    [tx, ty, tz] = native.tangent
    tangent = unit([-radius_scale * tx, -ty, -radius_scale * tz])
    basis = [native.radial, tangent, cross(native.radial, tangent)]

    %{
      index: index,
      ordinal: ordinal,
      sample: sample,
      degrees: index * 45,
      point: point,
      basis: basis,
      ray: unit(sub(point, eye))
    }
  end

  defp signed(point, chart) do
    regarded = CardRelationings.point(point, chart)
    %{a: point, regarded: regarded, inverse: CardRelationings.native_point(regarded, chart)}
  end

  defp direction(direction, chart),
    do: sub(CardRelationings.point(direction, chart), CardRelationings.point([0, 0, 0], chart))
end
