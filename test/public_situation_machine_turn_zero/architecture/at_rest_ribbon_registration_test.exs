defmodule PublicSituationMachineTurnZero.Architecture.AtRestRibbonRegistrationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRibbonRegistration,
    CardRelationings,
    HeadTailRegistration,
    HelicalNext
  }

  test "preserves the ordered bend and distinguishes the two signed view returns" do
    for chart <- ~w(A B) do
      read = registration(chart)
      passage = read.passage
      assert passage.forward == sign([[1, 1, 1], [2, 1, 1], [2, 2, 1]], chart)
      assert passage.reciprocal == Enum.reverse(passage.forward)
      assert passage.bend.ordered == passage.forward
      assert passage.bend.degrees == 90.0
      assert passage.out_reading.return == passage.forward
      assert passage.out_reading.effect == :none
      assert length(passage.forward) == 3
      assert passage.scope.road == "own-road"
      assert passage.scope.offering_road == "offered-road"
      assert passage.pin.original == nil
      assert passage.pin.next_pin == nil
      assert passage.receiving_face.actual == nil
      assert passage.receiving_face.source =~ "FREE FOOT RESTINGING THING"
      assert passage.label =~ "RE-STRINGING"

      assert read.diagonal.a.name == :a
      assert read.diagonal.a.reciprocal == Enum.reverse(read.diagonal.a.forward)
      refute read.diagonal.a.reciprocal == read.diagonal.b.forward
    end

    assert is_nil(HeadTailRegistration.ordered_terminal_bend([[0, 0, 0], [0, 0, 0]]))
  end

  test "qualifies only the prepared floor, civic face and independent projectioning source" do
    a = registration("A")
    b = registration("B")
    assert a.floor.appointment.plan == [8, 8]
    assert a.floor.appointment.each_half == [8, 4]
    assert a.floor.cubical_comparison == %{cubical: 6, contiguous_square: 4, footing: 3}

    assert a.floor.lattice == %{
             cells: 512,
             directed_faces: 3072,
             paired_interfaces: 1344,
             exterior_faces: 384
           }

    assert a.floor.own_groundward == %{address: "local-four"}
    assert a.floor.seam.reciprocal == Enum.reverse(a.floor.seam.forward)
    assert b.floor.seam.forward == sign(a.floor.seam.forward, "B")
    assert hd(a.floor.seam.forward) == [0.5, 0, -2.5]
    assert hd(a.floor.alternate_partition.edge) == [4.5, 0, -6.5]
    assert length(b.floor.seam.bottom_layer_pairs) == 8

    assert Enum.all?(
             b.floor.seam.bottom_layer_pairs,
             &(&1.same_interface and &1.normal_residual < 1.0e-9)
           )

    assert b.floor.approach.signed_up == [0, 0, -1]
    assert b.floor.approach.material_effect == :none
    assert is_nil(b.floor.appointment.installed_seam)
    assert b.joint.cage.selected.opposite == b.joint.cage.reciprocal.id
    assert b.joint.cage.exterior.neighbor == nil
    assert b.joint.cage.center_residual < 1.0e-9
    refute b.joint.civic.eligible_as_eight_face
    assert b.joint.out_reading.after == nil
    assert b.joint.out_reading.return == [b.joint.civic.toe.point]
    assert a.crossing.id == b.crossing.id
    assert a.crossing.illumination == :dark
    assert a.crossing.receipt == nil
    assert b.crossing.corners == sign(a.crossing.corners, "B")
    assert b.helix.ordinals == Enum.to_list(0..16)
    assert Enum.map(b.helix.gallery_samples, & &1.sample) == Enum.to_list(96..0//-12)
    assert_in_delta b.helix.radius, 1.5, 1.0e-9
  end

  test "refuses a mismatched Road or TURN while retaining the registered Crossing" do
    for {road, turn} <- [{"another-road", 0}, {"own-road", 1}] do
      read = registration("B", road, turn)
      assert read.passage.forward == nil
      assert read.passage.original_point == nil
      assert read.crossing.illumination == :dark
      refute Enum.any?(read.datums, &(&1.id in ["zero-for-head", "one-for-tail"]))
    end
  end

  defp registration(chart, road \\ "own-road", turn \\ 0) do
    path = sign([[1, 1, 1], [2, 1, 1], [2, 2, 1]], chart)

    strings = %{
      road: "own-road",
      originating_turn: turn,
      term: "own-term",
      interim_head: %{point: hd(path), source: "own-head"},
      interim_interim_tail: %{point: List.last(path)}
    }

    traversaling = %{
      forward: %{"path" => path},
      road: road,
      interim_strings: strings,
      source: "filed-source",
      file: "own-file",
      pocket: "pocket",
      address: [0, 0],
      two: "saved-two",
      chart_inverse_residual: 0,
      terminal_arrival: nil
    }

    scope = %{road: "offered-road", file: "offered-file", term: "offered-term", turn: 0}
    stage = %{hairpin: %{traversaling: traversaling}}

    local_four = %{corners: sign([[1, 1, 1], [5, 1, 1], [5, 1, 5], [1, 1, 5]], chart)}
    source = HelicalNext.reference()
    signed = HelicalNext.regarding(source, chart)

    advance = %{
      helix: %{
        source: signed.source,
        step: signed.station_step,
        pitch: signed.next_pitch,
        radius: signed.radius,
        stations: signed.stations,
        terminal_binding: nil,
        inverse_residual: 0
      }
    }

    AtRestRibbonRegistration.read(
      chart,
      scope,
      stage,
      local_four,
      %{address: "local-four"},
      advance
    )
  end

  defp sign(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
