defmodule BillXXVCR283AddendumWitness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestInscriptioning,
    CardRelationings,
    ClaspedSections,
    CubicalFaceRegistration,
    HelicalNext,
    InscriptionResolution,
    ProjectioningLaw
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def check_five(five, stage) do
    bridge = five.purchase_section.engaging_menting.seventh_bridge
    assert bridge.helix.common_caging_point == nil
    assert bridge.caging.mounted_toes == nil
    assert Enum.map(bridge.helix.stations, & &1.index) == [0, 2, 4, 8]
    assert [_, two | _] = bridge.helix.stations
    assert two.sample == 72 and two.degrees == 90
    assert_close(two.point.a, [3, -0.75, -4.5])
    assert_close(two.point.regarded, CardRelationings.point(two.point.a, stage.chart))
    assert_close(two.point.inverse, two.point.a)
    assert stage.station_registration.material_point == nil
    assert stage.station_registration.actual_datum.knowledge == :unknown
    assert stage.turn == 0
  end

  test "B-first U13 .50 follows placed chord length to sample 72 and prepared TWO" do
    {reference, placed, developed} = placed_course()
    assert length(placed) == 145
    assert_in_delta developed, 14.214012619927, @epsilon

    lengths =
      placed |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)

    assert Enum.max(lengths) - Enum.min(lengths) < 1.0e-14
    civic_u = InscriptionResolution.curved_cage("inscription-letter-13")
    assert_close(Enum.at(civic_u["native"]["centerline"], 4), [1.6, 0.289356729, 2.517722298])

    for subdivisions <- [4, 8] do
      catalogue = InscriptionResolution.transport(placed, developed, subdivisions)
      assert Enum.map(Enum.chunk_by(catalogue, & &1["word"]), &length/1) == [3, 6, 9, 7]
      u13 = Enum.at(catalogue, 12)
      assert u13["index"] == 13 and u13["interval"] == [0.48, 0.52]
      u = Enum.at(u13["samples"], div(subdivisions, 2))
      assert u["address"] == 0.5
      assert_close(u["point"], Enum.at(placed, 72))

      for chart <- ~w(B A) do
        two = HelicalNext.regarding_station(reference, chart, 2).station
        assert two.sample == 72 and two.degrees == 90
        assert_close(two.point.a, [3, -0.75, -4.5])
        assert_close(two.point.regarded, CardRelationings.point(u["point"], chart))
        assert_close(two.point.inverse, u["point"])
        if chart == "B", do: assert_close(two.point.regarded, [6, 0.52, 1.15])
        refute two.point.a == Enum.at(placed, 13)
        refute two.point.a == HelicalNext.regarding_station(reference, chart, 13).station.point.a
        local = InscriptionResolution.cages(catalogue, nil) |> Enum.at(12)
        refute two.point.a == local["native"]["leadingToe"]
        refute two.point.a == local["native"]["glyph"]["point"]
      end
    end
  end

  test "N18 uses finite dense brackets and joins M19 only at the carried centerline" do
    {reference, placed, developed} = placed_course()
    [n, m] = Enum.slice(InscriptionResolution.transport(placed, developed, 8), 17, 2)
    assert n["id"] == "inscription-letter-18" and m["id"] == "inscription-letter-19"
    [from, toward] = [hd(n["samples"]), List.last(n["samples"])]
    assert from["address"] == 0.68 and toward["address"] == 0.72
    assert toward == hd(m["samples"])

    for {row, bracket, expected} <- [{from, 97, 0.92}, {toward, 103, 0.68}] do
      [a, b] = Enum.slice(placed, bracket, 2)
      u = sub(b, a)
      t = dot(sub(row["point"], a), u) / dot(u, u)
      assert_in_delta t, expected, @epsilon
      assert_close(row["point"], add(a, scale(u, t)))
      assert_close(row["point"], add(b, scale(sub(a, b), 1 - t)))
    end

    zero = HelicalNext.regarding_station(reference, "A", 0).station
    assert zero.sample == 96
    assert_close(sub(from["point"], zero.point.a), [-0.012063021, -0.02, 0.187974521])
    assert_close(CardRelationings.point(toward["point"], "B"), [7.313844828, 2.742298571, 1.48])
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    assert law.opening.registered_boundary == toward["address"]
    assert law.opening.signed_open_faces == nil and law.half_turn.receiving_assent == nil
    assert {:error, refusals} = ProjectioningLaw.require_integrated(law)
    assert length(refusals) == 5
  end

  test "N18 local ribbon normal, half extent and content identity survive both signed carriers" do
    {reference, placed, developed} = placed_course()
    civic = InscriptionResolution.curved_cage("inscription-letter-18")

    transported =
      InscriptionResolution.transport(placed, developed, 4)
      |> InscriptionResolution.cages(nil)
      |> Enum.at(17)

    for chart <- ~w(B A) do
      for {cage, expected_normal} <- [
            {civic, [-1, 0, 0]},
            {transported, [-0.353908571, -0.921071019, -0.162409672]}
          ] do
        read = CubicalFaceRegistration.read(cage, chart)
        [rim | _] = read.faces
        [tangent, across, normal] = cage["native"]["from"]["basis"]
        assert_close(normal, expected_normal)
        assert_close(normal, unit(cross(tangent, across)))
        signed = ClaspedSections.vector(normal, chart)
        assert_close(read.toes.leading.point, add(rim.center, scale(signed, 0.5)))
        assert abs(dot(rim.normal, signed)) < @epsilon
        assert rim.inverse_residual < @epsilon
      end

      ordinary =
        Enum.find(
          AtRestInscriptioning.cages(reference.roundabout, chart),
          &(&1["id"] == transported["id"])
        )

      assert ordinary.carrier == "operating-witness.json#/assembly/coil"

      assert ordinary.face_registration.toes.leading ==
               CubicalFaceRegistration.read(transported, chart).toes.leading

      refute ordinary.face_registration.toes.leading.point ==
               CubicalFaceRegistration.read(civic, chart).toes.leading.point
    end
  end

  defp placed_course do
    reference = HelicalNext.reference()
    placed = Enum.map(reference.roundabout.spatial, & &1.a)

    developed =
      placed |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> norm(sub(a, b)) end)

    {reference, placed, developed}
  end

  defp assert_close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end
