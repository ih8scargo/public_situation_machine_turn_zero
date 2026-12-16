defmodule PublicSituationMachineTurnZero.CR132Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    CommonPittoning,
    EncompassingCards,
    GroundwardUpstanding,
    TraversalingPurchase
  }

  test "ordered carrier and VII retain depth, clearance and signed orientation" do
    face = [[-2, -2, 0], [2, -2, 0], [2, 2, 0], [-2, 2, 0]]
    cap = [[1, -1, -1], [3, -1, -1], [3, 1, 1], [1, 1, 1]]
    rim = CommonPittoning.rim(cap, face)
    assert rim.corners == cap
    assert rim.clearance == -1
    assert rim.inverse < 1.0e-9
    refute rim.mounted
    sign = fn path -> Enum.map(path, &CardRelationings.point(&1, "B")) end
    other = CommonPittoning.rim(sign.(cap), sign.(face))
    assert_in_delta other.clearance, rim.clearance, 1.0e-9

    for {p, q} <- Enum.zip(other.corners, rim.corners), {x, y} <- Enum.zip(p, q) do
      assert_in_delta x, y, 1.0e-9
    end

    # Opposite winding reverses the normal. A positive plan margin alone cannot confer contact.
    reversed = CommonPittoning.rim(cap, Enum.reverse(face))
    assert Enum.map(reversed.corners, &List.last/1) == [1, 1, -1, -1]

    assert %{clearance: 1.0, mounted: nil} =
             CommonPittoning.rim([[-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]], face)

    for broken <- [
          List.replace_at(face, 2, [2, 2, 0.1]),
          List.replace_at(face, 3, hd(face)),
          Enum.take(face, 3)
        ] do
      refute CommonPittoning.rim(cap, broken)
      refute CommonPittoning.rim(broken, face)
    end
  end

  test "medium points and vectors stay distinct on a round trip with no additional pose" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    reference = EncompassingCards.reference(sources)
    assert reference.medium == TraversalingPurchase.medium()["standing"]
    assert reference.calibration == GroundwardUpstanding.calibration()
    assert_in_delta reference.bar_extent, 2.4, 1.0e-9
    a = reference.charts["A"].furnishing
    b = reference.charts["B"].furnishing
    assert a.cob == sources["bodily-cob"].origin
    assert hd(a.voice) == reference.charts["A"].tenth.voice

    for ray <- [:eye, :light] do
      assert b[ray].origin == CardRelationings.point(a[ray].origin, "B")
      assert b[ray].direction == ClaspedSections.vector(a[ray].direction, "B")
      refute b[ray].direction == CardRelationings.point(a[ray].direction, "B")
    end

    assert b.bar == Enum.map(a.bar, &CardRelationings.point(&1, "B"))
  end

  test "a restored draft at a later revision cannot authorize a previous Card read" do
    current = %{
      revision: "build",
      geometry_revision: 1,
      scope: "local",
      owner_scope: "a",
      turn: 0,
      draft_digest: "same",
      receiver_revision: ["personal", 1, 9, "ninth-perch"]
    }

    request =
      Map.new(current, fn {key, value} -> {to_string(key), value} end)
      |> Map.merge(%{
        "ordinal" => 9,
        "source" => CardMotor.face(9, "A")["id"],
        "elected" => true,
        "mode" => "thing",
        "chart" => "A"
      })

    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    assert {:ok, original} = EncompassingCards.read(request, current, sources)

    for wrong <- [nil, ["personal", 1, 7, "ninth-perch"], ["personal", 2, 9, "ninth-perch"]] do
      assert {:error, :stale_receiver} =
               EncompassingCards.read(
                 Map.put(request, "receiver_revision", wrong),
                 current,
                 sources
               )
    end

    assert {:ok, ^original} = EncompassingCards.read(request, current, sources)
  end
end
