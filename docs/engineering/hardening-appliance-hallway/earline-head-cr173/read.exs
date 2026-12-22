# Read only from the exact native successor with mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestStagePlate, AtRestTableGauge, AtRestWedgingNeedle, CardMotor,
  AnchoredProjectioning, AtRestBodilySection, CageCensus, ClaspedSections,
  FurnishingSurface, NinthPerch, OriginatingStanding, ProjectioningManifold, ResoundingReadiness,
  ResponsiveApproach, SensoryRegarding, StandingLandinging, TransverseRegarding
}

roomings =
  for i <- 1..8 do
    id = "ROOMING/" <> String.pad_leading(Integer.to_string(i), 2, "0")
    ResponsiveApproach.rooming(id)
    |> Map.take(~w(id points threshold bearing width height floor table tablePath tableSource thresholdSource floorSource))
  end

initial = ResponsiveApproach.initial()
{choice, _} =
  Enum.map_reduce(["ROOMING/06", "ROOMING/07", "ROOMING/06"], initial, fn id, prev ->
    next = ResponsiveApproach.command(prev, "elect", %{"id" => id})
    {Map.take(next, [:locality, :selected, :phase, :yaw, :human_pivot]), next}
  end)

cards = CardMotor.initial()
resounding = ResoundingReadiness.read(cards)
valve = ClaspedSections.valve()
manifold = ProjectioningManifold.reliable()
{:ok, staged_cards} = CardMotor.command(cards, :ft, "ordinary_aboard", %{"holding" => "cr173-read"})
reading = fn station ->
  approach =
    staged_cards
    |> get_in(["native", "A"])
    |> ResponsiveApproach.restore()
    |> ResponsiveApproach.command("bar-regarding", %{"station" => to_string(station)})
    |> Map.put(:seventh_reference, true)
  proposal = FurnishingSurface.ordinary_proposal(staged_cards)
  model = StandingLandinging.read(staged_cards, approach, proposal, "A")
  reference = model.seventh_reference
  view = SensoryRegarding.read(staged_cards, reference, nil, %{"sourceDigest" => "cr173-read"},
    CageCensus.resolve([0, 0, 0]), SensoryRegarding.initial())
  %{
    mappings: view["sounding"]["mappings"],
    bar: Map.take(reference["bar"], ~w(source coordinate degrees lock approaching returning road)),
    election: view["sounding"]["election"],
    acquired: view["sounding"]["acquired"]
  }
end
bar_rows = for station <- [0, 3, -3, TransverseRegarding.limit(), 0], do: reading.(station)
true = hd(bar_rows) == List.last(bar_rows)
approach = ResponsiveApproach.restore(get_in(staged_cards, ["native", "A"]))
model = StandingLandinging.read(staged_cards, Map.put(approach, :seventh_reference, true),
  FurnishingSurface.ordinary_proposal(staged_cards), "A")
road_a = %{"ownerReference" => "synthetic-A", "revision" => "synthetic-revision-A"}
road_b = %{"ownerReference" => "synthetic-B", "revision" => "synthetic-revision-B"}
reference = Map.put(model.seventh_reference, "acquired", %{"road" => road_a, "turn" => 3})
operand = fn source, q ->
  %{"gauge" => %{"source" => source, "entered" => q,
    "particular" => %{"three" => %{"reliable" => 3}, "four" => %{"developed" => 3.4}}}}
end
read_ratio = fn record, upstanding ->
  read = SensoryRegarding.read(staged_cards, record, upstanding, %{"sourceDigest" => "cr173-read"},
    CageCensus.resolve([0, 0, 0]), SensoryRegarding.initial())
  get_in(read, ["sounding", "mappings", "gauge"])
end
source_controls = %{
  same_synthetic_road: read_ratio.(reference, operand.(road_a, 0.22)),
  exchanged_road: read_ratio.(reference, operand.(road_b, 0.22)),
  incomplete_road: read_ratio.(reference, operand.(Map.delete(road_a, "ownerReference"), 0.22)),
  lost_receipt: read_ratio.(Map.put(reference, "acquired", nil), operand.(road_a, 0.22)),
  unelected_extent: read_ratio.(reference, operand.(road_a, nil))
}
true = source_controls.same_synthetic_road["eligible"]
true = Enum.all?(Map.drop(source_controls, [:same_synthetic_road]), fn {_, v} -> is_nil(v) end)
result = %{
  monitor: if(function_exported?(Code.ensure_loaded!(AtRestStagePlate), :first_touch_monitor, 0), do: AtRestStagePlate.first_touch_monitor()),
  eighth_reference: manifold["historical"],
  reliable_seam: manifold["seam"],
  ninth: Map.take(NinthPerch.read(), [:origin, :groundward, :optics]),
  gauge: AtRestTableGauge.gauge(),
  marks: %{
    standing_cob: AtRestBodilySection.read(),
    originating_pointing: OriginatingStanding.read()["pointing"],
    table_marks: AtRestTableGauge.table_marks(),
    bar_rows: bar_rows,
    limit: TransverseRegarding.limit(),
    pure_comparator_source_controls: source_controls,
    ratio_controls: %{
      zero: SensoryRegarding.ratio(2, 2.5, 0),
      unequal: [SensoryRegarding.ratio(2, 2.5, 0.15), SensoryRegarding.ratio(3, 3.4, 0.22)],
      equal_ratio_distinct_operands: [SensoryRegarding.ratio(2, 2.5, 0.4), SensoryRegarding.ratio(3, 3.6, 0.6)],
      invalid: [SensoryRegarding.ratio(0, 2, 0), SensoryRegarding.ratio(2, 3, -0.1),
        SensoryRegarding.ratio(2, 3, 1.1)],
      variance: AnchoredProjectioning.variance(2.5, 2, 0.30)
    }
  },
  table: AtRestTableGauge.table(),
  valve: Map.take(valve, [:references, :native_margin, :interval, :native_pan, :installed_actuation]),
  roomings: roomings,
  selections: choice,
  cloth: resounding.cloth,
  centered_receiver: Map.take(resounding.centered_receiver, [:mounting, :gauge, :five, :seventh]),
  wedge: AtRestWedgingNeedle.wedge()
}

File.write!(System.fetch_env!("CR173_NATIVE"), Jason.encode!(result, pretty: true))
