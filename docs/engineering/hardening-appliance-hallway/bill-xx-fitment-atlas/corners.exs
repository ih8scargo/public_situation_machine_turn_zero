# Run on the held application with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  Bearingings,
  CardMotor,
  CardRelationings,
  ProjectioningManifold
}

alias PublicSituationMachineTurnZero.Workshop.{ComingAboardAppliance, GeometryExploration}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2]

refs = GeometryExploration.references()
r05 = fn id -> Enum.find(refs, &(&1.id == "diagonal-" <> id)).points end
measure = GeometryExploration.current_turn_measure()
true = measure.points == r05.("B")
false = Enum.reverse(r05.("A")) == r05.("B")
true = abs(measure.actual_length - 6 * :math.sqrt(2)) < 1.0e-12
true = measure.center == [3, 3, 0]

reliable = ProjectioningManifold.reliable()["here"]
[origin | _] = reliable["corners"]
[u, v, n] = reliable["basis"]
m = fn [x, y] -> origin |> add(scale(u, x)) |> add(scale(v, y)) end
point = &CardRelationings.point(&1, "B")
source_inverse = &CardRelationings.native_point(&1, "B")
subtract = &sub(&1, &2)

center = m.([2, 2])
true = center == reliable["center"]

rows = [
  {"LL", "XT", "UL", "XT TOWARD XT", [0, 0]},
  {"UL", "XT", "UR", "XT TOWARD YT", [0, 4]},
  {"UR", "YT", "LR", "YT TOWARD YT", [4, 4]},
  {"LR", "YT", "LL", "YT TOWARD XT", [4, 0]}
]

entrances =
  for {id, side, next, relation, uv} <- rows do
    from = m.(uv)
    toward = center
    b_from = point.(from)
    b_toward = point.(toward)
    true = norm(subtract.(source_inverse.(b_from), from)) < 1.0e-12
    true = norm(subtract.(source_inverse.(b_toward), center)) < 1.0e-12
    true = abs(norm(sub(toward, from)) - 2 * :math.sqrt(2)) < 1.0e-12

    %{
      id: id,
      source_side: side,
      next_perimeter: next,
      relation: relation,
      local: uv,
      approach_uv: sub([2, 2], uv),
      chart_a: %{from: from, toward: toward, vector: sub(toward, from)},
      chart_b: %{from: b_from, toward: b_toward, vector: sub(b_toward, b_from)},
      bearing_office: "OVER ACROSS",
      scope: "signed HERE reference correspondence, no live corner admission"
    }
  end

true = Enum.map(entrances, & &1.chart_a.from) |> Enum.uniq() |> length() == 4
true = Enum.map(entrances, & &1.chart_a.vector) |> Enum.uniq() |> length() == 4
true = Enum.map(entrances, & &1.chart_b.toward) |> Enum.uniq() |> length() == 1
true = Enum.map(entrances, & &1.chart_a.from) |> Enum.sort() == Enum.sort(reliable["corners"])

# Re-expression and the existing role-swapping word office are distinct native calls.
probe = hd(entrances).chart_a
word_b = Bearingings.word_standing(probe.from, probe.toward, "B")
true = word_b["HERE"] == point.(probe.toward)
true = word_b["THERE"] == point.(probe.from)

st = CardMotor.initial()
sweep = %{"token" => "unissued", "face" => "A", "from" => [300, 60], "toward" => [302, 120]}
{:error, no_lock} = AtRestRestep.sweep(nil, st, nil, nil, sweep)

cab = ComingAboardAppliance.new()

%{diagonal: "B"} =
  diagonal_b = ComingAboardAppliance.operate(cab, "diagonal", %{"selection" => "B"})

^diagonal_b = ComingAboardAppliance.operate(diagonal_b, "diagonal", %{"selection" => "reverse-A"})

^diagonal_b =
  ComingAboardAppliance.operate(diagonal_b, "corner-entry", %{"corner" => "LL"})

out = %{
  method:
    "native R05, reliable HERE, signed chart and originating sweep readbacks; four entrance paths are a detached reference comparison",
  reliable_here: reliable,
  chart_b_center: point.(center),
  coordinate_bases: %{
    a: [u, v, n],
    b: Enum.map([u, v, n], &sub(point.(add(origin, &1)), point.(origin)))
  },
  r05_trial: %{
    a: r05.("A"),
    b: r05.("B"),
    frame: measure.frame,
    length: measure.actual_length,
    center: measure.center
  },
  local_diagonals: %{a: [[0, 0], [4, 4]], b: [[0, 4], [4, 0]], chord: 4 * :math.sqrt(2)},
  entrances: entrances,
  controls: %{
    reverse_a_is_b: false,
    originating_sweep_without_lock: no_lock,
    b_word_office_swaps_endpoints: true,
    mounted_stock: nil,
    independent_b_here: nil,
    incoming_corner_event_native: nil,
    native_b_election_and_invalid_alias_preserve_state: true
  }
}

IO.puts(Jason.encode!(out, pretty: true))
