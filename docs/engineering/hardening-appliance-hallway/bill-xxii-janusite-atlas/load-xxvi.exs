# MIX_ENV=test, a84775c8, in-memory synthetic draft only. Reuse CR-127 fixture definitions.
[path] = System.argv()
{rev, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"a84775c88b0f8630e149a62ee234061ad1bc8dc0" = String.trim(rev)
fixture = Path.join(__DIR__, "lock-xxvi.exs")
[definitions, _] = String.split(File.read!(fixture), "\nalias PublicSituationMachineTurnZero.Architecture.{AtRestScene,", parts: 2)
Code.compile_string(definitions, fixture)
alias PublicSituationMachineTurnZero.Architecture.{AtRestStorybooking, AtRestScene, AtRestOnOn, EncompassingCards}
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
result = for name <- ~w(alpha beta), into: %{} do
  cards = LockXXVI.ready(name) |> LockXXVI.open()
  alias PublicSituationMachineTurnZero.Architecture.FirstXtLineage
  %{} = FirstXtLineage.issuing_origin(cards, "personal")
  nil = FirstXtLineage.issuing_origin(cards, "foreign")
  incomplete = Map.update!(cards, "events", &Enum.reject(&1, fn e -> e["operation"] == "inaugural_confirm" end))
  nil = FirstXtLineage.issuing_origin(incomplete, "personal")
  pending = cards |> LockXXVI.cmd("appoint_needle_from", %{"preceding" => 1}) |> LockXXVI.draft(name, "Later File · retained opening", 1)
  {:ok, state} = AtRestOnOn.begin(pending, sources, "personal", 7)
  {:ok, other} = AtRestOnOn.begin(pending, sources, "personal", 8)
  true = other.revision != state.revision and other.subject == state.subject
  alias PublicSituationMachineTurnZero.Architecture.{AtRestTableGauge, RetainedFifth, TheatreStanding, OriginatingStanding}
  turn = TheatreStanding.current_turn(cards)
  receipt = turn["reciprocalSuccession"]
  ticks = for {d,s} <- [{"forward",1},{"reverse",-1}], into: %{} do
    scope = AtRestTableGauge.treadmill_course(cards,"personal",d)
    dt = scope.tick_seconds
    acc = s * scope.settings.working
    args = %{"distance" => scope.drive.distance+acc*dt*dt/2, "velocity"=>acc*dt, "reverse"=>scope.drive.reverse}
    tick = AtRestTableGauge.treadmill_tick(scope,args)
    nil = AtRestTableGauge.treadmill_tick(scope,Map.put(args,"distance",args["distance"]+0.01))
    nil = tick.station_arrival
    {d,%{source: scope.source, origin: scope.road_pose.origin, tangent: scope.road_pose.tangent, displacement: tick.displacement_components, point: tick.road_point, arrival: tick.station_arrival}}
  end
  alias PublicSituationMachineTurnZero.Architecture.{AtRestGlass, ClaspedSections, TraversalingPurchase}
  charts = for side <- ~w(A B), into: %{} do
    cob = AtRestStorybooking.cob(cards, side)
    seat = EncompassingCards.shared_seat(0,side,cob.turn)
    fifth = RetainedFifth.read(cards,turn,side)
    {side,%{glass: AtRestGlass.traversaling_reservation(side), halves: Enum.filter(ClaspedSections.course(side).sections, fn sect -> String.contains?(sect.id, "Crossing") end), seat: seat.seat, fifth: fifth && Map.take(fifth.purchase, ~w(pointingable fifthPoint opening establishedAt openingMaterial receiver)),following: AtRestStorybooking.following(cards,side),pin: cob.pin,tail: cob.tail,second: cob.second_xt}}
  end
  {name,%{head: Map.take(receipt["headTail"]["head"]["projected"], ~w(point toward)), tail: Map.take(receipt["headTail"]["tail"], ~w(point from direction)),pan: ClaspedSections.valve().relieved_pan, shaft: TraversalingPurchase.medium()["needle"],road: Map.take(receipt["road"],~w(path registration developed)),ticks: ticks, charts: charts, pointing: OriginatingStanding.read()["pointing"],needles: receipt["needles"],material: receipt["material"],revision: receipt["revision"],file: state.subject.file}}
end
defmodule SignedExport do
  def order(v) when is_map(v) do
    v |> Enum.map(fn {k, a} -> {to_string(k), order(a)} end) |> Enum.sort() |> Jason.OrderedObject.new()
  end
  def order(v) when is_list(v), do: Enum.map(v, &order/1)
  def order(v), do: v
end
File.write!(path, Jason.encode!(SignedExport.order(result), pretty: true) <> "\n")
