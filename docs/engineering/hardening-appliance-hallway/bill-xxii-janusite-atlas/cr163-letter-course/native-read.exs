# MIX_ENV=test mix run --no-start --no-compile native-read.exs
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestClosure,
  AtRestConjoint,
  AtRestRestep,
  AtRestScene,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardThreshold,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  ProjectioningLaw,
  RibbonSection,
  SameMaterialSource,
  TheatreStanding
}

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(head)
true = executable == "7d1d0c15b0d8f269e2bfc2bb2def82e3b8a4f491"

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
[_first, second] = CardThreshold.source()["pockets"]
fresh = CardMotor.initial()

{:error, unmounted} =
  AtRestClosure.begin(fresh, "cr163-inert", %{subject: %{pocket: second["key"]}})

{:error, duplicate_roll} = ProjectioningLaw.horn_release(nil, %{"already_rolled" => true})

read = fn cards, holding, chart ->
  turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

  context =
    BoundedStageOne.context(executable, scene.geometry_revision, holding, %{turn: turn}, cards)

  AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context).tupleship
end

command = fn cards, op, data, holding ->
  {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(data, "holding", holding))
  next
end

fixture = fn owner, pivot, text ->
  holding = "cr163-public-synthetic-" <> owner

  source = %{
    "descriptor" => %{
      "id" => "cr163-file-" <> owner,
      "revision" => "lecture-fixture-1",
      "label" => "CR-163 synthetic " <> owner,
      "source" => "public constructed fixture"
    },
    "path" => ["cr163-public-synthetic", owner]
  }

  c = fn cards, op, params -> command.(cards, op, params, holding) end

  empty =
    fresh
    |> c.("ordinary_aboard", %{})
    |> c.("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
    |> c.("elect_pocket", %{"id" => second["key"]})

  written = c.(empty, "ordinary_text", %{"text" => text, "turn" => "0", "draft_source" => source})
  staged = c.(written, "ordinary_square", %{"index" => 3})

  pointing =
    c.(staged, "ordinary_regarding", %{
      "action" => "point",
      "along" => 0,
      "pivot" => pivot,
      "address" => [0, 0],
      "occasion" => FurnishingSurface.ordinary_occasion(staged)
    })

  reseated =
    pointing
    |> c.("leave_seat", %{})
    |> c.("take_seat", %{})

  plan = FurnishingSurface.ordinary_proposal(reseated)
  token = FurnishingSurface.token(reseated, plan)
  lock = AtRestRestep.cross_election(plan)
  params = %{"token" => token, "holding" => holding, "expected_elected_line" => lock}
  {:error, foreign} = CardMotor.command(reseated, :tf, "surface_open", params)

  moved =
    update_in(lock, ["plane", "corners", Access.at(0)], fn [x, y, z] -> [x + 0.25, y, z] end)

  {:error, shifted} =
    CardMotor.command(
      reseated,
      :ft,
      "surface_open",
      Map.put(params, "expected_elected_line", moved)
    )

  filed = c.(reseated, "surface_open", params)
  true = TheatreStanding.current_turn(filed)["index"] == 1
  {:error, repeat} = CardMotor.command(filed, :ft, "surface_open", params)
  restored = Jason.decode!(Jason.encode!(filed))
  retained = SameMaterialSource.read(filed)
  turn = TheatreStanding.current_turn(filed)
  receipt = turn["reciprocalSuccession"]
  ledger = receipt["authoredMarks"]
  true = TheatreStanding.current_turn(restored) == Jason.decode!(Jason.encode!(turn))
  true = SameMaterialSource.read(restored) != nil == (retained != nil)
  charts = if owner == "B", do: ["B", "A"], else: ["A", "B"]

  curve = fn cards, chart ->
    tube = read.(cards, holding, chart)

    %{
      chart: chart,
      geometry: tube.gallery_handle.gallery,
      handle: tube.gallery_handle.handle,
      regions: tube.five_seven,
      ray: tube.cage_ray,
      purchase: tube.reseating_purchase
    }
  end

  before = read.(reseated, holding, owner)
  true = before.reseating_purchase.acquired == nil
  after_views = Enum.map(charts, &curve.(filed, &1))

  true =
    Jason.decode!(Jason.encode!(curve.(restored, owner))) ==
      Jason.decode!(Jason.encode!(hd(after_views)))

  true = length(ledger["marks"]) == String.length(text)

  %{
    owner: owner,
    setup: "fresh synthetic File at /02, no persisted session",
    fitting_head: RibbonSection.head(plan["plane"]["center"], nil),
    ribbon_section: RibbonSection.section(FurnishingSurface.acquired_road(turn)),
    binding: %{
      turn: receipt["turn"],
      term: receipt["revision"],
      pocket: turn["aperture"],
      address: turn["address"],
      material: receipt["material"],
      file: ledger["source"]["descriptor"],
      road: ledger["road"]
    },
    authored_head: receipt["authoredHead"],
    native_face: "A",
    selected_mark: hd(ledger["marks"]),
    marks: ledger["marks"],
    strict_built_material_reader_available: retained != nil,
    retained_source: Map.take(receipt, ~w(headTail stringingCustody road authoredHead)),
    phases: %{
      before_save: get_in(FurnishingSurface.read(empty), ["authoredMarks", "count"]) || 0,
      after_save: FurnishingSurface.read(written)["authoredMarks"]["count"],
      approach:
        Map.take(FurnishingSurface.ordinary_proposal(pointing), ~w(from pocket address bearing)),
      reseating: before.reseating_purchase.prepared,
      acquired_before: nil,
      lock: lock,
      after_turn: 1,
      exact_json_rehydration: true
    },
    signed_views: after_views,
    refusals: %{foreign_face: foreign, displaced_receiver: shifted, duplicate: repeat}
  }
end

b_text = "B HERE FOR RETURN"
a_text = String.slice("A THROUGH THIS ONE LETTER HERE NOW", 0, 31)
true = String.length(b_text) == 17 and String.length(a_text) == 31
b = fixture.("B", 10, b_text)
a = fixture.("A", 9, a_text)
true = a.binding.term != b.binding.term

true =
  CardRelationings.native_point(
    a.fitting_head["openingCenter"] |> CardRelationings.point("B"),
    "B"
  )
  |> Enum.zip_with(a.fitting_head["openingCenter"], &abs(&1 - &2))
  |> Enum.max() < 1.0e-9

{:ok, diameter} = AtRestTableGauge.table_reference(fresh, "table-left", "table-right")

IO.puts(
  Jason.encode!(%{
    executable: executable,
    geometry: scene.geometry_revision,
    fixtures: [b, a],
    table: diameter,
    measures: Computatorium.measures(),
    refusals: %{unmounted_reclasp: unmounted, duplicate_roll: duplicate_roll},
    standalone_speech: "unexecuted",
    live_writes: 0,
    live_advances: 0
  })
)
