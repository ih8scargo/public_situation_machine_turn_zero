defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiveAttachmentTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFiveAttachment,
    CardMotor,
    CardThreshold
  }

  test "the Card preserves an authenticated real ZERO across charts without filling the Door joint" do
    five = %{
      chart: "A",
      receipt: "elected-five",
      purchase_section: %{
        engaging_menting: %{
          material_point: [0, 0, 0],
          material_datum: %{reference: "signed-datum", normal: [0, 0, 1], chart: "A"},
          authored_placement: %{scope: %{}, authored_occurrence: %{"address" => 7}}
        },
        zero_i: %{}
      }
    }

    read = AtRestFiveAttachment.door_card_read(five, %{first_touch: nil}, "B")
    assert [x, y, z] = read.original.point
    assert_in_delta x, 3, 1.0e-9
    assert_in_delta y, 5.02, 1.0e-9
    assert_in_delta z, 0.4, 1.0e-9
    for ordinate <- read.original.inverse, do: assert_in_delta(ordinate, 0, 1.0e-9)
    assert [a, b, c] = read.original.normal
    assert_in_delta a, 0, 1.0e-9
    assert_in_delta b, 1, 1.0e-9
    assert_in_delta c, 0, 1.0e-9
    assert read.original.residual < 1.0e-9
    assert read.original.datum == "signed-datum"
    assert read.first_missing == :held_door_cross
    assert read.fifth_point == nil

    substituted =
      five
      |> put_in([:purchase_section, :engaging_menting, :material_point], [0.125, 0, 0])
      |> put_in(
        [:purchase_section, :engaging_menting, :authored_placement, :authored_occurrence],
        %{"address" => 8}
      )
      |> AtRestFiveAttachment.door_card_read(%{first_touch: nil}, "B")

    assert substituted.original.residual < 1.0e-9
    refute substituted.original.mark == read.original.mark
    refute substituted.original.inverse == read.original.inverse
    assert substituted.placement == nil
    assert substituted.fifth_point == nil
  end

  test "Door TWO's own opening accepts the threshold ray before the distinct Pocketing miss" do
    read = CardThreshold.gallery_rotation("ROOMING/02")
    assert read.own_aperture.source == "responsive-registration.json#/doors/1/points"
    assert read.own_aperture.incidence.inside
    assert_in_delta read.own_aperture.incidence.parameter, 4.6, 1.0e-9
    assert read.own_aperture.inverse_residual < 1.0e-9
    assert read.own_aperture.first_missing == :directed_receiver
    [first, _second] = read.pockets
    refute first.optics["A"]["directedReceiving"]
  end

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
             ~w(material_point material_datum ordered_vertices seat_transform support)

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
      seventh_bridge: %{
        chart: "A",
        gauge: "exact-gauge-reading",
        source: %{
          registration: "current-hailing",
          screen: "receiving-screen",
          term: "supplying-term",
          road: "supplying-road",
          extent: [2, 4]
        }
      },
      direction: %{from: "original-author", toward: "receiving-owner"},
      turn: 0,
      center: %{
        screen: "receiving-screen",
        point: [1, 1, 0],
        corners: [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]
      },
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
      chart: "A",
      seat: %{occasion: 1, signed: [3, 1, -3]}
    }

    assert %{
             section: ^section,
             content_receipt: "content-only",
             gauge_stationing: "exact-gauge-reading",
             seventh_bridge: %{receiving_seat: %{occasion: 1, point: [3, 1, -3]}},
             first_missing: "material_point",
             material_point: nil,
             material_datum: nil,
             authored_placement: %{
               scope: %{author: "original-author", recipient: "receiving-owner"},
               first_missing: ["material_point", "material_datum"],
               out_reading: %{effect: :none, after: nil, return: [_, _, _, _]}
             },
             mounted_e: nil,
             acquisition: nil,
             restep: :held
           } = AtRestFiveAttachment.course(record, stage, attachment)

    foreign_gauge = put_in(stage.oag_station.stationing.current.extent, [1, 4])

    assert %{gauge_stationing: nil, seventh_bridge: nil, restep: :held} =
             AtRestFiveAttachment.course(record, foreign_gauge, attachment)

    for foreign <- [
          put_in(stage.seventh_bridge.source.term, "another-source"),
          put_in(stage.seventh_bridge.chart, "B"),
          put_in(stage.seventh_bridge.gauge, "different-gauge")
        ] do
      assert %{seventh_bridge: nil, restep: :held} =
               AtRestFiveAttachment.course(record, foreign, attachment)
    end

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
