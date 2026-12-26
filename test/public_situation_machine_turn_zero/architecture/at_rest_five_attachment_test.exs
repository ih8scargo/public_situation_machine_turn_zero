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

  test "accepted finite section reaches FIVE only with the corresponding extent and Screen" do
    record = %{
      "id" => "selected-five",
      "grant" => "exact-range",
      "extent" => [2, 4],
      "screen" => "receiving-screen",
      "road" => "supplying-road",
      "binding" => %{"term" => "supplying-term"}
    }

    section = %{
      registration: "current-hailing",
      authored_extent: [2, 4],
      source_order: "original-ordered-marks",
      inverse_residual: 0.0
    }

    stage = %{
      registration: "current-hailing",
      chart: "A",
      oag_station: %{
        stationing: %{
          chart: "A",
          reference: "exact-gauge-reading",
          current: %{
            registration: "current-hailing",
            screen: "receiving-screen",
            term: "supplying-term",
            road: "supplying-road",
            extent: [2, 4]
          }
        }
      },
      center: %{screen: "receiving-screen"},
      path: %{
        term: "supplying-term",
        road: "supplying-road",
        receipt: "content-only",
        file: "authored-file",
        selected_section: section
      }
    }

    attachment = %{
      receipt: "selected-five",
      grant: "exact-range",
      extent: [2, 4],
      recipient: %{screen: "receiving-screen", registration: "current-hailing"},
      material_contract: %{first_missing: "material_point"},
      seat: %{occasion: 1}
    }

    assert %{
             section: ^section,
             content_receipt: "content-only",
             gauge_stationing: "exact-gauge-reading",
             first_missing: "material_point",
             material_point: nil,
             mounted_e: nil,
             acquisition: nil,
             restep: :held
           } = AtRestFiveAttachment.course(record, stage, attachment)

    foreign_gauge = put_in(stage.oag_station.stationing.current.extent, [1, 4])

    assert %{gauge_stationing: nil, restep: :held} =
             AtRestFiveAttachment.course(record, foreign_gauge, attachment)

    for changed <- [
          put_in(stage.path.selected_section.authored_extent, [3, 4]),
          put_in(stage.path.selected_section.registration, "stale-hailing"),
          put_in(stage.path.term, "different-original"),
          put_in(stage.center.screen, "another-screen")
        ] do
      assert %{first_missing: "selected_section_or_seat_binding", restep: :held} =
               AtRestFiveAttachment.course(record, changed, attachment)
    end
  end
end
