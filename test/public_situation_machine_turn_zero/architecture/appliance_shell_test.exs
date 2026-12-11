defmodule PublicSituationMachineTurnZero.Architecture.ApplianceShellTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{ApplianceShell, AtRestScene, CageCensus}

  test "the four Regardings share the complete native census and carry separate geometry" do
    shell = ApplianceShell.read(AtRestScene.read())

    assert Map.keys(shell.cards) |> Enum.sort() == ~w(0 1 3 6)
    assert shell.addresses == 512
    assert Enum.map(shell.cells, & &1["id"]) == CageCensus.address_ids()
    assert map_size(shell.phases) == 1344 + 384
    assert shell.theatre.cutaway.pitch == 45
    assert shell.crossing["seam"] == shell.apron.passage
    assert length(shell.land["ringsA"]) == 2
    assert shell.land["diameter"] == 6
    refute shell.land["bounds"] == shell.theatre.bounds
    assert shell.cards["1"].primary == ~w(seat seated-human)
    assert "table" in shell.cards["1"].secondary
    assert "reciprocal-five" in shell.cards["6"].secondary
    assert shell.things["reciprocal-five"].registration.direct_miss.through == false
    assert shell.reciprocal.from == shell.perch.origin
    assert shell.reciprocal.away != shell.reciprocal.toward
    assert shell.reciprocal.residual < 1.0e-12
    assert shell.line.extent == 2 * shell.line.radius
  end
end
