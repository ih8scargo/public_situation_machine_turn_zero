# Read-only source replay and in-memory Card fixtures. No application or database is started.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestRestep,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CollarRegistration,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  GroundwardUpstanding,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningManifold,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{source, 0} = System.cmd("git", ["rev-parse", "HEAD"])
source = String.trim(source)
true = source == "63e6b8f67519bee8971598213ac79b9e24add990"
point_b = &CardRelationings.point(&1, "B")
vector_b = fn [x, y, z] -> [x, z, -y] end
coeff = fn [x, y, z] -> [x, y - z, :math.sqrt(2) * z] end

course = fn a, b ->
  d = sub(b, a)

  %{
    a: [a, b],
    b: Enum.map([a, b], point_b),
    direction_a: d,
    direction_b: vector_b.(d),
    oag_a: coeff.(d),
    oag_b_display: coeff.(vector_b.(d)),
    extent: norm(d),
    return_a: [b, a],
    return_b: Enum.map([b, a], point_b),
    return_oag_a: coeff.(sub(a, b)),
    return_oag_b_display: coeff.(vector_b.(sub(a, b)))
  }
end

join = fn a, b, office ->
  [xt, p] = a["xtTowardYt"]
  [yb, xb] = b["xtTowardYt"] |> Enum.reverse()
  [native, tip] = a["ytTowardYt"]
  directed = sub(tip, native)
  [^p, ^xt] = a["ytToXt"]
  [^yb, ^xb] = b["ytToXt"]

  inverse = fn points ->
    Enum.zip_with(
      points,
      Enum.map(points, &(point_b.(&1) |> CardRelationings.native_point("B"))),
      &norm(sub(&1, &2))
    )
    |> Enum.max()
  end

  true = b["xtTowardYt"] == Enum.map([xt, p], point_b)
  true = norm(sub(directed, sub(p, xt))) < 1.0e-10

  %{
    office: office,
    pocket: a["pocket"],
    bearing: a["apertureBearing"],
    through: course.(xt, p),
    reciprocal: course.(p, xt),
    producer_continuation: course.(native, tip),
    appointed_pretend_continuation: course.(p, add(p, directed)),
    producer_terminal_local: a["pinning"]["terminalInDeparture"],
    endpoint_delta_a: sub(native, p),
    endpoint_delta_b: vector_b.(sub(native, p)),
    endpoint_residual: norm(sub(native, p)),
    vector_residual: norm(sub(directed, sub(p, xt))),
    inverse: inverse.([xt, p, native, tip]),
    retained_opening: a["openedAt"]
  }
end

initial = CardMotor.initial()

prepare = fn cards, tag ->
  plan = FurnishingSurface.ordinary_proposal(cards)
  a = CollarRegistration.prospective(plan, ConstitutionalAlignment.read(cards, "A"), "A")
  b = CollarRegistration.prospective(plan, ConstitutionalAlignment.read(cards, "B"), "B")

  %{
    read: join.(a, b, tag),
    aperture_office: plan["apertureOffice"],
    authorized_address: plan["address"],
    preceding: plan["from"],
    revision: plan["draftDigest"],
    draft_source: FurnishingSurface.read(cards)["draftSource"],
    plane: Map.take(plan["plane"], ~w(center basis corners))
  }
end

command = fn cards, operation, params, holding ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
  next
end

stage = fn cards, holding, turn, body ->
  authored =
    command.(cards, "ordinary_text", %{"text" => body, "turn" => to_string(turn)}, holding)

  command.(authored, "ordinary_square", %{"index" => 3}, holding)
end

