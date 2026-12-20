alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  AtRestRegarding,
  AtRestRestep,
  AtRestScene,
  AtRestSeamAccounts,
  AtRestTableGauge,
  BoundedStageOne,
  CageCensus,
  CardMotor,
  CardRelationings,
  Computatorium,
  ConjointTurnRegard,
  EncompassingCards,
  FurnishingSurface,
  InauguralComingAboard,
  OrdinaryFraming,
  OriginatingStanding,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  RetainedFifth,
  SameMaterialCourse,
  SameMaterialSource,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.ThreeFourStudy

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

close = fn a, b -> true = norm(sub(a, b)) < 1.0e-9 end
signed = fn p, chart -> CardRelationings.point(p, chart) end
vector = fn p, chart -> sub(signed.(p, chart), signed.([0, 0, 0], chart)) end
axes = Computatorium.axes()
%{across: across, up: up, out: out} = axes
det = dot(across, cross(up, out))
true = abs(det) > 1.0e-9

coordinates = fn movement ->
  %{
    across: dot(movement, cross(up, out)) / det,
    up_by: dot(movement, cross(out, across)) / det,
    out_by: dot(movement, cross(across, up)) / det
  }
end

resolve = fn chart, c ->
  add(
    add(scale(vector.(across, chart), c.across), scale(vector.(up, chart), c.up_by)),
    scale(vector.(out, chart), c.out_by)
  )
end

make_course = fn holding, third_turn ->
  command = fn cards, operation, params ->
    {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
    next
  end

  door = InauguralComingAboard.prepared()
  [_, pocket | _] = InauguralComingAboard.pockets(door)

  {:ok, prospect} =
    InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

  seated =
    CardMotor.initial()
    |> command.("inaugural_seat", %{})
    |> command.("inaugural_within", %{"direction" => 1})
    |> command.("inaugural_rooming", %{"door" => door})
    |> command.("inaugural_confirm", %{"lock" => prospect})
    |> command.("ordinary_aboard", %{})

  file = %{
    "path" => ["garden"],
    "descriptor" => %{"id" => "fixture-" <> holding, "revision" => "fixture-revision"}
  }

  draft = fn cards, index ->
    cards
    |> command.("ordinary_text", %{
      "draft_source" => file,
      "text" => "R origin #{holding} · #{index}",
      "turn" => to_string(index)
    })
    |> command.("ordinary_square", %{"index" => 3})
  end

  open = fn cards, attrs ->
    plan = FurnishingSurface.ordinary_proposal(cards, attrs["bearing"])
    command.(cards, "surface_open", Map.put(attrs, "token", FurnishingSurface.token(cards, plan)))
  end

  prepared = draft.(seated, 0)

  pointed =
    command.(prepared, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(prepared),
      "action" => "point",
      "along" => 0,
      "pivot" => 0
    })

  first = open.(pointed, %{})
  second = first |> draft.(1) |> open.(%{})
  inspected = command.(second, "inspect_whole_framing", %{})

  observe = fn current, op, args ->
    from = get_in(current, ["native", "A"])
    toward = ResponsiveApproach.command(from, op, args)

    command.(current, "observe", %{
      "thing" => "Responsive Gallery · " <> op,
      "reading" => %{"from" => from, "toward" => toward}
    })
  end

  third =
    inspected
    |> observe.("return", %{})
    |> observe.("arrive", %{"id" => door})
    |> draft.(2)

  bearing = TheatreStanding.current_turn(second)["bearing"] + third_turn
  plan = FurnishingSurface.ordinary_proposal(third, bearing)
  token = FurnishingSurface.token(third, plan)

  {:error, _} =
    CardMotor.command(third, :ft, "surface_open", %{
      "token" => token,
      "bearing" => bearing,
      "framing" => "whole",
      "holding" => "foreign"
    })

  current = open.(third, %{"bearing" => bearing, "framing" => "whole"})

  {:error, _} =
    CardMotor.command(current, :ft, "surface_open", %{
      "token" => token,
      "bearing" => bearing,
      "framing" => "whole",
      "holding" => holding
    })

  next = draft.(current, 3)
  prepared_next = FurnishingSurface.ordinary_proposal(next)
  true = prepared_next["from"] == TheatreStanding.current_turn(current)["index"]
  true = TheatreStanding.current_turn(next) == TheatreStanding.current_turn(current)
  {second, current, Map.take(prepared_next, ~w(from pocket address apertureOffice bearing))}
end

{first_a, owner_a, next_a} = make_course.("fixture-A", -1.25)
{first_b, owner_b, next_b} = make_course.("fixture-B", -2.5)
%{binding: token_a} = SameMaterialSource.read(owner_a)
%{binding: token_b} = SameMaterialSource.read(owner_b)
true = token_a.token != token_b.token and token_a.term != token_b.term
nil = SameMaterialCourse.read(owner_a, "A", token_b.token, 3)
nil = SameMaterialCourse.read(owner_b, "B", token_a.token, 3)

