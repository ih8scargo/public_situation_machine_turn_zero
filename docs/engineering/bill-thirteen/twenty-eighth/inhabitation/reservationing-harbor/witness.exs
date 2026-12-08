# Run from the exact d4c0654 checkout with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  HarborGauge,
  HarborMouthing,
  InauguralComingAboard,
  OriginatingStanding,
  ResponsiveApproach,
  RibbonSection,
  TheatreStanding,
  TwoArrows
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, dot: 2, norm: 1]

eps = 1.0e-9
near = fn a, b -> assert norm(sub(a, b)) < eps end
to_b = &CardRelationings.point(&1, "B")
to_a = &CardRelationings.native_point(&1, "B")
vector_b = &sub(to_b.(&1), to_b.([0, 0, 0]))
extent = &norm(sub(Enum.at(&1, 1), hd(&1)))

crossing = CivicInstrument.source()["cross"]["point"]
head = RibbonSection.head(crossing, nil)
cage = head["openingCenter"]
[zero, one | _] = head["opening"]
near.(cage, head["toe"])
assert_in_delta norm(sub(one, zero)), 0.3, eps

zero_one =
  for {label, points} <- [{"ZERO to ONE", [zero, one]}, {"ONE toward mouth center", [one, cage]}] do
    [from, toward] = points
    b = Enum.map(points, to_b)
    Enum.zip_with(points, b, fn a, reciprocal -> near.(a, to_a.(reciprocal)) end)

    %{
      office: label,
      points_a: points,
      points_b: b,
      vector_a: sub(toward, from),
      vector_b: vector_b.(sub(toward, from)),
      extent: extent.(points)
    }
  end

# Native inaugural Confirmationing and separate subsequent material acquisition.
holding = "reservationing-harbor-synthetic"

command = fn cards, operation, data ->
  CardMotor.command(cards, :ft, operation, Map.put(data, "holding", holding))
end

