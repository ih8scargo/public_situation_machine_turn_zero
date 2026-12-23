# Run on the pinned executable with an isolated, already saved Tail B fixture.
# Reads only after authenticating the four synthetic profiles.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestConjoint,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardRelationings,
  ClaspedSections,
  EnFurnishing,
  FurnishingSurface,
  GroundwardUpstanding,
  HeldPurchase,
  HelicalNext,
  NinthPerch,
  OriginatingStanding,
  ProjectioningManifold,
  ResoundingReadiness,
  RetainedFifth,
  TerminalBearinging
}

alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

database = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr189_" <> _ = database
^database = System.fetch_env!("PSM_TEST_DATABASE")
{out, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(out)
"3b53c8db0ce529e773fc1ed65c15c46167eae20b" = build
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
[owner, visitor | _] = profiles
holding = "personal"
cards = Grounding.diorama_standing(owner.token).cards
[older, current] = cards["traversaling_purchase"]["turns"]
%{"index" => 1} = older
%{"index" => 2} = current
restep = AtRestRestep.read(cards, holding, nil)
nil = TerminalBearinging.read(Grounding.diorama_standing(visitor.token).cards)
transfer = TerminalBearinging.read(cards)

%{terminal: %{"turn" => 1}, head: %{"turn" => 2}, mounted_terminal: nil, landing_receipt: nil} =
  transfer

nil = TerminalBearinging.between(holding, older, %{current | "preceding" => 0})

true =
  older["reciprocalSuccession"]["needles"]["toward"] ==
    current["reciprocalSuccession"]["needles"]["from"]

digest = fn value ->
  :crypto.hash(:sha256, :erlang.term_to_binary(value, [:deterministic]))
  |> Base.encode16(case: :lower)
end

occurrences =
  for t <- [older, current] do
    receipt = t["reciprocalSuccession"]
    authored = AuthoredOrigin.for_material(cards, receipt["material"])
    file = authored["descriptor"]
    folder = authored["folderPath"]
    true = authored["authoredRevision"] == receipt["revision"]

    {:ok, _, fetched} =
      Grounding.ordinary_resources(owner.token, holding, folder, file["id"], 0,
        revision: file["revision"]
      )

    true = Map.take(file, ~w(id source revision)) == Map.take(fetched, ~w(id source revision))

    {:error, _} =
      Grounding.ordinary_resources(visitor.token, holding, folder, file["id"], 0,
        revision: "unrelated-source-revision"
      )

    %{
      turn: t["index"],
      file: Map.take(file, ~w(id source revision)),
      term: receipt["revision"],
      receipt_sha256: digest.(receipt),
      groundward_frame:
        Map.take(receipt["groundwardCoursing"]["originating"], ~w(chart source address phase))
    }
  end

expected_hashes = [
  "a36f558a0ec231d0d017eb1d10b970c00b56f11e8c23bfba91110bc0da5fe3e9",
  "688290887c8229a3f2870ef77a3bac5fb3f065ba7398570a2cb2872ac32c65cf"
]

^expected_hashes = Enum.map(occurrences, & &1.receipt_sha256)

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
context = BoundedStageOne.context(build, scene.geometry_revision, owner.owner, %{turn: 2}, cards)
folder = EnFurnishing.reference()
perch = NinthPerch.reciprocal_regard()
pointable = OriginatingStanding.read()["pointing"]

read_chart = fn chart ->
  fifth = FurnishingSurface.fifth_projection(chart)
  retained = RetainedFifth.read(cards, current, chart)
  %{previous: %{tail: pin}, pin: pin, purchase_from: pin} = tail = AcquiredTail.read(cards, chart)
  nil = tail.roundabout.supported_return
  nil = retained.purchase["fifthPoint"]
  4 = length(retained.purchase["four"])
  %{state: "acquired", turn: 2} = held = HeldPurchase.current(cards, chart, restep)
  groundward = GroundwardUpstanding.weaving(cards, restep, chart)
  true = groundward.acquired.turn == 2
  true = groundward.acquired.weaving["file"]["authoredRevision"] == List.last(occurrences).term

  true =
    groundward.acquired.weaving["file"]["file"]["revision"] ==
      List.last(occurrences).file["revision"]

  conjoint =
    AtRestConjoint.read(
      cards,
      sources,
      chart,
      %{folder: nil, file: nil, acquired_file: nil},
      basis,
      context
    )

  %{evidence: fifth_panel} = Enum.find(conjoint.fifth_regarding.studies, &(&1.id == "06"))
  nil = fifth_panel.actual_fifth
  nil = fifth_panel.actual_support
  true = fifth_panel.reference.toward == fifth.point
  direction = unit(fifth.offset)

  # Conditional Five fallback comparison. Its result is evidence of signed
  # transport only. The native read above must continue to report fifthPoint nil.
  delta = scale(direction, 0.01)
  terminal = add(fifth.point, delta)
  returned = sub(terminal, delta)
  cut = ProjectioningManifold.incidence(retained.purchase["four"], fifth.point, delta)
  pointable_line = Enum.map(pointable["outComparison"], &CardRelationings.point(&1, chart))
  pointable_direction = unit(sub(List.last(pointable_line), hd(pointable_line)))
  distinct_direction = dot(direction, pointable_direction)

  %{
    chart: chart,
    structural_five: fifth,
    structural_extent: norm(fifth.offset),
    panel: Map.take(fifth_panel, [:source, :actual_fifth, :actual_support, :surrounding_four]),
    registered_pointable: %{
      source: pointable["source"],
      line: pointable_line,
      extent: pointable["extent"],
      direction: pointable_direction,
      cosine_to_five: distinct_direction
    },
    conditional_only: %{
      from: fifth.point,
      direction: direction,
      displacement: delta,
      toward: terminal,
      length: norm(sub(terminal, fifth.point)),
      return_to_origin: returned,
      inverse_residual: norm(sub(returned, fifth.point)),
      finite_four: cut,
      within_segment: !!((cut && cut.inside && cut.parameter >= 0) and cut.parameter <= 1)
    },
    retained: %{
      prior_tail: tail.previous.tail,
      next_pin: pin,
      filed_return: tail.roundabout.filed_return,
      filed_return_inverse: tail.roundabout.return_inverse_residual,
      finite_sacral_return: tail.roundabout.supported_return,
      original_current_tail: tail.current.tail,
      exact_forward_frame: transfer.charts[chart]
    },
    groundward: %{
      same_file_term: true,
      signed_read: groundward.frame,
      turn: groundward.acquired.turn,
      source: groundward.source,
      held_state: held.state,
      locality: folder.locality
    }
  }
end

b = read_chart.("B")
a = read_chart.("A")
^b = read_chart.("B")
inverse = fn p, q -> norm(sub(p, CardRelationings.native_point(q, "B"))) end
disp_b = ClaspedSections.vector(a.conditional_only.displacement, "B")
forward_error = norm(sub(disp_b, b.conditional_only.displacement))
back_error = inverse.(a.conditional_only.toward, b.conditional_only.toward)
true = max(forward_error, back_error) < 1.0e-9
true = abs(a.conditional_only.length - 0.01) < 1.0e-9
true = abs(b.conditional_only.length - 0.01) < 1.0e-9
true = inverse.(a.retained.filed_return, b.retained.filed_return) < 1.0e-9
true = inverse.(a.retained.next_pin, b.retained.next_pin) < 1.0e-9
true = inverse.(perch.from, perch.fromB) < 1.0e-9

%{qualified_resounding: nil, operative_tone: nil, observationing_bell: nil} =
  ResoundingReadiness.cupping(cards, 2)

^saved = Enum.map(profiles, row)

evidence = %{
  build: build,
  charts: [b, a],
  occurrence_receipts: occurrences,
  exact_b_a_b: true,
  vector_forward_error: forward_error,
  endpoint_back_error: back_error,
  ninth_rail: perch,
  folder: Map.take(folder, [:authority, :locality, :groundward]),
  same_fixture_as_cr194: true,
  saved_rows_unchanged: 4,
  ordinary_inputs: "read-only",
  mounted_second_pin: nil,
  registered_ultimate_point: nil,
  joined_pointable_to_five: nil,
  no_new_turn: true
}

File.write!(System.fetch_env!("EARLINE_CR197_EVIDENCE"), [
  Jason.encode_to_iodata!(evidence, pretty: true),
  "\n"
])
