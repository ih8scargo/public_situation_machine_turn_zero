defmodule PublicSituationMachineTurnZero.Architecture.GroundwardUpstandingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AuthoredMarkAddresses,
    CardRelationings,
    GroundwardUpstanding,
    TenthMaterial.Authorship
  }

  test "the Groundward plate retains the registered coordinates and distinct receiving directions" do
    a = GroundwardUpstanding.plate("A")
    b = GroundwardUpstanding.plate("B")
    assert a.computers.real_real.point == nil
    assert a.computers.real_pretend.point != a.computers.pretend_pretend.point
    assert a.calibration.stations == [0, 1, 4, 5]
    assert length(a.receiving.corners) == 4
    assert a.resounding.additional_roll_applied == false
    assert Enum.all?(a.resounding.echo_cups, &is_nil(&1.shell))
    assert a.resounding.fitted_opening_slice == nil

    for {path, reciprocal} <- Enum.zip(a.paths, b.paths) do
      assert path.source == reciprocal.source
      assert path.pinning.originating.point == hd(path.points)
      assert path.pinning.receiving.point == List.last(path.points)
      assert reciprocal.pinning.chart == "B"
      assert path.native == reciprocal.native
      assert Enum.map(path.points, &CardRelationings.point(&1, "B")) == reciprocal.points
    end
  end

  test "the exact chart preserves authored identity and unequal Pointer allocations" do
    source = %{
      "descriptor" => %{"id" => "sample", "revision" => "sample-file"},
      "path" => ["garden"]
    }

    marks = fn text -> AuthoredMarkAddresses.revise(text, nil, %{}, source)["marks"] end

    {:ok, four} = Authorship.pointer_reading(marks.("ROOM"))
    {:ok, nine} = Authorship.pointer_reading(marks.("ROOM HERE"))

    assert_in_delta four["pointerInterval"] |> List.last(), 1.728035085020, 1.0e-9
    assert_in_delta nine["preparedSeventh"]["developed"], 0.475960359188, 1.0e-9

    assert Enum.map(nine["cage"], & &1["identity"]) ==
             Enum.map(marks.("ROOM HERE"), & &1["identity"])

    assert List.last(nine["cage"])["trailingToe"] == nine["interimTail"]
    assert Enum.all?(nine["cage"], &is_nil(&1["physicalStitching"]))

    plan = %{
      "draftDigest" => "accepted",
      "pocket" => "rooming:pretend/01/pocketing/02",
      "address" => [0, 0],
      "from" => 1,
      "plane" => %{
        "center" => [3, 1, -1],
        "basis" => [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
        "corners" => [[2, 0, -1], [4, 0, -1], [4, 2, -1], [2, 2, -1]]
      }
    }

    reading = GroundwardUpstanding.preparation(%{}, plan)
    assert reading["receiving"]["chart"] == "B"
    assert reading["receiving"]["inverseResidual"] < 1.0e-12
    assert Map.keys(reading["pointer"]) == ["status"]

    state = %{
      "furnishing_surface" => %{
        "draftSource" => source,
        "authoredMarks" => %{"revision" => "accepted", "marks" => marks.("ROOM HERE")}
      }
    }

    native = %{
      plan
      | "from" => 0,
        "pocket" => "rooming:pretend/01/pocketing/01",
        "address" => [0.0, 0.0]
    }

    reading = GroundwardUpstanding.preparation(state, native)
    assert reading["pointer"]["file"]["revision"] == "sample-file"
    assert length(reading["pointer"]["cage"]) == 9

    off_center = %{native | "address" => [0.0, 0.001]}
    assert Map.keys(GroundwardUpstanding.preparation(state, off_center)["pointer"]) == ["status"]
  end
end
