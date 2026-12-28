defmodule PublicSituationMachineTurnZero.Architecture.AtRestRoomingSequence do
  @moduledoc "Seated ROOMING regard, paired floor comparisons, and source-addressed marks."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRibbon,
    AtRestRibbonRegistration,
    AtRestRoomingSurvey,
    CardRelationings,
    CardThreshold,
    Computatorium,
    EmbodiedRegarding,
    InscriptionResolution
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

  def regard(gallery, survey, from), do: regard(gallery, survey, from, nil)

  def regard(gallery, survey, from, prior) do
    row = gallery.selected_plan
    native = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    stock = Computatorium.native_world()
    optics = Computatorium.optics()
    rooms = Enum.map(gallery.plan.doors, & &1.door)
    order = Enum.find_index(rooms, &(&1 == row.door))
    previous = Enum.at(rooms, Integer.mod(order - 1, length(rooms)))
    next = Enum.at(rooms, Integer.mod(order + 1, length(rooms)))
    threshold = gallery.regarding.toward
    origin_door = Enum.find(gallery.plan.doors, &(&1.door == (prior || from)))
    relative = if origin_door, do: transition(gallery, origin_door)

    %{
      from: from,
      toward: row.door,
      surveyed: rooms,
      previous: previous,
      next: next,
      opposite: row.opposite.door,
      source: gallery.plan.source,
      parent_source: "CardThreshold.gallery_rotation/1",
      reference_source:
        "EmbodiedRegarding.read/4 · neutral seated source and Computatorium.optics/0",
      available: %{
        opening: survey.opening,
        successor: survey.pair.next_receiver,
        further: survey.pair.further_receiver,
        mounted_receiver: nil,
        refusal:
          if(survey.opening,
            do: nil,
            else: "This ROOMING needs its own directed opening initializer."
          )
      },
      charts:
        Map.new(~w(A B), fn chart ->
          sign = &CardRelationings.point(&1, chart)
          eye = gallery.regarding.eye

          references = %{
            eye: sign.(native["eye"]["origin"]),
            seat: sign.(gallery.pivot),
            sacral: sign.(native["sacral"]),
            pan: Enum.map(stock["stock"]["cb:seat"]["bounds"], sign),
            eye_bar: sign.(native["eyeBar"]["tip"]),
            camera: sign.(optics.invariant_camera),
            world: Enum.map(stock["eight"], sign),
            xt_table: sign.(optics.structural_table),
            prepared_ribbon_face: sign.(AtRestRibbon.comparison()["two"]["centerOfFront"])
          }

          {chart,
           %{
             fixed: references,
             regard_origin: sign.(eye),
             regard_toward: sign.(threshold),
             direction: sub(sign.(threshold), sign.(eye)),
             finite_door: Enum.map(row.corners, &sign.(&1.point)),
             proposed_mark: sign.(row.door_center),
             ordered: survey.charts[chart],
             physical_yt_offset: nil,
             supported_head_turn: nil,
             new_occupation: nil,
             from_prior_door: relative && signed_transition(relative, chart)
           }}
        end)
    }
  end

  defp transition(gallery, origin_door) do
    target_door = gallery.selected_plan
    [first, second] = gallery.pockets
    offset = sub(second.center, first.center)
    radians = (target_door.entered_azimuth - origin_door.entered_azimuth) * :math.pi() / 180
    angle = :math.atan2(:math.sin(radians), :math.cos(radians))
    pivot = gallery.pivot

    spin = fn point, turn ->
      add(pivot, RoomRibbon.rotate(sub(point, pivot), gallery.signed_axis, turn))
    end

    origin = spin.(first.center, -angle)
    reacquired = spin.(sub(second.center, offset), -angle)
    wrong = sub(spin.(second.center, -angle), offset)

    %{
      from: origin_door.door,
      toward: target_door.door,
      degrees: angle * 180 / :math.pi(),
      from_first: origin,
      turned_to_first: first.center,
      toward_second: second.center,
      origin_recovered: reacquired,
      residual: norm(sub(reacquired, origin)),
      wrong_order_residual: norm(sub(wrong, origin))
    }
  end

  defp signed_transition(read, chart) do
    for field <- [:from_first, :turned_to_first, :toward_second, :origin_recovered],
        reduce: read do
      result -> Map.update!(result, field, &CardRelationings.point(&1, chart))
    end
  end

  def floor_trials(chart, reciprocal) do
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    here = Enum.map(reciprocal.groundward.four.corners, native)
    [_, _, hz] = native.(reciprocal.groundward.here_center)
    [_, _, nz] = native.(reciprocal.groundward.next_center)
    next = Enum.map(here, &add(&1, [0, 0, nz - hz]))

    %{
      here: Enum.map(here, sign),
      over_across_trial: Enum.map(next, sign),
      inverse: Enum.map(Enum.reverse(next), sign),
      inner_margins: [1, 1],
      shared_floor_center: reciprocal.groundward.common_center,
      enclosing_six: reciprocal.groundward.native_six,
      appointed_internal_level: 1.75,
      registered_independent_ceiling: nil,
      independently_supported_b: nil,
      owner_local_fit: nil,
      source: reciprocal.groundward.source
    }
  end

  def marks(chart) do
    sign = &CardRelationings.point(&1, chart)
    letters = InscriptionResolution.letters()
    situation = Enum.filter(letters, &(&1["word"] == "SITUATION"))

    catalogued_e =
      letters
      |> Enum.filter(&(&1["letter"] == "E"))
      |> Enum.map(&Map.take(&1, ~w(id letter word index)))

    tail = Enum.find(letters, &(&1["index"] == 16))
    tail_sample = Enum.at(tail["samples"], div(length(tail["samples"]), 2))["point"]

    %{
      offices: AtRestRibbonRegistration.offices(),
      eye: %{label: "EYE BAR FOR REGARDING", source: "EmbodiedRegarding.read/4 · fixed Eye Bar"},
      prepared_ribbon_receiver: %{
        point: sign.(AtRestRibbon.comparison()["two"]["centerOfFront"]),
        source: "priv/at_rest/ribbon_comparison.json#/two/centerOfFront",
        actual_i_pin: nil,
        verified_ribbon_entry: nil
      },
      catalogue_e: catalogued_e,
      catalogue_tail: %{id: tail["id"], point: tail_sample, frame: "filed civic glyph sample"},
      situation: %{
        forward: Enum.map(situation, &Map.take(&1, ~w(id index letter))),
        inverse: Enum.map(Enum.reverse(situation), &Map.take(&1, ~w(id index letter))),
        source: "InscriptionResolution.letters/0 · filed civic catalogue",
        rooming_occurrences: nil
      },
      emerging_line_source: "EmergingLine.reference/0 · NINTH signed Letter course",
      installed_e: nil,
      direction_word_join: nil,
      terminal_to_next_origin: nil
    }
  end

  def transitions(plan) do
    Map.new(plan.doors, fn target ->
      gallery = CardThreshold.gallery_rotation(target.door)

      pairs =
        Map.new(plan.doors, fn origin ->
          read = transition(gallery, origin)
          {origin.door, Map.new(~w(A B), &{&1, signed_transition(read, &1)})}
        end)

      {target.door, pairs}
    end)
  end

  def all(plan) do
    Enum.map(plan.doors, fn row ->
      gallery = CardThreshold.gallery_rotation(row.door)
      regard(gallery, AtRestRoomingSurvey.read(gallery), :seated_here)
    end)
  end
end
