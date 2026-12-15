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
    assert Enum.map(a.prepared_step.order, & &1.id) == ["half-here", "half-across"]
    assert a.prepared_step.order == b.prepared_step.order
    assert a.prepared_step.points == [[3, 1, -3], [3, 1, -3.5], [3.5, 1, -3.5]]

    assert b.prepared_step.points ==
             Enum.map(a.prepared_step.points, &CardRelationings.point(&1, "B"))

    assert_in_delta a.prepared_step.developed, 1, 1.0e-12
    assert_in_delta b.prepared_step.developed, 1, 1.0e-12
    assert_in_delta b.prepared_step.chord, :math.sqrt(0.5), 1.0e-12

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

    road_tail = %{"from" => [3, 1, -2], "point" => [3, 1, -1]}

    prepared = %{
      draft_revision: "accepted",
      documented_source: source,
      groundward: GroundwardUpstanding.preparation(state, plan),
      plane: plan["plane"],
      tail: %{"charts" => %{"A" => road_tail}},
      reservation: %{"interval" => [0, 1]},
      pocket: plan["pocket"],
      address: plan["address"],
      preceding: plan["from"]
    }

    restep = %{prepared: prepared, acquired: nil}
    a = GroundwardUpstanding.weaving(state, restep, "A")
    b = GroundwardUpstanding.weaving(state, restep, "B")

    assert a.accepted["entries"] ==
             Enum.map(marks.("ROOM HERE"), &Map.take(&1, ~w(identity address)))

    assert a.accepted == b.accepted
    assert a.loom.receiver.corners == plan["plane"]["corners"]

    assert b.loom.receiver.corners ==
             Enum.map(a.loom.receiver.corners, &CardRelationings.point(&1, "B"))

    assert a.loom.road == prepared.reservation
    assert a.loom.road_tail == road_tail
    assert a.loom.receiving_comparison.within_segment
    assert a.loom.receiving_comparison.incidence.point == road_tail["point"]
    assert a.loom.receiving_comparison.incidence.uv == [0.5, 0.5]
    assert a.loom.receiving_comparison.incidence.parameter == 1
    short = put_in(restep, [:prepared, :tail, "charts", "A", "point"], [3, 1, -1.5])
    rejected = GroundwardUpstanding.weaving(state, short, "A").loom.receiving_comparison
    assert rejected.incidence.parameter == 2
    refute rejected.within_segment
    assert a.loom.pointer.status =~ "/02 count-dependent"
    assert a.loom.pointer.chart_source == nil
    assert a.loom.pointer.reserved_extent == nil
    assert a.loom.pointer.fitted_segment_pinning == nil

    earlier = put_in(restep, [:prepared, :draft_revision], "earlier")
    assert GroundwardUpstanding.weaving(state, earlier, "A").loom == nil

    foreign =
      put_in(restep, [:prepared, :documented_source, "descriptor", "revision"], "other-file")

    assert GroundwardUpstanding.weaving(state, foreign, "A").loom == nil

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
