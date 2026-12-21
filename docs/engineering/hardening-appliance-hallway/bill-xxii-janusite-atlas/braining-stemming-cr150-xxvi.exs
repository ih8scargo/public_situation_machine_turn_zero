defmodule BillGreenXXVICR150SourceWitness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningLawU13
  }

  test "separate catalogue identity, forward registered geometry and integrated qualification" do
    letters = InscriptionResolution.letters()
    phase = %{opened_yt_toward_yt: nil}
    retained = ProjectioningLaw.read(phase, letters)
    u13 = retained.u13
    assert ProjectioningLawU13.registered?(u13)
    assert {:error, requirements} = ProjectioningLaw.require_integrated(retained)
    assert length(requirements) == 5

    source_changes = [
      {["samples", Access.at(4), "point"], [3, 3, 3]},
      {["samples", Access.at(4), "tangent"], [0, 0, -1]},
      {["samples", Access.at(0), "point"], [4, 5, 6]},
      {["word"], "PUBLIC"}
    ]

    for {address, value} <- source_changes do
      altered = put_in(letters, [Access.at(12) | address], value)
      assert %{letters: [_ | _]} = ProjectioningLaw.catalogue(altered)
      assert %{refusal: _} = ProjectioningLaw.u13(altered)
      assert {:error, [_]} = phase |> ProjectioningLaw.read(altered) |> ProjectioningLaw.require_integrated()
    end

    assert %{refusal: _} =
             ProjectioningLaw.catalogue(put_in(letters, [Access.at(12), "id"], "inscription-letter-5"))

    [left, right] = u13.tines
    altered_readings = [
      %{u13 | center: [15, 4, 0]},
      put_in(u13.zeroeth.direction, [0, 0, -1]),
      %{u13 | tines: [left]},
      %{u13 | tines: [%{left | endpoints: Enum.reverse(left.endpoints)}, right]},
      %{u13 | tines: [%{left | endpoints: List.duplicate(hd(left.endpoints), 2)}, right]},
      %{u13 | maximum_projectioning_height: 3},
      put_in(u13.actual_return.finite_line, u13.historical_return.line)
    ]

    for altered <- altered_readings do
      refute ProjectioningLawU13.registered?(altered)
      assert {:error, [_]} = ProjectioningLaw.require_integrated(%{retained | u13: altered})
    end
  end

  test "both signed prepared mounts retain adverse incidence and exact reciprocal endpoints" do
    u13 = ProjectioningLaw.u13(InscriptionResolution.letters())

    for chart <- ["A", "B"] do
      read = u13.charts[chart].mounting
      assert_in_delta read.placement.determinant, 1, 1.0e-12
      assert read.placement.mounted == nil
      assert read.actual_return.finite_line == nil
      assert read.locking.operative == nil
      assert read.receiver.signed_local == [0.0, 2.0]
      assert read.receiver.inverse_local == [0.0, -2.0]
      assert %{parameter: parameter, uv: [u, v], inside: false} = read.placement_bearing.hit
      assert_in_delta parameter, -0.653887146, 1.0e-8
      assert_in_delta u, 1.31165, 1.0e-5
      assert_in_delta v, 0.22945, 1.0e-5
      assert_in_delta read.placement_bearing.separation_from_here, 3.140190386, 1.0e-8

      for tine <- read.placement.tines do
        assert_in_delta tine.segment.extent, 2.4, 1.0e-12
        assert tine.segment.reciprocal == Enum.reverse(tine.segment.endpoints)
        assert tine.inverse_residual < 1.0e-12
      end
    end
  end
end
