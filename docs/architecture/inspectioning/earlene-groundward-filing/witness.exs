# Exact-source, private disposable database and Cabinet only. See the Return for reproduction.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestNativeIII,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  ResponsiveApproach,
  TheatreStanding,
  TwoZeroLocalities,
  UpstandingRegarding
}

[output | args] = System.argv()
executable = "7da5cc0fc079b9426536b7c28b0c4153db8a8e10"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == executable
"psm_thirtieth_earlene_filing" = Repo.config()[:database]
55436 = Repo.config()[:port]
true = String.ends_with?(System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT"), "/cabinet")
owners = if args == [], do: [Ecto.UUID.generate(), Ecto.UUID.generate()], else: args
initial = CardMotor.initial()

for owner <- owners, into: [] do
  {:ok, folder} = Grounding.open_personal(owner, :ft)
  holding = folder["id"]

  {:ok, _, author} =
    Grounding.ordinary_resources(owner, holding, ["garden"], "garden-notes", 0)

  {:ok, _, adjacent} =
    Grounding.ordinary_resources(owner, holding, ["garden", "plans"], "garden-log", 0)

  {:error, :resource} =
    Grounding.ordinary_resources(owner, "work", ["accounting"], "work-instructions", 0)

  {:error, :resource} =
    Grounding.ordinary_resources(owner, holding, ["plans"], "garden-log", 0)

  {:error, :resource} =
    Grounding.ordinary_resources(owner, holding, ["garden"], "garden-notes", 0, revision: "stale")

  {:ok, before} = Grounding.read(owner)
  sequence = get_in(before, ["cardMotor", "sequence"]) || 0

  {:error, :resource} =
    Grounding.ordinary_resources(owner, holding, ["garden"], "garden-notes", 0,
      standing: [before["scope"], before["revision"], sequence + 1]
    )

  {:ok, ^before} = Grounding.read(owner)

  selected = %{"descriptor" => author, "path" => ["garden"]}
  other = %{"descriptor" => adjacent, "path" => ["garden", "plans"]}

  change = fn operation, data ->
    {:ok, cards} = Grounding.card_event(owner, :ft, operation, data, initial)
    cards
  end

  change.("ordinary_aboard", %{})

  acquire = fn number, bearing, text, selector ->
    drafted =
      change.("ordinary_text", %{
        "text" => text,
        "turn" => to_string(number),
        "draft_source" => selected
      })

    {:authored, ^author, ["garden"]} = AtRestConjoint.file_origin(drafted, nil)
    prepared = change.("ordinary_square", %{"index" => 3})
    proposal = FurnishingSurface.ordinary_proposal(prepared, bearing)

    packet = %{
      "bearing" => bearing,
      "token" => FurnishingSurface.token(prepared, proposal),
      "ordinary_source" => selector
    }

    {:error, _} = Grounding.card_event(owner, :tf, "surface_open", packet, initial)

    stale = put_in(selector, ["descriptor", "revision"], "sha256:altered")

    {:error, _} =
      Grounding.card_event(
        owner,
        :ft,
        "surface_open",
        %{packet | "ordinary_source" => stale},
        initial
      )

    change.("surface_open", packet)
  end

  persisted = fn ->
    {:ok, standing} = Grounding.read(owner)
    standing["cardMotor"]
  end

  acquire.(0, 0, " First synthetic TERM α ", selected)
  first = persisted.()
  turn_one = TheatreStanding.current_turn(first)
  {:acquired, ^author, ["garden"]} = AtRestConjoint.acquired_file_origin(first)
  acquire.(1, turn_one["bearing"] - 1.25, " Second synthetic TERM β ", other)
  next = persisted.()
  turn_two = TheatreStanding.current_turn(next)
  true = Enum.find(next["traversaling_purchase"]["turns"], &(&1["index"] == 1)) == turn_one
  {:acquired, ^adjacent, ["garden", "plans"]} = AtRestConjoint.acquired_file_origin(next)

  piece_one = first["piece"]
  piece_two = next["piece"]
  true = Enum.find(next["versions"], &(&1["id"] == piece_one["id"])) == piece_one

  {:ok, %{files: files_before}} = Grounding.cabinet(owner, :ft)
  2 = length(files_before)
  true = Enum.all?(files_before, &(&1.status == :verified))

  _raw_draft =
    change.("ordinary_text", %{
      "text" => "Third draft pending; prior TURN is held",
      "turn" => "2",
      "draft_source" => selected
    })

  pending = persisted.()
  {:authored, ^author, ["garden"]} = AtRestConjoint.file_origin(pending, nil)
  true = pending["piece"] == piece_two
  true = TheatreStanding.current_turn(pending) == turn_two
  {:ok, %{files: ^files_before}} = Grounding.cabinet(owner, :ft)

  {:error, _} =
    Grounding.card_event(
      owner,
      :ft,
      "conjoint_voice",
      %{"text" => "Fixture VOICING trial"},
      initial
    )

  {:error, no_bodily} = HelicalNext.onward(pending)
  {:ok, standing} = Grounding.read(owner)
  true = standing["cardMotor"] == pending

  scene = AtRestScene.read()
  sources = Map.new(scene.things, &{&1.id, &1})

  phase =
    BoundedStageOne.context(executable, scene.geometry_revision, holding, %{turn: 2}, pending)

  basis = HelicalNext.reference()
  read = fn chart -> AtRestConjoint.read(pending, sources, chart, %{}, basis, phase) end
  a = read.("A")
  b = read.("B")
  true = a == read.("A")
  true = a.material.identity == b.material.identity
  true = a.material.material_receipt == b.material.material_receipt
  true = a.material.native_bearing == b.material.native_bearing
  true = a.material.ordinary_resource["id"] == adjacent["id"]
  nil = a.computing.real_real.point
  nil = a.optical.opened.moving_pan_polygon

  state = UpstandingRegarding.initial()

  reference =
    UpstandingRegarding.source(
      pending,
      ResponsiveApproach.restore(get_in(pending, ["native", "A"]))
    )

  reciprocal =
    UpstandingRegarding.apply(reference, state, "grip", %{"token" => reference["token"]})

  returned = UpstandingRegarding.apply(reference, reciprocal, "return", %{})

  true =
    Map.delete(UpstandingRegarding.read(reference, state), "events") ==
      Map.delete(UpstandingRegarding.read(reference, returned), "events")

  native_pin = a.material.pin["point"]

  true =
    Enum.zip_with(
      CardRelationings.point(native_pin, "B"),
      b.material.pin["presented"],
      &abs(&1 - &2)
    )
    |> Enum.max() < 1.0e-11

  cycle =
    for door <- ResponsiveApproach.source()["doors"] do
      id = door["id"]
      registered = ResponsiveApproach.rooming(id)
      pockets = InauguralComingAboard.pockets(id)

      %{
        id: id,
        floor: registered["floorSource"],
        threshold: registered["thresholdSource"],
        bearing_a: registered["bearing"],
        locative_pockets: length(pockets)
      }
    end

  8 = length(cycle)
  8 = length(Enum.uniq_by(cycle, & &1.floor))
  [prepared | surveyed] = cycle
  true = prepared.locative_pockets > 0
  true = Enum.all?(surveyed, &(&1.locative_pockets == 0))
  nil = AtRestNativeIII.locative_receipts(pending).first

  %{
    executable: executable,
    synthetic: true,
    office: %{
      real_real: :no_world_point,
      real_pretend: a.computing.real_pretend.point,
      pretend_pretend: a.computing.pretend_pretend.point,
      pointer: TwoZeroLocalities.pointer(author)
    },
    files: %{
      draft_origin: Map.take(author, ~w(id source revision folder)),
      different_current_selector: Map.take(adjacent, ~w(id source revision folder)),
      turn_one_bound_file: get_in(turn_one, ~w(reciprocalSuccession ordinaryResource id)),
      turn_two_bound_file: a.material.ordinary_resource["id"],
      immutable_earlier_turn: true,
      verified_cabinet_turns: Enum.map(files_before, & &1.entry["turn"]) |> Enum.sort(),
      read_guards: ~w(wrong-root skipped-folder stale-revision stale-standing),
      writer_guards: ~w(reciprocal-write stale-source),
      provenance_discontinuity: true
    },
    signed: %{
      turn: a.material.identity["turn"],
      bearing: a.material.native_bearing,
      original_bearing: turn_one["bearing"],
      delta_bearing: a.material.native_bearing - turn_one["bearing"],
      pin_a: native_pin,
      pin_b: b.material.pin["presented"],
      actual_mount: a.material.pin["actualMount"],
      original_text_preserved: a.material.inscription == " Second synthetic TERM β ",
      draft_unchanged_after_read: true,
      exact_ab_return: true,
      no_bodily: no_bodily,
      ordinary_voicing_refused: true
    },
    roomings: cycle
  }
end
|> then(fn results ->
  true = Enum.uniq(results) |> length() == 1

  File.write!(
    output,
    Jason.encode!(%{isolated_holdings: length(results), replay: hd(results)}, pretty: true) <>
      "\n"
  )
end)
