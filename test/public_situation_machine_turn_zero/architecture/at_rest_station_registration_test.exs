defmodule PublicSituationMachineTurnZero.Architecture.AtRestStationRegistrationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestClosure,
    AtRestPipeFaces,
    AtRestStationRegistration,
    CardRelationings
  }

  test "the named SEVENTH offices distinguish unelected, ZERO, one eighth and ONE on the same Road" do
    for {fraction, office, used, remaining} <- [
          {nil, :available_unelected, nil, 0.39},
          {0, :constitutioning_human_regarding, 0.0, 0.39},
          {0.125, :toward_little_rounding_footing_scooping, 0.04875, 0.34125},
          {1, :prepared_through_station_27, 0.39, 0.0}
        ] do
      read = AnchoredProjectioning.variance_reference(3.02, 2.63, fraction)
      assert read.office == office and read.effect == :none
      assert read.arithmetic["humanFraction"] == fraction
      assert_in_delta read.arithmetic["remaining"], remaining, 1.0e-12

      if used do
        assert_in_delta read.arithmetic["particular"], used, 1.0e-12
      else
        assert is_nil(read.arithmetic["particular"])
      end

      assert read.arithmetic["reciprocalResidual"] < 1.0e-12
    end
  end

  alias PublicSituationMachineTurnZero.Floatationing.{CageRegarding, Diorama}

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

    assert %{
             status: :held,
             known_center: %{
               point: ^point,
               disposition: %{knowledge: :known, registration: :registered}
             },
             first_missing: "authenticated_seat"
           } =
             AtRestStationRegistration.read(stage, relation, advances, %{})

    swapped = put_in(relation.there.ordered_receiver, Enum.reverse(corners))
    assert is_nil(AtRestStationRegistration.read(stage, swapped, advances, %{}))

    assert is_nil(
             AtRestStationRegistration.read(stage, put_in(relation.chart, "B"), advances, %{})
           )
  end

  test "emitted pipe boundary faces use native occurrences and internal interfaces remain known" do
    a = AtRestStationRegistration.ring("A")
    b = AtRestStationRegistration.ring("B")
    scope = %{reference: "current-signed-stage"}
    reg_a = %{ring: a, chart: "A", scope: scope}
    reg_b = %{ring: b, chart: "B", scope: scope}

    assert a.cell_face_census == %{
             revision: a.revision,
             native_cells: 96,
             directed_occurrences: 576,
             emitted_boundary_occurrences: 200,
             native_internal_occurrences: 376,
             carried_outer_addresses: 96,
             added_ordinary_boundary_addresses: 104
           }

    for id <- a.additional_face_addresses do
      assert %{boundary: true, outer_id: nil} = AtRestPipeFaces.occurrence(id)
      assert {native, ^id, a_face} = AtRestStationRegistration.datum(reg_a, id)
      assert {^native, ^id, b_face} = AtRestStationRegistration.datum(reg_b, id)
      expected = Enum.map(a_face.ordered_corners, &CardRelationings.point(&1, "B"))
      assert expected == b_face.ordered_corners
      assert length(b_face.ordered_edge_extents) == 4
    end

    outer = hd(a.faces)
    occurrence = AtRestPipeFaces.occurrence(outer.address)
    assert occurrence.outer_id == outer.address

    assert {_, _, %{native_occurrence: id}} =
             AtRestStationRegistration.datum(reg_a, outer.address)

    assert id == occurrence.id

    internal = "cb:yt-pipe/cell/24/0/face/0"
    assert %{boundary: false} = AtRestPipeFaces.occurrence(internal)
    assert is_nil(AtRestStationRegistration.datum(reg_a, internal))

    assert %{knowledge: :known, registration: :native_only, consequence: :ineligible} =
             AtRestStationRegistration.datum_disposition(reg_a, internal)

    assert %{knowledge: :unknown, registration: :unbound, consequence: :refused} =
             AtRestStationRegistration.datum_disposition(reg_a, "other/24")
  end

  test "cage interface reads carry basis changes or the exact known exterior Return" do
    reference = CageRegarding.reference(Diorama.build())

    params = %{
      "census" => reference.summary["sourceDigest"],
      "chart" => "B",
      "address" => "EIGHT/3/3/3",
      "face" => "EIGHT/3/3/3/face/Y/1",
      "direction" => "reciprocal"
    }

    assert %{status: :ok, out_reading: read} = CageRegarding.read_with_return(params, reference)
    assert read.before == read.after and read.return == read.before
    assert read.scope.before_basis != read.scope.after_basis
    assert read.effect == :none

    exterior = %{params | "address" => "EIGHT/0/0/0", "face" => "EIGHT/0/0/0/face/X/-1"}

    assert %{status: :boundary, out_reading: held} =
             CageRegarding.read_with_return(exterior, reference)

    assert held.after == nil and held.return == held.before
    assert held.disposition.knowledge == :known and held.disposition.consequence == :held
  end

  test "native Footing shifts and prepared RE-CLASP retain before and unchanged refusal Return" do
    prior = %{
      side: "B",
      native: Enum.map(0..4, &%{point: [&1, 0, 0]}),
      relations: [0, 2, 4],
      hold: "from",
      reclasp: false,
      selected: nil,
      half: 0,
      facet_direction: nil,
      body_regard: false,
      held: %{turn: 0, revision: "own-term", file: "own-file"}
    }

    change = %{"action" => "shift", "relation" => "through", "delta" => 1}
    moved = AtRestClosure.operate(prior, change)
    read = AtRestClosure.operation_read(prior, moved, "shift")
    assert Enum.map(read.offsets, & &1.extent) == [0.0, 1.0, 0.0]
    assert read.before == read.return and read.effect == :none
    assert read.scope.after_stations == [0, 3, 4]

    {:ok, shifted} = moved
    {:ok, clasped} = prepared = AtRestClosure.operate(shifted, %{"action" => "reclasp"})
    rec = AtRestClosure.operation_read(shifted, prepared, "reclasp")
    assert rec.scope.settings_after.reclasp
    assert rec.after == rec.before and rec.effect == :none

    denied = AtRestClosure.operate(clasped, change)
    refused = AtRestClosure.operation_read(clasped, denied, "shift")

    assert refused.status == :refused and refused.after == nil and
             refused.return == refused.before

    assert refused.disposition.knowledge == :known and refused.disposition.consequence == :held
    assert refused.settings_return.reclasp
  end
end
