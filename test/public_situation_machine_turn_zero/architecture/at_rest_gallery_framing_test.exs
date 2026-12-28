defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryFramingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGalleryFile,
    AtRestGalleryFraming,
    AtRestGalleryNav,
    CardMotor,
    CardRelationings,
    CardThreshold
  }

  setup_all do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "inaugural_seat", %{"holding" => "own"})

    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))

    params = %{
      "holding" => "own",
      "occasion" => touch["occasion"],
      "chart" => "A",
      "view" => "current"
    }

    %{cards: cards, params: params}
  end

  test "all surveyed Doors retain distinct Pocketings and reciprocal native bearings", c do
    frames =
      for number <- 1..8 do
        door = "ROOMING/0#{number}"
        assert {:ok, a} = read(c, door)
        assert {:ok, b} = read(c, door, %{"chart" => "B"})
        assert a.door == door
        assert a.first.id != a.second.id
        assert a.first.source != a.second.source
        assert a.relation.enclosed
        assert b.second.center == CardRelationings.point(a.second.center, "B")
        assert b.first.footprint.point == CardRelationings.point(a.first.footprint.point, "B")
        assert_in_delta a.diagonal.leg, 1 / :math.sqrt(2), 1.0e-9
        assert_in_delta a.midpoint.remaining_here, 0.000011270560, 1.0e-12
        assert_in_delta a.midpoint.remaining_total, 0.000022541120, 1.0e-12
        assert a.pivot_inverse < 1.0e-9
        assert a.material == nil
        a
      end

    assert length(Enum.uniq_by(frames, & &1.bearing)) == 8
    assert length(Enum.uniq_by(frames, & &1.first.center)) == 8
    assert length(Enum.uniq_by(frames, & &1.fixed_stanchion)) == 1
  end

  test "edits preserve the other Pocketing and closing and opening are independent", c do
    door = "ROOMING/06"
    assert {:ok, original} = read(c, door)

    draft =
      original.draft
      |> put_in(["second", "across"], 0.07)
      |> put_in(["second", "foot"], 1.77)
      |> Map.merge(%{"arrangement" => "alongside", "rule" => "first"})

    assert {:ok, a} = read(c, door, %{"draft" => draft})
    assert a.first == original.first
    assert a.second.center != original.second.center
    refute a.relation.enclosed
    assert a.closure.order == "TWO first"
    assert a.closure.ready
    assert a.closure.actual_closure == nil
    assert a.closure.displayed
    changed = Map.put(draft, "opening", 1.74)
    assert {:ok, b} = read(c, door, %{"draft" => changed, "view" => "succeeding"})
    assert b.closure == a.closure
    assert b.opening.gap < 0
    assert b.opening.inverse == -b.opening.gap
    assert b.opening.parents == [a.first.id, a.second.id]
    assert b.first == a.first and b.second == a.second
    assert b.mark == a.mark and b.fixed_stanchion == a.fixed_stanchion
    assert {:ok, returned} = read(c, door, %{"draft" => changed})
    assert returned.render.outlines == a.render.outlines
  end

  test "closure order and boundary trials retain unfitted Footings", c do
    door = "ROOMING/03"
    assert {:ok, a} = read(c, door)
    refute a.closure.ready

    for {one, two, order, ready} <- [
          {1.75, 1.7, "ONE first", false},
          {1.7, 1.76, "TWO first", false},
          {1.75, 1.75, "TOGETHER", true},
          {1.77, 1.77, "TOGETHER", true}
        ] do
      draft = a.draft |> put_in(["first", "foot"], one) |> put_in(["second", "foot"], two)
      assert {:ok, result} = read(c, door, %{"draft" => draft})
      assert result.closure.order == order
      assert result.closure.ready == ready
      assert result.first.footprint.actual == nil
    end

    assert {:error, _} = read(c, door, %{"holding" => "foreign"})
    assert {:error, _} = read(c, door, %{"occasion" => -1})
    assert {:error, _} = read(c, door, %{"draft" => put_in(a.draft, ["second", "depth"], 3)})
  end

  test "the particular signed File address rejects a reversed face and an outside ray", c do
    door = "ROOMING/01"
    gallery = CardThreshold.gallery_rotation(door)
    assert {:ok, frame} = read(c, door)
    source = %{revision: "synthetic", folder: "authorized"}
    [a, b, cc, d] = gallery.own_aperture.charts["A"].four
    origin = gallery.own_aperture.charts["A"].origin
    basis = gallery.own_aperture.charts["A"].basis
    point = CardThreshold.resolve([0.1, 0.15, 0.03], origin, basis)
    placed = put_in(frame.first.center, point)
    receipt = AtRestGalleryFile.placement(placed, gallery, source)
    assert receipt.source == source
    assert receipt.incidence.result == "HIT"
    assert receipt.incidence.edge_margin > 0
    assert_in_delta abs(Enum.at(receipt.address, 2)), 0.03, 1.0e-9
    assert receipt.fitted == nil and receipt.first_pinning == nil
    assert receipt.residual < 1.0e-9

    reversed = put_in(gallery.own_aperture.charts["A"].four, [a, d, cc, b])
    assert AtRestGalleryFile.placement(placed, reversed, source).incidence.result == "MISS"
    outside = put_in(frame.first.center, CardThreshold.resolve([3, 0, 0], origin, basis))
    assert AtRestGalleryFile.placement(outside, gallery, source).incidence.result == "MISS"

    assert {:ok, b_frame} = read(c, door, %{"chart" => "B"})
    b_placed = put_in(b_frame.first.center, CardRelationings.point(point, "B"))
    b_receipt = AtRestGalleryFile.placement(b_placed, gallery, source)
    assert b_receipt.source == receipt.source
    assert b_receipt.incidence.result == receipt.incidence.result
    assert b_receipt.chart_inverse_residual < 1.0e-9
    assert b_receipt.square.normalized_flat.i == CardRelationings.point(origin, "B")
  end

  test "ceiling furnishes a translated finite Floor trial before either NAV-STEP", c do
    for chart <- ~w(A B) do
      assert {:ok, frame} = read(c, "ROOMING/01", %{"chart" => chart})
      draft = Map.put(frame.draft, "opening", 1.82)
      assert {:ok, placed} = read(c, "ROOMING/01", %{"chart" => chart, "draft" => draft})
      file = %{refusal: "exact File missing"}
      before = AtRestGalleryNav.read(c.cards, placed, file, "zero", 0)
      one = AtRestGalleryNav.read(c.cards, placed, file, "within", 0)
      two = AtRestGalleryNav.read(c.cards, placed, file, "along", 0)
      assert before.preceding == one.preceding and one.preceding == two.preceding
      assert before.floor == one.floor and one.floor == two.floor
      assert before.purchase == one.purchase and one.purchase == two.purchase
      assert_in_delta before.vertical_offset, 0.07, 1.0e-10
      assert before.inverse == Enum.map(before.offset, &(-&1))
      assert before.inverse_residual < 1.0e-9
      assert before.purchase.available == 1
      assert_in_delta before.purchase.chord, 1 / :math.sqrt(2), 1.0e-10
      assert two.carried_loop == nil and two.actual_debit == nil
      assert two.material_turn == 0
    end
  end

  defp read(c, door, options \\ %{}),
    do:
      AtRestGalleryFraming.read(
        c.cards,
        "own",
        CardThreshold.gallery_rotation(door),
        Map.merge(c.params, options)
      )
end
