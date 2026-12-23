# Start the same isolated synthetic runtime as the served native fixture.
# Stop before that fixture opens its own witness or mutates fixture state.
[scratch] = System.argv()
driver = Path.join(scratch, "native.exs")
[bootstrap, _] = driver |> File.read!() |> String.split("holding = \"personal\"", parts: 2)
Code.eval_string(bootstrap, [], file: driver)

alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestConjoint,
  AtRestOagRegarding,
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  AtRestStorybooking,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ContinuityProduction,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  HeldPurchase,
  ProjectioningManifold,
  ResoundingReadiness,
  ResponsiveApproach,
  SeventhReference,
  TerminalBearinging,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

alias PublicSituationMachineTurnZero.Workshop.{
  SnailBody,
  SnailEmergence,
  SnailWeave,
  SnailWeaveGeometry
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2]

{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(sha)
true = build == "897b04f660e37d99ee05ad5ded0bf4c4739d99ea"
holding = "personal"
epsilon = 1.0e-9
private = scratch |> Path.join("entering-fixture.json") |> File.read!() |> Jason.decode!()

owners =
  for side <- ["a", "b"] do
    {:ok, token} = CoStewardingProfile.authenticate(private[side], "synthetic-private-passphrase")
    %{token: token, owner: CoStewardingProfile.active(token).owner_id}
  end

[owner_a, owner_b] = owners
true = owner_a.owner != owner_b.owner
rows = Enum.map(owners, &Repo.get!(Standing, &1.owner, log: false))
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
world = Computatorium.native_world()
axle = AtRestAxleSection.read()
[[lo_x, low_y, lo_z], [hi_x, high_y, hi_z]] = axle.stock["bounds"]
foot = [(lo_x + hi_x) / 2, low_y, (lo_z + hi_z) / 2]
axle_size = [hi_x - lo_x, high_y - low_y, hi_z - lo_z]
native_ground = basis.groundward["center"]
true = norm(sub(native_ground, foot)) < epsilon
medium = TraversalingPurchase.medium()
reference = Computatorium.reference()
monitor = ProjectioningManifold.reliable()["monitor"]
stock_monitor = world["stock"]["cb:monitor"]["bounds"]
point = &CardRelationings.point/2
inverse = &CardRelationings.native_point/2
vector = fn p, chart -> sub(point.(p, chart), point.([0, 0, 0], chart)) end
study = fn entries, id -> Enum.find(entries, &(&1.id == id)).evidence end
round_trip = fn p, chart -> norm(sub(p, inverse.(point.(p, chart), chart))) end

signed_owners =
  for owner <- owners do
    cards = Grounding.diorama_standing(owner.token).cards
    turn = TheatreStanding.current_turn(cards)
    restep = AtRestRestep.read(cards, holding, nil)
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    file = turn["reciprocalSuccession"]["authoredOrigin"]["descriptor"]
    true = is_binary(file["id"]) and is_binary(file["revision"])

    {%{native: road, exact_return: retained}, %{exact_return: retained}} =
      {ContinuityProduction.source_line(cards, holding, "A", owner.token, nil),
       ContinuityProduction.source_line(cards, holding, "B", owner.token, nil)}

    other = if owner.owner == owner_a.owner, do: owner_b, else: owner_a
    nil = ContinuityProduction.source_line(cards, holding, "A", other.token, nil)

    phase =
      BoundedStageOne.context(
        "fixture",
        scene.geometry_revision,
        holding,
        %{turn: turn["index"]},
        cards
      )

    charts =
      for chart <- ["A", "B"], into: %{} do
        line = ContinuityProduction.source_line(cards, holding, chart, owner.token, nil)
        full = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, phase)
        body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
        mark = full.tupleship.stage_plate.pretending.marks
        true = mark == full.tupleship.akimbo.seam.marks
        foot_signed = point.(foot, chart)
        eye = body["eye"]["origin"]
        [low, high] = stock_monitor
        [left, bottom, near] = low
        [right, top, _far] = high

        near_corners = [
          [left, bottom, near],
          [right, bottom, near],
          [right, top, near],
          [left, top, near]
        ]

        monitor_direction = vector.(sub(monitor["center"], eye), chart)
        signed_reliable = Enum.map(monitor["corners"], &point.(&1, chart))
        signed_near = Enum.map(near_corners, &point.(&1, chart))
        [c1, c2, _, c4] = signed_reliable
        geometric_normal = cross(sub(c2, c1), sub(c4, c1))
        reliable_normal = scale(geometric_normal, 1 / norm(geometric_normal))

        reliable_hit =
          ProjectioningManifold.incidence(signed_reliable, point.(eye, chart), monitor_direction)

        near_hit =
          ProjectioningManifold.incidence(signed_near, point.(eye, chart), monitor_direction)

        true = abs(reliable_hit.parameter - 1) < epsilon

        points = %{
          axle_foot: foot,
          axle_coupon: axle.origin,
          groundward_zero: native_ground,
          seat: body["seat"],
          sacral: body["sacral"],
          left_hip: body["hips"]["left"],
          right_hip: body["hips"]["right"],
          eye: eye,
          cup: medium["soundCup"],
          lower_voicing_zero: inverse.(full.conjoint_zero.lower.native_mouth, chart),
          upper_ray_zero: inverse.(full.conjoint_zero.upper.native_eye, chart),
          reliable_monitor_center: monitor["center"],
          finished_table: Computatorium.registration().optics.finished_table
        }

        offsets =
          for {label, p} <- points, into: %{} do
            signed = point.(p, chart)
            offset = sub(signed, foot_signed)
            native_offset = sub(p, foot)

            true =
              round_trip.(p, chart) < epsilon and
                norm(sub(offset, vector.(native_offset, chart))) < epsilon

            {label,
             %{point: signed, offset: offset, native: native_offset, distance: norm(offset)}}
          end

        [left_hip, right_hip] = [points.left_hip, points.right_hip]

        sections =
          for %{"vertices" => [pivot, from, toward, pivot]} = section <- body["hipSections"] do
            true = norm(sub(pivot, body["sacral"])) < epsilon

            %{
              source: section["materialAddress"],
              vertices: Enum.map([pivot, from, toward, pivot], &point.(&1, chart)),
              base_extent: norm(sub(toward, from))
            }
          end

        centerings = study.(full.oag_regarding.studies, "A")
        u13_tip = hd(full.motor_course.interfaces).reference
        toes = full.tupleship.akimbo.seam.registry.civic_comparison
        true = length(toes.toes) == 4
        oag = AtRestOagRegarding.acquired_line(line.course, chart)
        held = HeldPurchase.current(cards, chart, restep, true)
        readings = full.tupleship.stage_plate.turn_references
        native_case = full.tupleship.groundward_gallery
        sites = native_case.ring.helical
        enclosure_gap = norm(sub(hd(sites), List.last(sites)))
        zero = SeventhReference.registered_zero(cards)[chart].zero
        coc = ResoundingReadiness.cupping(cards, turn["index"])
        f = FurnishingSurface.fifth_projection(chart)
        up = Computatorium.axes()
        table = points.finished_table

        controls =
          for out <- [1, 2, 2.999, 3, 3.001] do
            target = add(table, add(up.up, scale(up.out, out)))
            from = point.(table, chart)
            dir = vector.(sub(target, table), chart)

            crossing =
              Enum.map(
                sources["projectioning-crossing"].registration["corners"],
                &point.(&1, chart)
              )

            %{
              out: out,
              endpoint: point.(target, chart),
              crossing: ProjectioningManifold.incidence(crossing, from, dir),
              seventh: ProjectioningManifold.incidence(held.seventh, from, dir)
            }
          end

        {:ok, initial_read} =
          CardMotor.command(CardMotor.initial(), :ft, "card", %{"ordinal" => 1, "face" => chart})

        nil = TheatreStanding.current_turn(initial_read)

        chart_witness = %{
          source_read: %{
            turn: turn["index"],
            authored_mark_count: length(line.marks),
            card_count: length(line.addresses),
            filed_length: line.course.filed.developed,
            prefix: line.course.interval,
            interval_count: length(line.course.filed.intervals),
            inverse_residual: line.inverse_residual,
            mark_distance_binding: Map.get(line.course, :mark_distance_binding),
            road_matches_owner: road == line.native
          },
          offsets: offsets,
          native_contact: %{
            hip_span: norm(sub(left_hip, right_hip)),
            sections: sections,
            pose_degrees: pose.human_pivot,
            prepared_hip: native_case.hips,
            mounted_human_pose: full.tupleship.akimbo.body.installed_pose
          },
          inscribed: %{
            lexical: centerings.n_e,
            E14: oag.e14,
            historical_u13: Map.take(u13_tip, [:center, :fixed_bearing, :actual_return]),
            civic_toes: toes,
            normalization_comparison:
              Map.take(full.tupleship.akimbo.seam.registry, [
                :normalized_center,
                :outgoing_boundary,
                :authored_adjacency,
                :mounted_stitch
              ]),
            native_zero: zero,
            interim_head_zero: %{glyph: "0", source_binding: nil},
            interim_tail_I: %{glyph: "I", source_binding: nil}
          },
          planes: %{
            groundward:
              Map.take(full.tupleship.planes.groundward, [
                :source,
                :folder_world_point,
                :computer_world_point,
                :acquired_here
              ]),
            reliable_monitor: %{
              center: point.(monitor["center"], chart),
              corners: signed_reliable,
              normal: reliable_normal,
              eye_to_registered_center: reliable_hit,
              stock_near_cut_of_same_ray: near_hit
            },
            monitor_stock_bounds: Enum.map(stock_monitor, &point.(&1, chart)),
            body_triangle:
              Map.take(full.tupleship.akimbo.body, [:points, :basis, :origin, :installed_pose]),
            receiving: held.seventh,
            mounted_pivot: nil
          },
          two_marks: %{
            projected:
              Map.take(mark.cob, [
                :source,
                :point,
                :tip,
                :direction,
                :modeled_anchor,
                :pointer_elected
              ]),
            acquired:
              mark.acquired && Map.take(mark.acquired, [:source, :terminal, :chord, :developed]),
            source_separation_vector:
              if(mark.acquired, do: sub(mark.acquired.terminal, mark.cob.point)),
            source_separation:
              if(mark.acquired, do: norm(sub(mark.cob.point, mark.acquired.terminal)))
          },
          agar: %{
            groundward: oag.groundward,
            monitor: oag.monitor,
            fitted_cube: Map.take(full.tupleship.cubical.cubical, [:center, :edge, :actual_fit]),
            bounded_ring: %{
              samples: length(sites),
              endpoint_gap: enclosure_gap,
              closure: native_case.ring.actual_envelope
            },
            netting:
              Enum.map(
                full.tupleship.akimbo.seam.netting.sections,
                &Map.take(&1, [:angle, :finite_forward, :hit])
              ),
            seated_eye: point.(eye, chart)
          },
          regard: %{
            initial_card_turn: TheatreStanding.current_turn(initial_read),
            finite_oag_bar: oag.bar
          },
          continuation: %{
            fifth: f.point,
            tenth: "Addressed Hailing with a separate guarded Harbor authority",
            sixth_common: "Existing finite Hailing registration; no joined paired acquisition",
            seventh_plane: held.seventh,
            phase: Map.take(AtRestStorybooking.phase(turn), [:prepared, :carried, :office]),
            consecutive_terminal_bound: is_map(TerminalBearinging.read(cards)),
            detached_stationing:
              Map.take(full.tupleship.stage_plate.pretending.bar, [
                :points,
                :forward,
                :return,
                :intervals,
                :mounted,
                :occurrence_binding
              ]),
            axis_stops: controls,
            road_receipt: is_map(turn["reciprocalSuccession"]),
            cup_records: length(coc.retained),
            qualified_resounding: coc.qualified_resounding,
            operative_tone: coc.operative_tone,
            observationing_bell: coc.observationing_bell,
            alternate_table_reference_count:
              if(is_map(readings), do: map_size(readings), else: length(readings || []))
          }
        }

        {chart, chart_witness}
      end

    for {label, a} <- charts["A"].offsets do
      b = charts["B"].offsets[label]
      true = norm(sub(a.point, inverse.(b.point, "B"))) < epsilon
      true = norm(sub(vector.(a.offset, "B"), b.offset)) < epsilon
    end

    charts
  end

