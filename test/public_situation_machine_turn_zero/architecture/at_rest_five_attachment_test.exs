defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiveAttachmentTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestFiveAttachment, CardMotor}

  test "the receipt agrees with the local course and distinguishes a missing Seat from material evidence" do
    surface = %{
      holding: "receiving",
      course: "own-course",
      screen: "own-screen",
      registration: "current",
      turn: 0,
      term: "own-term",
      road: "own-road"
    }

    record = %{
      "id" => "existing-B58",
      "grant" => "grant",
      "extent" => [1, 2],
      "screen" => "own-screen",
      "receiving" => %{"course" => "own-course", "term" => "own-term", "road" => "own-road"}
    }

    stage = %{
      chart: "A",
      center: %{point: [0, 0, 0], screen: "own-screen"},
      registration: "current",
      turn: 0
    }

    cards = CardMotor.initial()
    read = AtRestFiveAttachment.read(surface, record, stage, cards, "Actual point required")
    assert read.receipt == "existing-B58"
    assert read.recipient.term == "own-term"
    assert read.material_contract.first_missing == "authenticated_seat"

    assert Enum.map(read.material_contract.requirements, & &1.id) ==
             ~w(material_point ordered_vertices seat_transform support)

    assert Enum.all?(
             [read.material_point, read.ordered_vertices, read.seat_transform, read.support],
             &is_nil/1
           )

    assert is_nil(read.material_contract.pointing)

    for {substitution, stale} <- [
          {%{surface | term: "supplier-term"}, stage},
          {%{surface | road: "other-road"}, stage},
          {%{surface | screen: "other-screen"}, stage},
          {surface, %{stage | registration: "old"}},
          {surface, %{stage | turn: 1}}
        ] do
      assert is_nil(
               AtRestFiveAttachment.read(
                 substitution,
                 record,
                 stale,
                 cards,
                 "Actual point required"
               )
             )
    end
  end
end
