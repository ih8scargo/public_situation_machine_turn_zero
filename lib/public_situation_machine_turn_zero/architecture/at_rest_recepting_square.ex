defmodule PublicSituationMachineTurnZero.Architecture.AtRestReceptingSquare do
  @moduledoc "Signed plates for the existing owner-local opening of an addressed Hailing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlass,
    CardRelationings,
    EmbodiedRegarding,
    ResponsiveApproach,
    TheatreMotor
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def read(%{chart: "B", receiver: receiver, receiving_course: course} = opening, cards, term) do
    to_a = &CardRelationings.native_point(&1, "B")
    origin_a = to_a.(receiver.origin)
    basis_a = Enum.map(receiver.basis, &sub(to_a.(&1), to_a.([0, 0, 0])))
    corners_a = Enum.map(receiver.corners, to_a)
    here_a = to_a.(opening.here.point)
    [first, second, third | _] = receiver.corners
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "B")

    %{
      source: "AtRestOpening.read/5 · signed prepared TWO",
      reference: opening.reference,
      file: opening.file,
      saved_revision: opening.saved_revision,
      turn: opening.turn,
      term: term,
      route: opening.route,
      dimensions: [norm(sub(second, first)), norm(sub(third, second))],
      inverse_residual: receiver.inverse_residual,
      charts: %{
        "A" => %{origin: origin_a, basis: basis_a, corners: corners_a, here: here_a},
        "B" => Map.merge(receiver, %{here: opening.here.point})
      },
      fifth: opening.fifth,
      glass: AtRestGlass.engagingmenting(cards, "B").current,
      medium: %{
        bearing: EmbodiedRegarding.toward_sacral(body, receiver.origin, "B"),
        receiving_face: get_in(course, [:pinning, :receiving_face]),
        wall: get_in(course, [:pinning, :signed_wall]),
        directed_yt_toward_xt: nil
      },
      lanterning: current_lanterning(cards, term, opening.turn),
      mounted: nil,
      material_receipt: nil,
      tone: nil
    }
  end

  def read(_, _, _), do: nil

  defp current_lanterning(cards, term, turn) do
    case TheatreMotor.stationary_rule(cards) do
      %{"revision" => ^term, "antecedent" => ^turn} = rule ->
        Map.take(
          rule,
          ~w(station count branch if then revision antecedent status result presence)
        )

      _ ->
        nil
    end
  end
end
