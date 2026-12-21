# Pure public-source replay at the entering Gobbs executable.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  AtRestRestep,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  ConjointZero,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  HelicalNext,
  OperativeStringing,
  ProjectioningManifold,
  TheatreStanding,
  TransverseCircuit,
  UpstandingRegarding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(head)

true =
  executable in ~w(55581d3d99ee0bb2af50c1f8e9b81a6832925054 057a98376de25379ea069bb8c4c61104d2e2f288)

point = &CardRelationings.point/2
inverse = &CardRelationings.native_point/2
vector = &ClaspedSections.vector/2
close = fn a, b -> norm(sub(a, b)) < 1.0e-9 end
fresh = CardMotor.initial()
axes = Computatorium.axes()
measure = Computatorium.measures()
marks = AtRestTableGauge.table_marks()
finished = AtRestTableGauge.table().finished_table
{:ok, diameter} = AtRestTableGauge.table_reference(fresh, "table-left", "table-right")
{:ok, diameter_back} = AtRestTableGauge.table_reference(fresh, "table-right", "table-left")
true = diameter.offset.across == 3 and diameter_back.offset.across == -3

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()

context =
  BoundedStageOne.context(
    executable,
    scene.geometry_revision,
    "cr162-territory",
    %{turn: 0},
    fresh
  )

native = AtRestConjoint.read(fresh, sources, "A", %{folder: nil, file: nil}, basis, context)
tuples = native.tupleship
resolution = tuples.planes.interpolation.three_four_toward_seventh
[seat, table_three] = resolution.signed_two_toward_three

signed = fn from, toward ->
  %{
    a: [from, toward],
    b: Enum.map([from, toward], &point.(&1, "B")),
    extent: norm(sub(toward, from)),
    delta_a: sub(toward, from)
  }
end

up = axes.up
table_structural = Computatorium.registration().optics.structural_table
top = add(finished, scale(up, measure.cob_up))
three = ProjectioningManifold.reliable()["here"]
four = UpstandingRegarding.prepared()["preparedThere"]

territory = %{
  two_to_three: signed.(seat, table_three),
  table_up_one: signed.(finished, top),
  structural_table: table_structural,
  five_structural: TransverseCircuit.ordinary("A", "forward").legs,
  three_to_four: signed.(three["center"], four["center"]),
  four_to_three: signed.(four["center"], three["center"]),
  three_reference: three,
  four_reference: four,
  four_edge: resolution.four_signed_edge,
  four_entrances: resolution.four_entrances,
  seventh: ConjointZero.signed_resolution(),
  supported_three_four: resolution.authorized_course
}

view = fn eye, target, chart ->
  position = point.(eye, chart)
  eye_forward = unit(sub(point.(target, chart), position))
  right = unit(cross(eye_forward, vector.(up, chart)))
  image_up = cross(right, eye_forward)
  direction = vector.(axes.across, chart)
  depth = dot(direction, eye_forward)

  image = fn p ->
    ray = sub(point.(p, chart), position)
    z = dot(ray, eye_forward)
    [dot(ray, right) / z, dot(ray, image_up) / z]
  end

  picture_half_width = :math.tan(22 * :math.pi() / 180)

  v =
    if abs(depth) > 1.0e-10 do
      raw = [dot(direction, right) / depth, dot(direction, image_up) / depth]

      %{
        normalized_square_view: Enum.map(raw, &(&1 / picture_half_width)),
        ideal: false,
        direction_toward: if(depth > 0, do: direction, else: scale(direction, -1))
      }
    else
      %{normalized_square_view: nil, ideal: true, direction_toward: direction}
    end

  p_a = diameter.charts["A"].from
  p_b = diameter.charts["A"].toward
  f = image.(finished)

  %{
    chart: chart,
    eye: position,
    target: point.(target, chart),
    frame: [right, image_up, eye_forward],
    vanishing: v,
    left_image: image.(p_a),
    center_image: f,
    right_image: image.(p_b),
    apparent_slopes: [
      norm(sub(image.(p_a) ++ [0], f ++ [0])),
      norm(sub(image.(p_b) ++ [0], f ++ [0]))
    ]
  }
end

%{"eye" => e} = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye_a = e["origin"]
neutral_target = add(eye_a, e["direction"])

# Independent opposite-side Table comparison on identical stock. Its right-eye mounting is unregistered.
eye_b_trial = add(eye_a, scale(axes.across, 2 * dot(sub(finished, eye_a), axes.across)))

