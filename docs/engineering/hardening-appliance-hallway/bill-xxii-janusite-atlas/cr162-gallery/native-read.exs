# Run with MIX_ENV=test mix run --no-start --no-compile at the pinned Gobbs executable.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  ClaspedPassage,
  ClaspedSections,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  HelicalNext,
  InauguralComingAboard,
  ProjectioningLaw,
  ResponsiveApproach,
  RibbonSection,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.DoublePassageStudy

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(head)
true = executable == "55581d3d99ee0bb2af50c1f8e9b81a6832925054"

point = &CardRelationings.point/2
inverse = &CardRelationings.native_point/2
vector = &ClaspedSections.vector/2
close = fn a, b -> norm(sub(a, b)) < 1.0e-9 end
opposite = %{"A" => "B", "B" => "A"}
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()

read = fn cards, owner, chart ->
  turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

  context =
    BoundedStageOne.context(executable, scene.geometry_revision, owner, %{turn: turn}, cards)

  AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context).tupleship
end

command = fn cards, owner, operation, data ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(data, "holding", owner))
  next
end

fresh = CardMotor.initial()

fixtures =
  for {chart, yaw, text} <- [
        {"B", 12, "B · F from its own HERE"},
        {"A", 12, "A · F from its own HERE"}
      ] do
    owner = "cr162-synthetic-" <> chart

    cards =
      fresh
      |> command.(owner, "ordinary_aboard", %{})
      |> command.(owner, "ordinary_text", %{"text" => text, "turn" => "0"})
      |> command.(owner, "ordinary_square", %{"index" => 3})

    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    {sections, letter} = HeadTailRegistration.read_with_section(proposal, road, nil)
    native = letter["native"]
    [x, y, n] = native["from"]["basis"]
    rim = hd(native["faces"])
    true = dot(cross(x, y), n) > 0.999999
    true = length(rim) == 4

    preview =
      command.(cards, owner, "ordinary_regarding", %{
        "action" => "point",
        "along" => 0,
        "address" => [0, 0],
        "pivot" => yaw,
        "occasion" => FurnishingSurface.ordinary_occasion(cards)
      })

    returned =
      command.(preview, owner, "ordinary_regarding", %{
        "action" => "return",
        "occasion" => FurnishingSurface.ordinary_occasion(preview)
      })

    restored = Jason.decode!(Jason.encode!(returned))

    true =
      Map.take(restored, ["piece", "rooming", "views", "square"]) ==
        Map.take(returned, ["piece", "rooming", "views", "square"])

    true = TheatreStanding.current_turn(returned) == nil
    true = FurnishingSurface.ordinary_proposal(returned) == proposal
    true = returned["piece"] == cards["piece"]
    own = read.(cards, owner, chart)
    other = read.(cards, owner, opposite[chart])
    replay = read.(restored, owner, chart)
    # The signed plan and prepared material survive the in-memory Return/rehydration.
    true = own.gallery_handle == replay.gallery_handle
    true = own.state.draft == other.state.draft
    true = own.state.geometry_revision == other.state.geometry_revision

    views =
      for {role, frame, tuple} <- [
            {:approaching_owner, chart, own},
            {:receiving_comparison, opposite[chart], other}
          ] do
        ordered = Enum.map(rim, &point.(&1, frame))
        signed_axes = Enum.map([x, y, n], &vector.(&1, frame))
        [u, v, w] = signed_axes
        true = Enum.zip_with(ordered, rim, &close.(inverse.(&1, frame), &2)) |> Enum.all?()
        signed_door = hd(tuple.gallery_handle.gallery.surveyed)
        owner_body = EmbodiedRegarding.read(yaw, "monitorPlane", nil, frame)

        facing =
          dot(w, unit(sub(owner_body["eye"]["origin"], point.(native["from"]["origin"], frame))))

        %{
          role: role,
          chart: frame,
          eye_prepared: owner_body["eye"],
          body: tuple.gallery_handle.bodies.a,
          door: signed_door,
          regarding_order:
            if(role == :approaching_owner, do: signed_door.outward, else: signed_door.reciprocal),
          letter: %{
            source: RibbonSection.identity(road),
            revision: proposal["draftDigest"],
            ordered_rim: ordered,
            source_read_order: [0, 1, 2, 3],
            back_face_display_order: [3, 2, 1, 0],
            transverse_basis: signed_axes,
            handedness: dot(cross(u, v), w),
            eye_side_dot: facing,
            eye_side: if(facing > 0, do: "normal side", else: "opposite side"),
            optical_or_mounted_receipt: nil,
            opposite_face_trial: %{
              eye: add(point.(native["from"]["origin"], frame), scale(w, 2)),
              side_dot: 1,
              display_order: [0, 1, 2, 3],
              physical_appointment: nil
            },
            mirrored_control_handedness: dot(cross(scale(u, -1), v), w)
          },
          prepared_head: %{
            source: sections["head"]["source"],
            origin: point.(sections["head"]["frame"]["origin"], frame),
            direction: vector.(sections["head"]["projected"]["direction"], frame)
          }
        }
      end

    token = FurnishingSurface.token(cards, proposal)

    {:error, foreign} =
      CardMotor.command(cards, :tf, "surface_open", %{"holding" => owner, "token" => token})

    pocket = hd(InauguralComingAboard.pockets("ROOMING/01"))["key"]

    unbound =
      Map.new(2..8, fn index ->
        door = "ROOMING/0#{index}"

        comparable =
          command.(fresh, owner, "originate_rooming", %{"name" => "PRETEND", "door" => door})

        {:error, refusal} =
          CardMotor.command(comparable, :ft, "elect_pocket", %{"holding" => owner, "id" => pocket})

        {door, refusal}
      end)

    %{
      originator: chart,
      synthetic_holding: owner,
      draft_term: proposal["draftDigest"],
      views: views,
      point_then_return_serialized: true,
      turn_after_return: 0,
      prepared_angle_comparison: sections["receiving"]["signedTailPurchase"],
      acquired_purchase: nil,
      foreign_face_refusal: foreign,
      unbound_origin_refusal: unbound
    }
  end

