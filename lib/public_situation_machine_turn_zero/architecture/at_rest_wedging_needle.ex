defmodule PublicSituationMachineTurnZero.Architecture.AtRestWedgingNeedle do
  @moduledoc "Read-only native addresses for the Monitor/HERE WEDGING and PRETEND Seat pathway."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ReciprocalRegistration,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]

  def read(scene, perch) do
    reliable = ProjectioningManifold.reliable()
    threshold = CardThreshold.source()
    [pocket | _] = threshold["pockets"]
    half = threshold["address"]["addressHalf"]
    center = CardThreshold.pocket_reference(pocket, [0, 0], "A")["point"]
    finite = CardThreshold.pocket_reference(pocket, [-half, -half], "A")["point"]
    full = CardThreshold.resolve([-1, -1, 0], center, pocket["basis"])

    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    eye = body["eye"]["origin"]
    light = body["light"]["origin"]
    monitor = reliable["monitor"]["corners"]

    surfaces = %{
      monitor: monitor,
      slate: threshold["slate"]["native"] |> hd() |> Enum.take(4),
      closed_ninth: perch.readable.corners
    }

    locality = &locality(&1, &2, &3, &4, surfaces, eye, light)
    [[_, ground, _] | _] = scene.theatre.bounds
    things = Map.new(scene.things, &{&1.id, &1})

    %{
      localities: %{
        center: locality.("NINTH CENTER", "ninth-perch", nil, perch.origin),
        finite: locality.("Finite receiver lower-left XT", pocket["key"], [-half, -half], finite),
        two: locality.("Full TWO lower-left XT", pocket["key"], [-1, -1, 0], full)
      },
      pocket_center: locality.("Pocketing CENTER", pocket["key"], [0, 0], center),
      receiver_corners: pocket["footprint"],
      distances: %{finite: norm(sub(finite, center)), full_two: norm(sub(full, center))},
      wedging: wedge(),
      needle: needle(things["rail"].origin, things["seat"].origin, ground),
      optics: %{eye: pair(eye), light: pair(light)}
    }
  end

  def wedge do
    reliable = ProjectioningManifold.reliable()
    monitor = reliable["monitor"]["corners"]

    grounded =
      Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))

    waist = FurnishingSurface.geometry(0)
    joint = TraversalingPurchase.seam()

    %{
      monitor: monitor,
      here: reliable["here"]["corners"],
      seam: reliable["seam"],
      degrees: 90,
      waist_seam: waist.seam,
      waist_lower: FurnishingSurface.geometry(1).pivot_lower,
      waist_degrees: 45,
      lip_discrepancy: joint["discrepancy"],
      actual_pinning: joint["actualPinning"],
      groundward_boundary: grounded["boundary"]
    }
  end

  defp locality(label, source, address, point, surfaces, eye, light) do
    %{
      label: label,
      source: source,
      address: address,
      point: pair(point),
      eye: ray(eye, point, surfaces),
      light: ray(light, point, surfaces)
    }
  end

  defp ray(from, toward, surfaces) do
    direction = sub(toward, from)

    surfaces
    |> Map.new(fn {id, corners} ->
      {id, ProjectioningManifold.incidence(corners, from, direction)}
    end)
    |> Map.put(
      :reverse,
      ProjectioningManifold.incidence(surfaces.monitor, toward, sub(from, toward))
    )
  end

  defp needle(root, seat, ground) do
    valve = ClaspedSections.valve()
    stop = valve.references["Station 24"]
    pan = valve.native_pan
    [x, _, z] = valve.route.origin
    [_, [_, pan_top, _]] = pan
    top = [x, pan_top, z]

    %{
      root: pair(root),
      seat: pair(seat),
      shaft: TraversalingPurchase.medium()["needle"],
      tie: [root, [x, ground, z], valve.route.origin],
      route: [valve.route.origin, stop],
      pan: pan,
      blocked: [stop, top],
      continuation: [top, valve.flap.site, valve.route.toward],
      ordered_sites: [valve.route.origin, valve.flap.site, valve.route.toward],
      addresses: valve.route.addresses,
      station: ClaspedSections.seat_pan(valve.flap.site, "A")["nativeStation24"]
    }
  end

  defp pair(point), do: %{a: point, b: CardRelationings.point(point, "B")}
end
