alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestTableGauge,
  Bearingings,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  ResponsiveApproach,
  StandingLandinging,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, MaterialRibbon, RoomToyBox}

close = fn a, b -> true = abs(a - b) < 1.0e-10 end
max_distance = fn a, b -> a |> Enum.zip_with(b, &MaterialRibbon.distance/2) |> Enum.max() end

diagonal = GeometryExploration.current_turn_measure()
close.(diagonal.actual_length, 6 * :math.sqrt(2))
cubical = RoomToyBox.model(RoomToyBox.new()).body_bearing
close.(cubical.elevation, :math.atan2(1, :math.sqrt(2)) * 180 / :math.pi())
cubical_b = Enum.map(cubical.endpoints, &CardRelationings.point(&1, "B"))
cubical_return = Enum.map(cubical_b, &CardRelationings.native_point(&1, "B"))
close.(max_distance.(cubical.endpoints, cubical_return), 0)

close.(
  cubical.endpoints
  |> Enum.reverse()
  |> Enum.zip_with(cubical_return, &MaterialRibbon.add/2)
  |> then(fn [a, b] -> MaterialRibbon.distance(a, b) end),
  0
)

difference = cubical.flat_appearance - cubical.elevation
close.(difference, 9.735610317245346)

flats = AtRestTableGauge.flats()

reciprocal_error =
  flats.points
  |> Enum.map(fn point ->
    MaterialRibbon.distance(CardRelationings.native_point(point.reciprocal, "B"), point.prospect)
  end)
  |> Enum.max()

flat_return_error = flats.points |> Enum.map(& &1.residual) |> Enum.max()
close.(reciprocal_error, 0)
close.(flat_return_error, 0)

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)

reads =
  for face <- ["A", "B"] do
    approach =
      cards
      |> get_in(["native", face])
      |> ResponsiveApproach.restore()
      |> ResponsiveApproach.command("bar-regarding", %{"station" => "0"})
      |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
      |> Map.put(:finite_closure, true)
      |> Map.put(:seventh_reference, true)

    reference = StandingLandinging.read(cards, approach, proposal, face).seventh_reference
    nil = reference["acquired"]
    bar = reference["bar"]
    close.(bar["degrees"], 0)
    true = bar["approaching"] == Enum.reverse(bar["returning"])

    native_path = Enum.map(bar["approaching"], &CardRelationings.native_point(&1, face))
    base_path = Enum.map(proposal["wedgings"], & &1["center"])
    zero_residual = max_distance.(native_path, base_path)
    close.(zero_residual, 0)
    arc = Bearingings.arc(native_path, "A")
    reciprocal_arc = Bearingings.arc(native_path, "B")
    road = bar["road"]
    close.(road["developed"], arc["developed"])
    close.(road["chord"], arc["chord"])
    close.(arc["developed"], reciprocal_arc["developed"])
    close.(arc["chord"], reciprocal_arc["chord"])
    close.(arc["bearingFromGuide"], reciprocal_arc["bearingFromGuide"])

    returned = Enum.map(reciprocal_arc["path"], &CardRelationings.native_point(&1, "B"))
    close.(max_distance.(native_path, returned), 0)

    apportioned = AnchoredProjectioning.variance(arc["developed"], arc["chord"], 0.5)
    close.(apportioned["particular"] + apportioned["remaining"], road["seven"]["available"])
    close.(apportioned["reciprocalResidual"], 0)

    %{
      face: face,
      native_zero_reproduces_reference_flag: bar["zeroReproducesReference"],
      zero_residual: zero_residual,
      arc_angle_from_zeroeth_degrees: arc["bearingFromGuide"],
      chord: arc["chord"],
      developed: arc["developed"],
      material_variance: road["seven"]["available"],
      half_particular: apportioned["particular"],
      half_remaining: apportioned["remaining"],
      inverse_residual: max_distance.(native_path, returned),
      acquired: reference["acquired"]
    }
  end

equal = fn key -> close.(Map.fetch!(hd(reads), key), Map.fetch!(List.last(reads), key)) end
Enum.each([:chord, :developed, :material_variance], equal)

%{
  planar: Map.take(diagonal, [:frame, :turn_id, :points, :center, :actual_length]),
  cubical:
    Map.merge(cubical, %{
      chart_b: cubical_b,
      return_error: max_distance.(cubical.endpoints, cubical_return)
    }),
  differential_degrees: difference,
  flats: flats,
  flat_return_error: flat_return_error,
  reciprocal_error: reciprocal_error,
  seventh: reads
}
|> Jason.encode!(pretty: true)
|> IO.puts()
