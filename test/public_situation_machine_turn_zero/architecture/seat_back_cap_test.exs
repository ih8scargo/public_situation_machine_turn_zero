defmodule PublicSituationMachineTurnZero.Architecture.SeatBackCapTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardThreshold, SeatBackCap}

  test "only FIVE and SIX meet the Seat-back on all sixteen prepared Eye rays" do
    for ordinal <- 1..8 do
      gallery = CardThreshold.gallery_rotation("ROOMING/0#{ordinal}")

      for pocket <- gallery.pockets do
        case ordinal do
          5 -> check_cap(pocket.eye_cap, 0.417827227, 0.491561444)
          6 -> check_cap(pocket.eye_cap, 0.369908979, 0.435187035)
          _ -> assert pocket.eye_cap == nil
        end
      end
    end
  end

  test "the finite comparison clips at either end and keeps the UP graze explicit" do
    assert SeatBackCap.read([3, 1.63, -3], [3, 1.63, -3.2]) == nil

    early = SeatBackCap.read([3, 1.63, -3], [3, 1.63, -3.37])
    assert early.entry && !early.exit && early.clips_at_target

    inside = SeatBackCap.read([3, 1.63, -3.37], [3, 1.63, -4])
    assert inside.state == :start_inside
    assert inside.entry == nil && inside.exit
    assert [%{faces: [%{label: "Z−"}]}] = inside.charts["B"].reverse

    graze = SeatBackCap.read([3, 1.75, -3], [3, 1.75, -4])
    assert graze.state == :graze
    assert SeatBackCap.read([3, 1.76, -3], [3, 1.76, -4]) == nil

    raised = SeatBackCap.read([3, 1.73, -3], [3, 1.73, -4])
    assert raised.state == :crossing
    reverse = SeatBackCap.read([3, 1.73, -4], [3, 1.73, -3])
    assert reverse.entry.point == raised.exit.point
    assert reverse.exit.point == raised.entry.point
  end

  defp check_cap(cap, entry, exit) do
    assert cap.state == :crossing
    assert_in_delta cap.entry.distance, entry, 1.0e-9
    assert_in_delta cap.exit.distance, exit, 1.0e-9
    assert_in_delta cap.length, exit - entry, 1.0e-9

    for chart <- ["A", "B"] do
      assert [a, b] = cap.charts[chart].forward
      assert [recovered_b, recovered_a] = cap.charts[chart].reverse
      assert [front] = a.faces
      assert [rear] = b.faces
      assert front.label == "Z+" && front.side < 0
      assert rear.label == "Z−" && rear.side > 0
      assert recovered_b.point == b.point && recovered_a.point == a.point
      assert_in_delta recovered_b.distance, cap.extent - b.distance, 1.0e-9
      assert a.residual < 1.0e-9 && b.residual < 1.0e-9
    end

    [a, b] = cap.charts["B"].forward
    assert_in_delta Enum.at(a.point, 1), 1.68, 1.0e-9
    assert_in_delta Enum.at(b.point, 1), 1.62, 1.0e-9
    assert_in_delta Enum.at(a.point, 2), -1.23, 1.0e-9
  end
end
