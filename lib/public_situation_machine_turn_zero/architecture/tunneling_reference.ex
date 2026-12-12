defmodule PublicSituationMachineTurnZero.Architecture.TunnelingReference do
  @moduledoc "Finite optical comparisons for the two signed same-ROOMING Pocketings."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    EmbodiedRegarding,
    InauguralComingAboard,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, scale: 2, sub: 2]

  @lateral_control 0.16

  def read(
        %{
          first: %{door: door, pocket: first, holding: holding, sequence: occasion},
          successor: %{
            "door" => door,
            "source" => next,
            "holding" => holding,
            "predecessor" => %{"pocket" => first, "occasion" => occasion},
            "through" => %{"from" => from, "toward" => toward},
            "materialReceipt" => nil
          }
        },
        chart
      )
      when chart in ["A", "B"] do
    [%{"key" => ^first} = entry, %{"key" => ^next} = exit] = InauguralComingAboard.pockets(door)
    eye = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["eye"]["origin"]

    %{
      source: "InauguralComingAboard.successor_prospect/2 · signed finite FROM WITHIN",
      chart: chart,
      comparisons_chart: "A",
      room: door,
      eye: CardRelationings.point(eye, chart),
      entry: comparison(entry, eye, from),
      exit: comparison(exit, eye, toward),
      through: Enum.map([from, toward], &CardRelationings.point(&1, chart)),
      contrary: %{
        room: "ROOMING/02",
        directed_receivers: InauguralComingAboard.pockets("ROOMING/02")
      },
      occupied: nil,
      refusal:
        "Occupied passage requires actual Roller Feet contacts and a continuing signed Line in the same moving frame."
    }
  end

  def read(_, _), do: nil

  defp comparison(pocket, eye, target) do
    footprint = pocket["footprint"]
    ray = pocket["signedRay"]
    lateral = add(eye, scale(hd(pocket["basis"]), @lateral_control))

    %{
      source: pocket["key"],
      center_forward: ProjectioningManifold.incidence(footprint, eye, ray),
      center_reverse: ProjectioningManifold.incidence(footprint, eye, scale(ray, -1)),
      exterior: ProjectioningManifold.incidence(footprint, lateral, ray),
      lateral_offset: @lateral_control,
      elected_point: target,
      elected_ray: ProjectioningManifold.incidence(footprint, eye, sub(target, eye))
    }
  end
end
