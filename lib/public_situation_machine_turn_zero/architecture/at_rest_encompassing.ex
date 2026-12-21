defmodule PublicSituationMachineTurnZero.Architecture.AtRestEncompassing do
  @moduledoc "The ordered inscription and authored Road in the held recursive occasion."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    HeadTailRegistration,
    InscriptionResolution,
    OrdinaryFraming,
    SeatEqualization,
    SeventhReference,
    TerminalBearinging,
    TheatreStanding,
    TraversalingPurchase
  }

  def read(cards, election) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    %{"path" => path, "projection" => projection, "developed" => developed} = road
    charts = InscriptionResolution.transport(path, developed, 2, projection)
    cages = InscriptionResolution.cages(charts, road["fromFrame"]["basis"])

    letters = Enum.zip_with(InscriptionResolution.curved_cages(), cages, &letter/2)
    preceding = TheatreStanding.current_turn(cards)
    head_tail = HeadTailRegistration.read(proposal, road, preceding)
    seat = SeatEqualization.read(cards)
    [from, toward] = road["interval"]
    here = election.instrument.from_here
    there = election.subject.tail["point"]
    forward = [here, there]
    receive = Enum.reverse(forward)

    %{
      letters: letters,
      zeroeth: Computatorium.vertical_rail().zeroeth,
      road: Map.take(road, ~w(identity registration path developed chord interval)),
      projection: projection["seven"],
      composition: %{
        turns: ordered_turns(TraversalingPurchase.course(cards)),
        prospective:
          Map.take(
            road,
            ~w(identity registration interval receivingAddress fromFrame receivingFrame)
          ),
        developed_excess: road["developed"] - road["chord"],
        acquired_terminal_transport: TerminalBearinging.read(cards)
      },
      body: %{
        sacral: seat["sacral"],
        air_course: seat["airCourse"],
        windbag: Computatorium.windbag(),
        head: head_tail["head"],
        retained_tail: head_tail["tail"],
        regards:
          Map.new([0, 25], fn yaw ->
            pose = EmbodiedRegarding.read(yaw, "monitorPlane", nil, "A")
            {yaw, Map.take(pose, ~w(eye hips sacral seat axis))}
          end),
        issued_extent: toward - from,
        remaining_road: road["developed"] - (toward - from),
        pressure_transfer: seat["physicalTransmission"]
      },
      from_here: here,
      eye: election.instrument.eye,
      light: election.instrument.light,
      relations: %{
        excursion: %{a: forward, b: chart(forward)},
        receiving: %{a: receive, b: chart(receive)}
      },
      held: Map.take(election.subject, [:revision, :pocket, :address, :turn]),
      tail: election.subject.tail["point"],
      inscriptions: Enum.map(SeventhReference.inscription_references(), & &1["text"]),
      inherited_entry: entry(cards),
      mount: nil,
      scan_receipt: nil,
      landing_receipt: nil
    }
  end

  defp ordered_turns(%{"turns" => turns}) do
    for %{"reciprocalSuccession" => %{"road" => road} = witness} = turn <- turns do
      %{
        turn: turn["index"],
        material: witness["material"],
        revision: witness["revision"],
        predecessor: witness["predecessor"],
        road: Map.take(road, ~w(identity registration interval fromFrame receivingFrame)),
        occupied: get_in(witness, ["conJointing", "occupied"])
      }
    end
  end

  defp ordered_turns(_), do: []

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