true = hd(fixtures).draft_term != List.last(fixtures).draft_term
a = read.(fresh, "cr162-common", "A")
b = read.(fresh, "cr162-common", "B")
true = a.state.geometry_revision == b.state.geometry_revision
to_a = &inverse.(&1, "B")

courses =
  Enum.zip_with(a.gallery_handle.gallery.surveyed, b.gallery_handle.gallery.surveyed, fn c, d ->
    true = Enum.map(c.outward, &point.(&1, "B")) == d.outward
    source = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == c.id))
    room = ResponsiveApproach.rooming(c.id)
    true = ResponsiveApproach.articulation(source, nil).angle == 0
    res = Enum.zip_with(c.opening, d.opening, &norm(sub(&1, to_a.(&2)))) |> Enum.max()

    %{
      a: c,
      b: d,
      finite_round_trip: res,
      floor_source: room["floorSource"],
      threshold_source: room["thresholdSource"],
      pocketings: Enum.map(InauguralComingAboard.pockets(c.id), & &1["key"])
    }
  end)

historical = DoublePassageStudy.model()

roundabout =
  Map.new(["B", "A"], fn chart ->
    signed = fn p -> point.(p, chart) end
    surveyed = AtRestConjoint.roundabout_passage(chart)
    paths = Enum.map(historical.segments, &%{id: &1.id, points: Enum.map(&1.points, signed)})
    {chart, Map.put(surveyed, :paths, paths)}
  end)

true =
  Enum.map(roundabout["A"].paths, &Enum.map(&1.points, fn p -> point.(p, "B") end)) ==
    Enum.map(roundabout["B"].paths, & &1.points)

true = roundabout["B"].door == "gallery-door:1"

# Compare intermediate responsive yaw, settled re-seating and exact Return without a material TURN.
initial = ResponsiveApproach.initial()
turned = ResponsiveApproach.command(initial, "roundabout", %{"delta" => 12})
arrived = ResponsiveApproach.command(turned, "arrive", %{"id" => "ROOMING/01"})
back = ResponsiveApproach.command(arrived, "return", %{})
true = Map.take(turned, [:yaw, :distance]) == Map.take(back, [:yaw, :distance])
true = back.pointer == nil and back.locality == nil
true = arrived.yaw == 0 and arrived.phase == "re-seated"

# Separately repeat the earlier developed synthetic RE-SEATING witness. Its frame is not
# the ordinary Gallery draft or either owner-relative display above.
hold = "cr162-developed-guarded"
c = fn cards, action, params -> command.(cards, hold, action, params) end
[first, second] = CardThreshold.source()["pockets"]

