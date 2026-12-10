defmodule PublicSituationMachineTurnZero.Architecture.AtRestFurnishing do
  @moduledoc "Native civic Lettering and Door-addressed drafting prospects at rest."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlass,
    AtRestRibbon,
    Computatorium,
    InscriptionResolution,
    NinthPerch,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.WedgingGeometry

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def read(sources, cards) do
    globe = Enum.find(sources["cob"].shapes, &(&1.kind == :globe))
    pointing = sources["pointingable"]
    world = Computatorium.native_world()
    at_glass = AtRestGlass.origin(world)
    ready = AtRestRibbon.available?(cards)

    %{
      source: "af3e49c5d8dace7fe781a0bd90dc013ab8966f00",
      cob: %{
        body: sources["bodily-cob"].origin,
        globe: globe,
        axle: world["stock"]["cb:square-axle"]["bounds"],
        pointing: pointing.registration,
        glass_head: at_glass,
        pointing_gap: norm(sub(pointing.origin, at_glass)),
        story: "GIRAFFE-VIDEO-ONE.md · Movement Six · YT axle and Little Crystal Ball",
        fitted_ball: nil,
        supported_tip: nil,
        ribbon_ready: ready
      },
      letters: Enum.map(InscriptionResolution.curved_cages(), &letter/1),
      road: InscriptionResolution.road_identity(),
      light: NinthPerch.read().optics.aimed_light,
      gallery: %{
        floor: hd(sources["gallery-floor"].shapes).points,
        floor_source: sources["gallery-floor"].source,
        doors: doors(),
        mixing: sources["mixing-down-under"].shapes,
        mixing_source: sources["mixing-down-under"].source,
        occupied_material: is_map(cards["piece"]),
        eligible: if(ready, do: "ROOMING/01"),
        promotion: nil
      }
    }
  end

  defp letter(cage) do
    native = cage["native"]
    span = norm(sub(native["toward"]["origin"], native["from"]["origin"]))

    cage
    |> Map.take(~w(id source index word letter interval allocation))
    |> Map.merge(%{
      "from" => native["from"],
      "toward" => native["toward"],
      "toes" => [native["leadingToe"], native["trailingToe"]],
      "glyph" => native["glyph"],
      "glyphSpan" => span,
      "face" => native["materialFace"],
      "centerline" => native["centerline"]
    })
  end

  defp doors do
    bays = WedgingGeometry.bays(0, :forward, 1)

    ResponsiveApproach.source()["doors"]
    |> Enum.zip(bays)
    |> Enum.map(fn {%{"id" => id}, bay} ->
      ResponsiveApproach.rooming(id)
      |> Map.take(~w(id points threshold floor floorSource thresholdSource))
      |> Map.put("draftSource", "ca-door-draft-#{bay.id}")
      |> Map.put("draftBay", bay.id)
    end)
  end
end
