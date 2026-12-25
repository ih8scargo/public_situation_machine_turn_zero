defmodule PublicSituationMachineTurnZero.Floatationing.SurveyRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Floatationing.{Diorama, SurveyRegarding}

  test "eight unequal horizontal bearings retain signed finite source contact and the opposite miss" do
    %{bearings: bearings} = SurveyRegarding.read(Diorama.build())
    assert Enum.map(bearings, & &1.id) == Enum.map(1..8, &"ROOMING/0#{&1}")
    assert Enum.uniq_by(bearings, & &1.yaw) == bearings

    for row <- bearings do
      assert row.pitch == 0
      assert row.cut.inside
      assert_in_delta row.cut.parameter, 4.6, 1.0e-9
      assert row.opposite_trial == nil
      assert row.installed == nil
      assert row.signed["A"].points == row.native
      assert [dx, 0, dz] = row.direction
      assert [x, y, z] = row.signed["B"].direction
      assert_in_delta x, dx, 1.0e-9
      assert_in_delta y, dz, 1.0e-9
      assert_in_delta z, 0, 1.0e-9
    end
  end

  test "ROOMING/01 partitions a finite course through exact reciprocal interfaces" do
    %{course: %{forward: rows}} = SurveyRegarding.read(Diorama.build())
    assert length(rows) > 3
    assert hd(rows).entry == nil
    assert List.last(rows).exit == nil
    assert_in_delta Enum.sum(Enum.map(rows, & &1.extent)), 4.6, 1.0e-9

    for [first, second] <- Enum.chunk_every(rows, 2, 1, :discard) do
      assert first.extent > 0
      assert first.toward == second.from
      assert first.exit["opposite"] == second.entry["id"]
      assert second.entry["opposite"] == first.exit["id"]
      assert first.exit["interface"] == second.entry["interface"]
    end
  end
end