scene = Map.new(AtRestScene.read().things, &{&1.id, &1})
medium = TraversalingPurchase.medium()
four = ProjectioningManifold.reliable()["here"]
cob = scene["cob"].origin
table = AtRestTableGauge.table()
census = CageCensus.summary()
offset = ThreeFourStudy.model(0, false, true, 360)

workshop = %{
  id: offset.id,
  material: offset.points,
  source: "ThreeFourStudy.model/4 · native zero bend"
}

catalogue = ProjectioningLaw.read(BoundedStageOne.phase_registration(scene)).catalogue
pointing = OriginatingStanding.read()["pointing"]
[from, toward] = pointing["outComparison"]
fifth_delta = sub(toward, from)
fifth_components = coordinates.(fifth_delta)
true = abs(fifth_components.up_by) < 1.0e-9
true = abs(fifth_components.out_by - 0.5) < 1.0e-9

four_to_five =
  for chart <- ~w(A B), into: %{} do
    reading = AtRestHarbor.issuing_reference(scene, chart)
    true = reading.prepared_through.wall.inside
    false = reading.shifted.inside
    nil = reading.fitted_contact

    {chart,
     Map.take(reading, [:source, :prepared_route, :prepared_through, :shifted, :finite_passage])}
  end

read_owner = fn prior, cards, next_prepared, holding, owner_chart ->
  %{turn: turn, binding: binding} = SameMaterialSource.read(cards)
  %{"occasion" => _} = occurrence = OrdinaryFraming.restep_event(cards, turn)
  nil = AtRestTableGauge.treadmill_course(cards, "foreign", "forward")
  nil = SameMaterialCourse.read(prior, owner_chart, binding.token, 3)

  road = turn["reciprocalSuccession"]["road"]
  true = binding.road["registration"] == road["registration"]
  [from | _] = road["path"]
  toward = List.last(road["path"])
  course_delta = sub(toward, from)
  coefficients = coordinates.(course_delta)
  close.(resolve.("A", coefficients), course_delta)
  read = turn["reciprocalSuccession"]["headTail"]
  head = read["head"]["projected"]
  tail = read["tail"]
  corners = turn["plane"]["corners"]
  restep = AtRestRestep.read(cards, holding, nil)

  wrong_term =
    put_in(
      cards,
      ["traversaling_purchase", "turns", Access.at(-1), "reciprocalSuccession", "revision"],
      "other-term"
    )

  nil = SameMaterialCourse.read(wrong_term, owner_chart, binding.token, 3)

  for chart <- ~w(A B) do
    native =
      ConjointTurnRegard.read(cards, chart, workshop, catalogue).succession

    true = native.revision == binding.term and native.road.registration == road["registration"]
    true = native.road.reciprocal == Enum.reverse(native.road.forward)
    true = abs(native.up_by - coefficients.up_by) < 1.0e-9
    true = abs(native.out_by - coefficients.out_by) < 1.0e-9

    close.(
      resolve.(chart, coefficients),
      sub(List.last(native.road.forward), hd(native.road.forward))
    )

    nil = native.oag.arrival
  end

  reads =
    for chart <- ~w(A B), into: %{} do
      side = SameMaterialCourse.read(cards, chart, binding.token, 3)
      true = side.frame.inverse_error < 1.0e-9
      %{phase: "acquired"} = acquired = side.receiver
      true = acquired.forward.inside and acquired.forward.parameter > 0
      true = acquired.backward.inside and acquired.backward.parameter < 0
      nil = side.pinning

      plane = Enum.map(corners, &signed.(&1, chart))

      incidence = fn start, direction ->
        hit =
          ProjectioningManifold.incidence(plane, signed.(start, chart), vector.(direction, chart))

        if hit, do: Map.take(hit, [:parameter, :point, :uv, :inside])
      end

      head_ray = sub(head["toward"], head["point"])
      tail_ray = sub(tail["point"], tail["from"])
      hp = incidence.(head["point"], head_ray)
      hr = incidence.(head["point"], scale(head_ray, -1))
      tp = incidence.(tail["from"], tail_ray)
      tr = incidence.(tail["from"], scale(tail_ray, -1))
      true = hp.inside and hp.parameter > 0 and hr.parameter < 0
      true = tp.inside and tp.parameter > 0 and tr.parameter < 0

      close.(
        add(signed.(tail["point"], chart), vector.(scale(tail_ray, -1), chart)),
        signed.(tail["from"], chart)
      )

      local_receiver = AtRestRegarding.receiver(restep.acquired, chart)
      roots = AtRestSeamAccounts.local_roots(chart, binding.turn, restep, local_receiver)
      true = roots.road_and_gauge.local_road_registered
      "retained local receipt plane" = roots.optics.local_plane
      nil = roots.road_and_gauge.realized_arrival

      {[l, m, _, n], [x, y, _, z]} =
        {roots.center_and_up.lower_axle_order, roots.center_and_up.up_axle_order}

      close.(unit(cross(sub(m, l), sub(n, l))), scale(vector.(up, chart), -1))
      close.(unit(cross(sub(y, x), sub(z, x))), vector.(up, chart))

      {chart,
       %{
         head: %{
           axis: vector.(unit(head_ray), chart),
           origin: signed.(head["point"], chart),
           toward: signed.(head["toward"], chart),
           forward: hp,
           reversed: hr
         },
         tail: %{
           axis: vector.(unit(tail_ray), chart),
           origin: signed.(tail["from"], chart),
           toward: signed.(tail["point"], chart),
           forward: tp,
           reversed: tr
         },
         end_axis_cosine: dot(unit(head_ray), unit(tail_ray)),
         receiver_regard: [acquired.forward.parameter, acquired.backward.parameter],
         holding_chart: chart == owner_chart,
         frame_inverse_u: side.frame.inverse_error,
         fifth: RetainedFifth.read(cards, turn, chart),
         card_return_ids: for(i <- 0..9, do: CardMotor.face(i, chart)["returnTo"])
       }}
    end

  ticks =
    for direction <- ~w(forward reverse), into: %{} do
      course = AtRestTableGauge.treadmill_course(cards, holding, direction)
      true = course.source.road_revision == road["registration"]

      acceleration =
        if direction == "forward", do: course.settings.working, else: -course.settings.working

      elapsed = course.tick_seconds

      params = %{
        "distance" => course.drive.distance + acceleration * elapsed * elapsed / 2,
        "velocity" => acceleration * elapsed,
        "reverse" => course.drive.reverse
      }

      tick = AtRestTableGauge.treadmill_tick(course, params)
      nil = AtRestTableGauge.treadmill_tick(course, %{params | "reverse" => !params["reverse"]})
      nil = tick.station_arrival
      true = tick.road_point.on_segment
      readings = tick.displacement_components
      close.(resolve.("A", readings.ordered), readings.world)
      close.(resolve.("B", readings.ordered), vector.(readings.world, "B"))

      {direction,
       %{
         movement: readings,
         movement_b: vector.(readings.world, "B"),
         arrival: nil,
         finite_gauge: course.filed_section_comparison,
         station_address: course.station
       }}
    end

  %{
    holding: holding,
    elected_chart: owner_chart,
    turn: turn["index"],
    preceding: turn["preceding"],
    bearing: turn["bearing"],
    pocket: turn["aperture"],
    address: turn["address"],
    occurrence: occurrence,
    next_prepared: next_prepared,
    native_road_measures: Computatorium.ordinary_road_measures(road),
    term: binding.term,
    road: road["registration"],
    coefficients: coefficients,
    movement_a: course_delta,
    movement_b: vector.(course_delta, "B"),
    from: from,
    toward: toward,
    developed: road["developed"],
    chord: norm(course_delta),
    material_marks: binding.reservation.extent,
    tail_bend_degrees: tail["precedingBendDegrees"],
    head_predecessor_registered: read["head"]["authoredPredecessor"] != nil,
    toe_source: read["carrier"]["nativeToes"],
    reads: reads,
    ticks: ticks,
    current_card: EncompassingCards.shared_seat(cards["ordinal"], owner_chart, turn["index"])
  }