{:ok, seated} = command.(CardMotor.initial(), "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{"direction" => 1})
{:ok, roomed} = command.(within, "inaugural_rooming", %{"door" => "ROOMING/01"})
before = OriginatingStanding.table(roomed, FurnishingSurface.ordinary_proposal(roomed))
id = hd(InauguralComingAboard.pockets("ROOMING/01"))["key"]

{:ok, lock} =
  InauguralComingAboard.prospect("ROOMING/01", id, [0, 0], ResponsiveApproach.initial())

assert {:error, _} =
         command.(roomed, "inaugural_confirm", %{"lock" => %{lock | "bearing" => -179}})

{:ok, confirmed} = command.(roomed, "inaugural_confirm", %{"lock" => lock})
assert InauguralComingAboard.phase(confirmed) == "confirmed"
assert is_nil(TheatreStanding.current_turn(confirmed))

assert OriginatingStanding.table(confirmed, FurnishingSurface.ordinary_proposal(confirmed))[
         "acquired"
       ] == []

{:ok, drafted} = command.(confirmed, "ordinary_text", %{"text" => "G", "turn" => "0"})
{:ok, elected} = command.(drafted, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(elected)
token = FurnishingSurface.token(elected, proposal)
{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
assert {:error, _} = command.(acquired, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
material = acquired["piece"]["id"]

# Compare the ordinary Harbor offices with expressly synthetic file evidence.
candidate = HarborMouthing.candidate(acquired)
assert candidate["material"] == material

file = %{
  "holding" => candidate["holding"],
  "material" => material,
  "textDigest" => candidate["digest"],
  "turn" => 1,
  "reference" => "fixture/harbor-file",
  "digest" => "fixture/document",
  "towardHolding" => "synthetic-counterpart"
}

assert {:error, _} =
         command.(acquired, "appoint_harbor_mouthing", %{
           "material" => material,
           "cabinet_entry" => %{file | "turn" => 0}
         })

{:ok, pointed} =
  command.(acquired, "appoint_harbor_mouthing", %{"material" => material, "cabinet_entry" => file})

assert TheatreStanding.current_turn(pointed) == turn
harbor = HarborMouthing.read(pointed, "A")
assert is_nil(harbor["appointment"]["receipt"])
assert HarborMouthing.filed_appointment(pointed, file) == harbor["appointment"]
assert is_nil(HarborMouthing.filed_appointment(pointed, %{file | "digest" => "other"}))
gauge = HarborGauge.read(pointed, harbor["appointment"])

for side <- ["A", "B"] do
  assert gauge[side]["chartResidual"] < eps
  assert gauge[side]["seatResidual"] < eps
  assert is_nil(gauge[side]["operativeCoupling"])
end

assert {:error, _} =
         command.(pointed, "reappoint_harbor_tail", %{"material" => material, "degrees" => "181"})

{:ok, appointed_tail_reading} =
  command.(pointed, "reappoint_harbor_tail", %{"material" => material, "degrees" => "45"})

assert TheatreStanding.current_turn(appointed_tail_reading) == turn
tail_a = HarborMouthing.read(appointed_tail_reading, "A")["tailPinning"]
tail_b = HarborMouthing.read(appointed_tail_reading, "B")["tailPinning"]
near.(tail_b["regardedDirection"], vector_b.(tail_a["regardedDirection"]))

assert tail_a["tail"] ==
         HarborMouthing.read(appointed_tail_reading, "A")["tailPinning"]["regardedTail"]

# Rigid native comparison and one explicitly detached Table re-centering.
table = Computatorium.registration().optics.finished_table
structural_table = Computatorium.registration().optics.structural_table

composition =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  )

table_source = Enum.find(composition["things"], &(&1["id"] == "table"))
table_basis = table_source["frame"]["axes"]
[table_xt, _table_yt, table_normal] = table_basis
table_rim = hd(table_source["paths"])
bore = Enum.find(composition["things"], &(&1["id"] == "table-bore"))
bore_radius = norm(sub(hd(hd(bore["paths"])), table))
assert_in_delta bore_radius, 0.32, eps

assert Enum.all?(table_rim, &(abs(norm(sub(&1, table)) - 1.5) < eps))
diameter = [add(table, scale(table_xt, -1.5)), add(table, scale(table_xt, 1.5))]
assert_in_delta extent.(diameter), 3, eps
lift = sub(to_b.(crossing), table)
near.(lift, [0, 1, 0])
monitor_normal = [0, 0, -1]
near.(vector_b.(monitor_normal), scale(table_normal, -1))

course = sub(crossing, cage)
cage_at_table = sub(to_b.(cage), lift)
center_at_table = sub(to_b.(crossing), lift)
near.(center_at_table, table)
near.(to_a.(add(cage_at_table, lift)), cage)
assert_in_delta norm(sub(center_at_table, cage_at_table)), norm(course), eps
table_components = CardThreshold.chart(center_at_table, cage_at_table, table_basis)

cage_on_plane =
  sub(cage_at_table, scale(table_normal, dot(sub(cage_at_table, table), table_normal)))

assert_in_delta norm(course), 3.007299772, eps

# Check the surveyed indexed inlet against the finite diagonal as a negative control.
survey_file = "docs/architecture/inspectioning/machine-atlas/third/measurements.json"
survey = Jason.decode!(File.read!(survey_file))
inlet = Enum.at(survey["reinspection"]["localities"], 15)
{survey_source, wheel, native_mouth} = HarborMouthing.inlet_mark()
near.(inlet["point"], native_mouth)
normal = inlet["normal"]
t_plane = dot(sub(native_mouth, cage), normal) / dot(course, normal)
plane_hit = add(cage, scale(course, t_plane))
closest_t = dot(sub(native_mouth, cage), course) / dot(course, course)
closest = add(cage, scale(course, closest_t))
assert t_plane < 0
assert norm(sub(plane_hit, native_mouth)) > 1.0e-3
near.(to_a.(to_b.(native_mouth)), native_mouth)

road = FurnishingSurface.acquired_road(turn)
held = TwoArrows.held(turn)
closures = TwoArrows.closing_read(FurnishingSurface.ordinary_proposal(acquired), held)
assert is_nil(closures["end"])

fields =
  ~w(courseAddress chordRatio stationResidual developedResidual seatResidual chartResidual operativeCoupling)

IO.puts(
  Jason.encode!(
    %{
      baseline: "d4c065464fc494e1a7265e148e2301e5892a4ec0",
      reservation: %{
        source: head["cageSource"],
        head_a: cage,
        head_b: to_b.(cage),
        head_toe_offset: head["toeOffset"],
        interim_source: before["prospective"],
        comparisons: zero_one,
        finite_handle_extent: OriginatingStanding.read()["pointing"]["extent"]
      },
      confirmation: %{
        lock: Map.take(lock, ~w(pocket address bearing pivot)),
        phase: InauguralComingAboard.phase(confirmed),
        material_turn: TheatreStanding.current_turn(confirmed),
        acquired_index_after_re_step: turn["index"],
        material: material,
        road: Map.take(road, ~w(registration developed interval)),
        held_tail: held,
        subsequent_receiving_end: closures["end"]
      },
      table: %{
        monitor_a: crossing,
        monitor_normal_a: monitor_normal,
        monitor_b: to_b.(crossing),
        monitor_normal_b: vector_b.(monitor_normal),
        finished: table,
        structural: structural_table,
        ordinary_room_table:
          Map.take(
            FurnishingSurface.ordinary_table(acquired),
            ~w(door table sourceTable tableSource)
          ),
        axes: table_basis,
        table_bore_radius: bore_radius,
        diameter: diameter,
        distance: norm(course),
        excess_over_diameter: norm(course) - 3,
        directed_a: course,
        directed_b: vector_b.(course),
        directed_in_table_xt_yt_normal: table_components,
        recenter_after_b: scale(lift, -1),
        recentered_cage: cage_at_table,
        cage_planar_foot: cage_on_plane,
        planar_span: norm(sub(cage_on_plane, table))
      },
      harbor: %{
        source: survey_source,
        inlet_a: native_mouth,
        inlet_b: to_b.(native_mouth),
        wheel_course: inlet["course"],
        wheel: wheel,
        inlet_normal_a: normal,
        inlet_normal_b: vector_b.(normal),
        diagonal_inlet_plane_parameter: t_plane,
        diagonal_inlet_plane_hit: plane_hit,
        miss_from_inlet_at_plane: norm(sub(plane_hit, native_mouth)),
        closest_diagonal_parameter: closest_t,
        closest_diagonal_distance: norm(sub(closest, native_mouth)),
        appointment: harbor["appointment"],
        current_tail_appointment_a: tail_a,
        current_tail_appointment_b: tail_b,
        gauge_a: Map.take(gauge["A"], fields),
        gauge_b: Map.take(gauge["B"], fields)
      }
    },
    pretty: true
  )
)