instrument = AtRestOnOn.instrument(sources)
same_ref = instrument.crossing.corners

wobble =
  for {label, [l, r]} <- [
        {"neutral", [0, 0]},
        {"left_push", [1, 0]},
        {"right_push", [0, 1]},
        {"left_pull", [-1, 0]},
        {"right_pull", [0, -1]},
        {"common_push", [1, 1]},
        {"common_pull", [-1, -1]},
        {"opposed", [-1, 1]},
        {"opposed_reverse", [1, -1]},
        {"return", [0, 0]}
      ] do
    measured = AtRestOnOn.wall_registration(reference, l, r, same_ref, instrument.eye.origin)
    signs = for point_a <- measured.corners, do: point.(point_a, "B")

    residual =
      Enum.zip_with(signs, measured.corners, &norm(sub(inverse.(&1, "B"), &2))) |> Enum.max()

    true = residual < epsilon and measured.registration.residual < epsilon

    %{
      motion: label,
      side_stations: measured.stations,
      fold_degrees: measured.degrees,
      signed_a: measured.corners,
      signed_b: signs,
      signed_inverse_residual: residual,
      native_inverse_residual: measured.registration.residual,
      rectangular: not is_nil(measured.registration.cuts),
      fourth_corner_gap: measured.registration.corner_error,
      finite_bar_margins: measured.registration.margins,
      issued_station: measured.registration.station_arrival
    }
  end

