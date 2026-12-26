defmodule PublicSituationMachineTurnZero.Architecture.AtRestAxleRegarding do
  @moduledoc "Finite FOUR, PANE and Bobbining studies in the existing NINTH Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{LayeringZero, SnailBody}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "82f966ef3d0d3d6c19a8150dc8e5c8becccd47b3"
  @world "source-world.json"
  @copper_authority "c80ffac17cb0a429c2eef6b5c1c347a25cd27c20"
  @local_coil SnailBody.reference_arc()
  @rise [0, 4, 0]
  @up [0, 1, 0]
  @depth [0, 0, 1]
  @horizontal [1, 0, 0]
  @layering (
              model = LayeringZero.model()

              Map.take(model, [:center, :version])
              |> Map.put(:paths, Map.new(model.pieces, &{&1.id, &1.paths}))
            )

  @doc "Read the common stock and bodily references from the signed seated chart."
  def seated_reference(chart) when chart in ~w(A B) do
    axle = stock(Computatorium.native_world(), "cb:square-axle", chart)
    [[x, y, z], [xx, yy, zz]] = axle.a_bounds
    foot = [(x + xx) / 2, y, (z + zz) / 2]
    ground = TraversalingPurchase.medium()["zero"]
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    monitor = ProjectioningManifold.reliable()["monitor"]
    [_, _, normal] = monitor["basis"]
    stock_monitor = stock(Computatorium.native_world(), "cb:monitor", chart)
    signed_foot = CardRelationings.point(foot, chart)
    seat = body["seat"]

    landmarks = [
      {"axle-foot", axle.source, foot},
      {"axle-top", axle.source, List.replace_at(foot, 1, yy)},
      {"groundward-zero", "TraversalingPurchase.medium/0#/zero", ground},
      {"seat", "EmbodiedRegarding.read/4#/seat", seat},
      {"sacral", "EmbodiedRegarding.read/4#/sacral", body["sacral"]},
      {"XT hip", "EmbodiedRegarding.read/4#/hips/left", body["hips"]["left"]},
      {"YT hip", "EmbodiedRegarding.read/4#/hips/right", body["hips"]["right"]},
      {"eye", "EmbodiedRegarding.read/4#/eye/origin", body["eye"]["origin"]},
      {"light", "EmbodiedRegarding.read/4#/light/origin", body["light"]["origin"]},
      {"cup", "EmbodiedRegarding.read/4#/hipRegistration/cup", body["hipRegistration"]["cup"]},
      {"monitor", "ProjectioningManifold.reliable/0#/monitor/center", monitor["center"]}
    ]

    offices =
      for {id, source, p} <- landmarks do
        sign = CardRelationings.point(p, chart)
        offset = vector(sub(p, foot), chart)

        %{
          id: id,
          source: source,
          point: sign,
          offset: offset,
          monitor_distance: dot(sub(p, monitor["center"]), normal),
          inverse_residual:
            norm(sub(CardRelationings.native_point(add(signed_foot, offset), chart), p))
        }
      end

    %{
      units: "EX-TENT",
      axle: %{source: axle.source, foot: signed_foot, base: axle.foot, extent: axle.dimensions},
      offices: offices,
      planes: %{
        groundward: %{
          office: "FOR STANDING FROM",
          origin: CardRelationings.point(ground, chart),
          normal: vector(@up, chart)
        },
        monitor: %{
          office: "FOR REGARDING TOWARD",
          corners: points(monitor["corners"], chart),
          normal: vector(normal, chart),
          stock_faces: [stock_monitor.lower, stock_monitor.upper]
        },
        pivot: %{
          office: "FOR PIVOTING",
          origin: CardRelationings.point(body["sacral"], chart),
          axis: vector(body["axis"], chart)
        }
      },
      agar: center_reference(seat, body["eye"]["origin"], chart),
      native_hip_difference: Enum.at(sub(body["hips"]["right"], body["hips"]["left"]), 1),
      hip_sections:
        Enum.map(
          body["hipSections"],
          &Map.update!(&1, "vertices", fn path -> points(path, chart) end)
        ),
      actual_loaded_pose: nil
    }
  end

  defp center_reference(seat, eye, chart) do
    cabinet = Computatorium.intervening()
    center = cabinet.center
    sign = &CardRelationings.point(&1, chart)
    sign_path = &points(&1, chart)
    [approach] = @layering.paths["cob:approach"]
    [bank] = @layering.paths["cob:bank"]
    direction = sub(eye, center)

    cuts =
      for {face, index} <- Enum.with_index(cabinet.faces),
          %{point: p, parameter: t, inside: inside} <-
            [ProjectioningManifold.incidence(Enum.take(face, 4), center, direction)] do
        %{
          face: index,
          point: sign.(p),
          parameter: t,
          finite: inside and t >= 0 and t <= 1
        }
      end

    %{
      source: cabinet.source,
      center: sign.(center),
      finite_faces: Enum.map(cabinet.faces, sign_path),
      sight: sign_path.([center, eye]),
      return: sign_path.([eye, center]),
      seat: sign_path.([center, seat]),
      direction: vector(direction, chart),
      inverse: vector(scale(direction, -1), chart),
      sight_cuts: cuts,
      ribbon: %{
        source: @layering.version,
        approach: sign_path.(approach),
        bank: sign_path.(bank),
        source_join_residual: norm(sub(List.last(approach), hd(bank))),
        center_attachment: nil,
        mounted_closure: nil
      }
    }
  end

  def read(%{chart: chart, motor_course: motor, fifth_regarding: fifth, oag_regarding: oag}) do
    world = Computatorium.native_world()
    [_, zero, sacral, transmission, ground, _, continuity] = motor.interfaces
    [_, _, _, optical | _] = Enum.map(fifth.studies, & &1.evidence)
    [_, _, axes | _] = Enum.map(oag.studies, & &1.evidence)

    # These reads are the existing Layering ZERO paths, with their original split and endpoints.
    model = @layering
    source = model.paths
    [coil] = Map.fetch!(source, "snail:coil")
    [approach] = Map.fetch!(source, "cob:approach")
    [bank] = Map.fetch!(source, "cob:bank")
    [yt] = Map.fetch!(source, "cob:return")
    axle = stock(world, "cb:square-axle", chart)
    bore = AtRestAxleSection.read()
    seat = stock(world, "cb:seat", chart)
    table = stock(world, "cb:table", chart)
    enclosure = enclosure(world, chart)
    pane = pane(world, optical, chart)
    helix = helix(coil, model, chart)
    balance = balance(helix, optical, chart)
    adjacent = adjacent(coil, chart)
    contact = return_contact(yt, axle.a_bounds, chart)
    axes = %{bar: axes.bar.course, inscriptions: axes.courses}

    axle_read = %{
      axle: axle,
      retained_bore: %{
        source: bore.source,
        interval_a: bore.axial_interval,
        width: bore.bore,
        clearance_per_side: (bore.bore - bore.width) / 2
      },
      rear_wall: points(world["fixed"]["wall"]["points"], chart),
      fixed_post: points(world["fixed"]["post"], chart),
      axes: axes,
      layering_transverse: points(hd(source["transverse:axis"]), chart),
      return_source: "LayeringZero.model/0#/pieces/cob:return",
      yt_return: points(yt, chart),
      yt_axle_intersections: contact,
      yt_to_xt: yt_to_xt(chart, axle.a_bounds),
      ribbon: optical.stock,
      same_occurrence_support: nil,
      mounted_passage: nil
    }

    seating = %{
      source: [sacral.source, transmission.source, ground.source],
      seat: seat,
      table: table,
      upper_zero: zero.reference.upper,
      lower_zero: zero.reference.lower,
      landmarks: sacral.reference.landmarks,
      groundward: ground.reference,
      prepared_needle_to_collar: transmission.reference.trial_forward,
      reciprocal: transmission.reference.trial_reverse,
      cloth: transmission.reference.cloth,
      source_approach: points(approach, chart),
      source_bank: points(bank, chart),
      actual_seat_cup: nil,
      actual_sounding_cup: nil,
      loaded_valve_collar: nil
    }

    exercise = %{
      continuity: continuity.reference,
      own_archway: "Existing authenticated NINTH entrance",
      preview: "Open this Gaging and regard the signed source without changing it.",
      over_across: "Use the existing A and B Regard controls.",
      return: "Use the existing Return control to settle to the entering view.",
      acquired_material: nil,
      motor_turned: false
    }

    studies = [
      {"01", "Groundward FOUR and protected SIX",
       "Read the existing SIX footprint and the proposed FOUR rise above it. Actual seatedCeiling is held.",
       enclosure,
       diagram(chart, @depth, @up, [
         {"Grounded HERE", enclosure.ground},
         {"FOUR trial · translated footprint", enclosure.four, true},
         {"Protected SIX", enclosure.six},
         {"Fixed post", axle_read.fixed_post}
       ])},
      {"02", "Square axle, Bar, Ribbon and returning YT",
       "Regard the four separate source courses. Trial YT has no surveyed through-axle receiver.",
       axle_read,
       diagram(chart, @depth, @horizontal, [
         {"Axle section", axle.foot},
         {"ON–ON Bar", axes.bar.endpoints},
         {"Layering transverse bearing", axle_read.layering_transverse},
         {"Layering YT return", axle_read.yt_return, true},
         {"Filed YT TO XT", axle_read.yt_to_xt.course}
       ])},
      {"03", "Monitor, near aperture and rear Seat PANE",
       "Compare independent Eye, Light and Voicing with the rear Seat land and finite stock. The PANE remains PRETEND.",
       pane,
       diagram(chart, @depth, @up, [
         {"Monitor stock section", pane.monitor.profile},
         {"Near-aperture interval", pane.aperture.profile},
         {"Seat back stock section", pane.seat_back.profile},
         {"PRETEND PANE", pane.candidate.corners, true},
         {"Eye to Monitor", ray_witness(pane.incidence.monitor.eye, optical.eye)},
         {"Light to PANE reference", ray_witness(pane.incidence.candidate.light, optical.light),
          true},
         {"Initial Voicing source", optical.voicing.path}
       ])},
      {"04", "Traversaling Seat, Cup and Table",
       "Follow the Groundward and sacral landmarks beside the prepared Needle–Collar course. Actual Cup receipts are held.",
       seating,
       diagram(chart, @depth, @up, [
         {"Seat", seat.profile},
         {"Table", table.profile},
         {"Groundward / sacral", seating.groundward.through_sacral_comparison},
         {"Needle–Collar trial", seating.prepared_needle_to_collar, true},
         {"Seat approach and bank", seating.source_approach ++ tl(seating.source_bank), true}
       ])},
      {"05", "Helical source and material section",
       "Regard the established Old Copper Tunnel and the filed coil source. The particular PIN plate and fitted Seat return remain held.",
       helix,
       diagram(chart, @depth, @up, [
         {"Layering ZERO source coil", helix.points},
         {"Station 96 section reference", helix.frame.section, true}
       ])},
      {"06", "Equal quadrants and opposing Vanishing regards",
       "Equal roundabout samples balance. Ideal directions carry no finite endpoint or near P-I election.",
       balance,
       diagram(chart, @horizontal, @depth, [
         {"Source radial quadrants", balance.samples},
         {"Inward radial comparisons",
          [Enum.at(balance.samples, 0), balance.center, Enum.at(balance.samples, 2)], true},
         {"Independent Eye direction", direction_witness(optical.eye)},
         {"Independent Light direction", direction_witness(optical.light)}
       ])},
      {"07", "Adjacent Regardings of the same material",
       "Compare prospective stations 96 and 97. The shared stock and current TERM/TURN stay fixed.",
       adjacent,
       diagram(chart, @depth, @up, [
         {"One continuous local source", adjacent.neighborhood},
         {"Adjacent discrete cuts", Enum.map(adjacent.states, & &1.point), true}
       ])},
      {"08", "Owner-local Regard, OVER ACROSS and Return",
       "Open a Gaging, choose the reciprocal chart, then use Return to settle at the entering view.",
       exercise,
       diagram(chart, @depth, @up, [
         {"Groundward / sacral", seating.groundward.through_sacral_comparison},
         {"Seat approach", seating.source_approach},
         {"Fixed post", axle_read.fixed_post},
         {"FOUR trial", enclosure.four, true},
         {"Protected SIX", enclosure.six}
       ])}
    ]

    %{
      authority: @authority,
      chart: chart,
      units: "EX-TENT, radians and inverse EX-TENT",
      motor_turned: false,
      studies:
        Enum.map(studies, fn {id, title, summary, evidence, diagram} ->
          %{id: id, title: title, summary: summary, evidence: evidence, diagram: diagram}
        end)
    }
  end

  defp enclosure(world, chart) do
    [[x, floor, z], [xx, ceiling, zz]] = world["six"]
    registered = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
    [a, b, c, d] = ground = Enum.take(registered["boundary"], 4)
    four = Enum.map(ground, &add(&1, @rise))
    six = [[x, ceiling, z], [x, ceiling, zz], [xx, ceiling, zz], [xx, ceiling, z]]
    forward = vector(@rise, chart)

    %{
      source: "CardRelationings.source/0#/squares/grounded-HERE · " <> @world <> "#/six",
      ground: points(ground, chart),
      four: points(four, chart),
      six: points(six, chart),
      horizontal_dimensions: [norm(sub(b, a)), norm(sub(d, a))],
      six_horizontal_dimensions: [xx - x, zz - z],
      registered_boundary: points([a, b, c, d], chart),
      ground_normal: vector(@up, chart),
      upper_normal: vector(@up, chart),
      candidate_from: hd(points(ground, chart)),
      candidate_toward: hd(points(four, chart)),
      forward: forward,
      reverse: scale(forward, -1),
      inverse_residual: inverse_residual(four, chart),
      candidate_to_protected_six: ceiling - floor - Enum.at(@rise, 1),
      straight_four_plus_four: 8,
      seated_ceiling: nil,
      actual_support: nil
    }
  end

  defp pane(world, optical, chart) do
    aperture = world["aperture"]
    bounds = Enum.zip_with([aperture["x"], aperture["y"], aperture["z"]], & &1)
    aperture = section(@world <> "#/aperture", bounds, chart)
    monitor = stock(world, "cb:monitor", chart)
    seat_back = stock(world, "cb:seat-back", chart)
    [[_, _, rear_outer], [_, _, rear]] = seat_back.a_bounds
    [_, [_, _, near_back]] = aperture.a_bounds
    [[_, _, monitor_front], [_, _, monitor_back]] = monitor.a_bounds
    monitor_center = (monitor_front + monitor_back) / 2
    delta = vector([0, 0, rear - near_back], chart)
    candidate = %{corners: seat_back.upper, normal: vector(@depth, chart), stock: nil}
    rays = Map.take(optical, [:eye, :light, :voicing])

    %{
      source: @world <> "#/stock · #/aperture",
      monitor: monitor,
      aperture: aperture,
      seat_back: seat_back,
      candidate: candidate,
      forward_aperture_to_rear: delta,
      reverse: scale(delta, -1),
      signed_aperture_to_rear: rear - near_back,
      signed_monitor_to_rear: [rear - monitor_center, rear_outer - monitor_center],
      signed_aperture_to_outer: rear_outer - near_back,
      normal: vector(@depth, chart),
      inverse_residual: rear |> face(seat_back.a_bounds) |> inverse_residual(chart),
      optical_sources: rays,
      incidence: %{
        monitor: incidence(monitor.lower, rays),
        aperture: incidence(aperture.upper, rays),
        candidate: incidence(candidate.corners, rays),
        seat_back_outer: incidence(seat_back.lower, rays)
      },
      actual_fitted_pane: nil,
      supported_passage: nil
    }
  end

  defp incidence(corners, rays) do
    Map.new(rays, fn {key, ray} ->
      hit = ProjectioningManifold.incidence(corners, ray.origin, ray.direction)
      reverse = ProjectioningManifold.incidence(corners, ray.origin, scale(ray.direction, -1))

      reading =
        if hit do
          [a, b, _, d] = corners

          margins =
            Enum.zip_with([norm(sub(b, a)), norm(sub(d, a))], hit.uv, &(&1 * min(&2, 1 - &2)))

          Map.merge(hit, %{
            finite_margins: margins,
            forward_finite: hit.inside && hit.parameter > 0,
            reverse_parameter: reverse.parameter,
            inverse_residual: norm(sub(hit.point, reverse.point))
          })
        end

      {key, reading}
    end)
  end

  defp helix(coil, model, chart) do
    center = model.center
    point = Enum.at(coil, 96)
    a = Enum.at(coil, 95)
    c = Enum.at(coil, 97)
    tangent = unit(sub(c, a))
    binormal = unit(cross(sub(point, a), sub(c, point)))
    normal = unit(cross(binormal, tangent))
    width = 0.16
    thickness = 0.04

    section =
      for {side, depth} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}, {-1, -1}] do
        point
        |> add(scale(binormal, side * width / 2))
        |> add(scale(normal, depth * thickness / 2))
      end

    %{
      source: model.version <> "#/pieces/snail:coil · SnailBody.arc_point/1",
      points: points(coil, chart),
      axis_point: CardRelationings.point(center, chart),
      axis: vector(@up, chart),
      station_count: length(coil),
      radius: norm(radial(point, center)),
      axial_displacement_per_source_revolution: dot(sub(point, hd(coil)), @up),
      pitch_per_positive_right_hand_revolution: -dot(sub(point, hd(coil)), @up),
      step_angle_about_up: angle(radial(a, center), radial(point, center)),
      signed_winding_turns:
        (length(coil) - 1) * angle(radial(a, center), radial(point, center)) / (2 * :math.pi()),
      frame: %{
        station: 96,
        point: CardRelationings.point(point, chart),
        tangent: vector(tangent, chart),
        normal: vector(normal, chart),
        binormal: vector(binormal, chart),
        curvature: curvature(a, point, c),
        stride_two_curvature: curvature(Enum.at(coil, 94), point, Enum.at(coil, 98)),
        section: points(section, chart),
        section_source: "GeometryExploration retained Ribbon stock comparison",
        width: width,
        thickness: thickness
      },
      inverse_residual: inverse_residual(coil, chart),
      copper_tunnel: copper_identity(chart),
      actual_mounted_section: nil
    }
  end

  defp copper_identity(chart) do
    points = Enum.map(@local_coil.samples, & &1.point)
    frame = Enum.at(@local_coil.samples, 96)

    %{
      name: "Old Copper Tunnel",
      standing: "Recovered inherited Tunnel · registerable source identity",
      authority: @copper_authority,
      source: "9943c3a6cbd812f43d2f413f1107aa006e3ec534 · earline-responsive-4402/geometry.md",
      lineage: "Coil → Snail House → Copper Tunnel · one course with two ordered material sides",
      native_profile: %{
        source: @local_coil.version,
        stations: length(points),
        purchases: length(@local_coil.purchases),
        windings: 1.5,
        analytic_developed_length: @local_coil.length,
        sampled_developed_length: course_length(points),
        units: "Native reference units",
        station: 96,
        tangent: vector(frame.tangent, chart),
        radial: vector(frame.radial, chart),
        binormal: vector(frame.binormal, chart)
      },
      historic_roof: %{a_y: 6, paired_sites: 16, available_sites: 36},
      human_pin_identification: "Old Copper Wire Tunnel",
      exact_pin_plate: nil,
      physical_pin: nil,
      seat_return: nil,
      mounted_groundward_join: nil,
      registry_mutation: false
    }
  end

  defp balance(helix, optical, chart) do
    center = CardRelationings.native_point(helix.axis_point, chart)
    r = helix.radius
    origin = add(center, [0, 4, 0])
    offsets = [[r, 0, 0], [0, 0, r], [-r, 0, 0], [0, 0, -r]]
    samples = Enum.map(offsets, &add(origin, &1))
    inward = Enum.map(offsets, &vector(scale(&1, -1), chart))
    direction = optical.eye.direction

    %{
      source:
        "Equal-angle comparison at the FOUR trial plane, with Layering ZERO reference radius",
      center: CardRelationings.point(origin, chart),
      samples: points(samples ++ [hd(samples)], chart),
      inward: inward,
      outward: Enum.map(inward, &scale(&1, -1)),
      inward_balance: Enum.reduce(inward, [0, 0, 0], &add/2),
      radii: Enum.map(offsets, &norm/1),
      source_stations: [0, 24, 48, 72],
      source_quadrants: Enum.map([0, 24, 48, 72], &Enum.at(helix.points, &1)),
      ideal_vanishing: %{from: scale(direction, -1), toward: direction, finite_endpoint: nil},
      distinct_light: optical.light,
      near_p_i: nil,
      physical_convergence: nil,
      continuous_flow: nil
    }
  end

  defp adjacent(coil, chart) do
    total = course_length(coil)

    states =
      for station <- [96, 97] do
        {before, suffix} = Enum.split(coil, station)
        [point | _] = suffix
        prefix = before ++ [point]
        prefix_length = course_length(prefix)
        suffix_length = course_length(suffix)

        %{
          station: station,
          point: CardRelationings.point(point, chart),
          prefix_length: prefix_length,
          suffix_length: suffix_length,
          balance_residual: prefix_length + suffix_length - total,
          shared_endpoint: CardRelationings.point(List.last(prefix), chart),
          tangent: vector(unit(sub(Enum.at(coil, station + 1), List.last(before))), chart)
        }
      end

    forward = vector(sub(Enum.at(coil, 97), Enum.at(coil, 96)), chart)

    %{
      source: "LayeringZero.model/0#/pieces/snail:coil",
      developed_sampled_length: total,
      neighborhood: points(Enum.slice(coil, 92, 11), chart),
      states: states,
      forward: forward,
      reverse: scale(forward, -1),
      inverse_residual: inverse_residual(coil, chart),
      payout: nil,
      actual_progression: nil
    }
  end

  @doc "Read the filed straight Wall reference and the occupied Foot-Restinging Thing."
  def yt_to_xt(chart) do
    world = Computatorium.native_world()
    bounds = world["stock"]["cb:square-axle"]["bounds"]
    read = yt_to_xt(chart, bounds)
    [[left, bottom, near], [right, top, far]] = bounds
    foot = [(left + right) / 2, bottom, (near + far) / 2]
    axle_top = List.replace_at(foot, 1, top)
    terminal = List.last(read.course) |> CardRelationings.native_point(chart)
    signed_trial_end = add(terminal, scale(unit(sub(axle_top, terminal)), 1.50))
    bore = AtRestAxleSection.read()

    Map.merge(read, %{
      occupied: %{
        source: @world <> "#/stock/cb:square-axle",
        axis: points([foot, axle_top], chart),
        bounds_native: bounds
      },
      fixed_post: points(world["fixed"]["post"], chart),
      bore: %{
        source: bore.source,
        interval_a: bore.axial_interval,
        side_clearance: (bore.bore - bore.width) / 2
      },
      straight_trial: %{
        extent: 1.50,
        endpoint: CardRelationings.point(signed_trial_end, chart),
        occupied_hits: return_contact([terminal, signed_trial_end], bounds, chart)
      },
      developed_same_source: nil
    })
  end

  @doc "Register the native occupied stock and its ordered Groundward edge from TURN ZERO."
  def foot_restinging(chart) when chart in ~w(A B) do
    world = Computatorium.native_world()
    stock = stock(world, "cb:square-axle", chart)
    [[x, y, z], [xx, yy, zz]] = bounds = stock.a_bounds
    [zero, foot, seat] = world["fixed"]["zero_one"]
    [from, toward] = edge = Enum.take(stock.upper, 2)
    to_xt = return_contact([zero, foot], bounds, chart)
    [signed_zero, signed_foot] = xt_path = points([zero, foot], chart)

    face_cut =
      ProjectioningManifold.finite_incidence(
        stock.upper,
        signed_zero,
        sub(signed_foot, signed_zero)
      )

    faces = %{
      foot: %{
        corners: stock.foot |> Enum.take(4) |> Enum.reverse(),
        normal: vector([0, -1, 0], chart)
      },
      lower: %{corners: Enum.reverse(stock.lower), normal: vector([0, 0, -1], chart)},
      upper: %{corners: stock.upper, normal: vector([0, 0, 1], chart)},
      axial_top: %{
        corners: points([[x, yy, z], [x, yy, zz], [xx, yy, zz], [xx, yy, z]], chart),
        normal: vector([0, 1, 0], chart)
      },
      adjacent_positive_x: %{
        corners: points([[xx, y, zz], [xx, y, z], [xx, yy, z], [xx, yy, zz]], chart),
        normal: vector([1, 0, 0], chart)
      }
    }

    %{
      source: stock.source,
      revision: stock.revision,
      bounds_a: bounds,
      signed_bounds: points(bounds, chart),
      dimensions: stock.dimensions,
      faces: faces,
      fore_edge: %{
        id: "square-axle/fore-edge",
        source: stock.source,
        turn: 0,
        face: :upper,
        order: [1, 2],
        forward: edge,
        reciprocal: [toward, from],
        axis: unit(sub(toward, from)),
        normal: faces.upper.normal,
        native_return: Enum.map(edge, &CardRelationings.native_point(&1, chart))
      },
      foot_to_seat: points([foot, seat], chart),
      occupied_axis: points([foot, [Enum.at(foot, 0), yy, Enum.at(foot, 2)]], chart),
      fixed_six_post: points(world["fixed"]["post"], chart),
      xt_to_xt: %{
        source: @world <> "#/fixed/zero_one/0–1",
        path: xt_path,
        hits: to_xt,
        finite_face: %{
          incidence: face_cut,
          disposition: if(face_cut.inside, do: :interior, else: :boundary_not_interior),
          actual_pin: nil
        },
        return: points([foot, zero], chart)
      },
      yt_to_xt: yt_to_xt(chart),
      actual_receiver: nil,
      actual_pin: nil
    }
  end

  defp yt_to_xt(chart, [_, [_, top, _]] = bounds) do
    inscription = Enum.find(Computatorium.registration().inscriptions, &(&1.id == "yt-to-xt"))
    [_, terminal] = inscription.points

    %{
      source: inscription.source,
      course: points(inscription.points, chart),
      inverse: points(Enum.reverse(inscription.points), chart),
      axial_gap: Enum.at(terminal, 1) - top,
      axle_intersections: return_contact(inscription.points, bounds, chart)
    }
  end

  defp return_contact(path, bounds, chart) do
    faces =
      for axis <- [0, 1, 2], corner <- bounds do
        {u, v} = List.to_tuple(Enum.reject([0, 1, 2], &(&1 == axis)))
        [lo, hi] = bounds

        for {p, q} <- [{lo, lo}, {hi, lo}, {hi, hi}, {lo, hi}] do
          corner |> List.replace_at(u, Enum.at(p, u)) |> List.replace_at(v, Enum.at(q, v))
        end
      end

    for {[from, toward], segment} <-
          path |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index(),
        face <- faces,
        hit = ProjectioningManifold.incidence(face, from, sub(toward, from)),
        hit && hit.parameter >= 0 && hit.parameter <= 1 &&
          Enum.all?(hit.uv, &(&1 >= -1.0e-9 && &1 <= 1 + 1.0e-9)) do
      %{
        segment: segment,
        parameter: hit.parameter,
        point: CardRelationings.point(hit.point, chart)
      }
    end
  end

  defp stock(world, id, chart) do
    stock = world["stock"][id]

    section(@world <> "#/stock/" <> id, stock["bounds"], chart)
    |> Map.put(:revision, stock["revision"])
  end

  defp section(source, [[x, y, z], [xx, yy, zz]] = bounds, chart) do
    profile = [[x, y, z], [x, yy, z], [x, yy, zz], [x, y, zz], [x, y, z]]
    foot = [[x, y, z], [x, y, zz], [xx, y, zz], [xx, y, z], [x, y, z]]

    %{
      source: source,
      a_bounds: bounds,
      dimensions: [xx - x, yy - y, zz - z],
      lower: z |> face(bounds) |> points(chart),
      upper: zz |> face(bounds) |> points(chart),
      profile: points(profile, chart),
      foot: points(foot, chart)
    }
  end

  defp face(z, [[x, y, _], [xx, yy, _]]), do: [[x, y, z], [xx, y, z], [xx, yy, z], [x, yy, z]]

  defp radial([x, _, z], [a, _, b]), do: [x - a, 0, z - b]
  defp angle(a, b), do: :math.atan2(dot(cross(a, b), @up), dot(a, b))

  defp curvature(a, b, c) do
    2 * norm(cross(sub(b, a), sub(c, b))) / (norm(sub(b, a)) * norm(sub(c, b)) * norm(sub(c, a)))
  end

  defp course_length(path) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)
    |> Enum.sum()
  end

  defp ray_witness(nil, ray), do: direction_witness(ray)
  defp ray_witness(%{point: point}, ray), do: [ray.origin, point]
  defp direction_witness(ray), do: [ray.origin, add(ray.origin, ray.direction)]

  defp diagram(chart, horizontal, vertical, paths) do
    origin = CardRelationings.point([0, 0, 0], chart)
    horizontal = vector(horizontal, chart)
    vertical = vector(vertical, chart)

    %{
      basis: [horizontal, vertical],
      origin: origin,
      paths:
        Enum.map(paths, fn path ->
          [label, coordinates | options] = Tuple.to_list(path)

          %{
            label: label,
            trial: options == [true],
            points:
              Enum.map(coordinates, fn point ->
                delta = sub(point, origin)
                [dot(delta, horizontal), dot(delta, vertical)]
              end)
          }
        end)
    }
  end

  defp points(paths, chart), do: Enum.map(paths, &CardRelationings.point(&1, chart))
  defp vector(v, chart), do: ClaspedSections.vector(v, chart)

  defp inverse_residual(path, chart) do
    returned = path |> points(chart) |> Enum.map(&CardRelationings.native_point(&1, chart))
    Enum.zip_with(path, returned, &norm(sub(&1, &2))) |> Enum.max()
  end
end
