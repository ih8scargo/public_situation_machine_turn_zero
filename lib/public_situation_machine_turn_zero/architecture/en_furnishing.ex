defmodule PublicSituationMachineTurnZero.Architecture.EnFurnishing do
  @moduledoc "Source references for private, reversible Regarding through the NINTH Consoling Surfacing."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    Computatorium,
    EncompassingCards,
    ProjectioningManifold,
    ResoundingReadiness
  }

  @authority "294740802d19f359abce5d2a65c3f9d88f2429ae"
  @cartridge "LayeringZeroSecuring.specimens/3 · securing:cartridge-floor, cartridge-left, cartridge-right, cartridge-stop, string-key"
  @lockfile Path.expand("../../../assets/package-lock.json", __DIR__)
  @external_resource @lockfile
  @versions @lockfile |> File.read!() |> Jason.decode!() |> Map.fetch!("packages")

  def reference do
    guide = Bearingings.zeroeth("A")
    reliable = ProjectioningManifold.reliable()
    [left, right] = Computatorium.reference().bar
    pivot = Enum.zip_with(left, right, &((&1 + &2) / 2))
    u = ResoundingReadiness.bar(pivot).middle

    %{
      authority: @authority,
      locality: "ROUNDABOUT NINTH · Consoling Surfacing",
      folder:
        "THIS ONE FOLDER FOR EN-FURNISHING-MENTING FOR STANDING FROM HERE FOR HERE FOR THIS ONE CONSTITUTIONING HUMAN FROM HERE",
      celestial: %{
        title:
          "THIS ONE FOLDER FOR EN-FURNISHING-MENTING STANDS FROM HERE TOWARD CELESTIAL REGARDING BY WAY OF REFERENCING RE-REFERENCING-ABLY THE CELESTIAL PLACEMENTING OF THIS ONE COMPUTATORIUM FROM HERE FOR REGARDING OUTWARD FROM WITHIN THIS ONE COMPUTATORIUM FROM HERE",
        ephemeris: nil,
        bodies: ["Sun", "Moon", "planets", "stars"]
      },
      groundward: %{
        alongside: "Groundward EN-STANDING-MENTING Folder",
        through: "WEDGING → signed Pocketing → File File",
        scope: "Current Groundward Holding"
      },
      guide: %{
        source: "Bearingings.zeroeth/1 · ProjectioningManifold.reliable/0#/guide",
        a: guide,
        b: Bearingings.zeroeth("B"),
        u: u,
        u_pivot: %{a: pivot, b: CardRelationings.point(pivot, "B")},
        convention: "A: +X toward −Z about +Y. Azimuth is relative to the elected local zero."
      },
      overlays: [
        %{id: "guide", label: "Guide Meridian", paths: [[guide["from"], guide["toward"]]]},
        %{
          id: "wedging",
          label: "HERE and Monitor WEDGING",
          paths: Enum.map(["here", "monitor"], &perimeter(reliable[&1]["corners"]))
        }
      ],
      cards:
        Enum.map(EncompassingCards.index(), fn card ->
          status =
            case card.ordinal do
              0 -> "affected · local Guide read"
              4 -> "dependent · original HERE / WEDGING"
              9 -> "available · NINTH Consoling Surfacing"
              _ -> "unchanged"
            end

          Map.put(card, :status, status)
        end),
      resources:
        for {id, office} <- [
              {"three", "one spatial renderer"},
              {"paper", "planar paths and comparisons"},
              {"tone", "elected audio"}
            ] do
          %{
            id: id,
            version: @versions["node_modules/#{id}"]["version"],
            office: office,
            license: "MIT"
          }
        end,
      cartridge: %{
        source: @cartridge,
        parts: [
          "receiving floor",
          "left guide",
          "right guide",
          "terminal stop",
          "captive String key"
        ],
        frame: "Layering ZERO specimen",
        mounted_receiver: nil,
        authority: "Content comparison"
      }
    }
  end

  defp perimeter([start | _] = path), do: path ++ [start]
end
