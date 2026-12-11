alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  ProjectioningManifold,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{
  AlongsideStaging,
  ComingAboardAppliance,
  PairedMotor
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2]

near = fn a, b -> norm(sub(a, b)) < 1.0e-9 end
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
vector_b = fn v -> sub(b.(v), b.([0, 0, 0])) end

initial = ComingAboardAppliance.new(:historical)

records =
  for d <- ComingAboardAppliance.doors() do
    selected = ComingAboardAppliance.operate(initial, "door", %{"door" => to_string(d.id)})
    ^selected = ComingAboardAppliance.operate(selected, "approach", %{})

    staged =
      ComingAboardAppliance.operate(selected, "stage", %{
        "draft" => %{"text" => "Synthetic draft"}
      })

    ^staged =
      ComingAboardAppliance.operate(staged, "stage", %{"draft" => %{"text" => "Second draft"}})

    record = staged.material[d.id]
    false = record.acquired?
    false = record.pinned?
    nil = staged.approach
    approached = ComingAboardAppliance.operate(staged, "approach", %{})
    true = approached.approach.id == record.id
    %{door: d.id, status: record.status, same_context: approached.approach.id == record.id}
  end

true = Enum.map(records, & &1.door) == Enum.to_list(0..7)

trial = AlongsideStaging.new()
{:ok, trial, _, _} = AlongsideStaging.command(trial, {:pivot, 30})
{:ok, staged_frame, _, _} = AlongsideStaging.command(trial, :appoint_wedging)
{:ok, stage, _, _} = AlongsideStaging.command(staged_frame, :stage)
{:ok, refused, :blocked_staging, _} = AlongsideStaging.command(stage, :acquire_landing)
true = AlongsideStaging.materials(stage) == AlongsideStaging.materials(refused)

empty = CardMotor.initial()
nil = TheatreStanding.current_turn(empty)

{:error, denied} =
  CardMotor.command(empty, :ft, "ordinary_unbutton", %{"turn" => "0", "digest" => "comparison"})

paired = PairedMotor.new()
{:error, :prerequisite} = PairedMotor.operate(paired, paired.revision, :pending_un_buttoning)
{:ok, ground} = PairedMotor.operate(paired, paired.revision, :ground)
{:ok, pending} = PairedMotor.operate(ground, ground.revision, :pending_un_buttoning)
{:error, :prerequisite} = PairedMotor.operate(pending, pending.revision, :furnish_return)
true = pending.footings == ground.footings
true = pending.index == ground.index

valve = ClaspedSections.valve()
nil = valve.installed_actuation
negative = ClaspedSections.seat_pan(valve.references["Station 24"], "A")
false = get_in(negative, ["nativeStation24", "occupiedPassageAvailable"])
above = [3, valve.upper + valve.interval, -3]
positive = ClaspedSections.seat_pan(above, "A")
true = positive["projectedContinuationAvailable"]
true = near.(a.(ClaspedSections.seat_pan(above, "B")["point"]), above)

world = Computatorium.native_world()
axle = world["stock"]["cb:square-axle"]["bounds"]
axle_center = axle |> Enum.reduce(&add/2) |> scale(0.5)
chest = FurnishingSurface.chest_reference()
sacral = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["sacral"]
hinge = ProjectioningManifold.reliable()["guide"]["origin"]
h = List.replace_at(hinge, 2, world["stock"]["cb:glass"]["bounds"] |> List.last() |> List.last())
[pocket | _] = CardThreshold.source()["pockets"]
center = pocket["center"]
[u, v, _] = pocket["basis"]
offset = scale(add(u, v), -1)
purchase = add(center, offset)
true = abs(norm(offset) - :math.sqrt(2)) < 1.0e-9
true = near.(a.(b.(purchase)), purchase)
true = near.(CardThreshold.chart(a.(b.(purchase)), center, pocket["basis"]), [-1, -1, 0])
finite = ProjectioningManifold.incidence(pocket["footprint"], h, sub(purchase, h))
false = finite.inside

cage_corners =
  for x <- [-0.5, 0.5], y <- [0, 1], z <- [0, 1] do
    point = add(h, [x, y, z])
    true = near.(a.(b.(point)), point)
    point
  end

IO.puts(
  Jason.encode!(
    %{
      scope:
        "Exact source replay. Drafting and Pending are isolated rehearsal states. No owner or actual material is used.",
      drafting: records,
      mixing: %{
        staged_and_prior_ids: Enum.map(AlongsideStaging.materials(stage), & &1.id),
        material_unchanged_on_refusal: true
      },
      valve: %{
        references: valve.references,
        interval: valve.interval,
        flap: valve.flap,
        route: valve.route,
        projected: positive,
        refused: negative
      },
      pending: %{
        historical_phase: pending.phase,
        rehearsed_index: pending.index,
        ordinary_refusal: denied
      },
      axle: %{bounds: axle, center: axle_center, center_b: b.(axle_center)},
      projectioning: %{
        chest: chest,
        working_glass_head: h,
        architectural_sacral: sacral,
        chest_to_datum_comparison: sub(h, chest),
        correspondence_b: vector_b.(sub(h, chest)),
        reciprocal_sacral_b: b.(sacral),
        cube_center: center,
        lower_left: purchase,
        offset: offset,
        lower_left_b: b.(purchase),
        offset_b: vector_b.(offset),
        actual_narrow_receiver_control: finite
      },
      cage: %{
        scope: "Candidate ordered unit volume anchored on Glass, no mounted passage.",
        corners: cage_corners,
        post: [h, add(h, [0, 1, 0])],
        corners_b: Enum.map(cage_corners, b)
      }
    },
    pretty: true
  )
)
