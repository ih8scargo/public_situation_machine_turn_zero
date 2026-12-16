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
  AtRestStorybooking,
  ConditionalCorrespondencing,
  ProjectioningLaw,
  ReciprocalWedging,
  VisitingTupleShip
}

{:ok, signed} = AtRestStorybooking.replay(current)
pose = ResponsiveApproach.restore(seated["native"]["A"])
visitor = put_in(seated, ["native", "A"], %{pose | human_pivot: 31})
plane = Map.take(current["plane"], ~w(center basis corners))
vision = VisitingTupleShip.regard(visitor, "B", plane, signed["carried"])
opposite = VisitingTupleShip.regard(visitor, "A", plane, signed["carried"])
reference = VisitingTupleShip.regard(seated, "B", plane, signed["carried"])
true = vision.rays["eye"].origin != vision.rays["light"].origin
true = vision.rays["eye"].origin != reference.rays["eye"].origin
true = vision.wedging.inverse < 1.0e-9
true = opposite.wedging.inverse < 1.0e-9
true = vision.wedging.openings == opposite.wedging.openings

for office <- ~w(eye light) do
  ray = vision.rays[office]
  true = Enum.all?(ray.aimed.uv, &(abs(&1 - 0.5) < 1.0e-9))
  false = ray.through_perch
  true = ray.seventh_position in ["endpoint", "through"]
  [x, y, z] = vision.wedging.offices[office].origin
  [u, v, w] = opposite.wedging.offices[office].origin
  true = :math.sqrt((x - u) ** 2 + (y - v) ** 2 + (z - w) ** 2) < 1.0e-9
end

true =
  ReciprocalWedging.common(vision.wedging, reference.wedging) ==
    ReciprocalWedging.common(reference.wedging, vision.wedging) or
    Enum.all?(~w(eye light), fn office ->
      l = ReciprocalWedging.common(vision.wedging, reference.wedging)[office].perch
      r = ReciprocalWedging.common(reference.wedging, vision.wedging)[office].perch
      (is_nil(l) and is_nil(r)) or (l && r && abs(l.area - r.area) < 1.0e-9)
    end)

story = %{
  phase: "prepared",
  chart: "A",
  term: binding.term,
  order: binding.reservation.digest,
  turn: 1
}

no_request =
  ConditionalCorrespondencing.own(
    story,
    %{token: "probe", pending_buttoning: nil},
    nil,
    next_stage
  )

gallery =
  ConditionalCorrespondencing.own(
    story,
    %{token: "probe", pending_buttoning: nil},
    "probe",
    next_stage
  )

cup =
  ConditionalCorrespondencing.own(
    story,
    %{token: "probe", pending_buttoning: %{"synthetic" => true}},
    "probe",
    next_stage
  )

false = no_request.requested
nil = no_request.twist
true = gallery.requested
false = gallery.buttoned
nil = gallery.twist
true = cup.buttoned
false = cup.twist.applied

nil =
  ConditionalCorrespondencing.own(
    story,
    %{token: "probe", pending_buttoning: nil},
    "stale",
    next_stage
  )

nil =
  ConditionalCorrespondencing.own(
    %{story | chart: "B"},
    %{token: "probe", pending_buttoning: nil},
    "probe",
    next_stage
  )

{:error, duplicate} =
  ProjectioningLaw.horn_release(%{receiver: "here"}, %{"already_rolled" => true})

{:error, held} =
  ProjectioningLaw.horn_release(%{receiver: "here"}, %{
    "receiver" => "here",
    "ship" => "approaching",
    "hand" => 1
  })

{:error, wrong} = ProjectioningLaw.horn_release(%{receiver: "here"}, %{"receiver" => "elsewhere"})

da = a.directed
db = b.directed
nil = da.mounted
nil = db.mounted
true = da.phase == db.phase

true =
  Enum.map(da.fashioning, & &1.seventh.position) == Enum.map(db.fashioning, & &1.seventh.position)

true = Enum.map(da.regarding, & &1.position) == Enum.map(db.regarding, & &1.position)

summary = fn row ->
  %{
    fashioning:
      Enum.map(
        row.fashioning,
        &{&1.office, &1.seventh.position, &1.seventh_first, &1[:finite] && &1.finite.area}
      )
      |> Enum.map(&Tuple.to_list/1),
    regarding: Enum.map(row.regarding, & &1.position),
    center: row.center.position,
    road: row.road.position,
    toes: Enum.map(row.toes, & &1.position),
    lattice: Enum.map(row.lattice, & &1.position),
    phase: row.phase,
    mounted: row.mounted
  }
end

IO.puts(
  Jason.encode!(%{
    order_and_source: %{isolated_turn: 2, prior: 1, duplicate_refused: true, exact_return: true},
    distinct_pose: %{
      pivot: vision.pivot,
      local_inverse: vision.wedging.inverse,
      ray_cut_parameters:
        Map.new(vision.rays, fn {office, ray} ->
          {office,
           %{
             aimed: ray.aimed.uv,
             perch: ray.through_perch,
             seventh: ray.through_seventh,
             seventh_position: ray.seventh_position,
             seventh_parameter: ray.seventh.parameter,
             parameters: Enum.map(ray.openings, &(&1 && &1.parameter))
           }}
        end),
      same_local_openings_across_charts: true
    },
    conditional_read: %{
      without_request: no_request.disposition,
      without_buttoning: gallery.disposition,
      with_synthetic_ticket: cup.disposition,
      applied: cup.twist.applied,
      stale_refused: true,
      b_refused: true,
      duplicate_roll: duplicate,
      mounted_release: held,
      wrong_receiver: wrong
    },
    directed_sleeve: %{a: summary.(da), b: summary.(db)}
  })
)
