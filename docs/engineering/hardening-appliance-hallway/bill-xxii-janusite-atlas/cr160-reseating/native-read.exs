# Run at the locked CR-159 integrated executable, without a Repo or live Motor.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  AtRestRestep,
  AtRestScene,
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedPassage,
  ClaspedSections,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  InscriptionResolution,
  NinthPerch,
  OperativeStringing,
  ReceivedHailing,
  ResoundingReadiness,
  ResponsiveApproach,
  SeatEqualization,
  TerminalBearinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
source = String.trim(ref)
true = source == "9e304f0ac8be7b50e7f8f7d67856fb8a415f25ed"
point_b = &CardRelationings.point(&1, "B")
vector_b = fn [x, y, z] -> [x, z, -y] end
up = [0, 1, 0]
x_axis = [1, 0, 0]
half_turn = fn [x, y, z] -> [-x, y, -z] end
coeff = fn [x, y, z] -> [x, y - z, :math.sqrt(2) * z] end

bounds = fn points ->
  transposed = Enum.zip_with(points, & &1)
  [Enum.map(transposed, &Enum.min/1), Enum.map(transposed, &Enum.max/1)]
end

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
seat = body["seat"]

source_points = %{
  "seat" => seat,
  "sacral" => body["sacral"],
  "eye" => body["eye"]["origin"],
  "left_hip" => body["hips"]["left"],
  "right_hip" => body["hips"]["right"],
  "medium_zero" => [3, 0, -2],
  "stock_center" => [3, 2.4, -1],
  "camera" => body["camera"]
}

perch = NinthPerch.read()
template_pose = fn p -> add(seat, half_turn.(sub(p, seat))) end
native = fn p -> CardRelationings.native_point(point_b.(p), "B") end

pose_points =
  Map.new(source_points, fn {label, p} ->
    turned = template_pose.(p)

    %{
      a: p,
      b_chart: point_b.(p),
      seat_local: sub(p, seat),
      opposed_comparison_a: turned,
      opposed_comparison_b: point_b.(turned),
      chart_inverse: norm(sub(native.(p), p)),
      half_turn_inverse: norm(sub(template_pose.(turned), p))
    }
    |> then(&{label, &1})
  end)

local_basis = fn [l, s, r] ->
  u = unit(sub(s, l))
  n = unit(cross(sub(s, l), sub(r, l)))
  [u, cross(n, u), n]
end

body_basis =
  local_basis.([source_points["left_hip"], source_points["sacral"], source_points["right_hip"]])

offset = sub(source_points["stock_center"], seat)
opposed_basis = Enum.map(body_basis, half_turn)

true =
  Enum.zip_with(body_basis, opposed_basis, fn axis, turned ->
    abs(dot(offset, axis) - dot(half_turn.(offset), turned)) < 1.0e-12
  end)
  |> Enum.all?()

leg = sub(seat, source_points["medium_zero"])
true = abs(norm(leg) - :math.sqrt(2)) < 1.0e-12

screen = %{
  reference: "physical Monitor bounds; body comparison transported about Seat ONE",
  actual_a: source_points["stock_center"],
  template_center_a: template_pose.(source_points["stock_center"]),
  body_offset_a: offset,
  body_offset_b_chart: vector_b.(offset),
  anatomical_coordinates: Enum.map(body_basis, &dot(offset, &1)),
  opposed_world_offset: half_turn.(offset),
  stock_plane_basis_a: [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
  template_stock_plane_basis_a: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], half_turn),
  template_stock_plane_basis_b:
    Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &(half_turn.(&1) |> vector_b.())),
  opposed_anatomical_coordinates: Enum.map(opposed_basis, &dot(half_turn.(offset), &1)),
  native_ninth: perch.readable,
  fixed_camera: body["camera"],
  installed_opposed_owner_b: nil
}

aperture = %{
  near_a: hd(perch.aperture),
  far_a: List.last(perch.aperture),
  near_b: Enum.map(hd(perch.aperture), point_b),
  far_b: Enum.map(List.last(perch.aperture), point_b),
  eye_reference: perch.optics.eye,
  independent_light_reference: perch.optics.aimed_light,
  opposed_near_comparison: Enum.map(hd(perch.aperture), template_pose),
  mounted_ft_over_tf: nil
}

