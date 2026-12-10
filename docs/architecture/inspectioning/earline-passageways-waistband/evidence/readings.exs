alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestGlass,
  AtRestOnOn,
  AtRestScene,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  NinthPerch,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)
seated = OriginatingStanding.read()["charts"]["A"]["landmarks"]
chest = FurnishingSurface.chest_reference()
[mouth, neck | _] = hd(CardThreshold.source()["paths"]["c-voice"])

# A one-interval extension on the existing mouthward voice line, for PRETEND.
horn_candidate = Vector.add(mouth, Vector.sub(mouth, neck))
seat = seated["seatedSupport"]
gear_candidate = Vector.add(seat, [0, 0.5, -0.5])
pedal_reference = [3.175, 1.10, -3]
approach = ResponsiveApproach.initial()
room = ResponsiveApproach.rooming_section(%{approach | locality: "ROOMING/01"})
handle = ResponsiveApproach.table_section(approach, room)

foot = fn [left, right] ->
  edge = Vector.sub(right, left)
  t = Vector.dot(Vector.sub(chest, left), edge) / Vector.dot(edge, edge)
  Vector.add(left, Vector.scale(edge, min(1, max(0, t))))
end

handle_near =
  handle.path
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.map(foot)
  |> Enum.min_by(&Vector.norm(Vector.sub(&1, chest)))

hands =
  Map.new(
    [
      gear_trial: gear_candidate,
      wheel_historical: [3, 1.50, -2.48],
      pedal: pedal_reference,
      on_on_center: instrument.bar.center,
      on_on_plus_one: Vector.add(instrument.bar.center, [0.4, 0, 0]),
      table_handle_nearest: handle_near,
      horn_mouth_trial: horn_candidate,
      second_cross: seated["crossing"]
    ],
    fn {name, point} ->
      offset = Vector.sub(point, chest)
      {name, %{point: point, chest_offset: offset, distance: Vector.norm(offset)}}
    end
  )

# Straight point-line overlaps in named native stock. These are neither a
# physical human reach model nor a swept-hand or mechanical clearance check.
segment_box = fn from, toward, [low, high] ->
  deltas = Vector.sub(toward, from)

  Enum.zip([from, deltas, low, high])
  |> Enum.reduce_while({0.0, 1.0}, fn {origin, delta, minimum, maximum}, {enter, leave} ->
    if abs(delta) < 1.0e-12 do
      if origin >= minimum and origin <= maximum,
        do: {:cont, {enter, leave}},
        else: {:halt, nil}
    else
      [near, far] = Enum.sort([(minimum - origin) / delta, (maximum - origin) / delta])
      interval = {max(enter, near), min(leave, far)}
      if elem(interval, 0) <= elem(interval, 1), do: {:cont, interval}, else: {:halt, nil}
    end
  end)
end

stock = Computatorium.native_world()["stock"]
checked_stock = ~w(cb:seat cb:seat-back cb:square-axle cb:monitor cb:glass cb:table)

reach =
  Map.new(hands, fn {name, %{point: point}} ->
    hits =
      for id <- checked_stock,
          bounds = get_in(stock, [id, "bounds"]),
          {entry, exit} <- [segment_box.(chest, point, bounds)] do
        %{id: id, interval: [entry, exit]}
      end

    {name, hits}
  end)

[dx, dy, dz] = Vector.sub(gear_candidate, chest)
wheel_trial_radius = :math.sqrt(:math.pow(:math.sqrt(dx * dx + dy * dy) + 0.22, 2) + dz * dz)

glass = AtRestGlass.read(CardMotor.initial())
reliable = ProjectioningManifold.reliable()
axle = AtRestAxleSection.read()

record = %{
  reference:
    Map.take(seated, ~w(seatedEye seatedSupport seatedSacral seatedLeftHip seatedRightHip)),
  chest: chest,
  mouth: mouth,
  neck: neck,
  hand_comparisons: hands,
  sight_line_stock: reach,
  wheel_trial_point_radius: wheel_trial_radius,
  horn_mouth_delta: Vector.sub(horn_candidate, mouth),
  table_handle_axis: handle.axis,
  instrument: Map.take(instrument, [:bar, :from_here, :eye, :light, :limit]),
  glass: Map.take(glass.glass, [:head, :basis, :bounds]),
  glass_trials:
    Enum.map(
      glass.addresses,
      &Map.take(&1, [
        :label,
        :address,
        :two,
        :stock_hit,
        :computational,
        :physical,
        :reciprocal_error
      ])
    ),
  rail:
    Enum.map(
      Computatorium.vertical_rail().stations,
      &Map.take(&1, [:id, :ordinal, :point, :source])
    ),
  rail_cards: Computatorium.stations(Computatorium.reference()),
  perch: Map.take(NinthPerch.read(), [:origin, :eighth_reference]),
  axle_trial:
    Map.take(axle, [:basis, :bore, :axial_interval, :width, :origin, :inverse_residual]),
  sections: Map.take(reliable, ["here", "monitor", "staging", "seam", "guide"]),
  square_corners:
    Enum.map(reliable["here"]["corners"], fn point ->
      other = CardRelationings.point(point, "B")
      %{a: point, b: other, recovered: CardRelationings.native_point(other, "B")}
    end)
}

IO.puts(Jason.encode!(record, pretty: true))
