Code.require_file("camera.exs", __DIR__)

defmodule Bill139.ReadTest do
  use ExUnit.Case, async: true
  alias Bill139.Camera

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestScene,
    HeldPurchase,
    HelicalNext,
    ReciprocalBearings,
    TheatreStanding,
    SameMaterialSource,
    ResponsiveApproach,
    CardRelationings,
    ProjectioningManifold
  }

  setup_all do
    %{w: Camera.read()}
  end

  test "no straight passage at FOUR, no purchase from a projection", %{w: w} do
    {stage, first, next, second, _} = Camera.pair()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    h = HelicalNext.reference()
    before = AtRestRestep.read(stage, "test", nil)
    assert is_map(before.prepared) and is_nil(before.acquired)

    for side <- ~w(A B) do
      read = fn c ->
        ReciprocalBearings.attach(%{chart: side}, %{"line" => "actual"}, sources, h, c).bearings
      end

      f = read.(stage).four
      assert f.xt_depth < 0 and Enum.max(f.wall_depths) < 0
      refute f.straight.inside || f.actual.wall.inside || f.pretend.wall.inside
      assert f.structural.inside and f.structural.parameter > 1
      assert f.finished.inside and f.finished.parameter > 1

      assert Enum.map(f.rims, fn rim -> Enum.count(rim, &(&1.inside and &1.parameter > 0)) end) ==
               [8, 33, 6, 33]

      assert f == read.(second).four
      refute TheatreStanding.current_turn(stage) || SameMaterialSource.read(stage)
      staged = HeldPurchase.current(stage, side, before, true)
      refute Map.has_key?(staged, :seventh)
      assert staged.state == if(side == "A", do: "prospective", else: "unavailable")

      current = fn cards ->
        HeldPurchase.current(cards, side, AtRestRestep.read(cards, "test", nil), true)
      end

      prior = current.(first)
      assert prior.turn == 1 and prior.seventh == current.(next).seventh
      assert current.(second).turn == 2
      refute prior.seventh == current.(second).seventh

      assert HeldPurchase.current(second, side, AtRestRestep.read(first, "test", nil), true).state ==
               "unavailable"

      fake =
        update_in(
          first,
          ["traversaling_purchase", "turns", Access.at(-1), "deformation", "carried"],
          &Enum.reverse/1
        )

      assert HeldPurchase.current(fake, side, AtRestRestep.read(first, "test", nil), true).state ==
               "unavailable"
    end

    assert w.atlas["a"].turn == 1 and w.atlas["b"].turn == 0
  end

  test "NINTH through the actual signed VII to the Screen is a conditional finite subset", %{w: w} do
    for r <- w.synthetic do
      a = r.views["A"]
      b = r.views["B"]
      assert_in_delta a.through.area, b.through.area, 1.0e-9
      assert a.through.area > 0 and a.through.area < 1

      for v <- [a, b] do
        assert v.through.transit.inside and v.through.endpoint.inside
        assert v.through.transit.parameter > 0 and v.through.transit.parameter < 1
        assert_in_delta v.through.endpoint.parameter, 1, 1.0e-9
        assert_in_delta v.to_terminal.parameter, 1, 1.0e-9
        assert v.through.inverse < 1.0e-9
        refute v.rail_seventh.inside || v.rail_screen || v.to_zero.inside
        refute v.section.supported_pivot
        refute Camera.finite(v.ninth, v.screen, v.screen)
      end

      assert CardRelationings.point(a.ninth, "B") == b.ninth
    end

    [a, z] = w.synthetic

    assert z.views["A"].pin == a.views["A"].tail and
             z.views["A"].purchase_from == z.views["A"].pin

    assert z.views["A"].here == a.views["A"].here and a.road == z.road
  end

  test "ordered bearings are conditional and leave selection distinct", %{w: w} do
    assert length(w.tuple) == 7 and length(w.rooms) == 8
    assert Enum.count(w.rooms, & &1.earlier) == 1

    for r <- w.rooms do
      assert r.aligned.lock == r.unturned.lock and r.arrival.yaw == 0
      assert r.return.yaw == r.aligned.yaw
      assert r.conditional.inside and not r.retained_eye.inside
      assert_in_delta r.conditional.parameter, 4.6, 1.0e-9

      reversed =
        ProjectioningManifold.incidence(Enum.reverse(r.face), w.eye, r.aligned.basis.reading)

      assert_in_delta reversed.signed, -r.conditional.signed, 1.0e-9
      assert reversed.inside

      assert_raise MatchError, fn ->
        d = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == r.id))
        Camera.room(Map.put(d, "points", Enum.reverse(r.face)), w.eye)
      end
    end

    for {_, chart} <- w.charts do
      assert Enum.map(Enum.filter(chart.scans, & &1.available), & &1.station) == [5]
      assert chart.zero.paired_extent.max_rate_residual < 1.0e-9
      refute chart.bearings.gauge_station_binding || chart.bearings.receiving_rail
    end
  end

  test "two material receipts, one geometric range, no stock debit inferred", %{w: w} do
    assert Enum.map(w.synthetic, & &1.extent) == [24, 27]

    for r <- w.synthetic do
      assert r.same_term and r.same_road and r.ordered == r.extent
      assert r.stringing["extent"] == 1.5 and r.chain["terminal"] == r.views["A"].tail
      refute r.stringing["physicalIssue"] || r.chain["physicalSecuring"] || r.fitted

      for g <- r.gauge do
        assert_in_delta g["available"], 0.27351188569, 1.0e-9
        assert_in_delta g["particular"]["particular"], g["entered"], 1.0e-9
        assert g["particular"]["reciprocalResidual"] < 1.0e-9
      end
    end

    assert Jason.decode!(Jason.encode!(w)) ==
             Jason.decode!(File.read!(Path.join(__DIR__, "native.json")))
  end
end