fixtures =
  for holding <- ["synthetic-cr159-alpha", "synthetic-cr159-beta"], into: %{} do
    aboard = command.(initial, "ordinary_aboard", %{}, holding)
    first = stage.(aboard, holding, 0, "G · CR-159 synthetic outward String")

    moved =
      command.(
        first,
        "ordinary_regarding",
        %{
          "action" => "point",
          "along" => 1,
          "pivot" => 30,
          "address" => [0, 0],
          "occasion" => FurnishingSurface.ordinary_occasion(first)
        },
        holding
      )
      |> then(&command.(&1, "ordinary_square", %{"index" => 3}, holding))

    moved_plan = FurnishingSurface.ordinary_proposal(moved)

    {:error, moved_refusal} =
      CardMotor.command(moved, :ft, "surface_open", %{
        "holding" => holding,
        "token" => FurnishingSurface.token(moved, moved_plan)
      })

    true = TheatreStanding.current_turn(moved) == nil

    second = fn turn -> stage.(turn, holding, 1, "U · CR-159 synthetic successor String") end

    {records, _last} =
      Enum.map_reduce(1..2, first, fn index, cards ->
        plan = FurnishingSurface.ordinary_proposal(cards)
        token = FurnishingSurface.token(cards, plan)
        next = command.(cards, "surface_open", %{"token" => token}, holding)
        turn = TheatreStanding.current_turn(next)
        ^index = turn["index"]
        turns = next["traversaling_purchase"]["turns"]

        acquired =
          join.(
            CollarRegistration.acquired(turns, turn, "A"),
            CollarRegistration.acquired(turns, turn, "B"),
            "acquired from retained opening"
          )

        wrong_turn = put_in(turn, ["succession", "tunnel", "openedAt"], 999)
        true = CollarRegistration.acquired(turns, wrong_turn, "A") == nil

        {:error, _} =
          CardMotor.command(next, :ft, "surface_open", %{"holding" => holding, "token" => token})

        {:error, _} =
          AtRestRestep.sweep(nil, cards, holding, %{token: "synthetic", command: %{}}, %{
            "token" => "synthetic",
            "face" => "B",
            "from" => [300, 60],
            "toward" => [301, 120]
          })

        receipt = turn["reciprocalSuccession"]
        true = turn["plane"]["corners"] == plan["plane"]["corners"]
        true = turn["plane"]["basis"] == plan["plane"]["basis"]

        row = %{
          owner_fixture: holding,
          index: index,
          aperture: turn["aperture"],
          address: turn["address"],
          preview: prepare.(cards, "elected prospective"),
          acquired: acquired,
          terminal: ConstitutionalAlignment.terminal(turn),
          turn_pin: turn["succession"]["pin"],
          predecessor: receipt["predecessor"],
          authored_origin: receipt["authoredOrigin"],
          writing_reference: turn["writingReference"],
          piece_writing_reference: next["piece"]["writingReference"],
          authorized_scope: "isolated in-memory state",
          road: Map.take(receipt["road"] || %{}, ~w(registration interval developed)),
          head_tail: receipt["headTail"],
          marks: receipt["authoredMarks"],
          arc: turn["anchored"],
          opening_tunnel: turn["succession"]["tunnel"],
          supported_material_receipt: nil
        }

        {row, if(index == 1, do: second.(next), else: next)}
      end)

    {holding,
     %{
       acquired: records,
       moved_prospect: prepare.(moved, "separate /02 +30° candidate"),
       moved_open_refusal: moved_refusal
     }}
  end

reliable = ProjectioningManifold.reliable()
bodily = AtRestBodilySection.read()
ground_seat = course.(bodily.foot, bodily.seat)
body_offset = course.(bodily.seat, add(bodily.seat, [0, 1, 1]))
true = abs(body_offset.extent - :math.sqrt(2)) < 1.0e-12
ground = ProjectioningManifold.square(bodily.foot, [[1, 0, 0], [0, 0, -1], [0, 1, 0]], 4)

pretend_over =
  ProjectioningManifold.square(add(bodily.foot, [0, 1, 0]), reliable["monitor"]["basis"], 4)

square = fn s ->
  corners = s["corners"] || Enum.take(s["boundary"], 4)
  s = Map.put(s, "corners", corners)

  %{
    a: s,
    corners_b: Enum.map(s["corners"], point_b),
    center_b: point_b.(s["center"]),
    basis_b: Enum.map(s["basis"], vector_b),
    plan_xz: Enum.map(s["corners"], fn [x, _, z] -> [x, z] end),
    elevation_xy: Enum.map(s["corners"], fn [x, y, _] -> [x, y] end),
    transverse_zy: Enum.map(s["corners"], fn [_, y, z] -> [z, y] end)
  }
end

stock_center = [3, 2.4, -1]
perch = NinthPerch.read()
[near, far] = perch.aperture
[a, b, _, d] = near
w = norm(sub(b, a))
h = norm(sub(d, a))
opening_basis = [unit(sub(b, a)), unit(sub(d, a)), unit(cross(sub(b, a), sub(d, a)))]

down_origin = [2.94, 0, -1]
down = fn [x, y, z] -> add(down_origin, [x - 2.94, z + 1, -(y - 3.54)]) end
restore = fn [x, y, z] -> [x, -z + 2.54, y - 1] end
true = Enum.all?(near ++ far, fn q -> norm(sub(q, restore.(down.(q)))) < 1.0e-12 end)

aperture = %{
  source: "NinthPerch.read/0 · aperture/0 and aperture/1",
  near_a: near,
  far_a: far,
  near_b: Enum.map(near, point_b),
  far_b: Enum.map(far, point_b),
  width: w,
  height: h,
  area: w * h,
  depth: norm(sub(hd(far), a)),
  near_down_over_ground_a: Enum.map(near, down),
  far_down_over_ground_a: Enum.map(far, down),
  near_down_over_ground_b: Enum.map(near, &(down.(&1) |> point_b.())),
  far_down_over_ground_b: Enum.map(far, &(down.(&1) |> point_b.())),
  groundwise_status:
    "PRETEND rotation −90° about ordered +X and translation; finite aperture remains separate",
  basis_a: opening_basis,
  basis_b: Enum.map(opening_basis, vector_b),
  local_a: Enum.map(near, &CardThreshold.chart(&1, a, opening_basis)),
  ground_shadow_a: Enum.map(near, fn [x, _, z] -> [x, 0, z] end)
}

