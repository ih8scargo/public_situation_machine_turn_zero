defmodule PublicSituationMachineTurnZero.CR137Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CardMotor,
    CardRelationings,
    EncompassingCards,
    HelicalNext,
    ReciprocalBearings
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, add: 2]

  @selection %{
    "line" => "actual",
    "from" => "computatorium/0/0",
    "table" => "table",
    "via" => "projectioning-crossing",
    "toward" => "RE-STEP-Wall-FOUR"
  }
  setup_all do
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    helix = HelicalNext.reference()

    [a, b] =
      for chart <- ~w(A B) do
        ReciprocalBearings.attach(%{chart: chart}, @selection, things, helix, %{}).bearings
      end

    %{a: a, b: b, things: things}
  end

  test "two distinct directed bearings, same length on reversal and chart inverse", %{a: a, b: b} do
    assert_in_delta a.actual.extent, 10.295435881982, 1.0e-10
    assert_in_delta a.actual.elevation, 10.974705819, 1.0e-9
    assert_in_delta a.actual.azimuth, 2.154666499, 1.0e-9
    assert a.pretend.from == [0.5, 0, -6.5]
    assert a.pretend.world == [0, 8, 8]
    assert b.pretend.vector == [0, 8, -8]
    assert a.pretend.elevation == 45 and a.pretend.azimuth == 90

    for k <- [:actual, :pretend] do
      r = ReciprocalBearings.measure(a[k].toward, a[k].from, "B")
      assert r.extent == a[k].extent and r.elevation == -a[k].elevation
      assert_in_delta abs(r.azimuth - a[k].azimuth), 180, 1.0e-9
      assert norm(add(r.vector, b[k].vector)) < 1.0e-9
      assert norm(sub(b[k].vector, sub(b[k].toward, b[k].from))) < 1.0e-9
    end

    for k <- [:here, :ground, :gallery, :rail, :hips],
        {p, q} <- Enum.zip(a[k], b[k]) do
      assert norm(sub(p, CardRelationings.native_point(q, "B"))) < 1.0e-9
    end
  end

  test "registered stock, independent source gauges and unmounted stations", %{a: d, b: b} do
    assert d.gallery |> Enum.at(144) == d.actual.from
    assert d.rail |> Enum.at(168) == d.actual.toward
    assert d.seat_xt == [3.35, 1.1, -3.35] and d.pan == [3.35, 1.04, -3.35]
    assert d.structural == [6, 3, -2] and d.finished == [6, 3.02, -2]

    assert Enum.map(d.table, fn ps -> Enum.uniq(Enum.map(ps, &Enum.at(&1, 1))) end) == [
             [3.02],
             [3.02],
             [2.98],
             [2.98]
           ]

    assert d.workshop == b.workshop

    for {g, r} <- [{d.workshop.six, 1.5}, {d.workshop.four, 1}] do
      assert length(g.points) == 25

      for {[x, y, z], i} <- Enum.with_index(g.points) do
        assert x == 15
        assert_in_delta y, r * :math.sin(i * :math.pi() / 48), 1.0e-9
        assert_in_delta z, r * :math.cos(i * :math.pi() / 48), 1.0e-9
      end
    end

    assert d.workshop.two["points"] == [[15, 0, -1.5], [15, 3, 0]]
    assert Enum.map(d.footings, & &1.station) == [12, 24]

    for f <- d.footings do
      refute f.acquired
      assert Enum.at(d.arc, f.station) == f.native.point
      refute Enum.at(d.gallery, f.station) == f.native.point
    end

    assert [
             d.receiving_rail,
             d.gauge_station_binding,
             d.workshop.interpolation_formula,
             d.workshop.source_to_cubical
           ] == [nil, nil, nil, nil]

    fixture =
      Path.expand(
        "../docs/engineering/hardening-appliance-hallway/gobbs-cr137/bearings.json",
        __DIR__
      )

    assert Jason.decode!(File.read!(fixture)) == Jason.decode!(Jason.encode!(d))
  end

  test "FOUR projects the actual rims, but no XT-to-Wall segment can cross FOUR", %{a: a, b: b} do
    for d <- [a, b] do
      f = d.four
      assert f.source == "RE-STEP-Wall-FOUR"
      assert f.inverse < 1.0e-9
      assert f.xt_depth < 0 and Enum.max(f.wall_depths) < -0.027
      assert f.finished.inside and f.structural.inside
      assert f.finished.parameter > 1
      assert Enum.map(f.rims, fn ps -> Enum.count(ps, & &1.inside) end) == [8, 33, 6, 33]
      refute f.straight.inside

      for line <- [f.actual, f.pretend] do
        refute line.crossing.inside
        refute line.wall.inside
      end
    end

    assert a.four.center == [3, 1.75, -2.0875]

    for {p, q} <- Enum.zip(List.flatten(a.four.rims), List.flatten(b.four.rims)) do
      assert_in_delta p.parameter, q.parameter, 1.0e-9
      assert p.inside == q.inside
      assert norm(sub(p.point, CardRelationings.native_point(q.point, "B"))) < 1.0e-9
    end
  end

  test "validate the office and occasion before returning a comparison", %{things: things} do
    current = %{
      revision: "build",
      geometry_revision: 1,
      scope: "local",
      owner_scope: "a",
      turn: 1,
      draft_digest: "same",
      generation: 3,
      receiver_revision: [1, 2]
    }

    request =
      Map.new(current, fn {k, v} -> {to_string(k), v} end)
      |> Map.merge(%{
        "ordinal" => 9,
        "source" => CardMotor.face(9, "A")["id"],
        "elected" => true,
        "mode" => "thing",
        "chart" => "A",
        "bearings" => @selection
      })

    read = fn p -> EncompassingCards.read(p, current, things) end
    assert {:ok, _} = read.(request)

    for wrong <- [
          %{"from" => "seat-upper-xt"},
          %{"from" => "seat-pan"},
          %{"table" => "projectioning-crossing"},
          %{"table" => "world-4"},
          %{"line" => "plan"},
          %{"via" => "projectioning-cross"},
          %{"toward" => "table"},
          %{"phase" => 0}
        ] do
      assert {:error, :wrong_bearing_source} =
               read.(Map.put(request, "bearings", Map.merge(@selection, wrong)))
    end

    assert {:error, :foreign_receiver} = read.(%{request | "scope" => "elsewhere"})
    assert {:error, :stale_receiver} = read.(%{request | "generation" => 2})
    assert {:error, :stale_receiver} = read.(%{request | "receiver_revision" => [1, 1]})
  end
end