true = hd(wobble).signed_a == List.last(wobble).signed_a

{:ok, woven} =
  SnailWeave.import(File.read!("docs/visual-witnesses/snail-weave/two-woven-turns.json"))

emergence = SnailEmergence.model(woven, SnailWeaveGeometry.model(woven))
prefix = emergence.binding.prefix
coil = Enum.map(SnailBody.reference_arc().samples, & &1.point)
pairs = Enum.zip(coil, Enum.drop(coil, 96))
true = norm(sub(List.last(prefix), hd(coil))) < epsilon

{plan, vertical} =
  Enum.map(pairs, fn {[x, y, z], [u, v, w]} ->
    {:math.sqrt((x - u) ** 2 + (z - w) ** 2), abs(y - v)}
  end)
  |> Enum.unzip()

^rows = Enum.map(owners, &Repo.get!(Standing, &1.owner, log: false))

result = %{
  build: build,
  exact_owner_rows: true,
  separate_synthetic_owners: true,
  axle: %{
    size: axle_size,
    foot: foot,
    coupon_origin: axle.origin,
    coupon_bore: axle.bore,
    coupon_axial_interval: axle.axial_interval,
    coupon_axis_inverse: axle.inverse_residual,
    transverse_wall_clearance: (axle.bore - axle.width) / 2
  },
  owners: signed_owners,
  retained_seam_wobble: wobble,
  inherited_ribbon: %{
    here: Enum.at(prefix, 32),
    prefix_start: hd(prefix),
    prefix_end: List.last(prefix),
    prefix_points: length(prefix),
    coil_points: length(coil),
    source_join_gap: norm(sub(List.last(prefix), hd(coil))),
    plan_pairs: length(pairs),
    maximum_plan_residual: Enum.max(plan),
    minimum_height_gap: Enum.min(vertical)
  },
  station_24:
    ClaspedSections.seat_pan(ClaspedSections.references()["Station 24"], "A")["nativeStation24"],
  same_register_station_27: ClaspedSections.references()["Station 27"]
}

File.write!(Path.join(scratch, "operands.json"), Jason.encode!(result, pretty: true))
