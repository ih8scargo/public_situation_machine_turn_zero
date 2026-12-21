defmodule PublicSituationMachineTurnZero.Architecture.AtRestHarbor do
  @moduledoc "Signed Harbor, Bellows and Knotting Rail comparisons for the ordinary aperture."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    NinthPerch,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RailRecovery

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(sources) do
    world = Computatorium.native_world()
    perch = NinthPerch.read()
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    gauge = AtRestTableGauge.gauge()
    r59 = sources["reciprocal-five"].registration.reciprocal_five
    seat = sources["seat-back"]
    tongue = CardThreshold.source()["tongue"]
    seam = ProjectioningManifold.reliable()["seam"]
    [pocket | _] = CardThreshold.source()["pockets"]
    two = ProjectioningManifold.square(pocket["center"], pocket["basis"], 2)

    %{
      source: "af3e49c5d8dace7fe781a0bd90dc013ab8966f00",
      harbor: harbor(r59, world, gauge, perch, body),
      bellows: bellows(world),
      rail: %{
        title: "KNOTTING RAIL",
        seat_back: seat.registration.corners,
        source: seat.source,
        stitching: "Inherited Stitching beyond present Regard",
        inscription_source: "c26e03c · TurnZeroLive · position TWO Knotting Rail",
        cross: seam,
        working_seam: Computatorium.reference().seam,
        tongue: Map.take(tongue, ~w(footing needle)),
        prepared_front: two["corners"],
        prepared_back: Enum.map(two["corners"], &sub(&1, scale(List.last(two["basis"]), 2))),
        gate: "PENDING UN-BUTTONING",
        acquired_exchange: nil,
        mounted_route: nil
      }
    }
  end

  def wall_source do
    wall = Enum.find(RailRecovery.apparatus(), &(&1.id == "RE-STEP-Wall-FOUR"))
    [width, height, depth] = wall.half
    origin = add(wall.center, [0, 0, depth])
    local = for {u, v} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}], do: [u * width, v * height, 0]

    %{
      id: wall.id,
      origin: origin,
      local: local,
      face: Enum.map(local, &add(&1, origin)),
      half_width: width
    }
  end

  @doc "Regard the filed Eye and Light against the same finite Pocketing as the elected aim."
  def pretend_miss(
        %{"pocket" => key, "address" => address, "plane" => %{"center" => center}} = plan,
        %{"key" => key, "footprint" => face, "basis" => basis, "halfSpans" => spans},
        %{"source" => key, "sourceAddress" => address, "point" => point}
      ) do
    with %{"pocket" => ^key, "address" => ^address, "face" => "A", "target" => target} = aim <-
           plan["opticalPurchase"],
         true <- norm(sub(target, center)) < 1.0e-9 and norm(sub(point, center)) < 1.0e-9 do
      body = EmbodiedRegarding.read(aim["pivot"], aim["monitorDatum"], nil, "A")
      axle = AtRestAxleSection.read()

      %{
        office: "Oscillationing Airiness Gauge · Observationing Harbor",
        source: aim["source"],
        axle: Map.take(axle, [:source, :origin, :basis]),
        center: center,
        face: face,
        interval: Enum.map(spans, &[-&1, &1]),
        rays: %{
          eye: miss_ray(body["eye"], aim["eye"], face, center, basis),
          light: miss_ray(body["light"], aim["projection"], face, center, basis)
        },
        physical_passage: nil
      }
    else
      _ -> nil
    end
  end

  def pretend_miss(_, _, _), do: nil

  defp miss_ray(%{"origin" => origin, "direction" => direction}, aimed, face, center, basis) do
    hit = ProjectioningManifold.incidence(face, origin, direction)

    %{
      origin: origin,
      direction: direction,
      hit: hit,
      forward: match?(%{parameter: t} when t > 0, hit),
      received: match?(%{inside: true, parameter: t} when t > 0, hit),
      deviation: hit && CardThreshold.chart(hit.point, center, basis),
      aimed: aimed["receiving"]
    }
  end

  def four_reference([from, four, three]) do
    wall = wall_source()
    basis = ProjectioningManifold.chord_basis(unit(sub(from, three)))
    face = Enum.map(wall.local, &CardThreshold.resolve(&1, four, basis))

    returned =
      Enum.map(face, fn point ->
        point
        |> reciprocal()
        |> CardRelationings.native_point("B")
        |> CardThreshold.chart(four, basis)
        |> add(wall.origin)
      end)

    off = add(four, scale(hd(basis), wall.half_width + 0.1))

    %{
      source_id: wall.id,
      source_face: wall.face,
      face: face,
      basis: basis,
      center: ProjectioningManifold.incidence(face, from, sub(four, from)),
      off_face: ProjectioningManifold.incidence(face, from, sub(off, from)),
      inverse_residual: Enum.zip_with(returned, wall.face, &norm(sub(&1, &2))) |> Enum.max()
    }
  end

  @doc "Read the prepared Wall reference for the authorized Furnishing Tip inquiry."
  def issuing_reference(sources, chart) do
    structural = sources["reciprocal-five"]
    prepared_route = structural.registration.reciprocal_five
    [toward, _, from] = prepared_route
    wall = four_reference(prepared_route)
    project = &CardRelationings.point(&1, chart)
    reading = &Map.update!(&1, :point, project)
    through = ProjectioningManifold.incidence(wall.face, from, sub(toward, from))

    %{
      office: "Furnishing · YT TOWARD YT",
      appointment:
        "THROUGH THE CENTER of the RE-STEPPING WALL FROM HERE · TWO to FIVE BY WAY OF SEVEN",
      source: structural.source,
      chart: chart,
      wall: wall.source_id,
      wall_office: "THROUGHBY · along through toward Purchasing Surfacing",
      prepared_route: Enum.map(Enum.reverse(prepared_route), project),
      prepared_basis: Enum.map(wall.basis, &ClaspedSections.vector(&1, chart)),
      prepared_through: %{
        from: project.(from),
        wall: reading.(through),
        toward: project.(toward)
      },
      boundary: Enum.map(wall.face, project),
      center: reading.(wall.center),
      shifted: reading.(wall.off_face),
      inverse_residual: wall.inverse_residual,
      fitted_contact: nil,
      finite_passage: %{
        entrance: nil,
        through_section: nil,
        departure: nil,
        terminal_purchase: nil
      }
    }
  end

  defp harbor(r59, world, gauge, perch, body) do
    [g0, g1] = gauge.section
    axle = world["stock"]["cb:square-axle"]["bounds"]

    %{
      r59: r59,
      b: Enum.map(r59, &reciprocal/1),
      reverse: Enum.reverse(r59),
      four: four_reference(r59),
      axle: axle,
      axle_top: axle |> List.last() |> Enum.at(1),
      screen_mount: nil,
      gauge: %{
        source: gauge.source,
        section: gauge.section,
        bounds: gauge.stock["bounds"],
        seat_back: segment_interval(g0, g1, gauge.stock["bounds"])
      },
      ninth: %{
        from: perch.origin,
        eye: perch.optics.eye,
        light: perch.optics.aimed_light,
        direct_five: perch.optics.five_control
      },
      sacrum: body["sacral"],
      hips: [body["hips"]["left"], body["hips"]["right"]]
    }
  end

  defp segment_interval(from, to, [low, high]) do
    intervals =
      Enum.zip([from, sub(to, from), low, high])
      |> Enum.map(fn {origin, direction, lo, hi} ->
        Enum.sort([(lo - origin) / direction, (hi - origin) / direction])
      end)

    [
      Enum.max([0 | Enum.map(intervals, &hd/1)]),
      Enum.min([1 | Enum.map(intervals, &List.last/1)])
    ]
  end

  defp bellows(world) do
    [clear, stopped | _] = CardThreshold.source()["bellows"]
    [_, _, z] = clear["reference"]
    sections = for id <- ["eight", "six"], into: %{}, do: {id, slice(world[id], z)}
    edge = [hd(sections["eight"]), List.last(sections["eight"])]

    %{
      source: "twentieth-c-relationings.json#/bellows",
      clear: clear,
      blocked: stopped,
      sections: sections,
      outer_rim: %{
        source: "source-world.json#/eight",
        endpoints: edge,
        reciprocal: Enum.map(edge, &reciprocal/1),
        mounted_wedging: nil
      },
      four_join: nil
    }
  end

  defp slice([[left, bottom, _], [right, top, _]], z) do
    [[left, bottom, z], [right, bottom, z], [right, top, z], [left, top, z]]
  end

  defp reciprocal(point), do: CardRelationings.point(point, "B")
end
