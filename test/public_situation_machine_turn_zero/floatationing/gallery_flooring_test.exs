defmodule PublicSituationMachineTurnZero.Floatationing.GalleryFlooringTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, HelicalNext}
  alias PublicSituationMachineTurnZero.Floatationing.GalleryFlooring

  test "Flooring reference and signed stations remain sparse over the same surveyed rooms" do
    reference = HelicalNext.reference()
    reading = GalleryFlooring.read(reference)
    assert [zero, first, sparse] = reading.levels
    assert zero.id == "flooring:0"
    assert Enum.map(zero.addresses, & &1.station) == Enum.to_list(0..7)
    assert Enum.map(first.addresses, & &1.station) == Enum.to_list(8..15)
    assert Enum.map(sparse.addresses, & &1.station) == [16 | List.duplicate(nil, 7)]
    assert Enum.all?(reading.levels, &is_nil(&1.world_transform))
    assert reading.fixed["A"].seat == reference.seat
    assert reading.fixed["B"].seat == CardRelationings.point(reference.seat, "B")

    for room <- reading.rooms do
      assert hd(room.floor) == List.last(room.floor)
      assert room.charts["B"].floor == Enum.map(room.floor, &CardRelationings.point(&1, "B"))
      assert room.charts["A"].jamb == room.jamb
    end
  end

  test "own Line Placementing is explicit, source-bound and quiet until elected inquiry" do
    a = %{status: :ok, binding: "own A"}
    b = %{status: :ok, binding: "own B"}

    payload = %{
      "election" => "place",
      "binding" => "own A",
      "placement_revision" => 0,
      "text" => "Own bounded synthetic Noticingmenting"
    }

    assert {%{placement: nil, conditioning: "Quiet · awaiting election"}, nil} =
             GalleryFlooring.operate(a, nil, %{"election" => "read"})

    assert {%{placement: %{"text" => _}, placement_revision: 2}, local} =
             GalleryFlooring.operate(a, nil, payload)

    assert {%{status: :placement_held}, ^local} = GalleryFlooring.operate(a, local, payload)
    assert {%{status: :placement_held}, ^local} = GalleryFlooring.operate(b, local, payload)

    assert {%{placement: nil}, ^local} =
             GalleryFlooring.operate(b, local, %{"election" => "read"})

    assert {%{question: "IN-QUESTIONINGMENTING" <> _}, ^local} =
             GalleryFlooring.operate(a, local, %{
               payload
               | "election" => "inquire",
                 "placement_revision" => 2
             })
  end
end
