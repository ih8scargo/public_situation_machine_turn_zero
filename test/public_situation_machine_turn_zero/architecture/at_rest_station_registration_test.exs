defmodule PublicSituationMachineTurnZero.Architecture.AtRestStationRegistrationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestStationRegistration, CardRelationings}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, sub: 2]

  test "the three native ring regions retain their ordered station, edge and original face addresses" do
    a = AtRestStationRegistration.ring("A")
    b = AtRestStationRegistration.ring("B")
    assert a.revision == b.revision
    assert a.regions == b.regions
    assert Enum.map(a.regions, & &1.stations) == [[20, 24], [24, 28], [28, 32]]
    assert a.interval_degrees == 11.25
    assert Enum.map(a.stations, & &1.address) == Enum.map(20..32, &["cb:yt-pipe", &1])
    assert Enum.all?(a.stations, fn %{point: [_, y, _]} -> y == 3.6 end)
    assert length(a.edges) == 12
    assert length(Enum.uniq_by(a.faces, & &1.address)) == 96
    assert hd(a.faces).address == "cb:yt-pipe/outer/20-21/0-1"
    assert List.last(a.faces).address == "cb:yt-pipe/outer/31-32/7-0"

    for {from, toward} <- Enum.zip(a.faces, b.faces) do
      assert from.address == toward.address
      assert from.stations == toward.stations
      assert from.corners != from.source_order
      assert Enum.map(from.corners, &CardRelationings.point(&1, "B")) == toward.corners
      assert Enum.map(from.source_order, &CardRelationings.point(&1, "B")) == toward.source_order
      assert toward.inverse_residual < 1.0e-9
    end

    assert is_nil(a.physical_join)
    assert is_nil(b.physical_join)
  end

  test "ordered authenticated-sheet shape refuses a crossed, degenerate or outside face" do
    [a, b, c, d] = corners = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]

    assert %{center: [1, 1, 0], address: "screen", corners: ^corners} =
             AtRestStationRegistration.finite_face("screen", [1, 1, 0], corners, "A")

    for rejected <- [[a, c, b, d], [a, b, b, d], [a, b, [2, 2, 0.01], d]] do
      refute AtRestStationRegistration.finite_face("screen", [1, 1, 0], rejected, "A")
    end

    refute AtRestStationRegistration.finite_face("screen", [3, 1, 0], corners, "A")
    refute AtRestStationRegistration.finite_face("screen", [1, 1, 0.01], corners, "A")
    assert is_nil(AtRestStationRegistration.read(%{}, %{}, %{}, %{}))
  end

  test "read-only offsets preserve exact ancestry, signed inverse and no material effect" do
    native = [2, 3, -4]
    scope = %{turn: 0, term: "this-TERM", screen: "own-screen"}
    chart = "B"
    before = CardRelationings.point(native, chart)
    after_read = CardRelationings.point(add(native, [0, 1, 0]), chart)
    frame = AtRestStationRegistration.chart_frame(chart)

    pose = fn columns, point ->
      columns
      |> Enum.zip_with(point, fn column, n -> Enum.map(column, &(&1 * n)) end)
      |> Enum.reduce([0, 0, 0], &add/2)
    end

    implied = add(pose.(frame.linear_columns, native), frame.translation)
    restored = add(pose.(frame.inverse_linear_columns, implied), frame.inverse_translation)
    assert norm(sub(implied, before)) < 1.0e-9
    assert norm(sub(restored, native)) < 1.0e-9

    read = AtRestStationRegistration.out_read(scope, chart, :prepared, [before], [after_read])
    assert read.scope == scope
    assert read.before == read.return
    assert read.status == :read_only and read.effect == :none
    assert [offset] = read.offsets
    assert norm(sub(offset.vector, [0, 0, -1])) < 1.0e-9
    assert dot(offset.vector, offset.reciprocal) == -1
    assert offset.inverse_residual < 1.0e-9
  end

  test "even an exact point and ordered face cannot supply another owner's Seat" do
    point = [1, 1, 0]
    corners = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]

    stage = %{
      chart: "A",
      registration: "this-hailing",
      center: %{screen: "exact-screen", point: point, corners: corners},
      receiving_here: %{holding: "personal"},
      turn: 0,
      path: %{
        term: "authorized-term",
        file: "authorized-file",
        road: "authorized-road",
        selected_section: %{authored_extent: [3, 10]}
      },
      oag_station: %{stationing: nil}
    }

    relation = %{
      chart: "A",
      there: %{receiver: "exact-screen", point: point, ordered_receiver: corners},
      receiving: %{holding: "personal", turn: 0, occurrence: "this-only"}
    }

    advances = %{regarding: nil, stages: [], retained_tail: nil}

    assert %{status: :held, first_missing: "authenticated_seat"} =
             AtRestStationRegistration.read(stage, relation, advances, %{})

    swapped = put_in(relation.there.ordered_receiver, Enum.reverse(corners))
    assert is_nil(AtRestStationRegistration.read(stage, swapped, advances, %{}))

    assert is_nil(
             AtRestStationRegistration.read(stage, put_in(relation.chart, "B"), advances, %{})
           )
  end
end
