defmodule PublicSituationMachineTurnZero.Architecture.InstrumentedSurfacing do
  @moduledoc "Signed ordinary Diorama paths and the addresses available FOR Regarding."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    SituatedCamera,
    FurnishingSurface,
    HarborMouthing,
    HornTunneling,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, scale: 2, sub: 2]

  @operating Path.expand(
               "../../../docs/architecture/inspectioning/one-working-machine/operating-witness.json",
               __DIR__
             )
  @external_resource @operating
  @rail @operating |> File.read!() |> Jason.decode!() |> get_in(["assembly", "coil"])

  @addresses ~w(computatorium-corner ninth-five transverse-center inner-aperture harbor-mouthing)

  def addresses, do: @addresses ++ Computatorium.addresses()

  def read(reference, transverse, cards, state, face) do
    world = Computatorium.world_paths()
    registration = Computatorium.registration()
    [world_floor, _, world_corner | _] = hd(world)
    frame = FurnishingSurface.geometry(0)
    signed = &CardRelationings.point(&1, face)
    native = &CardRelationings.native_point(&1, face)
    directions = Computatorium.axes()
    [left, right] = reference.seam
    center = scale(add(left, right), 0.5)
    inner = Enum.map(transverse["inner"], native)
    mark = inner |> Enum.zip_with(fn values -> Enum.sum(values) / length(values) end)
    latest = TraversalingPurchase.current(TraversalingPurchase.course(cards))
    {mouth_source, wheel, mouth} = HarborMouthing.inlet_mark()

    points = [
      {"computatorium-corner", "Computatorium · upper corner",
       "card-sources.json#/computatorium/paths/0/2", "/computatorium/paths/0/0", world_floor,
       world_corner},
      {"ninth-five", "NINTH Perch · toward FIVE", "FurnishingSurface.geometry/1 · fifth",
       "FurnishingSurface.geometry/1 · aperture", frame.aperture, frame.fifth},
      {"transverse-center", "Transverse Bar · elected grip", "transverse-regarding · grip",
       "TransverseRegarding · midpoint of the native SEAM", center, native.(transverse["grip"])},
      {"inner-aperture", "Inner aperture · center", "transverse-regarding · inner",
       "TransverseRegarding · signed grip", native.(transverse["grip"]), mark},
      {"harbor-mouthing", "Harbor Mouthing · surveyed inlet", mouth_source <> "/point",
       mouth_source <> "/course/0", wheel, mouth}
    ]

    readings =
      Enum.map(points, fn {id, label, address, origin_address, origin, point} ->
        delta = sub(point, origin)

        %{
          id: id,
          label: label,
          address: address,
          origin_address: origin_address,
          origin: signed.(origin),
          point: signed.(point),
          up: axis_reading(delta, directions.up, face),
          out: axis_reading(delta, directions.out, face),
          across: axis_reading(delta, directions.across, face),
          displacement: sub(signed.(point), signed.(origin)),
          office: "Regarding",
          face: face
        }
      end)

    rail = registration.vertical_rail

    rail_marks =
      for station <- rail.stations do
        %{
          id: station.id,
          label: station.ordinal <> " · " <> station.office,
          office: rail.office,
          source: station.source,
          origin: rail.pinning,
          point: station.point
        }
      end

    stations =
      for station <- Computatorium.stations(reference) ++ rail_marks do
        delta = sub(station.point, station.origin)

        reading =
          Map.new(directions, fn {key, axis} -> {key, axis_reading(delta, axis, face)} end)

        Map.merge(reading, %{
          id: station.id,
          label: station.label,
          office: station.office,
          face: face,
          address: station.source,
          origin_address: station.source,
          origin: signed.(station.origin),
          point: signed.(station.point),
          displacement: sub(signed.(station.point), signed.(station.origin))
        })
      end

    readings = readings ++ stations

    body = EmbodiedRegarding.read(state.human_pivot, state.seated_plane, nil, "A")
    hips = Enum.map(body["hipSections"], &line(&1["id"], &1["vertices"], "#b78cba"))
    joins = Enum.map(registration.joins, &line(&1.id, &1.points, "#6d9fb3"))

    paths =
      hips ++
        joins ++
        [
          line("vertical-rail", Enum.map(rail.stations, & &1.point), "#edc979"),
          line("hip-re-clasping", body["hipRegistration"]["reClasping"], "#a989af")
        ] ++
        Enum.map(world, &line("computatorium", &1, "#718d98")) ++
        Enum.map(Computatorium.body_paths(), &line("intervening-region", &1, "#9b779e")) ++
        [
          line("ninth-perch", reference.perch ++ [hd(reference.perch)], "#a8c1d5"),
          line("bar", reference.bar, "#e1bf71"),
          line("receiving", inner ++ [hd(inner)], "#63afe3"),
          line("rail-line", @rail, "#e6b56c")
        ]

    path = get_in(latest, ["anchored", "curvature", "path"]) || []
    anchor_face = get_in(latest, ["anchored", "fromFace"])

    paths =
      if length(path) > 1 do
        paths ++
          [
            line(
              "acquired-rail",
              Enum.map(path, &CardRelationings.native_point(&1, anchor_face)),
              "#53aa88"
            )
          ]
      else
        paths
      end

    horn = get_in(cards, ["seventh_staging", "horn"]) || List.last(HornTunneling.history(cards))

    paths =
      if horn do
        square = horn["aperture"]["corners"]

        sections =
          Enum.map(horn["sections"], fn outline ->
            line("horn-section", outline ++ [hd(outline)], "#83a99b")
          end)

        paths ++
          sections ++
          [
            line("horn-tunneling", horn["path"], "#86cab0"),
            line("horn-aperture", square ++ [hd(square)], "#efcd8d"),
            line("horn-eye", [horn["eye"]["origin"], horn["eye"]["intersection"]], "#76b5ea"),
            line("preceding-tail", horn["predecessor"]["along"], "#a88e81")
          ]
      else
        paths
      end

    chosen = Enum.find(readings, &(&1.id == state.surface_address)) || hd(readings)

    camera =
      add(
        center,
        RoomRibbon.rotate(
          sub(frame.camera, center),
          directions.up,
          state.yaw * :math.pi() / 180
        )
      )

    %{
      readings: readings,
      registration: registration,
      optics: SituatedCamera.read(reference, state, face),
      embodied:
        if(face == "A",
          do: body,
          else: EmbodiedRegarding.read(state.human_pivot, state.seated_plane, nil, face)
        ),
      active: chosen,
      address_elected: state.surface_address,
      face: face,
      bearing: %{gallery: state.yaw, transverse: transverse["foldDegrees"]},
      rail_source: "operating-witness.json#/assembly/coil",
      paths:
        Enum.map(paths, &Map.update!(&1, :points, fn path -> Enum.map(path, signed) end)) ++
          [line("from-mark", [chosen.origin, chosen.point], "#73dbb5")],
      marks: Map.new(readings, &{&1.id, &1.point}) |> Map.put("bar", signed.(center)),
      camera: signed.(camera)
    }
  end

  defp axis_reading(delta, axis, face) do
    %{
      extent: dot(delta, axis),
      direction: sub(CardRelationings.point(axis, face), CardRelationings.point([0, 0, 0], face))
    }
  end

  defp line(office, points, color), do: %{office: office, points: points, color: color}
end
