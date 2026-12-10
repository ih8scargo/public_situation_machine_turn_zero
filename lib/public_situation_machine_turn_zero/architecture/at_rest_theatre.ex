defmodule PublicSituationMachineTurnZero.Architecture.AtRestTheatre do
  @moduledoc "The registered shell and its elective presentation comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{CardThreshold, Computatorium}
  alias PublicSituationMachineTurnZero.Workshop.LayeringZeroOpening

  def read(native, survey) do
    [[left, ground, here], [right, roof, across]] = native["eight"]
    center_z = (here + across) / 2
    [foot, seat] = Enum.take(native["fixed"]["zero_one"], -2)
    opening = LayeringZeroOpening.build(foot, seat)
    bellows = hd(CardThreshold.source()["bellows"])

    %{
      bounds: native["eight"],
      contraption: native["six"],
      partition: %{here: [here, center_z], across: [center_z, across]},
      seam: [[left, ground, center_z], [right, ground, center_z]],
      gallery: survey["floor"],
      doors: Enum.map(survey["doors"], &Map.take(&1, ~w(id points threshold))),
      opening_slices: Enum.map(opening.doors, &Map.take(&1, [:id, :string, :points])),
      cutaway: detached_cutaway(native["aperture"]),
      axial: Computatorium.reference() |> Map.take([:seam, :bar]),
      bellows: Map.take(bellows, ~w(index angle reference section opening sight basis rayFits)),
      rim: [[left, roof, here], [right, roof, here]],
      sources: %{
        volumes: "source-world.json#/eight and /six",
        cutaway: "machine-atlas/third/opening-the-tuple/corner-study.py",
        slices: "LayeringZeroOpening.build/2 · original Groundward center",
        bellows: "twentieth-c-relationings.json#/bellows/0"
      }
    }
  end

  defp detached_cutaway(%{"x" => [left, right], "y" => [bottom, top], "z" => [_, near]}) do
    rise = (top - bottom) / :math.sqrt(2)

    %{
      hinge: [[left, bottom, near], [right, bottom, near]],
      corners: [
        [left, bottom, near],
        [right, bottom, near],
        [right, bottom + rise, near + rise],
        [left, bottom + rise, near + rise]
      ],
      pitch: 45,
      refusal: "The detached CAB cut retains the native Glass and Monitor obstruction."
    }
  end
end
