defmodule PublicSituationMachineTurnZero.Architecture.AtRestYtPinningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestYtPinning, CardRelationings}

  test "common address, separate center steps and EARLINE returns use integer thousandths" do
    ledger = AtRestYtPinning.ledger()
    assert ledger.bounds == [[1225, 1265], [1240, 1280], [1255, 1295]]
    assert ledger.common == [1255, 1265]
    assert ledger.flanks == [[1240, 1255], [1265, 1280]]
    assert ledger.halves == [[1255, 1260], [1260, 1265]]
    assert ledger.reverse == [1275, 1260, 1245, 1230]
    assert ledger.collar_common == [1270, 1280]
    assert ledger.world_conversion == nil

    for address <- [1170, 1190, 1230, 1240, 1245, 1255, 1260, 1265, 1275, 1280, 1320, 1247, 1273] do
      assert {:ok, here} = AtRestYtPinning.travel(address, "here")
      assert {:ok, across} = AtRestYtPinning.travel(address, "across")
      assert here.from_terminal + here.from_upper == 150
      assert here.signed_from_u13 == -across.signed_from_u13
    end

    assert {:ok, %{from_terminal: 90, from_upper: 60}} = AtRestYtPinning.travel(1260, "here")
    assert {:error, _} = AtRestYtPinning.travel(1169, "here")
    assert {:error, _} = AtRestYtPinning.travel(1321, "across")
    assert {:error, _} = AtRestYtPinning.travel(1260, "foreign")
  end

  test "Ingram's held point survives all four windows and lowering fails to cure the left miss" do
    controls = [
      {0, 0.056353562340967, 0.011353562340967},
      {12, 0.01585, 0.06085},
      {24, -0.03881, 0.00619},
      {36, -0.08176, -0.04715}
    ]

    points =
      for {angle, held, lowered} <- controls do
        a = AtRestYtPinning.bellows(angle, "A")
        b = AtRestYtPinning.bellows(angle, "B")
        assert_in_delta a.held.margin, held, 1.0e-5
        assert_in_delta a.lowered.margin, lowered, 1.0e-5
        assert b.held.point == CardRelationings.point(a.held.point, "B")
        assert b.held.misses == a.held.misses
        assert b.calibrated_rim == nil and b.fold_passage == nil
        a.held.point
      end

    assert length(Enum.uniq(points)) == 1
    [_, y, _] = hd(points)
    assert_in_delta y, 2.39615, 1.0e-9

    assert %{held: %{misses: ["left", "high"]}, lowered: %{misses: ["left", "high"]}} =
             AtRestYtPinning.bellows(36, "A")

    assert %{native_depths: [%{finite: false}, %{finite: false}]} =
             AtRestYtPinning.bellows(0, "A")

    assert AtRestYtPinning.bellows(18, "A") == nil
  end

  alias PublicSituationMachineTurnZero.Architecture.{AtRestHeadTrial, AtRestGalleryNav}

  test "signed HEAD retains independent origins, rearward UP, inverse and finite controls" do
    for chart <- ~w(A B) do
      h = AtRestHeadTrial.read(chart)
      assert is_nil(h.registration)

      for {signed, a} <- [
            {h.head, [3, 1.75, -3.12]},
            {h.eye, [3, 1.63, -3]},
            {h.archived, [3, 1.6, -3.045]},
            {Enum.zip_with(h.head, h.back, &+/2), [3, 1.63, -3]}
          ] do
        Enum.zip(CardRelationings.native_point(signed, chart), a)
        |> Enum.each(fn {x, y} -> assert_in_delta x, y, 1.0e-9 end)
      end

      for {r, y, angle} <- Enum.zip([h.rays, [1.63, 1.75], [21.1532, 17.1218]]) do
        assert r.up.status == "backward"
        assert r.up.t == -y
        assert r.down.t == y
        assert r.parallel.status == "parallel"
        assert r.projection.point != r.down.point

        assert_in_delta List.last(CardRelationings.native_point(r.down.point, chart)),
                        -1.37,
                        1.0e-9

        assert r.glass.first < r.glass.last and r.glass.last < r.monitor.first
        assert_in_delta r.center_elevation, angle, 0.0001
      end
    end

    assert AtRestHeadTrial.ground([3, 1, 0], [0, -1, 1], "A").status == "outside HERE"
  end

  test "both knees distinguish Pan contact, HERE, body interception and outside" do
    h = AtRestHeadTrial.read("A")
    [_, below, low, mid, high, above, _] = h.samples
    assert_in_delta h.width, 0.126846458, 1.0e-9

    for i <- 0..1 do
      assert Enum.at(below.knees, i).stock["cb:seat"]
      pan = Enum.at(low.knees, i).stock["cb:seat"]
      assert_in_delta pan.first, pan.last, 1.0e-9
      k = Enum.at(mid.knees, i)
      assert k.stock == %{}
      assert_in_delta k.here.t, 0.061013636, 1.0e-9
      assert_in_delta k.here.t + k.here.back, 1, 1.0e-9
      assert_in_delta hd(k.body).t, 0.923196935, 2.0e-9
      assert_in_delta Enum.at(high.knees, i).here.t, 0, 1.0e-9
      refute Enum.at(above.knees, i).here
    end
  end

  test "visits preserve repeated vertices without assigning authored marks" do
    for chart <- ~w(A B) do
      path = [[3, 1, -3], [3, 1, -3.5], [3, 1, -3]]
      road = AtRestGalleryNav.road_visits(path, chart, "control")
      assert Enum.map(Enum.reverse(road.visits), & &1.visit) == [3, 2, 1]
      assert hd(road.visits).point == List.last(road.visits).point
      assert Enum.all?(road.visits, &(&1.inverse_error < 1.0e-9))
      assert is_nil(road.positions)
    end
  end
end
