defmodule PublicSituationMachineTurnZero.Floatationing.DimensionalRegarding do
  @moduledoc "Read-only dimensional sources for the existing Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjointDiorama,
    AtRestHarbor,
    AtRestQuadrangling,
    AtRestScene,
    CardRelationings,
    Computatorium,
    HelicalNext,
    InauguralComingAboard,
    ProjectioningManifold,
    ResponsiveApproach,
    RoundaboutPlan
  }

  alias PublicSituationMachineTurnZero.Workshop.{
    CoBuilding,
    GeometryExploration,
    Lanterning,
    RailRecovery
  }

  alias PublicSituationMachineTurnZero.Floatationing.{
    CageRegarding,
    GlassIncidence,
    GalleryFlooring,
    SurveyRegarding,
    ThroughingSection
  }

  def read(world) do
    model = CoBuilding.model(CoBuilding.new())

    stock_ids =
      ~w(cb:table cb:pivot-three cb:seat cb:seat-back cb:square-axle cb:monitor cb:glass)

    stock = Enum.map(stock_ids, &piece(CoBuilding.selected(model, &1)))
    [table, pivot | _] = stock
    optics = Computatorium.registration().optics
    plane = ProjectioningManifold.reliable()
    heli = HelicalNext.reference()
    gallery = RoundaboutPlan.read()
    wall = AtRestHarbor.wall_source()
    wall_stock = Enum.find(RailRecovery.apparatus(), &(&1.id == wall.id))
    chart = CardRelationings.source()["chart"]
    footings = Enum.map([1, 2], &GeometryExploration.coil/1)

    world_datums =
      [
        datum("seat", "Fixed Seat", "CoBuilding.model/1 · ONE", model.one),
        datum("table", "Structural THREE", optics.source, optics.structural_table),
        datum("surfacing", "Finished Table Surfacing", optics.source, optics.finished_table),
        datum(
          "monitor",
          "Monitor Aperture center",
          "ProjectioningManifold.reliable/0",
          plane["monitor"]["center"]
        ),
        datum(
          "crossing",
          "Projectioning Crossing",
          "CivicInstrument.source/0#/cross",
          crossing()
        ),
        datum(
          "ground",
          "Gallery Grounding",
          "ResponsiveApproach.source/0#/origin",
          ResponsiveApproach.source()["origin"]
        ),
        datum(
          "cob-departure",
          "COB source departure",
          heli.source,
          hd(heli.roundabout.spatial).a
        ),
        datum(
          "cob-terminal",
          "COB source terminal",
          heli.source,
          List.last(heli.roundabout.spatial).a
        )
      ] ++
        for door <- gallery.doors,
            pocket <- InauguralComingAboard.pockets(door["id"]) do
          datum(
            pocket["key"],
            door["id"] <> " · " <> List.last(String.split(pocket["key"], "/")),
            "InauguralComingAboard.pockets/1 · finite PRETEND Pocketing",
            pocket["center"]
          )
        end

    %{
      digest: world.digest,
      caging: CageRegarding.reference(world),
      survey: SurveyRegarding.read(world),
      gallery_flooring: GalleryFlooring.read(heli),
      glass_incidence: GlassIncidence.read(),
      quadrangling: quadrangling(footings),
      throughing: ThroughingSection.read(world, table, pivot),
      stock: stock,
      datums: world_datums,
      table: %{
        structural: optics.structural_table,
        finished: optics.finished_table,
        stock: table,
        pivot: pivot
      },
      six: world.six.edges,
      floor: ResponsiveApproach.source()["floor"],
      floor_y: world.coordinates.ground_y,
      rim: gallery.rim,
      aperture: %{
        seam: plane["seam"],
        monitor: plane["monitor"],
        here: plane["here"],
        staging: plane["staging"],
        comparison: 0.04
      },
      eighth: %{
        facets: world.facets,
        reference: "cb:yt-pipe/outer/28-29/2-3",
        refusal:
          "0–I · first missing operand is the signed same-occurrence Bar-to-Aperture correspondence with its particular EIGHTH refusal. Authorized EIGHTH Regarding stands. Passage remains held."
      },
      coil: %{source: heli.source, points: Enum.map(heli.roundabout.spatial, & &1.a)},
      footings: Enum.map(footings, &Map.take(&1, [:id, :points, :frame, :entrance])),
      wall:
        Map.merge(wall, %{
          depth: 2 * List.last(wall_stock.half),
          bounds: wall_stock.points |> Enum.zip() |> Enum.map(&Tuple.to_list/1) |> bounds()
        }),
      chart: Map.take(chart, ~w(basis native table source)),
      lanterning: %{presence: Lanterning.footing_lights(), appointment: Lanterning.appointment(2)}
    }
  end

  defp quadrangling(footings) do
    crossing = AtRestScene.projectioning_crossing()
    ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))

    Map.new(~w(A B), fn chart ->
      manifold = ProjectioningManifold.crossing_regard(crossing, chart)
      origin = CardRelationings.point(ground["center"], chart)
      geometry = AtRestQuadrangling.comparison(chart)

      {chart,
       %{
         geometry: geometry,
         conjoint:
           AtRestConjointDiorama.read(
             chart,
             crossing,
             manifold.native_squares,
             geometry,
             footings
           ),
         regard: AtRestQuadrangling.regarding(manifold, origin),
         ground: "lawful-relationings.json#/squares/grounded-HERE"
       }}
    end)
  end

  defp bounds(points), do: [Enum.map(points, &Enum.min/1), Enum.map(points, &Enum.max/1)]

  defp crossing do
    PublicSituationMachineTurnZero.Architecture.CivicInstrument.source()["cross"]["point"]
  end

  defp datum(id, label, source, point),
    do: %{id: id, label: label, source: source, point: point}

  defp piece(part) do
    geometry = part.source_geometry
    depths = for face <- geometry.faces, [_, _, z] <- face, do: z
    heights = for face <- geometry.faces, [_, y, _] <- face, do: y

    Map.merge(
      Map.take(part, [:id, :source_hash, :inner_radius, :outer_radius]),
      %{
        label: part.name,
        hash: part.source_hash,
        faces: geometry.faces,
        height: [Enum.min(heights), Enum.max(heights)],
        depth: [Enum.min(depths), Enum.max(depths)],
        transparent: part.id == "cb:glass"
      }
    )
  end
end
