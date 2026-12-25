ExUnit.start()

defmodule CR269Reciprocal do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint, AtRestRestep, AtRestStanchion, CardMotor, CardRelationings,
    CardThreshold, FirstXtLineage, HelicalNext, InauguralComingAboard,
    ResponsiveApproach, RoomingFashion, RoundaboutRegarding
  }
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [
    add: 2, sub: 2, scale: 2, norm: 1, unit: 1
  ]

  @tolerance 1.0e-9

  test "B-first Tongue transport returns to SEAM and preserves the developed-length scale" do
    reference = HelicalNext.reference()
    seat = reference.seat
    result = AtRestConjoint.reliable_six(seat)
    path = result["path"]
    native = CardThreshold.source()["seam"]["halfSections"]
      |> Enum.flat_map(& &1["path"])
      |> Enum.dedup()
    first = hd(native)
    seam = result["predecessor"]
    old_chord = sub(List.last(native), first)
    new_chord = sub(seat, seam)
    ratio = norm(new_chord) / norm(old_chord)

    for chart <- ["B", "A"] do
      signed = &CardRelationings.point(&1, chart)
      restore = &CardRelationings.native_point(&1, chart)
      points = Enum.map(path, signed)
      assert norm(sub(hd(points), signed.(seam))) < @tolerance
      assert norm(sub(List.last(points), signed.(seat))) < @tolerance

      recovered = Enum.map(Enum.reverse(points), fn point ->
        point |> restore.() |> CardThreshold.chart(seam, basis(new_chord))
        |> scale(1 / ratio) |> CardThreshold.resolve(first, basis(old_chord))
      end)
      assert max_error(recovered, Enum.reverse(native)) < @tolerance
    end

    developed = Enum.chunk_every(native, 2, 1, :discard)
      |> Enum.map(fn [from, toward] -> norm(sub(toward, from)) end)
      |> Enum.sum()
    assert_in_delta result["developed"], developed * ratio, @tolerance
    assert result["engagement"] == nil
    IO.inspect({seam, seat, ratio, result["developed"], result["seatResidual"], result["oneTenth"]},
      label: "Tongue model registration")
  end

  test "ordered coil offsets swing in PRETEND and return around the fixed Seat" do
    reference = HelicalNext.reference()
    axis = unit(reference.next_pitch)
    # Fixture angle only. The source supplies no fitted Tunnel swing angle.
    angle = :math.pi() / 7
    for chart <- ["B", "A"] do
      reading = RoundaboutRegarding.read(reference.roundabout, chart)
      signed = &CardRelationings.point(&1, chart)
      origin = signed.(reference.seat)
      signed_axis = sub(signed.(axis), signed.([0, 0, 0]))
      offsets = Enum.map(reading.stations, & &1.seat_offset)

      moved = Enum.map(offsets, &add(origin, RoomRibbon.rotate(&1, signed_axis, angle)))
      returned = Enum.map(moved, &add(origin, RoomRibbon.rotate(sub(&1, origin), signed_axis, -angle)))
      assert max_error(returned, Enum.map(reading.stations, & &1.regarded)) < @tolerance
      assert norm(sub(hd(moved), hd(returned))) > @tolerance
      assert norm(RoomRibbon.rotate([0, 0, 0], signed_axis, angle)) < @tolerance
      assert reading.occupation.roller_feet == nil
      assert reading.junction.finite_entry == nil
    end
  end

  test "independent owner scopes do not identify one common TURN ZERO Gate" do
    cards = first_pocketing()
    {:ok, b} = RoomingFashion.frame(cards, "personal", "detached-B")
    {:ok, a} = RoomingFashion.frame(cards, "personal", "detached-A")
    assert b["identity"] != a["identity"]
    assert b["antecedent"]["turn"] == 0
    assert a["antecedent"]["turn"] == 0
    assert b["offsetB"] == a["offsetB"]
    seat = FirstXtLineage.issuing_origin(cards, "personal")
    assert FirstXtLineage.issuing_origin(cards, "other") == nil

    for chart <- ["B", "A"] do
      occurrence = if chart == "B", do: "detached-B-current", else: "detached-A-current"
      ground = %{holding: "personal", occurrence: occurrence, locative: %{door: b["anchor"]["door"]}}
      read = AtRestStanchion.read(ground, cards, %{}, chart)
      assert read.occurrence == occurrence
      assert read.own_seat == CardRelationings.point(seat["seat"], chart)
      assert read.shared_aperture == nil
      assert read.prepared == nil
      assert read.acquired == nil
    end
    assert AtRestRestep.tongue_source(cards, "personal") == nil
  end

  defp basis([0, y, z] = chord), do: [[1, 0, 0], unit([0, z, -y]), unit(chord)]
  defp max_error(a, b), do: Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()

  defp first_pocketing do
    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)
    {:ok, prospect} =
      InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

    for {action, params} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ], reduce: CardMotor.initial() do
      cards ->
        {:ok, next} = CardMotor.command(cards, :ft, action, Map.put(params, "holding", "personal"))
        next
    end
  end
end
