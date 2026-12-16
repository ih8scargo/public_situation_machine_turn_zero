defmodule CR101Test do
  use ExUnit.Case, async: true
  alias PublicSituationMachineTurnZero.Architecture.{AtRestStorybooking, DirectedSleeve}

  test "edge proximity does not put the plane on the directed segment" do
    plane = [[0, 0, 2], [1, 0, 2], [1, 1, 2], [0, 1, 2]]

    for {z, position} <- [{1, "beyond"}, {2, "boundary"}, {4, "boundary"}] do
      r = DirectedSleeve.trace([-1.0e-10, 0.5, 0], [-1.0e-10, 0.5, z], plane, "A")
      assert r.near_edge and r.position == position
      assert r.hit.parameter == 2 / z
      refute r.hit.inside
    end
  end

  test "a retained election never overwrites the carried section. A fresh aperture must agree" do
    t = %{
      "succession" => %{"office" => "retained-tunnel"},
      "deformation" => %{"fraction" => 0},
      "regarding" => %{"interpolation" => 0},
      "reciprocalSuccession" => %{"interpolation" => %{"fraction" => 0.75}}
    }

    assert %{prepared: 0.75, carried: 0} = AtRestStorybooking.phase(t)
    refute AtRestStorybooking.phase(put_in(t, ["succession", "office"], "new-aperture"))
    refute AtRestStorybooking.phase(put_in(t, ["deformation", "fraction"], 0.25))
    refute DirectedSleeve.read(t, "A", nil, nil, nil)
  end
end
