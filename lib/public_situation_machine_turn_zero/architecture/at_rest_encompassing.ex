defmodule PublicSituationMachineTurnZero.Architecture.AtRestEncompassing do
  @moduledoc "The ordered inscription and authored Road in the held recursive occasion."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    FurnishingSurface,
    InscriptionResolution,
    OrdinaryFraming
  }

  def read(cards, election) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    %{"path" => path, "projection" => projection, "developed" => developed} = road
    charts = InscriptionResolution.transport(path, developed, 2, projection)
    cages = InscriptionResolution.cages(charts, road["fromFrame"]["basis"])

    letters = Enum.zip_with(InscriptionResolution.curved_cages(), cages, &letter/2)
    here = election.instrument.from_here
    there = election.subject.tail["point"]
    forward = [here, there]
    receive = Enum.reverse(forward)

    %{
      letters: letters,
      zeroeth: Computatorium.vertical_rail().zeroeth,
      road: Map.take(road, ~w(identity registration path developed chord interval)),
      projection: projection["seven"],
      from_here: here,
      eye: election.instrument.eye,
      light: election.instrument.light,
      relations: %{
        excursion: %{a: forward, b: chart(forward)},
        receiving: %{a: receive, b: chart(receive)}
      },
      held: Map.take(election.subject, [:revision, :pocket, :address, :turn]),
      tail: election.subject.tail["point"],
      inscriptions: ["THIS ONE MACHINE FOR EVERY ONE", "THIS ONE MACHINE FOUR EVERY ONE"],
      inherited_entry: entry(cards),
      mount: nil,
      scan_receipt: nil,
      landing_receipt: nil
    }
  end

  defp letter(registry, authored) do
    native = authored["native"]
    toes = [native["leadingToe"], native["trailingToe"]]
    glyph = native["glyph"]["point"]

    registry
    |> Map.take(~w(id word letter index source interval))
    |> Map.merge(%{
      authored_interval: authored["interval"],
      toes: %{a: toes, b: chart(toes)},
      glyph: %{a: glyph, b: CardRelationings.point(glyph, "B")},
      projected_glyph: get_in(authored, ["projection", "glyph", "point"]),
      authored_path: native["centerline"]
    })
  end

  defp entry(cards) do
    case OrdinaryFraming.admit(cards, "whole") do
      {:ok, prepared} -> %{prepared: true, stage: prepared["stage"], source: prepared["source"]}
      {:error, refusal} -> %{prepared: false, refusal: refusal}
    end
  end

  defp chart(points), do: Enum.map(points, &CardRelationings.point(&1, "B"))
end
