defmodule PublicSituationMachineTurnZero.Architecture.AtRestPreReference do
  @moduledoc "Read-only File-backed PRE-REFERENCING and separate Pocketing antecedence and placement."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGoldRing,
    AtRestNativeIII,
    AtRestRoomingSequence,
    AtRestRoomingSurvey,
    CardRelationings,
    CardThreshold,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def read(cards, trace, rooming, holding, chart) when chart in ~w(A B) do
    receipts = AtRestNativeIII.locative_receipts(cards)
    marks = AtRestRoomingSequence.marks(chart)
    door = if match?(%{}, ResponsiveApproach.rooming(rooming)), do: rooming
    first = retained_first(cards, receipts.first, holding, chart)
    own_first = if first && first.receipt.door == door, do: first
    authoring = FurnishingSurface.read(cards)["draftSource"]
    selected_file = trace.file

    %{
      source:
        "CR-290 · AtRestGoldRing.pre_reference/1 · filed Head/Tail detents and detached Wobble image",
      chart: chart,
      file: selected_file,
      owner_scope: trace.owner_scope,
      holding_revision: trace.holding_revision,
      term: trace.term,
      issuing_file:
        if(
          is_map(authoring) && is_map(authoring["descriptor"]) &&
            Map.take(authoring["descriptor"], ~w(id folder source revision)) ==
              Map.take(selected_file, ~w(id folder source revision)),
          do: %{file: selected_file, standing: :authored_draft}
        ),
      turn: trace.turn,
      door: door,
      head_tail: AtRestGoldRing.pre_reference(chart),
      depths: [0.390, 0.395],
      sights: %{
        actual_trace: nil,
        course_origin: [0, 0],
        mark_roles: marks.offices,
        eye_bar: marks.eye,
        ribbon_entry: marks.prepared_ribbon_receiver,
        installed_e: marks.installed_e,
        supported_join: nil,
        first_missing:
          "The same-owner finite Ribbon entry, common physical point and supported JOINED-I receiver."
      },
      first: first,
      successor: if(first, do: receipts.successor),
      arrangements: arrangements(cards, door, own_first, trace.owner_scope, chart),
      counterpart: nil
    }
  end

  defp retained_first(cards, %{holding: holding} = receipt, holding, chart) do
    point = get_in(cards, ["inaugural_coming_aboard", "evidence", "reference", "point"])

    %{
      receipt: Map.take(receipt, [:door, :pocket, :source, :sequence, :address]),
      picked_point: if(point, do: CardRelationings.point(point, chart))
    }
  end

  defp retained_first(_, _, _, _), do: nil

  defp arrangements(_cards, nil, _first, _owner, _chart), do: nil

  defp arrangements(cards, door, first, owner, chart) do
    gallery = CardThreshold.gallery_rotation(door)
    [one, two] = gallery.pockets
    survey = AtRestRoomingSurvey.read(gallery)
    sign = &CardRelationings.point(&1, chart)
    eye = gallery.regarding.eye
    starting_address = one.pretend.address
    target_address = two.pretend.address
    [u1, v1] = one.pretend.projected_address
    [u2, v2] = two.pretend.projected_address
    candidate = InauguralComingAboard.successor_candidate(cards)

    directed =
      if first && candidate && candidate["door"] == door do
        case InauguralComingAboard.successor_prospect(
               cards,
               %{
                 "door" => door,
                 "source" => candidate["source"],
                 "address" => [0, 0],
                 "placement" => "from-within"
               },
               owner
             ) do
          {:ok, read} -> Map.take(read, ~w(address source through qualification))
          _ -> nil
        end
      end

    first_missing =
      cond do
        !survey.opening ->
          "This ROOMING needs its own directed FIRST."

        !first ->
          "Confirm this Holding's own directed FIRST before an eligible SECOND."

        !directed ->
          "Recover an eligible unconsumed same-Holding successor and its finite FROM WITHIN receiver."

        true ->
          nil
      end

    %{
      source:
        "CardThreshold.gallery_rotation/1 · AtRestRoomingSurvey.read/1 · InauguralComingAboard.successor_prospect/3",
      addresses: [starting_address, target_address],
      pair: %{
        forward: Enum.map([one.center, two.center], sign),
        inverse: Enum.map([two.center, one.center], sign),
        centers: norm(sub(two.center, one.center)),
        depth: Enum.map([one, two], &norm(sub(&1.center, eye))),
        lateral: :math.sqrt((u2 - u1) ** 2 + (v2 - v1) ** 2),
        signed_lateral: [u2 - u1, v2 - v1],
        envelope: survey.pair.opening_margins,
        shell: survey.pair.shell_margins,
        support: nil,
        viewing: "Use the ordinary signed Gallery plan for actual viewport clipping."
      },
      alongside: %{
        antecedent: first && first.receipt.pocket,
        parent: nil,
        proposed_parent: nil,
        target: target_address,
        first_missing:
          first_missing || "Register the directed same-owner ALONGSIDE WITH receiving support."
      },
      within: %{
        antecedent: first && first.receipt.pocket,
        parent: nil,
        proposed_parent: starting_address,
        target: target_address,
        directed_preview: directed,
        first_missing: first_missing,
        mounted_parent: nil
      }
    }
  end
end
