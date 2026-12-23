defmodule EarlineCR187Readback do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CardMotor,
    CardRelationings,
    EmbodiedRegarding,
    ProjectioningManifold,
    ResponsiveApproach,
    SameMaterialSource
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, norm: 1, scale: 2, sub: 2]

  def read(first, second, [stages_a, stages_b]) do
    owners =
      for {cards, stages} <- [{first, stages_a}, {second, stages_b}] do
        %{binding: binding, turn: turn} = SameMaterialSource.read(cards)
        true = binding.turn == 1 and is_binary(binding.file["id"]) and is_binary(binding.term)
        true = is_map(binding.road) and is_binary(binding.road["registration"])

        pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

        charts =
          for {chart, stage} <- Enum.zip(~w(A B), stages) do
            origin = CardMotor.originating_bar(cards, chart, nil)
            body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, chart)
            true = body["sacral"] == origin.zero.pivot
            true = length(body["hipSections"]) == 3

            hip_sections =
              for %{"vertices" => [pivot, from, toward, pivot]} <- body["hipSections"] do
                true = pivot == origin.zero.pivot
                normal = cross(sub(from, pivot), sub(toward, pivot))
                true = norm(normal) > 0
                %{corners: [pivot, from, toward, pivot], normal: scale(normal, 1 / norm(normal))}
              end

            cross_to_sacral = sub(origin.zero.registered_purchase, origin.two.registered_cross)
            {:ok, regard} = CardMotor.regard_bar(cards, origin, "1")
            {:error, :unregistered_bar_station} = CardMotor.regard_bar(cards, origin, "99")
            true = regard.toward != origin.zero.registered_purchase

            %{
              chart: chart,
              registered_two: origin.two.registered_cross,
              registered_sacral: origin.zero.registered_purchase,
              ordered_two_to_sacral: cross_to_sacral,
              length: norm(cross_to_sacral),
              native_hip_sections: hip_sections,
              working_from: regard.from,
              working_toward_five: regard.toward,
              owner_center: stage.center.point,
              stage_road_retained: is_binary(stage.path.road),
              stage_is_prospective: is_nil(stage.acquisition)
            }
          end

        [a, b] = charts
        native_b = CardRelationings.native_point(b.ordered_two_to_sacral, "B")
        translation = CardRelationings.native_point([0, 0, 0], "B")
        true = norm(sub(a.ordered_two_to_sacral, sub(native_b, translation))) < 1.0e-9

        %{
          local_turn: binding.turn,
          local_file: binding.file["id"],
          resource_folder: binding.folder,
          road_retained: true,
          pin_retained: turn["succession"]["pin"] == turn["reciprocalSuccession"]["pinning"],
          charts: charts
        }
      end

    reliable = ProjectioningManifold.reliable()

    %{
      owners: owners,
      reliable_here: reliable["here"],
      signed_monitor: reliable["monitor"],
      synthetic_authority: true
    }
  end

  def outward_apertures(raw) do
    crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))

    for {owner, stages} <- Enum.sort(raw["native_staging"]), stage <- stages do
      chart = stage["chart"]
      screen = stage["center"]["corners"]
      course = ProjectioningManifold.corner_regard(crossing, "lower-left", chart)
      true = is_nil(course.mounted_registration)

      finite =
        for entrance <- course.entrances do
          hit = ProjectioningManifold.incidence(screen, entrance.from, entrance.direction)

          %{
            corner: entrance.corner,
            signed_from: entrance.from,
            inverse_residual: entrance.inverse_residual,
            screen: hit,
            in_forward_segment:
              not is_nil(hit) and hit.inside and hit.parameter > 0 and hit.parameter < 1
          }
        end

      %{
        owner: owner,
        chart: chart,
        ordered_legs: course.legs,
        source: course.source,
        regarding_toward: course.regard.target,
        receiving_center: stage["center"]["point"],
        finite_candidate_cuts: finite,
        mounted_registration: nil
      }
    end
  end
end