end

owners = [
  read_owner.(first_a, owner_a, next_a, "fixture-A", "A"),
  read_owner.(first_b, owner_b, next_b, "fixture-B", "B")
]

true = hd(owners).bearing != List.last(owners).bearing
body = Map.take(medium, ~w(seat sacral hips))

frame =
  for chart <- ~w(A B), into: %{} do
    {chart,
     %{
       seat: signed.(body["seat"], chart),
       sacral: signed.(body["sacral"], chart),
       hips: Map.new(body["hips"], fn {k, p} -> {k, signed.(p, chart)} end),
       cob: signed.(cob, chart),
       axes: Map.new(axes, fn {k, p} -> {k, vector.(p, chart)} end),
       structural_table: signed.(table.structural_table, chart),
       finished_table: signed.(table.finished_table, chart),
       four_center: signed.(four["center"], chart),
       crossing_center: signed.(scene["projectioning-crossing"].origin, chart)
     }}
  end

rail = AtRestHarbor.read(scene).rail
two = rail.prepared_front ++ rail.prepared_back
8 = length(Enum.uniq(two))
nil = rail.mounted_route
nil = rail.acquired_exchange
road_path = FurnishingSurface.acquired_road(TheatreStanding.current_turn(owner_a))["path"]
road_origin = hd(road_path)

