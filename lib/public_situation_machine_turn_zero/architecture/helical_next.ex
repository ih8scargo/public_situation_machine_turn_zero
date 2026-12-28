defmodule PublicSituationMachineTurnZero.Architecture.HelicalNext do
  @moduledoc "Signed prepared station recurrence from one fixed seated Eye."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    TerminalBearinging,
    TheatreStanding,
    EmbodiedRegarding,
    ProjectioningManifold,
    ReciprocalRegistration,
    RoundaboutRegarding,
    TraversalCourse
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, cross: 2, norm: 1, unit: 1]

  @source "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @path Path.expand("../../../" <> @source, __DIR__)
  @external_resource @path
  @native @path |> File.read!() |> Jason.decode!()
  @snail_source "lib/public_situation_machine_turn_zero/workshop/snail_body.ex#reference_arc"
  @nav_source "lib/public_situation_machine_turn_zero/architecture/traversal_course.ex#initial"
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
      radius: radius_scale * abs(hd(hd(native.samples).point)),
      station_step: %{degrees: 45, up: scale(pitch, 1 / @stations_per_winding)},
      courses: courses(native, placed, pitch),
      roundabout: RoundaboutRegarding.register(placed, native, seat),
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
      :opening,
      :radius,
      :courses,
      :mounted_wheel,
      :gauge_station_binding
    ])
    |> Map.merge(%{
      chart: chart,
      reference_chart: "A",
      station_step: Map.update!(reference.station_step, :up, &direction(&1, chart)),
      fixed_seat: signed(reference.seat, chart),
      fixed_eye: signed(reference.eye, chart),
      independent_light: signed(reference.light, chart),
      next_pitch: direction(reference.next_pitch, chart),
      stations: Enum.map(reference.stations, &present_station(&1, chart))
    })
  end

  def regarding_station(reference, chart, index) when chart in ["A", "B"] do
    if station = Enum.find(reference.stations, &(&1.index == index)) do
      %{
        station: present_station(station, chart),
        stations: Enum.map(reference.stations, & &1.index),
        source: reference.source,
        fixed_eye: signed(reference.eye, chart),
        adjacent: %{
          prior: interval(reference.stations, station, index - 1, chart),
          next: interval(reference.stations, station, index + 1, chart)
        },
        step_degrees: reference.station_step.degrees,
        steps_per_winding: @stations_per_winding,
        samples_per_winding: @samples_per_winding,
        pitch: direction(reference.next_pitch, chart),
        axis: direction(unit(reference.next_pitch), chart),
        height_axis: direction([0, 1, 0], chart),
        signed_elevation: signed_elevation(reference, station, chart),
        radius: reference.radius,
        first_missing: :common_authored_five_installed_axis_phase_pitch_gauge_and_receiver
      }
    end
  end

  defp signed_elevation(reference, station, chart) do
    axis = direction([0, 1, 0], chart)
    origin = CardRelationings.point(hd(reference.stations).point, chart)
    offset = sub(CardRelationings.point(station.point, chart), origin)
    offset |> Enum.zip_with(axis, &Kernel.*/2) |> Enum.sum()
  end

  defp interval(stations, from, index, chart) do
    case Enum.find(stations, &(&1.index == index)) do
      nil ->
        nil

      toward ->
        origin = CardRelationings.point(from.point, chart)
        arrival = CardRelationings.point(toward.point, chart)
        offset = sub(arrival, origin)
        inverse = sub(arrival, offset)

        %{
          from: from.index,
          toward: toward.index,
          offset: offset,
          inverse: inverse,
          residual: norm(sub(inverse, origin)),
          degrees: toward.degrees - from.degrees,
          sample_step:
            (from.index - toward.index) * div(@samples_per_winding, @stations_per_winding)
        }
    end
  end

  defp present_station(station, chart) do
    %{
      station
      | point: signed(station.point, chart),
        basis: Enum.map(station.basis, &direction(&1, chart)),
        ray: direction(station.ray, chart)
    }
  end

  @doc "Check the consequential predecessor before electing ordinary representative movement."
  def onward(cards) do
    case {TheatreStanding.current_turn(cards), TerminalBearinging.read(cards)} do
      {nil, _} ->
        {:error,
         "COB ONWARD requires the acquired source and its signed receipt. The prepared Eye course remains available for Regarding."}

      {_, nil} ->
        {:error, "COB ONWARD requires a receipt-bound terminal bearing in the same Holding."}

      {_, %{}} ->
        {:error,
         "The exact terminal-to-helical address, finite entry, loaded Roller Feet and continuing Line are unregistered."}
    end
  end

  defp courses(native, placed, pitch) do
    historical =
      TraversalCourse.initial(%{
        standing: %{
          "opening_geometry" => %{
            "stick" => %{"cob_center" => [0, 0, 1], "direction" => [0, 0, 1]}
          }
        }
      })

    last = length(native.samples) - 1
    step = 360 / @samples_per_winding

    %{
      spatial: %{
        source: @snail_source,
        placement: @source <> "#/assembly/coil",
        indices: [0, last],
        count: last + 1,
        degrees: last * step,
        step_degrees: step,
        developed: native.length,
        winding: [0, @samples_per_winding],
        winding_developed: Enum.at(native.samples, @samples_per_winding).address,
        descending_pitch_a: scale(pitch, -1),
        endpoints_a: [hd(placed), List.last(placed)]
      },
      prepared: %{
        source: "HelicalNext.reference/0 · fixed Eye TWO",
        indices: [0, 16],
        count: 17,
        first_native_sample: @samples_per_winding,
        final_native_sample: @samples_per_winding,
        step_samples: -div(@samples_per_winding, @stations_per_winding),
        prepared_levels: [0, 2]
      },
      historical_nav: %{
        source: @nav_source,
        id: historical["id"],
        count: length(historical["samples"]),
        reference_operands: "Historical detached NAV witness",
        mounted_here: false
      }
    }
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
      winding: level,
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
