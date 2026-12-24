# Native read-only replay. Inputs are already saved Tail B synthetic fixtures.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestObservationaryNetting,
  AtRestBoundedFurnishing,
  BoundedStageOne,
  ProjectioningManifold,
  ProjectioningLaw,
  AtRestRestep,
  AtRestScene,
  AtRestTableGauge,
  AuthoredMarkAddresses,
  Bearingings,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ContinuityProduction,
  InscriptionResolution,
  ResoundingReadiness,
  ResoundingReceiver,
  TerminalBearinging,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

database = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr189_" <> _ = database
^database = System.fetch_env!("PSM_TEST_DATABASE")
{out, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(out)
"b722ae6df513b4c28a366cf95dd575c9b05003ca" = build
app = :public_situation_machine_turn_zero
Application.put_env(app, :dev_routes, true)

Application.put_env(app, :private_machine,
  database: database,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true
)

fixtures =
  for name <- ~w(EARLINE_CR130_FIXTURE EARLINE_CR190_FIXTURE) do
    System.fetch_env!(name) |> File.read!() |> Jason.decode!()
  end

[previous, pair] = fixtures

profiles =
  for name <- [previous["teacher"], previous["visitor"], pair["b"], pair["a"]] do
    {:ok, token} =
      CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    %{token: token, owner: CoStewardingProfile.active(token).owner_id}
  end

4 = length(Enum.uniq_by(profiles, & &1.owner))
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
saved = Enum.map(profiles, row)
[previous_owner, foreign, owner_b, owner_a] = profiles
holding = "personal"
sign = fn p, chart -> CardRelationings.point(p, chart) end
vector = &ClaspedSections.vector/2
same = fn p, q -> norm(sub(p, q)) < 1.0e-9 end
source = Map.new(AtRestScene.read().things, &{&1.id, &1})
crossing = Map.fetch!(source, "projectioning-crossing")
held = AtRestObservationaryNetting.reference(crossing, "field-side")
bar = Computatorium.reference()
table = AtRestTableGauge.table()
stock = ClaspedSections.table("A")
[tx, _, tz] = stock.center
{upper, lower} = {stock.top, stock.underside}
radius = stock.radius

footprint =
  for {dx, dz} <- [{-1, -1}, {-1, 1}, {1, 1}, {1, -1}],
      do: [tx + dx * radius, upper, tz + dz * radius]

upper_center = [tx, upper, tz]
true = abs(upper - lower - 0.04) < 1.0e-9

digest = fn value ->
  :crypto.hash(:sha256, :erlang.term_to_binary(value, [:deterministic]))
  |> Base.encode16(case: :lower)
end

read = fn profile, chart ->
  cards = Grounding.diorama_standing(profile.token).cards
  {:ok, state} = Grounding.read(profile.token)
  scope = [state["scope"], state["revision"], cards["sequence"]]
  line = ContinuityProduction.source_line(cards, holding, chart, profile.token, scope)
  ^line = ContinuityProduction.source_line(cards, holding, chart, profile.token, scope)
  nil = ContinuityProduction.source_line(cards, holding, chart, foreign.token, scope)
  %{course: %{filed: %{intervals: intervals, developed: developed}}} = line
  arc = Bearingings.arc(line.native, chart)
  reverse = Bearingings.arc(Enum.reverse(line.native), chart)
  true = abs(arc["developed"] - developed) < 1.0e-9
  true = abs(arc["developed"] - reverse["developed"]) < 1.0e-9
  true = arc["developed"] > arc["chord"]
  edges = Enum.zip(intervals, tl(intervals))

  {entry, exit} =
    Enum.max_by(edges, fn {left, right} -> norm(sub(left.tangent, right.tangent)) end)

  true = same.(entry.point, exit.from)

  current = List.last(cards["traversaling_purchase"]["turns"])
  receipt = current["reciprocalSuccession"]
  ledger = receipt["authoredMarks"]
  1 = ledger["extentPerMark"]
  nil = line.surfacing.mark_distance
  nil = line.succession.authored_mark_point
  tail = AcquiredTail.read(cards, chart)
  nil = tail.roundabout.supported_return
  restep = AtRestRestep.read(cards, holding, nil)
  {:error, no_election} = AtRestRestep.sweep(profile.token, cards, holding, nil, %{})
  flat = AtRestBoundedFurnishing.read("tables", cards, source, nil).tables["xt"]
  square = Enum.map(flat.corners, &sign.(&1, chart))
  [_, _, xt_normal] = Enum.map(flat.basis, &vector.(&1, chart))

  square_crossings =
    Enum.flat_map(intervals, fn i ->
      case ProjectioningManifold.incidence(square, i.from, sub(i.point, i.from)) do
        %{parameter: t} = hit when t >= 0 and t <= 1 -> [%{span: i.index, hit: hit}]
        _ -> []
      end
    end)

  peak = Enum.max(Enum.map(line.native, &Enum.at(&1, 1)))
  peak_gap = lower - peak
  true = peak_gap > 0

  [:turn, :registration] =
    Enum.filter([:turn, :registration], &Map.has_key?(line.exact_return, &1))

  [_, last_mark_coordinate] = line.course.interval

  cuts =
    intervals
    |> Enum.flat_map(fn interval ->
      normal = vector.([0, 1, 0], chart)
      point = sign.(upper_center, chart)
      delta = sub(interval.point, interval.from)
      den = dot(delta, normal)

      if abs(den) < 1.0e-10 do
        []
      else
        t = dot(sub(point, interval.from), normal) / den

        if t >= 0 and t < 1 do
          hit = add(interval.from, scale(delta, t))
          radial = norm(sub(hit, point))

          [
            %{
              segment: interval.index,
              parameter: t,
              point: hit,
              radial: radial,
              finite_annulus: radial >= stock.bore and radial <= radius
            }
          ]
        else
          []
        end
      end
    end)

  previews =
    for {move, pivot} <- [{"center", 0}, {"left", -9}, {"right", 9}, {"up", 0}, {"down", 0}] do
      view = AtRestObservationaryNetting.preview(cards, restep, held, chart, move, pivot)
      :pretend = view.election
      true = same.(view.target.point, sign.(held.target, chart))
      true = abs(norm(view.table.displacement) - 3) < 1.0e-9

      %{
        move: move,
        reference: view.reference,
        target: view.target,
        local_seat: view.seat,
        groundward: view.groundward,
        pittoning: view.pittoning,
        direction: view.tunneling.direction,
        crossing_cut: view.crossing.cut,
        table: view.table,
        seventh: view.seventh && Map.take(view.seventh, [:source, :cut, :segments]),
        bar_candidate:
          view.bar_candidate && Map.take(view.bar_candidate, [:station, :inverse_residual]),
        curvature: view.curvature && Map.take(view.curvature, [:held, :axis, :degrees, :lock])
      }
    end

  center = hd(previews)

  true =
    Enum.all?(
      previews,
      &(&1.reference == center.reference && &1.table.center == center.table.center &&
          &1.local_seat == center.local_seat && &1.groundward == center.groundward)
    )

  true = Enum.uniq_by(previews, & &1.direction) |> length() == 5
  nil = AtRestObservationaryNetting.preview(cards, restep, held, chart, "reverse-election", 0)

  %{qualified_resounding: nil, operative_tone: nil, observationing_bell: nil} =
    ResoundingReadiness.cupping(cards, line.turn)

  %{applied: false} = twist = ResoundingReadiness.twist(cards)
  receiver = ResoundingReceiver.read(TerminalBearinging.read(cards), current, nil)
  nil = receiver.mounting
  ^line = ContinuityProduction.source_line(cards, holding, chart, profile.token, scope)
  true = Enum.all?(line.collar.tracks, &(abs(&1.extent - 6) < 1.0e-9))

  signed_table = Enum.map(footprint, &sign.(&1, chart))

  %{
    chart: chart,
    stationary_xt_and_collar_references: line.collar.tracks,
    owner_hash: digest.(profile.owner),
    exact_source: line.exact_return,
    no_election_refusal: no_election,
    xt_square: %{
      source: flat.source,
      center: sign.(flat.center, chart),
      corners: square,
      normal: xt_normal,
      road_crossings: square_crossings
    },
    pocket: line.pocket,
    marks: %{
      count: ledger["count"],
      first: Enum.at(ledger["reservedMarkAddresses"], 0),
      last: List.last(ledger["reservedMarkAddresses"]),
      reservation: ledger["markDerivedExtent"],
      geometry_binding: line.surfacing.mark_distance,
      first_one_extent_gap: 1 - last_mark_coordinate
    },
    road: %{
      filed_developed: developed,
      reported_chord: arc["chord"],
      segment_count: length(intervals),
      corner: %{entrance: entry, departure: exit},
      first: hd(arc["path"]),
      last: List.last(arc["path"]),
      reverse_first: hd(reverse["path"]),
      reverse_last: List.last(reverse["path"]),
      inverse_residual: line.inverse_residual,
      prepared_prefix: line.course.interval
    },
    table: %{
      support: table.support.source,
      structural: sign.(table.structural_table, chart),
      finished: sign.(table.finished_table, chart),
      normal: vector.([0, 1, 0], chart),
      bounding_top: signed_table,
      enclosed_radius: radius,
      bore_radius: stock.bore,
      thickness: upper - lower,
      finite_road_intersections: cuts,
      underside_clearance_of_highest_road_knot: peak_gap,
      span: [lower, upper],
      flatness:
        Enum.max(
          Enum.map(
            signed_table,
            &abs(dot(sub(&1, sign.(upper_center, chart)), vector.([0, 1, 0], chart)))
          )
        )
    },
    comparisons: previews,
    receipt_sha256: digest.(receipt),
    filed_return: tail.roundabout.filed_return,
    mounted_sacral_return: nil,
    enrolled_cup: Map.take(receiver, [:presentation, :motion, :original_cup, :mounting]),
    twist: Map.take(twist, [:applied, :degrees, :supported_cup])
  }
end

b = read.(owner_b, "B")
a = read.(owner_a, "A")
^b = read.(owner_b, "B")
false = a.owner_hash == b.owner_hash
adjacent = read.(previous_owner, "B")
cards = Grounding.diorama_standing(previous_owner.token).cards

%{terminal: %{"turn" => 1}, head: %{"turn" => 2}, mounted_terminal: nil} =
  transfer = TerminalBearinging.read(cards)

%{previous: %{tail: pin}, pin: pin, purchase_from: pin} = AcquiredTail.read(cards, "B")

nil =
  TerminalBearinging.between(
    holding,
    Enum.at(cards["traversaling_purchase"]["turns"], 0),
    Map.put(List.last(cards["traversaling_purchase"]["turns"]), "preceding", 0)
  )

letters = InscriptionResolution.letters()
25 = length(letters)
25 = length(Enum.uniq_by(letters, & &1["id"]))
synthetic_region = %{"holding" => holding, "pocket" => b.pocket, "turn" => 1}

initial =
  AuthoredMarkAddresses.revise("AB", nil, synthetic_region, "CR-199 pure ledger comparator")

next =
  AuthoredMarkAddresses.revise("ABC", initial, synthetic_region, "CR-199 pure ledger comparator")

^next =
  AuthoredMarkAddresses.revise("ABC", next, synthetic_region, "CR-199 pure ledger comparator")

true = initial["marks"] == Enum.take(next["marks"], 2)

limit = TransverseRegarding.limit()

grades =
  for station <- -limit..limit do
    moved = TransverseRegarding.move_section(bar, %{bar_scan: station}, footprint)

    residual =
      Enum.zip_with(footprint, moved.inverse, fn p, q -> norm(sub(p, q)) end) |> Enum.max()

    true = residual < 1.0e-9
    %{station: station, degrees: moved.fold, grip: moved.grip, inverse: residual}
  end

horn = BoundedStageOne.phase_registration(source)

{:error, horn_refusal} =
  ProjectioningLaw.horn_release(horn, %{
    "receiver" => horn.receiver,
    "ship" => "approaching",
    "hand" => 1
  })

^saved = Enum.map(profiles, row)

evidence = %{
  build: build,
  owners: [b, a],
  adjacent: %{
    owner: adjacent.owner_hash,
    file: adjacent.exact_source,
    carried_prior_pin: pin,
    retained_receipt_hashes:
      Enum.map(cards["traversaling_purchase"]["turns"], &digest.(&1["reciprocalSuccession"])),
    prior_frame: transfer.charts["B"],
    unchanged_rows: 4
  },
  grades: grades,
  lettering:
    Enum.map(Enum.with_index(letters, 1), fn {letter, ordinal} ->
      Map.put(Map.take(letter, ~w(id letter word)), "ordinal", ordinal)
    end),
  append_retain_and_replay: true,
  ledger_comparator_counts: [2, 3, 3],
  native_airplane_distance: nil,
  passive_reference_fixed: true,
  horn_refusal: horn_refusal,
  onward_y_t: nil,
  same_occurrence_peer_cup_return: nil,
  no_new_turn: true
}

File.write!(System.fetch_env!("EARLINE_CR199_EVIDENCE"), [
  Jason.encode_to_iodata!(evidence, pretty: true),
  "\n"
])
