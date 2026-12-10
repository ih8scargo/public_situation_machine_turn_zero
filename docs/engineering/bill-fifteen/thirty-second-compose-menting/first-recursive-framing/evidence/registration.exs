alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClosingFraming,
  ClaspedSections,
  Computatorium,
  ConjointDiorama,
  NinthPerch,
  OrdinaryFraming,
  ProjectioningManifold,
  SeamContacts,
  TheatreMotor,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{
  GeometryExploration,
  Lanterning,
  RoomFromHere,
  SnailBody
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [norm: 1, sub: 2]

near = fn p, q -> norm(sub(p, q)) < 1.0e-9 end
a = &CardRelationings.native_point(&1, "B")
b = &CardRelationings.point(&1, "B")
empty = CardMotor.initial()
nil = TheatreStanding.current_turn(empty)
nil = TheatreMotor.stationary_rule(empty)
{:error, closure_refusal} = OrdinaryFraming.inspect(empty, "synthetic-no-holding")
world = Computatorium.native_world()
lo = world["eight"] |> hd() |> List.last()
hi = world["eight"] |> List.last() |> List.last()
span = hi - lo
8.0 = span
table = Computatorium.registration().optics

sections =
  for fraction <- [0, 0.25, 0.5, 0.75, 1] do
    z = lo + span * fraction
    [x, y, tz] = table.finished_table
    point = [x, y, z]
    true = near.(a.(b.(point)), point)

    %{
      world_z: z,
      fraction: fraction,
      station_a: point,
      station_b: b.(point),
      relative_to_table_z: z - tz
    }
  end

here = ProjectioningManifold.reliable()["here"]

corners =
  here["corners"]
  |> Enum.zip([[-1, -1], [1, -1], [1, 1], [-1, 1]])
  |> Enum.map(fn {p, local} ->
    true = near.(a.(b.(p)), p)
    %{a: p, b: b.(p), ordered_local: local}
  end)

staircase = RoomFromHere.staircase()
true = Enum.all?(staircase.references, &(&1.acquired == false))
native = SnailBody.reference_arc()

samples =
  for i <- [0, 12, 24, 48, 72, 96, 120, 144] do
    sample = Enum.at(native.samples, i)
    Map.put(sample, :station, i)
  end

foots =
  for n <- [1, 2] do
    c = GeometryExploration.coil(n)
    true = near.(hd(c.points), List.last(c.points))

    %{
      id: c.id,
      entrance: c.entrance,
      depth: c.depth,
      width: c.width,
      thickness: c.thickness,
      points: c.points,
      material_length: c.material_length,
      source: c.source,
      ordered_entrance_profile: hd(c.sections).corners,
      stand: c.status
    }
  end

[one, two] = Enum.map([1, 2], &GeometryExploration.coil/1)
collision = GeometryExploration.interference(one, two)

a_closing = ClosingFraming.read("A")
b_closing = ClosingFraming.read("B")
true = a_closing["residual"] == 0
true = b_closing["residual"] == 0
true = near.(a_closing["approachingFloor"], a.(b_closing["approachingFloor"]))
false = a_closing["source"]["actualAcquired"]
nil = a_closing["source"]["receipt"]
frame = ConjointDiorama.framing([], "A")
[] = frame.footings
[] = frame.completed
true = near.(frame.ceiling, a_closing["approachingFloor"])

2 = Lanterning.inaugural()
2 = Lanterning.footing_lights()
shoe = Enum.map([1, 2, 3], &Lanterning.appointment/1)
frame_extent = GeometryExploration.frame()
source = AtRestScene.read()
five = Enum.find(source.things, &(&1.id == "reciprocal-five")).registration.reciprocal_five
perch = NinthPerch.read()
valve = ClaspedSections.valve()
native_line = Computatorium.reference().seam
seam_contacts = SeamContacts.read(native_line, "A")
1 = seam_contacts["distinctContacts"]

IO.puts(
  Jason.encode!(
    %{
      scope:
        "Exact executable source replay, independent comparisons and historical PRETEND specimens. No owner state or acquired material.",
      executable: "69428a7a5a583a8496b612149f1fe320f5b3c6bb",
      geometry_revision: source.geometry_revision,
      world: Map.take(world, ~w(eight six)),
      reliable_here: here,
      corners: corners,
      table: table,
      divisions: sections,
      five: five,
      five_b: Enum.map(five, b),
      ninth: %{origin: perch.origin, receiving: perch.eighth_reference},
      lanterning: %{
        default: Lanterning.inaugural(),
        footing_lights: Lanterning.footing_lights(),
        appointments: shoe,
        empty_live_rule: nil
      },
      helix: %{
        source: native.version,
        length: native.length,
        samples: samples,
        ordered_local_reverse: staircase.references
      },
      footing_trials: foots,
      common_center_interference: collision,
      initial_framing_model: frame,
      inherited_frame_source: frame_extent,
      closing_a: a_closing,
      closing_b: b_closing,
      native_empty_closure_refusal: closure_refusal,
      working_seam: native_line,
      native_contacts: seam_contacts,
      bellows:
        Enum.map(
          CardThreshold.source()["bellows"],
          &Map.take(&1, ~w(angle index reference nativeOcclusion))
        ),
      valve: %{
        native_margin: valve.native_margin,
        relieved_margin: valve.relieved_margin,
        fitted: valve.installed_actuation
      }
    },
    pretty: true
  )
)