projection_max = fn points, chart, measure ->
  origin = signed.(road_origin, chart)

  points
  |> Enum.map(fn p -> measure.(sub(signed.(p, chart), origin), chart) end)
  |> Enum.max()
end

support =
  for chart <- ~w(A B), into: %{} do
    axis_projection = fn displacement, side -> dot(displacement, vector.(out, side)) end

    ordered = fn displacement, side ->
      dot(displacement, vector.(cross(across, up), side)) / det
    end

    p_two = projection_max.(two, chart, axis_projection)
    p_road = projection_max.(road_path, chart, axis_projection)
    o_two = projection_max.(two, chart, ordered)
    o_road = projection_max.(road_path, chart, ordered)
    true = p_two > p_road and o_two > o_road

    {chart,
     %{
       two_axis_projection: p_two,
       road_axis_projection: p_road,
       two_ordered_out: o_two,
       road_ordered_out: o_road
     }}
  end

composition =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  )

four_volume = Enum.find(composition["things"], &(&1["id"] == "quadrangling"))
box = Enum.concat(four_volume["paths"])
two_bottom = Enum.min_by(two, &Enum.at(&1, 1)) |> Enum.at(1)
two_far = Enum.max_by(two, &Enum.at(&1, 2)) |> Enum.at(2)
four_bottom = Enum.min_by(box, &Enum.at(&1, 1)) |> Enum.at(1)
four_far = Enum.max_by(box, &Enum.at(&1, 2)) |> Enum.at(2)
true = two_bottom < four_bottom and two_far > four_far
b_two = Enum.map(two, &signed.(&1, "B"))
b_four = Enum.map(box, &signed.(&1, "B"))
true = Enum.max(Enum.map(b_two, &Enum.at(&1, 2))) > Enum.max(Enum.map(b_four, &Enum.at(&1, 2)))
true = Enum.max(Enum.map(b_two, &Enum.at(&1, 1))) > Enum.max(Enum.map(b_four, &Enum.at(&1, 1)))

operating =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
  )

route = operating["route"]
[cross_low, cross_high] = route["crossingEnvelope"]

[world_low, world_high] =
  for extreme <- [&Enum.min/1, &Enum.max/1] do
    for index <- 0..2, do: extreme.(Enum.map(box, &Enum.at(&1, index)))
  end

named_crossing =
  for x <- [hd(cross_low), hd(cross_high)],
      y <- [Enum.at(cross_low, 1), Enum.at(cross_high, 1)],
      z <- [List.last(cross_low), List.last(cross_high)],
      do: [x, y, z]

cross_center = scale(add(cross_low, cross_high), 0.5)
cob_displacement = sub(route["cob"], cross_center)
close.(cob_displacement, [0, 2.5, 2.5])

relative_offsets =
  Enum.zip_with(sub(world_low, cross_low), sub(world_high, cross_high), &[&1, &2])

true = hd(hd(relative_offsets)) > 0
false = route["actualCourseAuthorized"]
nil = route["receipt"]

named_support =
  for chart <- ~w(A B), into: %{} do
    ordered = fn d, side -> dot(d, vector.(cross(across, up), side)) / det end
    crossing_out = projection_max.(named_crossing, chart, ordered)
    road_out = projection_max.(road_path, chart, ordered)
    true = crossing_out > road_out

    {chart,
     %{
       crossing_ordered_out: crossing_out,
       road_ordered_out: road_out,
       excess: crossing_out - road_out
     }}
  end

IO.puts(
  Jason.encode!(
    %{
      owners: owners,
      reference: frame,
      census: census,
      named_crossing: %{
        source: "operating-witness.json#/route/crossingEnvelope",
        bounds: route["crossingEnvelope"],
        center_to_cob: cob_displacement,
        cob_ordered_coordinates: coordinates.(cob_displacement),
        signed_support: named_support,
        translation_intervals_at_fixed_orientation: relative_offsets,
        actual_course_authorized: route["actualCourseAuthorized"],
        receipt: route["receipt"]
      },
      prepared_out_support: %{
        scope: "Knotting Rail TWO and complete authored Road compared at the Road origin",
        a_origin: road_origin,
        signed: support,
        four_containment_a: %{
          two_min_y: two_bottom,
          four_min_y: four_bottom,
          two_max_z: two_far,
          four_max_z: four_far
        }
      },
      pointing_read: %{
        source: pointing["source"],
        a: fifth_delta,
        b: vector.(fifth_delta, "B"),
        coefficients: fifth_components
      },
      prepared_four_to_five: four_to_five,
      filed_projectioning_crossing_section_extent_u:
        scene["projectioning-crossing"].registration["extent"],
      body_scope:
        "One CivicInstrument COB reference. Prepared chart geometry and synthetic owner-local TURNs."
    },
    pretty: true
  )
)
