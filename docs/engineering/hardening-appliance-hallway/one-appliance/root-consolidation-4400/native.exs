alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  EncompassingCards,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

build = "241d61a88a580ba00dc1bfe206568cb56e92a969"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(head)
scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})
initial = CardMotor.initial()
filing_path = "priv/grounding/eighteenth/configurationings.json"
filing = filing_path |> File.read!() |> Jason.decode!()
root_things = filing["things"]

context = %{
  revision: build,
  geometry_revision: scene.geometry_revision,
  scope: "isolated proof",
  owner_scope: "synthetic",
  turn: 0,
  draft_digest: "synthetic"
}

chart = &CardRelationings.point(&1, "B")
segment = fn rows -> [hd(rows), List.last(rows)] end

pairs =
  for ordinal <- 0..9 do
    {:ok, elected} = CardMotor.command(initial, :ft, "card", %{"ordinal" => ordinal})
    true = TheatreStanding.current_turn(elected) == TheatreStanding.current_turn(initial)

    modes =
      for side <- ["A", "B"] do
        raw = CardMotor.face(ordinal, side)
        view = CardMotor.view(elected, side)

        read = fn mode ->
          params =
            context
            |> Map.new(fn {key, value} -> {Atom.to_string(key), value} end)
            |> Map.merge(%{
              "ordinal" => ordinal,
              "chart" => side,
              "mode" => mode,
              "elected" => true,
              "source" => raw["id"]
            })

          {:ok, result} = EncompassingCards.read(params, context, things)
          result
        end

        thing = read.("thing")
        ^thing = read.("pretending")
        true = raw["object"] == view.subject["id"]
        true = root_things[raw["object"]] == view.subject

        %{
          side: side,
          native_object: raw["object"],
          resolved_subject: view.subject["id"],
          subject_point: view.subject["point"],
          native_card: raw["id"],
          reciprocal_card: raw["returnTo"],
          native_source: raw["source"],
          native_primary: raw["paths"] |> hd() |> segment.(),
          served_thing: thing.thing,
          served_anchor: thing.anchor,
          served_anchor_source: thing.anchor_source,
          served_primary: [thing.direction.from, thing.direction.toward],
          observations: Enum.map(thing.observations, &Map.take(&1, [:label, :source, :points])),
          story_digest: thing.story_digest,
          bow:
            if(thing.bow,
              do: Map.put(Map.drop(thing.bow, [:points]), :endpoints, segment.(thing.bow.points))
            )
        }
      end

    [a, b] = modes
    true = a.native_card == b.reciprocal_card and b.native_card == a.reciprocal_card
    true = a.native_object == b.native_object and a.served_thing == b.served_thing
    true = a.story_digest == b.story_digest

    %{
      ordinal: ordinal,
      a: a,
      b: b,
      served_anchor_frame: %{
        world_point: a.served_anchor,
        b_chart_required_if_displayed: chart.(a.served_anchor)
      },
      served_primary_b_transform_residual:
        Enum.zip_with(a.served_primary, b.served_primary, &norm(sub(chart.(&1), &2)))
        |> Enum.max()
    }
  end

eight = Enum.at(pairs, 8)
nine = Enum.at(pairs, 9)
true = eight.a.native_object == "ninth" and nine.a.native_object == "ninth"
true = eight.a.resolved_subject == nine.a.resolved_subject
true = eight.a.served_thing == "bow-string" and nine.a.served_thing == "ninth-perch"
true = eight.a.served_primary != eight.a.bow.endpoints
true = eight.b.served_primary != eight.b.bow.endpoints
true = eight.a.served_anchor_source == eight.a.native_card

{:ok, view_a} = CardMotor.command(initial, :ft, "card", %{"ordinal" => 8})
{:ok, view_b} = CardMotor.command(view_a, :tf, "card", %{"ordinal" => 9})
true = TheatreStanding.current_turn(view_b) == TheatreStanding.current_turn(initial)
native_perch = things["ninth-perch"].registration.perch

report = %{
  build: build,
  geometry: scene.geometry_revision,
  filing_revision: filing["revision"],
  native_filing_path: filing_path,
  pairs: pairs,
  control: %{
    historical_ninth: Map.take(root_things["ninth"], ~w(id point registeredAddress filing)),
    exact_ninth_flat: Map.take(native_perch, [:source, :origin]),
    exact_ninth_eighth_optical_target: native_perch.eighth_reference,
    old_center_to_physical_flat: norm(sub(root_things["ninth"]["point"], native_perch.origin)),
    eight_same_subject_as_nine: true,
    the_reader_has_a_different_named_eight: true,
    native_turn_unchanged: true
  }
}

IO.puts(Jason.encode!(report))