views = %{
  native_neutral_a: view.(eye_a, neutral_target, "A"),
  native_neutral_b: view.(eye_a, neutral_target, "B"),
  table_facing_from_a: view.(eye_a, finished, "A"),
  table_facing_from_b_comparison: view.(eye_b_trial, finished, "B")
}

ordered = fn d ->
  vol = dot(axes.across, cross(up, axes.out))

  [
    dot(d, cross(up, axes.out)),
    dot(d, cross(axes.out, axes.across)),
    dot(d, cross(axes.across, up))
  ]
  |> Enum.map(&(&1 / vol))
end

reconstruct = fn [across, up_by, out_by] ->
  add(scale(axes.across, across), add(scale(up, up_by), scale(axes.out, out_by)))
end

w = tuples.gallery_handle.handle.placement.distinct_footing_purchase
allocation = tuples.ninth_crossing.allocations
true = allocation.here.length == measure.footing_here
true = allocation.over_across.length == measure.footing_there
true = close.(allocation.here.toward, w)
true = close.(allocation.over_across.from, w)
out_horizontal = unit(sub(axes.out, scale(up, dot(axes.out, up))))

pretend =
  for angle <- [30, 45, 60] do
    r = angle * :math.pi() / 180

    motion =
      scale(
        add(scale(up, :math.cos(r)), scale(out_horizontal, :math.sin(r))),
        allocation.here.length
      )

    coords = ordered.(motion)
    restore = reconstruct.(coords)
    true = close.(restore, motion)
    true = close.(inverse.(point.(add(w, restore), "B"), "B"), add(w, motion))

    %{
      tilt_from_up: angle,
      a: signed.(w, add(w, motion)),
      components: coords,
      exact_inverse_residual: norm(sub(restore, motion)),
      direction_return: Enum.map(coords, &(-&1))
    }
  end

displaced = add(diameter.charts["A"].toward, scale(axes.across, 0.125))
true = abs(norm(sub(diameter.charts["A"].from, displaced)) - 3.125) < 1.0e-10

advance = fn cards, holding ->
  plan = FurnishingSurface.ordinary_proposal(cards)
  parameters = %{"holding" => holding, "token" => FurnishingSurface.token(cards, plan)}

  case CardMotor.command(cards, :ft, "surface_open", parameters) do
    {:ok, opened} ->
      opened

    {:error, reason} ->
      raise "#{reason} #{inspect(Map.take(plan, ~w(pocket bearing receivingFitment)), limit: 14)}"
  end
end

snapshot = fn cards ->
  surface = FurnishingSurface.read(cards)
  turn = TheatreStanding.current_turn(cards)
  plan = FurnishingSurface.ordinary_proposal(cards)
  ledger = surface["authoredMarks"]
  receipt = turn && turn["reciprocalSuccession"]

  %{
    turn: (turn && turn["index"]) || 0,
    draft: %{
      source: surface["draftSource"],
      mark_order: (ledger && Enum.map(ledger["marks"], & &1["address"])) || [],
      revision: ledger && ledger["revision"],
      prior_material: ledger && ledger["priorMaterial"]
    },
    held: Map.take(cards, ~w(rooming pocket_reference)),
    author_square: surface["square"],
    native_card_index: cards["square"],
    left: get_in(cards, ~w(piece writingReference)),
    piece: get_in(cards, ~w(piece id)),
    prospect: Map.take(plan, ~w(pocket address bearing plane)),
    budget:
      if(receipt,
        do:
          OperativeStringing.budget(
            receipt["stringingCustody"],
            FurnishingSurface.acquired_road(turn),
            :filed
          )
      ),
    accepted:
      receipt &&
        Map.take(
          receipt["authoredMarks"],
          ~w(count source revision marks road extentPerMark markDerivedExtent priorMaterial)
        )
  }
end

