# The acquisition setup follows Bill CR-092 at bb85f4b1. The 31-degree pose,
# conditional read and paired signed sleeve comparisons are Earline probes.

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CardMotor,
  FurnishingSurface,
  InauguralComingAboard,
  ResponsiveApproach,
  SameMaterialCourse,
  SameMaterialGeometry,
  SameMaterialSource,
  TheatreStanding
}

holding = "test"

command = fn cards, operation, attrs ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
  next
end

door = InauguralComingAboard.prepared()
[_, pocket | _] = InauguralComingAboard.pockets(door)

{:ok, prospect} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

seated =
  Enum.reduce(
    [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}},
      {"inaugural_confirm", %{"lock" => prospect}}
    ],
    CardMotor.initial(),
    fn {operation, data}, cards -> command.(cards, operation, data) end
  )

file = %{
  "path" => ["garden"],
  "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
}

draft = fn cards, text, index ->
  cards
  |> command.("ordinary_text", %{
    "draft_source" => file,
    "text" => text,
    "turn" => Integer.to_string(index)
  })
  |> command.("ordinary_square", %{"index" => 3})
end

first_stage = seated |> command.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

first_stage =
  command.(first_stage, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(first_stage),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })

first_proposal = FurnishingSurface.ordinary_proposal(first_stage)

first =
  command.(first_stage, "surface_open", %{
    "token" => FurnishingSurface.token(first_stage, first_proposal)
  })

%{"index" => 1} = prior = TheatreStanding.current_turn(first)
next_stage = draft.(first, "R SECOND · synthetic String", 1)

%{prepared: %{preceding: 1}, acquired: %{turn: 1}} =
  AtRestRestep.read(next_stage, holding, nil)

^prior = TheatreStanding.current_turn(next_stage)
true = first["piece"] == next_stage["piece"]
nil = AtRestRestep.read(next_stage, "foreign", nil).prepared

bearing = prior["bearing"] - 1.25
proposal = FurnishingSurface.ordinary_proposal(next_stage, bearing)
token = FurnishingSurface.token(next_stage, proposal)

{:error, _} =
  CardMotor.command(next_stage, :ft, "surface_open", %{
    "token" => token,
    "holding" => "foreign",
    "bearing" => bearing
  })

cards = command.(next_stage, "surface_open", %{"token" => token, "bearing" => bearing})
%{"index" => 2} = current = TheatreStanding.current_turn(cards)

{:error, _} =
  CardMotor.command(cards, :ft, "surface_open", %{
    "token" => token,
    "holding" => holding,
    "bearing" => bearing
  })

%{binding: binding, marks: [mark | _]} = SameMaterialSource.read(cards)
a = SameMaterialCourse.read(cards, "A", binding.token, 1)
b = SameMaterialCourse.read(cards, "B", binding.token, 1)
^a = SameMaterialCourse.read(cards, "A", binding.token, 1)
true = a.binding == b.binding and a.occurrence == b.occurrence
true = a.occurrence.identity == mark["identity"]
true = a.seventh == b.seventh and a.seventh == current["deformation"]
"re-seated" = b.staging.phase
nil = a.sleeve
nil = b.pinning
nil = SameMaterialCourse.read(CardMotor.initial(), "B", binding.token, 1)
nil = SameMaterialGeometry.mount(cards, "A").mounted

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  AtRestStorybooking,
  CardRelationings,
  DirectedSleeve,
  HelicalNext,
  TerminalBearinging
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

%{head: %{"turn" => 2}, terminal: %{"turn" => 1}} = terminal = TerminalBearinging.read(cards)
nil = terminal.mounted_terminal
true = a.occurrence.identity == b.occurrence.identity
true = a.binding == b.binding
nil = a.sleeve
nil = a.pinning
nil = a.pointer
true = a.alongside.extent > 0
true = a.terminal.reservations.here == 0.01
true = abs(a.alongside.extent - 0.01) < 1.0e-9

first_helix = HelicalNext.reference()
station_a = HelicalNext.regarding(first_helix, "A")
station_b = HelicalNext.regarding(first_helix, "B")
true = length(station_a.stations) == 17
true = first_helix.mounted_wheel == nil and first_helix.gauge_station_binding == nil

inverse =
  Enum.zip_with(station_a.stations, station_b.stations, fn p, q ->
    norm(sub(p.point.regarded, CardRelationings.native_point(q.point.regarded, "B")))
  end)
  |> Enum.max()

true = inverse < 1.0e-9
{:error, onward_refusal} = HelicalNext.onward(cards)
true = onward_refusal =~ "entry"