table_state =
  ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => "ROOMING/01"})

table_room = ResponsiveApproach.rooming_section(table_state)
table_section = ResponsiveApproach.table_section(table_state, table_room)
[door | _] = ResponsiveApproach.source()["doors"]
[one, two] = InauguralComingAboard.pockets("ROOMING/01")
one_pt = CardThreshold.pocket_reference(one, [0, 0], "A")["point"]
two_pt = CardThreshold.pocket_reference(two, [0, 0], "A")["point"]
delta = sub(two_pt, one_pt)

holding = %{
  room: "ROOMING/01",
  threshold: door["threshold"],
  rooming_to_table_a: [door["threshold"], table_section.point],
  out_from_table: %{
    reference_origin_a: table_section.point,
    axis_a: table_section.axis,
    mounted_handle_contact: nil
  },
  prepared_pointing: %{
    first: one["key"],
    second: two["key"],
    address: [0, 0],
    a: [one_pt, two_pt],
    b: Enum.map([one_pt, two_pt], point_b),
    delta_a: delta,
    delta_b: vector_b.(delta),
    oag_a: coeff.(delta),
    oag_b_display: coeff.(vector_b.(delta)),
    reciprocal_a: [two_pt, one_pt],
    reciprocal_b: Enum.map([two_pt, one_pt], point_b),
    shared_actual_furnishing: nil
  }
}

witness = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
route = witness |> File.read!() |> Jason.decode!() |> Map.fetch!("route")

toe_pair =
  for key <- ~w(leadingToe trailingToe) do
    raw = route["securing"][key]
    p = raw["point"]
    corners = raw["vertices"]

    turns =
      for sign <- [1, -1] do
        moved =
          Enum.map(corners, &add(p, RoomRibbon.rotate(sub(&1, p), x_axis, sign * :math.pi())))

        restored =
          Enum.map(moved, &add(p, RoomRibbon.rotate(sub(&1, p), x_axis, -sign * :math.pi())))

        residual = Enum.zip_with(restored, corners, &norm(sub(&1, &2))) |> Enum.max()
        true = residual < 1.0e-12

        %{
          degrees: sign * 180,
          ordered_a: moved,
          ordered_b: Enum.map(moved, point_b),
          signed_inverse: residual,
          bounds: bounds.(moved)
        }
      end

    %{
      source: key,
      id: raw["id"],
      point_a: p,
      point_b: point_b.(p),
      axis_a: raw["axis"],
      axis_b: vector_b.(raw["axis"]),
      basis_a: [raw["width"], raw["up"], raw["normal"]],
      basis_b: Enum.map([raw["width"], raw["up"], raw["normal"]], vector_b),
      ordered_a: corners,
      ordered_b: Enum.map(corners, point_b),
      bounds: bounds.(corners),
      section: [
        norm(sub(Enum.at(corners, 1), hd(corners))),
        norm(sub(List.last(corners), hd(corners)))
      ],
      rotations_about_own_filed_center: turns
    }
  end

command = fn cards, operation, params, id ->
  case CardMotor.command(cards, :ft, operation, Map.put(params, "holding", id)) do
    {:ok, next} -> next
    {:error, reason} -> raise "#{operation}: #{reason}"
  end
end

id = "cr160-developed-synthetic"
c = fn state, op, params -> command.(state, op, params, id) end

open = fn cards, pocket, preceding ->
  cards
  |> c.("puff_seat", %{})
  |> c.("elect_pocket", %{"id" => pocket["key"]})
  |> c.("open_pocket", %{"id" => pocket["key"], "preceding" => preceding})
end

[first, second] = CardThreshold.source()["pockets"]

