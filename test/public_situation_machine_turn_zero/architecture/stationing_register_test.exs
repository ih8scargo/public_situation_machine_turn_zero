defmodule PublicSituationMachineTurnZero.Architecture.StationingRegisterTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.StationingRegister

  test "all filed endpoints carry their actual A/B positions and distinct phases" do
    register = StationingRegister.read()
    assert register.intervals == 32
    assert register.endpoints == 33
    assert register.closure_gap < 1.0e-12

    for chart <- ["A", "B"] do
      points = register.charts[chart]
      assert Enum.map(points, & &1.index) == Enum.to_list(0..32)
      assert hd(points).phase == :origin
      assert List.last(points).phase == :return_endpoint
      assert hd(points).id != List.last(points).id
      assert Enum.all?(points, &(&1.inverse_residual < 1.0e-12))
      assert Enum.at(points, 20).degrees == 225.0
      assert Enum.at(points, 24).degrees == 270.0
      assert Enum.at(points, 26).scissors == 26
      assert Enum.at(points, 26).quarter == 30
      assert Enum.at(points, 30).quarter == 26
      assert Enum.at(points, 28).quarter == 28
      assert Enum.at(points, 13).quarter == nil
    end

    assert length(register.tail.approach) == 2
    assert length(register.tail.exit) == 3
    assert register.tail.mounted == nil
  end

  test "the documentary inverse is not a native occurrence or a receipt" do
    register = StationingRegister.read()
    assert Enum.map(register.documentary, & &1.index) == Enum.to_list(24..32)
    gobbs = Enum.find(register.documentary, &(&1.role == "Gobbs FROM HERE"))
    assert gobbs.id == "correspondencing:engineering/station/28"
    assert gobbs.reciprocal == gobbs.id
    assert gobbs.id != Enum.at(register.charts["A"], 28).id
    assert register.relations.cage.cells == 512
    assert register.relations.cage.address_to_ring == :unknown
    assert length(register.relations.computatorium.rail) == 10
    assert length(register.relations.cards) == 10
    assert register.relations.fifth.available == "0.01"
    assert register.relations.rolling.permission == :held
    assert register.effect == :none
  end
end