from_receipt = fn pivot ->
  point =
    command.(first, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(first),
      "action" => "point",
      "along" => 0,
      "pivot" => pivot,
      "address" => [0, 0]
    })

  typed = draft.(point, "R SECOND · synthetic String", 1)

  selected =
    command.(typed, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(typed),
      "action" => "interpolate",
      "index" => 2
    })

  elect = FurnishingSurface.ordinary_proposal(selected, bearing)

  opened =
    command.(selected, "surface_open", %{
      "token" => FurnishingSurface.token(selected, elect),
      "bearing" => elect["bearing"]
    })

  current = TheatreStanding.current_turn(opened)
  %{binding: receipt} = SameMaterialSource.read(opened)
  same = SameMaterialCourse.read(opened, "A", receipt.token, 1)

  %{
    office: get_in(current, ["succession", "office"]),
    recorded: get_in(current, ["reciprocalSuccession", "interpolation", "fraction"]),
    carried: current["deformation"]["fraction"],
    readout_prepared: same.directed[:prepared],
    readout_carried: same.directed.phase,
    turn: current["index"]
  }
end

retained = from_receipt.(0)
fresh = from_receipt.(25)
0 = retained.carried
0.5 = retained.recorded
0.5 = fresh.carried

section = [[0.0, 0.0, 2.0], [1.0, 0.0, 2.0], [1.0, 1.0, 2.0], [0.0, 1.0, 2.0]]
edge = DirectedSleeve.trace([-1.0e-10, 0.5, 0.0], [-1.0e-10, 0.5, 1.0], section, "A")
2.0 = edge.hit.parameter
wrong = put_in(current, ["deformation", "fraction"], 0.5)
:unavailable = AtRestStorybooking.replay(wrong)
failure = DirectedSleeve.read(wrong, "A", a.terminal, a.pointer, a.crossing)
true = failure in [nil, :unavailable]

workload = fn ->
  for chart <- ~w(A B) do
    {AtRestGlass.paired_arcs(cards, chart),
     SameMaterialCourse.read(cards, chart, binding.token, 1)}
  end
end

expected = workload.()

measure = fn fnc ->
  {:reductions, before} = Process.info(self(), :reductions)
  {time, result} = :timer.tc(fnc)
  {:reductions, afterward} = Process.info(self(), :reductions)
  %{micros: time, reductions: afterward - before, result: result}
end

n = 7

tracecount = fn function ->
  {:call_count, count} = :erlang.trace_info(function, :call_count)
  count
end

ref_mfa = {HelicalNext, :reference, 0}
station_mfa = {HelicalNext, :regarding_station, 3}
:erlang.trace_pattern(ref_mfa, true, [:call_count])
:erlang.trace_pattern(station_mfa, true, [:call_count])
traced = workload.()
true = expected === traced
calls = %{reference: tracecount.(ref_mfa), regarding_station: tracecount.(station_mfa)}
:erlang.trace_pattern(ref_mfa, false, [:call_count])
:erlang.trace_pattern(station_mfa, false, [:call_count])

whole =
  for _ <- 1..n do
    %{result: ^expected} = row = measure.(workload)
    Map.delete(row, :result)
  end

# This is a bounded comparison of only the native helical projection work.
# Each pair uses the same exact fixed reference and acquired terminal.
tip = List.last(current["reciprocalSuccession"]["road"]["path"])

independent = fn ->
  for chart <- ~w(A B) do
    arc = HelicalNext.reference()

    station_rows =
      for selected <- arc.stations,
          do: HelicalNext.regarding_station(arc, chart, selected.index).station

    nearest =
      Enum.min_by(
        HelicalNext.reference().stations,
        &norm(sub(&1.point, tip))
      )

    {station_rows, nearest.index}
  end
end

shared_once = fn ->
  arc = HelicalNext.reference()

  nearest =
    Enum.min_by(
      arc.stations,
      &norm(sub(&1.point, tip))
    )

  for chart <- ~w(A B), do: {HelicalNext.regarding(arc, chart).stations, nearest.index}
end

same_output = independent.()
true = same_output === shared_once.()
true = Enum.all?(same_output, fn {_, index} -> index == a.terminal.nearest_sample end)

runs =
  for i <- 1..n do
    order =
      if rem(i, 2) == 1,
        do: [{:recompute, independent}, {:share, shared_once}],
        else: [{:share, shared_once}, {:recompute, independent}]

    Map.new(order, fn {name, probe} ->
      %{result: ^same_output} = row = measure.(probe)
      {name, Map.delete(row, :result)}
    end)
  end

IO.puts(
  Jason.encode!(%{
    fixture: %{
      turn: a.binding.turn,
      predecessor: a.binding.predecessor,
      same_file_order: true,
      physical_sleeve: a.sleeve,
      distinct_reservations: [a.terminal.reservations.here, a.alongside.extent],
      onward_refusal: onward_refusal
    },
    station: %{
      count: 17,
      chart_inverse: inverse,
      mounted_wheel: first_helix.mounted_wheel,
      gauge_binding: first_helix.gauge_station_binding
    },
    phase: %{
      retained: retained,
      new: fresh,
      wrong_return: failure,
      edge: Map.take(edge, [:position, :interval, :near_edge])
    },
    economy: %{
      full_a_b_calls: calls,
      full_a_b_samples: whole,
      subset_same_exact_output: true,
      subset_samples: runs,
      same_fixture: true,
      no_app_started: true
    }
  })
)