fixtures =
  for {label, yaw, text} <- [
        {"first-31", 9, Enum.join(1..31, "") |> String.slice(0, 31)},
        {"second-17", 10, "B HERE FOR RETURN"}
      ] do
    holding = "cr162-address-trace-" <> label

    cmd = fn cards, operation, params ->
      {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
      next
    end

    start = cmd.(fresh, "ordinary_aboard", %{})
    [_first, second] = CardThreshold.source()["pockets"]

    elective =
      start
      |> cmd.("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
      |> cmd.("elect_pocket", %{"id" => second["key"]})

    authored = cmd.(elective, "ordinary_text", %{"text" => text, "turn" => "0"})
    staged = cmd.(authored, "ordinary_square", %{"index" => 3})

    optical =
      cmd.(staged, "ordinary_regarding", %{
        "action" => "point",
        "along" => 0,
        "pivot" => yaw,
        "address" => [0, 0],
        "occasion" => FurnishingSurface.ordinary_occasion(staged)
      })

    optical_plan = FurnishingSurface.ordinary_proposal(optical)

    prepared =
      staged
      |> cmd.("ordinary_square", %{"index" => 3, "bearing" => optical_plan["bearing"]})

    lifted = cmd.(prepared, "leave_seat", %{})
    reseated = cmd.(lifted, "take_seat", %{})
    true = TheatreStanding.current_turn(reseated) == nil
    true = snapshot.(prepared).draft == snapshot.(reseated).draft

    plan = FurnishingSurface.ordinary_proposal(reseated)
    road = FurnishingSurface.road_registration(plan)
    trace = HeadTailRegistration.read(plan, road, nil)
    params = %{"holding" => holding, "token" => FurnishingSurface.token(reseated, plan)}
    elected = AtRestRestep.cross_election(plan)
    moved = update_in(elected, ["plane", "corners", Access.at(0)], &add(&1, [0.125, 0, 0]))

    {:error, moved_refusal} =
      CardMotor.command(
        prepared,
        :ft,
        "surface_open",
        Map.put(params, "expected_elected_line", moved)
      )

    stale_state = cmd.(prepared, "ordinary_text", %{"text" => text <> "X", "turn" => "0"})
    {:error, stale} = CardMotor.command(stale_state, :ft, "surface_open", params)
    {:error, foreign} = CardMotor.command(prepared, :tf, "surface_open", params)
    other_before = Jason.encode!(fresh)
    after_step = advance.(reseated, holding)
    true = Jason.encode!(fresh) == other_before
    {:error, duplicate} = CardMotor.command(after_step, :ft, "surface_open", params)
    current = TheatreStanding.current_turn(after_step)
    acquired = FurnishingSurface.acquired_road(current)
    restored = Jason.decode!(Jason.encode!(after_step))
    true = snapshot.(restored) == snapshot.(after_step)

    signed_reads =
      Map.new(~w(A B), fn chart ->
        {chart,
         %{
           road: Enum.map(acquired["path"], &point.(&1, chart)),
           reverse: acquired["path"] |> Enum.reverse() |> Enum.map(&point.(&1, chart)),
           section: get_in(current, ["reciprocalSuccession", "headTail", "tail", "charts", chart])
         }}
      end)

    true =
      Enum.zip_with(
        signed_reads["B"].road,
        signed_reads["A"].road,
        &close.(inverse.(&1, "B"), &2)
      )
      |> Enum.all?()

    {label,
     %{
       phase: %{
         before_authorship: snapshot.(start),
         elected_empty_pocket: snapshot.(elective),
         authored_before_election: snapshot.(authored),
         staged_square: snapshot.(staged),
         optical_approach: snapshot.(optical),
         prepared_approach_before_guard: snapshot.(prepared),
         reseated_before_guard: snapshot.(reseated),
         after_restep: snapshot.(after_step),
         restored: snapshot.(restored)
       },
       prepared_head: trace["head"],
       prepared_tail: trace["tail"],
       prepared_angle: trace["receiving"]["signedTailPurchase"],
       signed_retained: signed_reads,
       resolved_purchase:
         get_in(current, ~w(reciprocalSuccession headTail receiving signedTailPurchase)),
       road_resolution: Computatorium.ordinary_road_measures(acquired),
       acquired_shape: Map.take(acquired, ~w(developed chord registration interval)),
       optical_readiness: %{
         direct_route_qualified: FurnishingSurface.ordinary_ready?(optical, optical_plan),
         exact_monitor_check: optical_plan["receivingFitment"]["monitorObstruction"]
       },
       other_isolated_owner_unchanged: true,
       refusals: %{
         moved_lock: moved_refusal,
         stale_draft_after_lock: stale,
         foreign_face: foreign,
         duplicate: duplicate
       }
     }}
  end
  |> Map.new()

IO.puts(
  Jason.encode!(%{
    executable: executable,
    published_mode: "separate from Gobbs's authenticated synthetic fixture",
    diameter: diameter,
    diameter_return: diameter_back,
    marks: marks,
    views: views,
    displaced: %{
      original: diameter.charts["A"].toward,
      a: displaced,
      b: point.(displaced, "B"),
      recovered_discrepancy:
        norm(sub(inverse.(point.(displaced, "B"), "B"), diameter.charts["A"].toward))
    },
    oag: %{axes: axes, allocation: allocation, comparisons: pretend},
    territory: territory,
    synthetic_phases: fixtures,
    live_writes: 0,
    live_advances: 0
  })
)
