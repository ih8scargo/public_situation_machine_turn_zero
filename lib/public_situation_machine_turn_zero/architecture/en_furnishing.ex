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

  @authority "328a9e19fba4af57ceec87394b14f18dac2bf907"
  @cartridge "LayeringZeroSecuring.specimens/3 · securing:cartridge-floor, cartridge-left, cartridge-right, cartridge-stop, string-key"
  @lockfile Path.expand("../../../assets/package-lock.json", __DIR__)
  @external_resource @lockfile
  @versions @lockfile |> File.read!() |> Jason.decode!() |> Map.fetch!("packages")

  @manifold_lockfile Path.expand("../../../assets/manifold-service/package-lock.json", __DIR__)
  @external_resource @manifold_lockfile
  @manifold @manifold_lockfile
            |> File.read!()
            |> Jason.decode!()
            |> get_in(["packages", "node_modules/manifold-3d", "version"])

  @celestial_lockfile Path.expand("../../../assets/celestial-service/package-lock.json", __DIR__)
  @external_resource @celestial_lockfile
  @astronomy @celestial_lockfile
             |> File.read!()
             |> Jason.decode!()
             |> get_in(["packages", "node_modules/astronomy-engine", "version"])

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
        ephemeris: %{
          engine: "Astronomy Engine #{@astronomy} · MIT",
          frame: "Topocentric horizon · azimuth north through east · geometric altitude",
          star: "Polaris · SIMBAD α UMi · ICRS J2000 · fixed catalogue direction"
        },
        bodies: ["Sun", "Moon", "planets", "stars"]
      },
      offices: [
        %{
          label: "Human-carried",
          office: "Authenticated scoped Standing, signed File and retained Regard"
        },
        %{
          label: "Particular terrestrial computer",
          office: "Private placement, local Guide, display and input"
        },
        %{
          label: "Common Appliance",
          office: "Reliable geometry, native rendering and source-backed calculations"
        }
      ],
      terrestrial_computer:
        "Real Real · computering and authored Folder File. " <>
          "Real Pretend · Groundward selection and situated staging. " <>
          "Pretend Pretend · the NINTH’s registered WEDGING and Main Projectioning.",
      inquiry: [
        %{
          id: "frame",
          question: "Which frame carries this Guide?",
          answer: "A and B carry the same signed ZERO; the local reference is elected at U13."
        },
        %{
          id: "source",
          question: "Which source qualifies the frame?",
          answer: "Bearingings.zeroeth/1 uses the reliable Guide origin and direction."
        },
        %{
          id: "return",
          question: "What carries through Return?",
          answer: "The signed NINTH selection, original ZERO, and the entering camera."
        }
      ],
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
        convention:
          "A: +X toward −Z about +Y. B: +X toward −Y about −Z. Signed azimuth is relative to the elected local zero."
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
      resources: resources(),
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

  defp resources do
    bundled =
      for {id, office} <- [
            {"three", "native renderer · canvas when the Aperture is open"},
            {"paper", "planar paths · elected comparisons"},
            {"tone", "audio · user-elected SOUNDING"}
          ] do
        %{
          id: id,
          version: @versions["node_modules/#{id}"]["version"],
          office: office,
          license: "MIT"
        }
      end

    bundled ++
      [
        %{
          id: "manifold-3d",
          version: @manifold,
          office: "separate manifest · WASM on NINTH / axle request",
          license: "Apache-2.0"
        },
        %{
          id: "astronomy-engine",
          version: @astronomy,
          office: "private worker · loads on elected sky computation",
          license: "MIT"
        }
      ]
  end

  defp perimeter([start | _] = path), do: path ++ [start]
end