prior =
  CardMotor.initial()
  |> Map.put("developed_pretend", true)
  |> c.("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
  |> c.("take_seat", %{})
  |> open.(first, 0)
  |> open.(second, 1)
  |> open.(first, 2)
  |> c.("fashion", %{"text" => "G · inherited", "door" => "ROOMING/01"})
  |> c.("puff_seat", %{})

staged =
  prior
  |> c.("fashion", %{"text" => "G", "door" => "ROOMING/01"})
  |> c.("regard_posture", %{"posture" => "CLASPING"})

material = staged["piece"]["id"]
staged = c.(staged, "stage_clasped", %{"id" => material})

reseated =
  staged
  |> c.("leave_seat", %{})
  |> c.("take_seat", %{})
  |> c.("elect_pocket", %{"id" => second["key"]})

pre_turn = TheatreStanding.current_turn(reseated)
true = pre_turn["index"] == 3 and ClaspedPassage.active(reseated)["receivingPurchase"] == nil
opened = c.(reseated, "open_pocket", %{"id" => second["key"], "preceding" => 3})
record = ClaspedPassage.active(opened)
purchase = record["receivingPurchase"]
recovered = ClaspedSections.receiving_purchase(pre_turn)
true = Map.take(purchase, Map.keys(recovered)) == recovered
a = purchase["charts"]["A"]
b = purchase["charts"]["B"]
true = abs(a["signedDegrees"] - b["signedDegrees"]) < 1.0e-12
true = abs(a["signedDegrees"] + 50.710593137499636) < 1.0e-9
next = opened |> c.("elect_pocket", %{"id" => first["key"]}) |> c.("puff_seat", %{})

{:error, _} =
  CardMotor.command(next, :ft, "open_pocket", %{
    "id" => first["key"],
    "preceding" => 4,
    "holding" => id
  })

{:error, _} =
  CardMotor.command(next, :ft, "take_receiving_purchase", %{
    "id" => "substituted",
    "holding" => id
  })

adopted = c.(next, "take_receiving_purchase", %{"id" => material})
closed = c.(adopted, "open_pocket", %{"id" => first["key"], "preceding" => 4})
[confirmed] = ClaspedPassage.records(closed)
true = confirmed["receipt"] == nil and confirmed["confirmation"]["turn"] == 5

developed = %{
  reseating: %{
    turn: pre_turn["index"],
    seat: SeatEqualization.read(reseated),
    prepared_head: ClaspedPassage.active(reseated)["frame"],
    angle: nil
  },
  opened: %{
    turn: 4,
    provisional_tail: record["interimInterimTail"],
    purchase: purchase,
    carried_bearing: TheatreStanding.current_turn(opened)["bearing"]
  },
  confirmed: %{
    turn: 5,
    receipt: confirmed["receipt"],
    record: confirmed["confirmation"],
    signed_reverse: Bearingings.signed_angle(a["direction"], a["inherited"], a["axis"])
  },
  angle_operands: %{
    a_num: dot(cross(a["inherited"], a["direction"]), a["axis"]),
    a_den: dot(a["inherited"], a["direction"]),
    b_num: dot(cross(b["inherited"], b["direction"]), b["axis"]),
    b_den: dot(b["inherited"], b["direction"])
  },
  finite_support: confirmed["finiteSecuring"]
}

ordinary =
  for hold <- ["cr160-ordinary-first", "cr160-ordinary-second"], into: %{} do
    do_card = fn cards, op, data -> command.(cards, op, data, hold) end

    stage = fn cards, index, text ->
      cards
      |> do_card.("ordinary_text", %{"text" => text <> " · " <> hold, "turn" => to_string(index)})
      |> do_card.("ordinary_square", %{"index" => 3})
    end

    advance = fn cards ->
      proposal = FurnishingSurface.ordinary_proposal(cards)
      do_card.(cards, "surface_open", %{"token" => FurnishingSurface.token(cards, proposal)})
    end

    authored =
      CardMotor.initial()
      |> do_card.("ordinary_aboard", %{})
      |> stage.(0, "G · CR-160 first String")

    plan = FurnishingSurface.ordinary_proposal(authored)
    road = FurnishingSurface.road_registration(plan)
    prepared = AtRestRestep.read(authored, hold, nil)

    prepared_custody =
      OperativeStringing.read(
        plan,
        road,
        HeadTailRegistration.read(plan, road, nil),
        FurnishingSurface.read(authored)["draftSource"]
      )

    prospective = OperativeStringing.budget(prepared_custody, road, :prepared)
    first_turn = advance.(authored)
    next_prep = stage.(first_turn, 1, "U · CR-160 following String")
    second_turn = advance.(next_prep)
    t = TheatreStanding.current_turn(second_turn)
    p = t["reciprocalSuccession"]
    transfer = TerminalBearinging.read(second_turn)
    true = is_map(transfer)
    retained_road = FurnishingSurface.acquired_road(t)
    budget = OperativeStringing.budget(p["stringingCustody"], retained_road, :filed)
    true = budget == AtRestRestep.read(second_turn, hold, nil).acquired.budget
    true = budget == OperativeStringing.budget(p["stringingCustody"], retained_road, :filed)

    {hold,
     %{
       prepared: %{
         frame: Map.take(plan["plane"], ~w(center basis corners)),
         bearing: plan["bearing"],
         road: Map.take(road, ~w(registration interval developed chord)),
         budget: prospective,
         ordinary_lock_eligible: prepared.prepared != nil
       },
       filed: %{
         turn: t["index"],
         pocket: t["aperture"],
         address: t["address"],
         bearing: t["bearing"],
         receiving_basis: t["plane"]["basis"],
         marks: p["authoredMarks"]["count"],
         writing: second_turn["piece"]["writingReference"],
         term: p["revision"],
         needles: p["needles"],
         head_tail: p["headTail"],
         budget: budget,
         transfer: transfer,
         twist: ResoundingReadiness.twist(second_turn),
         clasped_angle: t["claspedPurchaseFrom"]
       }
     }}
  end

# This is the finite matching predicate only. An actual Hailing cannot be inferred from it.
receiver = FurnishingSurface.ordinary_proposal(CardMotor.initial())["plane"]
common = ReceivedHailing.common(receiver, receiver)
unmatched = Map.update!(receiver, "center", &add(&1, [0, 0, 0.01]))
true = ReceivedHailing.common(receiver, unmatched) == nil

true =
  ReceivedHailing.local_receiver(
    %{kind: "saved", index: 0, term: "wrong"},
    %{},
    CardMotor.initial(),
    "B"
  ) == nil

scene = AtRestScene.read()
scene_sources = Map.new(scene.things, &{&1.id, &1})
issuing_a = AtRestHarbor.issuing_reference(scene_sources, "A")
issuing_b = AtRestHarbor.issuing_reference(scene_sources, "B")

true =
  Enum.zip_with(issuing_a.boundary, issuing_b.boundary, fn a, b ->
    norm(sub(point_b.(a), b)) < 1.0e-12
  end)
  |> Enum.all?()

leading_letter_candidates =
  InscriptionResolution.curved_cages()
  |> Enum.slice(17, 2)
  |> Enum.map(fn cage ->
    %{
      office: "Letter-local only",
      id: cage["id"],
      letter: cage["letter"],
      leading_toe: cage["native"]["leadingToe"],
      from: cage["native"]["from"]
    }
  end)

io = %{
  source: source,
  live_writes: 0,
  live_advances: 0,
  issuing_five: %{a: issuing_a, b: issuing_b},
  separate_letter_leading_toes: leading_letter_candidates,
  body: %{
    points: pose_points,
    a_basis: body_basis,
    opposed_basis_a: opposed_basis,
    opposed_basis_b_chart: Enum.map(opposed_basis, vector_b),
    anatomical_basis_a: body_basis,
    anatomical_basis_b_chart: Enum.map(body_basis, vector_b),
    opposed_axis_a: up,
    opposed_axis_b: vector_b.(up),
    template_pivot_a: seat,
    template_pivot_b: point_b.(seat),
    installed_receiver_transform: nil,
    inaugural: %{
      a: leg,
      b: vector_b.(leg),
      length: norm(leg),
      oag_a: coeff.(leg),
      oag_b_display: coeff.(vector_b.(leg))
    }
  },
  screen: screen,
  aperture: aperture,
  holding: holding,
  contact_pair: %{
    source: witness,
    toes: toe_pair,
    identified_two_leading_toe_loops: nil,
    installed_coupling: nil
  },
  synthetic_clasped_purchase: developed,
  ordinary: ordinary,
  finite_match_control: %{same_frame: common, shifted_frame: nil, actual_hailing_or_consent: nil}
}

IO.puts(Jason.encode!(io))
