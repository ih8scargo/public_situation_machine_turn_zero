defmodule PublicSituationMachineTurnZero.Architecture.ApplianceShell do
  @moduledoc "The first four constitutional Regardings of the registered AT REST Theatre."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestWedgingNeedle,
    CageCensus,
    CardRelationings,
    CardThreshold,
    Computatorium,
    FurnishingSurface,
    NinthPerch,
    ProjectioningManifold,
    SeatEqualization,
    TheatreStanding,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @things ~w(cob rail seat seated-human table working-seam transverse-bar projectioning-cross
             projectioning-crossing ninth-perch reciprocal-five six here seat-back waistband gallery-floor)

  def read(scene) do
    cells = CageCensus.inventory()
    census = CageCensus.summary(cells)
    things = scene.things |> Enum.filter(&(&1.id in @things)) |> Map.new(&{&1.id, &1})
    perch = things["ninth-perch"].registration.perch
    reliable = ProjectioningManifold.reliable()
    seat = SeatEqualization.read(%{})["airCourse"]
    land = VolumetricStanding.registration()["landinging"]
    [ground, seat_support] = Enum.take(Computatorium.native_world()["fixed"]["zero_one"], -2)
    half_sections = CardThreshold.source()["seam"]["halfSections"]

    %{
      revision: scene.geometry_revision,
      theatre: scene.theatre,
      chart: CardRelationings.source()["chart"],
      addresses: census["addresses"],
      census: census,
      cells: Enum.map(cells, &Map.take(&1, ~w(id indices center frameB))),
      phases: phases(census, cells),
      things: things,
      crossing: reliable,
      ground: %{point: ground, support: seat_support, sacral: CardRelationings.source()["pivot"]},
      seat: Map.take(seat, ~w(cushionTrial seatPan)),
      reciprocal: NinthPerch.reciprocal_regard(),
      apron: TheatreStanding.stage_apron(),
      underside: TheatreStanding.underside_lines(),
      perch: perch,
      wedging_needle: AtRestWedgingNeedle.read(scene, perch),
      seam_curve: Enum.flat_map(half_sections, & &1["path"]),
      land: Map.take(land, ~w(bounds base top height diameter ringsA inverseResidual)),
      line: cob_line(things["cob"], TheatreStanding.stations()),
      cards: %{
        "0" => card("ZERO", "Groundward", ground, ~w(rail), ~w(seat), ~w(eight)),
        "1" =>
          card(
            "ONE",
            "Traversaling Seat",
            things["seat"].origin,
            ~w(seat seated-human),
            ~w(table),
            ~w(here projectioning-crossing)
          ),
        "3" =>
          card(
            "THREE",
            "Table and SEAM",
            things["table"].origin,
            ~w(table working-seam),
            ~w(transverse-bar apron),
            ~w(projectioning-crossing)
          ),
        "6" =>
          card(
            "SIX",
            "Standinging Landinging",
            land["base"],
            ~w(six here there),
            ~w(reciprocal-five seam-curve),
            ~w(eight projectioning-crossing)
          )
      }
    }
  end

  defp card(number, title, origin, primary, secondary, dim),
    do: %{
      number: number,
      title: title,
      origin: origin,
      primary: primary,
      secondary: secondary,
      dim: dim
    }

  defp cob_line(cob, stations) do
    radius = Enum.find(cob.shapes, &(&1.kind == :globe)).radius

    %{
      source: cob.source,
      original: cob.origin,
      rail: Computatorium.vertical_rail().stations,
      radius: radius,
      extent: 2 * radius,
      stations: stations,
      chain:
        Enum.zip(stations, tl(stations) ++ [nil])
        |> Enum.flat_map(fn
          {_, nil} ->
            []

          {%{"id" => from, "point" => a}, %{"id" => toward, "point" => b}} ->
            [
              %{
                from: from,
                toward: toward,
                A: [a, b],
                B: Enum.map([a, b], &CardRelationings.point(&1, "B")),
                extent: norm(sub(b, a))
              }
            ]
        end)
    }
  end

  defp phases(census, cells) do
    # Replay the registered shimmer formula for the inaugural, unacquired road.
    # The signed ordinary Sounding consumer stays in its original source custody.
    seed =
      {census["sourceDigest"], nil}
      |> :erlang.term_to_binary([:deterministic])
      |> FurnishingSurface.digest()

    cells
    |> Enum.flat_map(& &1["faces"])
    |> Map.new(fn %{"interface" => address} ->
      <<sample::unsigned-integer-size(16), _::binary>> = :crypto.hash(:sha256, seed <> address)
      {address, sample / 65_536}
    end)
  end
end
