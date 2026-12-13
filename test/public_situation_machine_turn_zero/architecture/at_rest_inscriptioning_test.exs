defmodule PublicSituationMachineTurnZero.Architecture.AtRestInscriptioningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestInscriptioning,
    CardMotor,
    CardRelationings,
    HelicalNext,
    OperativeAtRest
  }

  test "HERE, THREE and the local carriers retain their chart and separate finite qualifications" do
    %{sources: sources} = OperativeAtRest.prepare("signed-inscriptioning-test")
    cards = CardMotor.initial()
    a = AtRestInscriptioning.localities(sources, cards, nil, "A", nil)
    b = AtRestInscriptioning.localities(sources, cards, nil, "B", nil)

    assert a.three.point == [3, 3, -3]
    assert a.three.here == [3, 2.4, -3]
    assert a.three.seam == [3, 2.4, -1]
    assert a.three.one_extent == nil

    for {actual, expected} <- Enum.zip(b.three.point, [6, 2.02, -2.6]) do
      assert_in_delta actual, expected, 1.0e-12
    end

    assert a.phrase == b.phrase
    assert length(:binary.matches(a.phrase, "OVER ACROSS FROM THERE")) == 2
    assert a.binding == nil

    for {native, reciprocal} <- Enum.zip(a.cues, b.cues) do
      assert native.id == reciprocal.id
      assert native.signed == native.native
      assert reciprocal.signed == Enum.map(native.native, &CardRelationings.point(&1, "B"))
      assert native.limit == reciprocal.limit
    end
  end

  test "native helical pilot keeps glyph order, angular charts and transverse direction" do
    %{roundabout: course} = HelicalNext.reference()
    a = AtRestInscriptioning.cages(course, "A")
    b = AtRestInscriptioning.cages(course, "B")
    assert Enum.map(a, & &1["letter"]) == ~w(O N M)
    assert Enum.at(a, 1)["interval"] == [0.68, 0.72]
    assert Enum.at(a, 2)["interval"] == [0.72, 0.76]

    for {from, toward} <- Enum.zip(a, b) do
      assert from.native == toward.native
      assert from.span > 0
      assert from.transverse_offset == toward.transverse_offset
      assert toward.signed.anchor == CardRelationings.point(from.native.anchor, "B")

      for {axis, reciprocal} <- Enum.zip(from.native.basis, toward.signed.basis) do
        assert_in_delta 1, Enum.sum(Enum.map(axis, &(&1 * &1))), 1.0e-8
        assert_in_delta 1, Enum.sum(Enum.map(reciprocal, &(&1 * &1))), 1.0e-8
      end
    end
  end
end
