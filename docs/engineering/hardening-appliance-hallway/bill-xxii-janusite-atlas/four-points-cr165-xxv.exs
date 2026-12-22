import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  SeatEqualization,
  TheatreMotor,
  TheatreStanding,
  TraversalingPurchase
}

[output] = System.argv()
base = CardMotor.initial()

defmodule CR165Probe do
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, TheatreStanding}
  import ExUnit.Assertions

  def regarding(n, chart) do
    role = if chart == "A", do: :ft, else: :tf
    face = CardMotor.face(n, chart)
    {:ok, state} = CardMotor.command(CardMotor.initial(), role, "card", %{"ordinal" => n})
    view = CardMotor.view(state, chart)
    assert is_nil(TheatreStanding.current_turn(state))
    assert hd(state["events"])["consequential"] == false
    path = hd(face["paths"])
    advanced = CardMotor.command(state, role, "next", %{})

    effect =
      case advanced do
        {:ok, after_read} ->
          assert is_nil(TheatreStanding.current_turn(after_read))
          assert hd(after_read["events"])["consequential"] == false

          %{
            status: "PRETEND adjacent Card",
            ordinal: after_read["ordinal"],
            reading: hd(after_read["events"])["reading"]
          }

        {:error, reason} ->
          %{status: "refused", reason: reason}
      end

    {:error, refusal} = CardMotor.command(state, role, "surface_open", %{})

    %{
      source:
        Map.take(face, ~w(id title office object course source filing standing returnTo related
        register anchoredTurnIndex profileAuthority)),
      from: view.from,
      path_from: hd(path),
      path_toward: List.last(path),
      card_pointer: view.cob,
      control_operations: view.account["accepted"],
      counterpart: view.counterpart["id"],
      display_authority: view.authority,
      support: %{
        floor: view.floor["id"],
        handle: view.handle,
        prior: view.previous && view.previous["id"]
      },
      subject: view.subject && Map.take(view.subject, ~w(id point name)),
      next: effect,
      unsupported_material_opening: refusal,
      material_turn: nil
    }
  end

  def move(cards, action, input) do
    {:ok, next} =
      CardMotor.command(cards, :ft, action, Map.put(input, "holding", "bounded-cr165"))

    next
  end
end

cards =
  for n <- 0..9 do
    a = CR165Probe.regarding(n, "A")
    b = CR165Probe.regarding(n, "B")
    assert a.counterpart == b.source["id"]
    assert b.counterpart == a.source["id"]
    %{ordinal: n, A: a, B: b}
  end

assert {:error, _} =
         CardMotor.command(base, :ft, "ordinary_station", %{
           "holding" => "bounded-cr165",
           "count" => 2,
           "predicate" => "seated",
           "revision" => "absent"
         })

assert {:error, _} =
         TheatreMotor.command(base, "A", "theatre_rule", %{
           "holding" => "bounded-cr165",
           "condition" => "seated",
           "effect" => "footing"
         })

assert {:error, _} = AtRestRestep.sweep(nil, base, "personal", %{}, %{})
seated = SeatEqualization.command(base, "take_seat")
puffed = SeatEqualization.command(seated, "puff_seat")
assert SeatEqualization.read(puffed)["equalized"]
assert TheatreStanding.current_turn(puffed) == nil
assert {:error, _} = AtRestRestep.sweep(nil, puffed, "personal", %{}, %{})

door = InauguralComingAboard.prepared()
[_, pocket | _] = InauguralComingAboard.pockets(door)

{:ok, lock} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

draft =
  base
  |> CR165Probe.move("inaugural_seat", %{})
  |> CR165Probe.move("inaugural_within", %{"direction" => 1})
  |> CR165Probe.move("inaugural_rooming", %{"door" => door})
  |> CR165Probe.move("inaugural_confirm", %{"lock" => lock})
  |> CR165Probe.move("ordinary_aboard", %{})
  |> CR165Probe.move("ordinary_text", %{
    "text" => "A repeated A · same signed File",
    "turn" => "0",
    "draft_source" => %{
      "path" => ["bounded-comparison"],
      "descriptor" => %{"id" => "cr165", "revision" => "synthetic-comparison"}
    }
  })
  |> CR165Probe.move("ordinary_square", %{"index" => 3})

prepared =
  CR165Probe.move(draft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(draft),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })

proposal = FurnishingSurface.ordinary_proposal(prepared)
assert FurnishingSurface.ordinary_ready?(prepared, proposal)
off_seat = SeatEqualization.command(prepared, "leave_seat")
refute FurnishingSurface.ordinary_ready?(off_seat, proposal)

branches =
  for condition <- ["seated", "purchase"],
      branch <- ["single", "presence", "and", "or", "through"] do
    command = %{
      "holding" => "bounded-cr165",
      "count" => 2,
      "predicate" => condition,
      "revision" => proposal["draftDigest"],
      "branch" => branch,
      "effect" => "return"
    }

    {:ok, next} = CardMotor.command(prepared, :ft, "ordinary_station", command)
    assert TheatreStanding.current_turn(next) == nil
    assert {:error, _} = CardMotor.command(prepared, :tf, "ordinary_station", command)
    {:ok, repeated} = CardMotor.command(next, :ft, "ordinary_station", command)
    assert TheatreStanding.current_turn(repeated) == nil
    first = hd(next["events"])["reading"]
    assert hd(repeated["events"])["reading"] == first
    assert hd(next["events"])["consequential"] == false
    first
  end

assert {:error, _} = ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})

scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    String.duplicate("0", 40),
    scene.geometry_revision,
    "test",
    %{turn: 0},
    base
  )

reference = HelicalNext.reference()
scope = %{folder: nil, file: nil, acquired_file: nil}

views =
  Map.new(["A", "B"], fn side ->
    reading = AtRestConjoint.read(base, things, side, scope, reference, context)
    gallery = reading.tupleship.groundward_gallery
    sections = reading.tupleship.curved_leaves

    {side,
     %{
       hips: gallery.hips,
       seat_back: Map.take(sections.references, [:seat_back_front, :seat_back_rear]),
       anatomy: EmbodiedRegarding.read(0, "monitorPlane", nil, side),
       qualifying: %{transfer: sections.physical_transfer, twist: sections.physical_twist}
     }}
  end)

medium = TraversalingPurchase.medium()
native = CardThreshold.source()
witness = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
body = witness |> File.read!() |> Jason.decode!() |> Map.fetch!("datum")

out = %{
  build: "484ae68623f7d7994bdce5d42d2f8c789053c653",
  seal: "49f52f94eb436fd78af469b7065ecb4fcd606fae",
  anatomy: views,
  body_fittings: Map.take(medium["machinePiece"]["fittings"], ~w(human-bearing main-projection)),
  head: %{
    point: body["head"],
    source: witness <> "#/datum/head",
    anatomical_Eyes: nil,
    mounted_FOR_Head_to_Eye: nil
  },
  stock: Computatorium.native_world()["stock"]["cb:monitor"]["bounds"],
  slate: Enum.take(hd(native["paths"]["c-slate"]), 4),
  mathematical_screen: ProjectioningManifold.reliable()["monitor"],
  registered_card_eye_sources: CardMotor.source()["pairedEyes"],
  motors: cards,
  conditionings: %{
    native_legacy: TheatreMotor.operations(),
    tested: branches,
    nonsigned_card_and_cross_refused: true,
    unseated_readiness_refused: true,
    seated_no_lock_refused: true,
    duplicate_roll_refused: true,
    native_turn_for_all_controls: nil
  }
}

File.write!(output, Jason.encode!(out))
