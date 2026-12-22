# Pass the ordinary trace and output for 2460c05d, or one output for 43037f32.
if length(System.argv()) == 1 do
  [output] = System.argv()

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    HelicalNext
  }

  scene = AtRestScene.read()
  sources = Map.new(scene.things, &{&1.id, &1})
  cards = CardMotor.initial()

  context =
    BoundedStageOne.context(
      String.duplicate("0", 40),
      scene.geometry_revision,
      "test",
      %{turn: 0},
      cards
    )

  groundward = %{folder: nil, file: nil, acquired_file: nil}

  charts =
    Map.new(["A", "B"], fn chart ->
      {chart,
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship.curved_leaves}
    end)

  File.write!(output, Jason.encode!(charts))
  System.halt(0)
end

import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [sub: 2, norm: 1, dot: 2, cross: 2]

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge,
  CardMotor,
  CardThreshold,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  NinthPerch,
  OperativeStringing,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  RibbonSection,
  TheatreStanding,
  TransverseCircuit,
  TraversalingPurchase
}

[input, output] = System.argv()
browser = input |> File.read!() |> Jason.decode!()
build = "2460c05df4794653f2e67b163b5bcc60ed436119"
assert browser["build"] == build
assert browser["otherOwnerRemainedAtEnteringStanding"]
actual_marks = browser["result"]["marks"]
assert actual_marks["count"] == 31

tol = 1.0e-10
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
vb = fn [x, y, z] -> [x, z, -y] end

move = fn cards, action, input ->
  {:ok, result} =
    CardMotor.command(cards, :ft, action, Map.put(input, "holding", "two-leaves-native-control"))

  result
end

# Separate deterministic native fixture using the same text and exact /02,
# with its own synthetic File descriptor and guarded receipt.
id = InauguralComingAboard.prepared()
[_, second | _] = InauguralComingAboard.pockets(id)

{:ok, appointment} =
  InauguralComingAboard.prospect(id, second["key"], [0, 0], ResponsiveApproach.initial())

seated =
  CardMotor.initial()
  |> move.("inaugural_seat", %{})
  |> move.("inaugural_within", %{"direction" => 1})
  |> move.("inaugural_rooming", %{"door" => id})
  |> move.("inaugural_confirm", %{"lock" => appointment})
  |> move.("ordinary_aboard", %{})

assert TheatreStanding.current_turn(seated) == nil
assert FurnishingSurface.read(seated)["authoredMarks"] == nil

source = %{
  "path" => ["bounded-comparison"],
  "descriptor" => %{"id" => "xxv-164-31", "revision" => "synthetic-xxv-164"}
}

draft =
  seated
  |> move.("ordinary_text", %{
    "text" => Enum.map_join(actual_marks["marks"], & &1["mark"]),
    "turn" => "0",
    "draft_source" => source
  })
  |> move.("ordinary_square", %{"index" => 3})

assert FurnishingSurface.read(draft)["authoredMarks"]["count"] == 31

prepared =
  move.(draft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(draft),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })

proposal = FurnishingSurface.ordinary_proposal(prepared)
road = FurnishingSurface.road_registration(proposal)
prepared_section = HeadTailRegistration.read(proposal, road, nil)
cap = RibbonSection.head(proposal["plane"]["center"], nil)

prepared_budget =
  OperativeStringing.read(proposal, road, prepared_section, nil)
  |> OperativeStringing.budget(road, :prepared)

assert prepared_budget.receipt == nil
assert TheatreStanding.current_turn(prepared) == nil
assert road["receivingAddress"] == ["rooming:pretend/01/pocketing/02", [0, 0]]

token = FurnishingSurface.token(prepared, proposal)
filed = move.(prepared, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(filed)
receipt = turn["reciprocalSuccession"]
authored = receipt["authoredMarks"]
bound_head = receipt["authoredHead"]
assert turn["index"] == 1 and authored["count"] == 31
assert bound_head["address"] == 1
assert hd(authored["marks"])["identity"] == bound_head["identity"]
assert bound_head["revision"] == receipt["revision"]

term_section = receipt["headTail"]
read_b = HeadTailRegistration.acquired(turn, "B")
read_a = HeadTailRegistration.acquired(turn, "A")
assert read_b == HeadTailRegistration.acquired(turn, "B")
assert read_b.term == read_a.term and read_b.material == read_a.material
assert read_b.inverse_error < tol
assert norm(sub(a.(read_b.center), read_a.center)) < tol

wrong = put_in(turn, ["reciprocalSuccession", "ribbonSection", "revision"], "another-occurrence")
assert HeadTailRegistration.acquired(wrong, "B") == nil

assert {:error, _} =
         CardMotor.command(filed, :ft, "surface_open", %{
           "token" => token,
           "holding" => "two-leaves-native-control"
         })

assert {:error, "The same Letter refuses a duplicate roll."} =
         ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})