pocket = InauguralComingAboard.pockets("ROOMING/01") |> List.last()
aim = EmbodiedRegarding.receiving(pocket, [0, 0], 30, "A")
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
moved = EmbodiedRegarding.read(30, "monitorPlane", nil, "A")
body_source = [body["hips"]["left"], body["sacral"], body["hips"]["right"]]
[hip_l, sacral, hip_r] = body_source
u = unit(sub(sacral, hip_l))
n = unit(cross(sub(sacral, hip_l), sub(hip_r, hip_l)))
v = cross(n, u)
body_basis = [u, v, n]

footing = ProjectioningManifold.projected_footing(reliable["here"])["reliable"]

allocations = %{
  source: "ProjectioningManifold.projected_footing/1 in reliable HERE; 1.5 each",
  basis_a: footing["basis"],
  basis_b: Enum.map(footing["basis"], vector_b),
  here: course.(footing["from"], footing["purchase"]),
  over_across: course.(footing["purchase"], footing["toward"])
}

true = abs(allocations.here.extent - 1.5) < 1.0e-12
true = abs(allocations.over_across.extent - 1.5) < 1.0e-12

line = fn origin, finish, name, classification ->
  d = sub(finish, origin)

  surfaces = %{
    "groundward" => ground["corners"],
    "pretend_over" => pretend_over["corners"],
    "reliable_here" => reliable["here"]["corners"],
    "monitor" => reliable["monitor"]["corners"],
    "near_aperture" => near,
    "far_aperture" => far
  }

  hits =
    Map.new(surfaces, fn {id, face} ->
      intersection = ProjectioningManifold.incidence(face, origin, d)

      {id,
       %{
         forward: intersection,
         reciprocal: ProjectioningManifold.incidence(face, finish, scale(d, -1)),
         b:
           ProjectioningManifold.incidence(
             Enum.map(face, point_b),
             point_b.(origin),
             vector_b.(d)
           ),
         finite_segment:
           match?(%{parameter: t, inside: true} when t >= 0 and t <= 1, intersection)
       }}
    end)

  %{office: name, kind: classification, course: course.(origin, finish), hits: hits}
end

eye = body["eye"]
light = body["light"]
pivoted_eye = moved["eye"]
ground_aim = [0, 1, 0]
stock_foot = [3, 0, -1]
voicing = [3, 1.568, -2.957]

lines = [
  line.(bodily.foot, bodily.seat, "Groundward→Seat", "Standing FROM"),
  line.(bodily.seat, add(bodily.seat, [0, 1, 1]), "inaugural bodily √2", "Standing FROM"),
  line.(
    stock_foot,
    add(stock_foot, ground_aim),
    "Groundward→Monitor ONE at Monitor depth",
    "PRETEND projected registration"
  ),
  line.(
    eye["origin"],
    add(eye["origin"], scale(eye["direction"], 6)),
    "neutral Eye SIX reference",
    "Regarding"
  ),
  line.(pivoted_eye["origin"], aim["target"], "elected Eye /02 +30°", "Regarding"),
  line.(light["origin"], aim["target"], "independent aimed Light /02 +30°", "Projectioning"),
  line.(voicing, sacral, "lower Voicing to sacral", "Standing FROM"),
  line.(perch.optics.eye.from, perch.optics.eye.toward, "NINTH opening Eye", "Regarding")
]

initial_mask = %{prepared: nil, acquired: nil, token: nil}
true = Map.take(AtRestRestep.read(initial, nil, nil), Map.keys(initial_mask)) == initial_mask

evidence = %{
  source: source,
  storage_writes: 0,
  live_motor_advances: 0,
  neutral: prepare.(initial, "AT REST reliable producer"),
  fixtures: fixtures,
  squares: %{
    groundward: square.(ground),
    constitutional:
      square.(
        ProjectioningManifold.square(
          reliable["historical"]["here"]["center"],
          reliable["historical"]["here"]["basis"],
          4
        )
      ),
    reliable_here: square.(reliable["here"]),
    monitor: square.(reliable["monitor"]),
    staging: square.(reliable["staging"]),
    pretend_over: square.(pretend_over)
  },
  one: %{
    ground_to_seat: ground_seat,
    ground_to_pretend_monitor: course.(bodily.foot, pretend_over["center"]),
    actual_monitor_center: stock_center,
    actual_stock_lower_y: 1.5,
    actual_center_to_pretend: course.(stock_center, pretend_over["center"]),
    monitor_depth_comparison: course.(stock_foot, [3, 1, -1]),
    k_to_w: course.([3, 1.1, -1], [3, 2.4, -1])
  },
  body: %{
    landmarks_a: body_source,
    landmarks_b: Enum.map(body_source, point_b),
    basis_a: body_basis,
    basis_b: Enum.map(body_basis, vector_b),
    inaugural_sqrt_two: body_offset,
    camera: body["camera"],
    mounted_body_transform: nil
  },
  allocations: allocations,
  aperture: aperture,
  lines: lines,
  independent_aim: aim,
  native_prepared_step: GroundwardUpstanding.plate("A").prepared_step
}

IO.puts(Jason.encode!(evidence))
