defmodule PublicSituationMachineTurnZero.Architecture.AtRestInscriptioningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestInscriptioning,
    CardMotor,
    CardRelationings,
    CubicalFaceRegistration,
    HelicalNext,
    InscriptionResolution,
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

  test "public signed FOUR and Toe references keep their inverses and distinct civic E occurrences" do
    %{roundabout: course} = HelicalNext.reference()
    by_chart = for chart <- ~w(A B), do: AtRestInscriptioning.cages(course, chart)

    for {a, b} <- Enum.zip(hd(by_chart), List.last(by_chart)) do
      a = a.face_registration
      b = b.face_registration
      assert a.occurrence == b.occurrence
      refute a.toes.leading.point == a.toes.trailing.point
      assert b.toes.leading.point == CardRelationings.point(a.toes.leading.point, "B")
      assert b.toes.trailing.point == CardRelationings.point(a.toes.trailing.point, "B")
      assert length(a.faces) == 18
      assert Enum.any?(a.faces, &Map.has_key?(&1, :refusal))

      for {face_a, face_b} <- Enum.zip(a.faces, b.faces) do
        assert face_a.id == face_b.id
        assert length(face_a.ordered_four) == 4

        assert face_b.ordered_four ==
                 Enum.map(face_a.ordered_four, &CardRelationings.point(&1, "B"))

        assert face_a[:refusal] == face_b[:refusal]

        if face_a[:normal] do
          assert face_a.inverse_residual < 1.0e-9
          assert face_b.inverse_residual < 1.0e-9
          for local <- face_b.local_four, do: assert_in_delta(Enum.at(local, 2), 0, 1.0e-9)
        end
      end

      [leading, trailing | _] = b.faces
      assert leading.id == b.toes.leading.face
      assert trailing.id == b.toes.trailing.face
      assert leading.normal && trailing.normal
    end

    [e3, e25] =
      for ordinal <- [3, 25] do
        id = "inscription-letter-#{ordinal}"
        cage = InscriptionResolution.curved_cage(id)
        assert cage["letter"] == "E"
        CubicalFaceRegistration.read(cage, "B")
      end

    assert e3.preceding == "inscription-letter-2"
    assert e3.following == "inscription-letter-4"
    assert e25.preceding == "inscription-letter-24"
    assert e25.following == nil
    refute e3.toes.leading.face == e25.toes.leading.face
  end
end
