defmodule PublicSituationMachineTurnZero.Architecture.AtRestRecursive do
  @moduledoc "Source-bound Diorama and prospective recursive framing in the ordinary Machine."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFootings,
    AtRestOnOn,
    AtRestSuccessor,
    AtRestStringing,
    FurnishingSurface,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    Computatorium,
    NinthPerch,
    ProjectioningManifold,
    TraversalingPurchase
  }

  @revision "9360fd15bc0135c83901158243a61214cac502fc"
  @corner_offices ["TOWARD Folder", "Succeeding FROM", "TOWARD File File", "Inherited FROM"]

  def read(cards, sources, holding) do
    world = Computatorium.native_world()
    reference = ProjectioningManifold.reliable()
    table = Computatorium.registration().optics
    perch = NinthPerch.read()
    [pocket | _] = CardThreshold.source()["pockets"]
    [a, b, c, d] = sources["seat-back"].registration.corners
    toward = ProjectioningManifold.square(pocket["center"], pocket["basis"], 2)["corners"]

    %{
      source: @revision,
      volumes: Map.take(world, ~w(six eight)),
      four: reference["here"],
      transverse: reference["seam"],
      working_seam: Computatorium.reference().seam,
      table: table,
      body: paths(sources, ~w(seated-human seat-cushion un-vanishing)),
      voicing: hd(CardThreshold.source()["paths"]["c-voice"]),
      divisions: divisions(world["eight"], table.finished_table),
      ninth: [perch.origin, perch.eighth_reference],
      five: sources["reciprocal-five"].registration.reciprocal_five,
      purchasing: AtRestTableGauge.flats(),
      gauge: AtRestTableGauge.gauge(),
      corners: corners(reference["here"]["corners"]),
      chronology: chronology(cards),
      coiling: AtRestFootings.read(cards),
      on_on: Map.put(AtRestOnOn.instrument(sources), :station, AtRestOnOn.initial_station(cards)),
      successor: AtRestSuccessor.read(cards, holding),
      material: AtRestStringing.read(cards, sources, holding),
      draft_occasion: FurnishingSurface.ordinary_occasion(cards),
      seat_back: %{
        source: sources["seat-back"].source,
        wedgings: [[a, b, c], [a, c, d]],
        toward_wedgings: triangles(toward),
        here_here: pocket["center"],
        pocket: pocket["key"],
        mounted: false
      }
    }
  end

  defp triangles([a, b, c, d]), do: [[a, b, c], [a, c, d]]

  defp corners(points) do
    Enum.zip_with(
      [points, @corner_offices, ~w(lower-left lower-right upper-right upper-left)],
      fn [point, office, location] ->
        %{location: location, office: office, a: point, b: reciprocal(point)}
      end
    )
  end

  defp divisions([[left, _, lo], [right, _, hi]], [x, y, z]) do
    for i <- 0..4 do
      at = lo + i * (hi - lo) / 4
      point = [x, y, at]

      %{
        z: at,
        offset: at - z,
        a: point,
        b: reciprocal(point),
        horizon: [[left, y, at], [right, y, at]]
      }
    end
  end

  defp chronology(cards) do
    for turn <- get_in(TraversalingPurchase.course(cards), ["turns"]) || [],
        is_integer(turn["index"]),
        point = turn["projectedFooting"] || get_in(turn, ["plane", "center"]),
        is_list(point) do
      %{
        turn: turn["index"],
        point: point,
        revision: turn["revision"] || turn["ordinaryRevision"],
        material: turn["material"],
        predecessor: turn["preceding"],
        source: turn["pocket"] || turn["source"],
        acquired: true
      }
    end
    |> Enum.sort_by(& &1.turn)
  end

  defp paths(sources, addresses) do
    for address <- addresses, thing = sources[address], shape <- thing.shapes, do: shape.points
  end

  defp reciprocal(point), do: CardRelationings.point(point, "B")
end
