# Read the exact CR-167 source with MIX_ENV=test mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding,
  UpstandingRegarding
}

{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
seal = String.trim(commit)
true = seal == "03e356429609ce12a2f623da522b338eae709c64"
cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)
proposal = FurnishingSurface.ordinary_proposal(cards)
initial = ResponsiveApproach.initial()
reference = Computatorium.reference()
center = ResponsiveApproach.table_section(initial, nil).point
bounds = %{table_point: center, table: hd(ResponsiveApproach.source()["table"]["paths"])}
flats = AtRestTableGauge.flats()
[low, high] = reference.seam
middle = Enum.zip_with(low, high, &((&1 + &2) / 2))
axes = Computatorium.axes()

probe = [
  middle
  | Enum.map([axes.up, axes.out, axes.across], &Enum.zip_with(middle, &1, fn a, b -> a + b end))
]

table_pose = fn state ->
  %{
    section: ResponsiveApproach.table_section(state, nil),
    bounds: ResponsiveApproach.table_boundaries(state, bounds)
  }
end

bar_pose = fn station ->
  state = ResponsiveApproach.command(initial, "bar-regarding", %{"station" => to_string(station)})
  TransverseRegarding.move_section(reference, state, probe)
end

tip = fn state, angle -> ResponsiveApproach.command(state, "tip-table", %{"delta" => angle}) end

IO.puts(
  Jason.encode!(%{
    seal: seal,
    flats: flats,
    there: UpstandingRegarding.prepared(),
    gaze:
      Map.new(
        ~w(A B),
        &{&1,
         Map.take(EmbodiedRegarding.read(0, "monitorPlane", nil, &1), ~w(eye light cross seat))}
      ),
    glass: AtRestGlass.regarding_framing("A"),
    bellows: CardThreshold.source()["bellows"],
    here_charts: Map.new(~w(A B), &{&1, CardThreshold.here_chart(&1)}),
    chart_marks:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B")),
    table: ClaspedSections.table("A"),
    table_poses: Map.new([0, 45, 90], &{to_string(&1), table_pose.(tip.(initial, &1))}),
    table_return: table_pose.(tip.(tip.(initial, 90), -90)),
    pivots: CardRelationings.continuing()["pivot"],
    locus: CardRelationings.source()["pivot"],
    bar: reference.bar,
    bar_source: probe,
    bars: Map.new([-5, 0, 5], &{to_string(&1), bar_pose.(&1)}),
    bar_return: bar_pose.(0),
    ordinary_bar:
      Map.take(
        TransverseRegarding.read(reference, initial, proposal, "A"),
        ~w(position seam grip foldDegrees lockings)
      ),
    turn: TheatreStanding.current_turn(cards),
    axes: axes
  })
)