open = fn cards, pocket, turn ->
  cards
  |> c.("puff_seat", %{})
  |> c.("elect_pocket", %{"id" => pocket["key"]})
  |> c.("open_pocket", %{"id" => pocket["key"], "preceding" => turn})
end

staged =
  fresh
  |> Map.put("developed_pretend", true)
  |> c.("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
  |> c.("take_seat", %{})
  |> open.(first, 0)
  |> open.(second, 1)
  |> open.(first, 2)
  |> c.("fashion", %{"text" => "G · inherited", "door" => "ROOMING/01"})
  |> c.("puff_seat", %{})
  |> c.("fashion", %{"text" => "G", "door" => "ROOMING/01"})
  |> c.("regard_posture", %{"posture" => "CLASPING"})

material = staged["piece"]["id"]

reseated =
  staged
  |> c.("stage_clasped", %{"id" => material})
  |> c.("leave_seat", %{})
  |> c.("take_seat", %{})
  |> c.("elect_pocket", %{"id" => second["key"]})

before = ClaspedPassage.active(reseated)
true = TheatreStanding.current_turn(reseated)["index"] == 3
true = before["receivingPurchase"] == nil
opened = c.(reseated, "open_pocket", %{"id" => second["key"], "preceding" => 3})
record = ClaspedPassage.active(opened)
true = TheatreStanding.current_turn(opened)["index"] == 4
angle = record["receivingPurchase"]["charts"]
true = abs(angle["A"]["signedDegrees"] - angle["B"]["signedDegrees"]) < 1.0e-9

{:error, duplicate} = ProjectioningLaw.horn_release(nil, %{"already_rolled" => true})

twist =
  Map.new(ProjectioningLaw.horn_trials(), fn {hand, trial} ->
    samples =
      Enum.map([0, 90, 180], fn target ->
        Enum.min_by(trial.trace, &abs(abs(&1.degrees) - target))
      end)

    {Integer.to_string(hand),
     %{
       source: trial.source,
       id: trial.id,
       samples: samples,
       appointed_hand: trial.appointed_hand,
       clearance: trial.clearance
     }}
  end)

fixed =
  File.read!("docs/architecture/inspectioning/machine-atlas/source-world.json")
  |> Jason.decode!()
  |> Map.fetch!("stock")

w = CivicInstrument.source()["cross"]["point"]
[minimum, maximum] = fixed["cb:table"]["bounds"]

closest =
  Enum.zip([w, minimum, maximum])
  |> Enum.map(fn {coord, low, high} -> min(max(coord, low), high) end)

distance = norm(sub(w, closest))
true = abs(distance - 1.608228839) < 1.0e-8

door_refs =
  Map.new(["A", "B"], fn chart ->
    t = if chart == "A", do: a, else: b

    {chart,
     %{
       bodies: t.gallery_handle.bodies,
       handle: t.gallery_handle.handle,
       aperture: t.ninth_crossing.aperture,
       allocations: t.ninth_crossing.allocations,
       two: t.gallery_handle.rays.architectural_two
     }}
  end)

IO.puts(
  Jason.encode!(%{
    executable: executable,
    geometry_revision: a.state.geometry_revision,
    mode: "pure native A/B",
    live_writes: 0,
    live_advances: 0,
    worked_order: ["B", "A"],
    four_regardings: fixtures,
    courses: courses,
    historical_roundabout: roundabout,
    references: door_refs,
    fixed: %{
      table: fixed["cb:table"],
      screen: fixed["cb:monitor"],
      civic_two: w,
      closest_to_civic_two: closest,
      table_distance_lower_bound: distance,
      native_crossing_to_civic_two: norm(sub(a.gallery_handle.handle.placement.origin, w)),
      material_body_join: nil
    },
    responsive_yaw: %{
      staged: turned.yaw,
      reseated: arrived.yaw,
      returned: back.yaw,
      staged_pointer_cleared: not is_nil(turned.pointer) and is_nil(back.pointer)
    },
    prepared_material_twist: %{trials: twist, duplicate_refusal: duplicate, operative_mount: nil},
    guarded_distinct_developed: %{
      reseated_turn: 3,
      head_frame: before["frame"],
      angle_before: nil,
      re_stepped_turn: 4,
      interim_tail: record["interimInterimTail"],
      angle: angle,
      real_receipt: nil
    }
  })
)