source = CardThreshold.source()
paths = source["paths"]
medium = TraversalingPurchase.medium()
[eye, _] = hd(medium["machinePiece"]["fittings"]["human-bearing"])
seat = medium["seat"]
groundward = medium["groundward"]
assert seat == [3, 1, -3]
assert eye == [3, 1.63, -3]
assert groundward == [3, 0, -3]
assert cap["bodilyOrigin"]["exactOrigin"] == nil
assert norm(sub(b.(seat), [6, 2.02, -0.6])) < tol

cage_face = Enum.take(cap["opening"], 4)
up = ProjectioningManifold.incidence(cage_face, groundward, [0, 1, 0])
refute up.inside
assert_in_delta up.parameter, 1.137711991, 1.0e-9
assert_in_delta hd(up.uv), 3.324614988, 1.0e-9
assert_in_delta List.last(up.uv), 4.334152407, 1.0e-9
slate_face = Enum.take(hd(paths["c-slate"]), 4)
slate = source["slate"]["center"]
mouth = cap["bodilyOrigin"]["mouth"]
slate_hit = ProjectioningManifold.incidence(slate_face, mouth, sub(slate, mouth))
assert slate_hit.inside
assert norm(sub(slate_hit.point, slate)) < tol

[r0, r1, _, r3] = cage_face
normal = cross(sub(r1, r0), sub(r3, r0))
hand = dot(normal, normal)
assert_in_delta hand, dot(cross(vb.(sub(r1, r0)), vb.(sub(r3, r0))), vb.(normal)), tol

budget =
  OperativeStringing.read(proposal, road, term_section, nil)
  |> OperativeStringing.budget(road, :filed)

assert budget.receipt == term_section["result"]
assert budget.stringing.issued == nil and budget.chaining.used == nil
assert read_b.mounted_thickness == nil

tail = term_section["tail"]
direction = sub(tail["point"], tail["from"])
receiver = turn["plane"]["corners"]

readback_b =
  ProjectioningManifold.incidence(Enum.map(receiver, b), b.(tail["from"]), vb.(direction))

assert readback_b.inside and abs(readback_b.parameter - 1) < tol
assert norm(sub(a.(readback_b.point), tail["point"])) < tol

[door_1, door_2 | _] = ResponsiveApproach.source()["doors"]
wrong_door = ProjectioningManifold.incidence(door_1["points"], eye, door_2["bearing"])
refute wrong_door.inside
assert InauguralComingAboard.pockets("ROOMING/02") == []
wall = TransverseCircuit.longhouse_wall()

wall_hits =
  for [left, right] <- Enum.chunk_every(road["path"], 2, 1, :discard) do
    ProjectioningManifold.incidence(wall.face["corners"], left, sub(right, left))
  end

refute Enum.any?(wall_hits, &match?(%{inside: true, parameter: t} when t >= 0 and t <= 1, &1))
monitor = ProjectioningManifold.reliable()["monitor"]
table = AtRestTableGauge.table()
ninth = NinthPerch.read()

native = %{
  build: build,
  points: %{
    seat: seat,
    sacral: medium["sacral"],
    eye: eye,
    center: groundward,
    old_medium_zero: medium["zero"],
    mouth: mouth,
    slate: slate,
    table: table.finished_table,
    cage: cap["openingCenter"],
    screen_guide: monitor["center"],
    ninth: NinthPerch.origin()
  },
  planes: %{
    slate: slate_face,
    cage: cage_face,
    screen_guide: monitor["corners"],
    near: paths["c-pane-near"],
    far: paths["c-pane-far"],
    table: table.support,
    screen_stock_bounds: Computatorium.native_world()["stock"]["cb:monitor"]["bounds"],
    table_stock_bounds: Computatorium.native_world()["stock"]["cb:table"]["bounds"],
    longhouse: wall.face["corners"],
    receiver: receiver
  },
  ninth: Map.take(ninth, [:source, :mounting]),
  sections: %{
    cage_center_up: up,
    slate_comparator: slate_hit,
    slate_to_cage: norm(sub(slate, cap["openingCenter"])),
    sample_min_cap_margin: cap["capRimMargins"] |> List.flatten() |> Enum.min(),
    selected_bodily_origin: cap["bodilyOrigin"]["exactOrigin"]
  },
  road_control: %{
    path: road["path"],
    address: road["receivingAddress"],
    tail_receiver_b: readback_b,
    tail_receiver_a: a.(readback_b.point),
    transverse_hand: nil,
    mounted_thickness: read_b.mounted_thickness,
    stock_issued: budget.stringing.issued,
    tether_used: budget.chaining.used,
    wall_hits: wall_hits
  },
  controls: %{
    wrong_occurrence_refused: true,
    duplicate_turn_refused: true,
    duplicate_roll_refused: true,
    survey_pocket_unbound: true,
    wrong_door: wrong_door
  }
}

File.write!(output, Jason.encode!(native))
