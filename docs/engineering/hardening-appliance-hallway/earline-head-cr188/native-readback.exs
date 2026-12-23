defmodule EarlineCR188Readback do
  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    ConjointZero,
    HelicalNext,
    NinthPerch,
    TraversalingPurchase,
    FurnishingSurface,
    ResponsiveApproach,
    SameMaterialSource,
    TwoZeroLocalities,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.CoBuilding
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def read(profiles, cards, paired, stages) do
    owners =
      for {side, other, direction} <- [{"a", "b", "outward"}, {"b", "a", "inward"}] do
        profile = profiles[side]
        state = cards.(profile)
        %{binding: binding, turn: acquired} = SameMaterialSource.read(state)
        true = binding.turn == 1

        {:ok, folder, descriptor} =
          Grounding.ordinary_resources(
            profile.token,
            "personal",
            binding.folder,
            binding.file["id"],
            binding.turn
          )

        {:error, :resource} =
          Grounding.ordinary_resources(
            "not-an-active-credential",
            "personal",
            binding.folder,
            binding.file["id"],
            binding.turn
          )

        true = binding.file == Map.take(descriptor, ~w(id revision))
        retained = paired[direction]
        true = retained["term"] == binding.term
        true = retained["file"]["id"] == binding.file["id"]
        true = retained["chaining"]["road"] == binding.road["registration"]
        received = Enum.find(stages, &(&1.side != side and &1.chart == "A"))
        true = received.road == retained["chaining"]["road"]

        {:ok, read} = Grounding.read(profile.token)
        peer_name = CoStewardingProfile.active(profiles[other].token).name
        guard = [read["scope"], read["revision"], read["cardMotor"]["sequence"]]

        six =
          for chart <- ~w(A B), direction <- ~w(outward inward) do
            {:ok, %{motor: %{resolution: %{occurrence: occurrence, law: law}}}} =
              Grounding.situation_pathway(profile.token, "personal", guard, "region", %{
                "pupil" => peer_name,
                "purpose" => "paired-eighth",
                "motor" => %{"ordinal" => 6, "chart" => chart, "direction" => direction}
              })

            label =
              if side == "a",
                do: direction,
                else: if(direction == "outward", do: "inward", else: "outward")

            true = occurrence.receipt == paired[label]["receipt"]

            %{
              chart: chart,
              direction: direction,
              signed: law.hit.signed,
              parameter: law.hit.parameter,
              clearance: law.radial_clearance
            }
          end

        here = CardMotor.originating_bar(state, "A", nil)
        separate = FurnishingSurface.fifth_projection("A")
        true = here.zero.ground != separate.zero
        %{material_pinning: "held"} = TwoZeroLocalities.pointer(descriptor)
        inaugural = get_in(state, ["inaugural_coming_aboard", "evidence"])

        %{
          scope: side,
          turn: binding.turn,
          folder_path: binding.folder,
          folder: Map.take(folder, ~w(id label)),
          file: Map.take(descriptor, ~w(id label)),
          exact_resource_revision_term_and_road: true,
          owner_acquired_bearing: acquired["bearing"],
          inaugural_bearing: inaugural["bearing"],
          founding_aperture: inaugural["door"],
          acquired_pin: acquired["succession"]["pin"],
          ground_zero: here.zero.ground,
          computational_zero: separate.zero,
          five: separate.point,
          signed_source_matches_peer_center_stage: true,
          six: six
        }
      end

    [head, peer] = owners
    true = head.folder_path != peer.folder_path and head.file["id"] != peer.file["id"]

    survey =
      for door <- ResponsiveApproach.source()["doors"] do
        [x, _, z] = a = door["bearing"]
        offset = CardRelationings.point([0, 0, 0], "B")
        b = sub(CardRelationings.point(a, "B"), offset)

        native =
          sub(
            CardRelationings.native_point(b, "B"),
            CardRelationings.native_point([0, 0, 0], "B")
          )

        true = norm(sub(a, native)) < 1.0e-10
        true = length(door["points"]) == 4

        %{
          id: door["id"],
          source: door["source"],
          signed_bearing_a: a,
          signed_bearing_b: b,
          survey_degrees: :math.atan2(x, z) * 180 / :math.pi(),
          ordered_corners_a: door["points"],
          ordered_corners_b: Enum.map(door["points"], &CardRelationings.point(&1, "B"))
        }
      end

    8 = length(survey)

    parts = CoBuilding.model(CoBuilding.new()).parts

    material_study =
      for id <- ["cb:R", "cb:terminal-M"] do
        part = Enum.find(parts, &(&1.id == id))
        geometry = part.source_geometry
        moved = Enum.map(geometry.vertices, &CardRelationings.point(&1, "B"))
        inverse = Enum.zip(geometry.vertices, moved)

        residual =
          Enum.max(
            Enum.map(inverse, fn {a, b} ->
              norm(sub(a, CardRelationings.native_point(b, "B")))
            end)
          )

        true = residual < 1.0e-9

        %{
          id: id,
          source_letter: part.source_letter,
          ordered_source_vertices: geometry.vertices,
          ordered_source_faces: geometry.faces,
          inverse_residual: residual,
          physical_mount: false
        }
      end

    landing = VolumetricStanding.registration()["landinging"]
    nil = landing["mountedGroundwardBinding"]

    %{
      owners: owners,
      survey: survey,
      material_study: material_study,
      common_landinging: Map.take(landing, ~w(bounds base top diameter height source)),
      held_personal_resource: true
    }
  end

  def zero_offices do
    medium = TraversalingPurchase.medium()
    reference = HelicalNext.reference()
    perch = NinthPerch.read()

    for chart <- ~w(A B) do
      zero = ConjointZero.regard(medium, reference, perch, %{}, nil, chart)
      nil = zero.lower.originating_pinning
      nil = zero.upper.mounted_ray_origin

      %{
        chart: chart,
        voicing: Map.take(zero.lower, [:office, :native_mouth, :source, :through_sacral]),
        upper: Map.take(zero.upper, [:office, :native_eye, :pretend, :mounted_ray_origin]),
        appointed_seventh: zero.signed_resolution.appointed_seventh
      }
    end
  end
end
