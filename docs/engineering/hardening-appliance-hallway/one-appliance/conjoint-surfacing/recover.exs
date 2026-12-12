alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestBodilySection,
  AtRestScene,
  AtRestOnOn,
  AtRestTableGauge,
  AtRestStringing,
  Bearingings,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  InauguralComingAboard,
  InscriptionResolution,
  NinthPerch,
  PrimitiveRegistration,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

close? = fn a, b -> V.norm(V.sub(a, b)) < 1.0e-12 end
to_b = &CardRelationings.point(&1, "B")
to_a = &CardRelationings.native_point(&1, "B")
vector_b = &V.sub(to_b.(&1), to_b.([0, 0, 0]))

pair = fn p ->
  b = to_b.(p)
  true = close?.(to_a.(b), p)
  %{a: p, b: b}
end

reliable = ProjectioningManifold.reliable()
[axis, here_v, _] = reliable["here"]["basis"]
[_, stage_v, _] = reliable["staging"]["basis"]
[_, monitor_v, monitor_n] = reliable["monitor"]["basis"]
[shared_from, shared_toward] = reliable["seam"]

sections =
  for key <- ~w(here staging monitor), into: %{} do
    square = reliable[key]
    [a, b, c, d] = square["corners"]
    true = close?.(a, shared_from) && close?.(b, shared_toward)
    true = abs(V.norm(V.sub(c, b)) - 4) < 1.0e-12
    true = abs(V.norm(V.sub(d, b)) - 4 * :math.sqrt(2)) < 1.0e-12
    edge = V.sub(d, a)
    on_monitor = V.sub(edge, V.scale(monitor_n, V.dot(edge, monitor_n)))

    {key,
     %{
       center: pair.(square["center"]),
       corners: Enum.map(square["corners"], pair),
       axes_a: square["basis"],
       axes_b: Enum.map(square["basis"], vector_b),
       native_side: V.norm(edge),
       projected_orthogonal_to_monitor: V.norm(on_monitor)
     }}
  end

angle = &Bearingings.signed_angle/3
angle_a = angle.(here_v, stage_v, axis)
angle_b = angle.(vector_b.(here_v), vector_b.(stage_v), vector_b.(axis))
true = abs(angle_a - 135) < 1.0e-12 and abs(angle_b - angle_a) < 1.0e-12
true = abs(angle.(stage_v, here_v, axis) + 135) < 1.0e-12

frame = FurnishingSurface.geometry(0)
seated_rotated = FurnishingSurface.geometry(1)
[_, _, c_upper, d_upper] = frame.upper
[a_lower, b_lower, _, _] = frame.lower
true = abs(V.norm(V.sub(c_upper, d_upper)) - 4) < 1.0e-12
true = abs(V.norm(V.sub(b_lower, a_lower)) - 4) < 1.0e-12
upper_v = V.unit(V.sub(d_upper, hd(frame.seam)))
lower_v = V.unit(V.sub(a_lower, hd(frame.seam)))
true = close?.(upper_v, V.scale(lower_v, -1))
true = abs(abs(angle.(upper_v, lower_v, axis)) - 180) < 1.0e-12
true = abs(angle.(here_v, monitor_v, axis) + 90) < 1.0e-12

midpoint = fn a, b -> V.scale(V.add(a, b), 0.5) end
seated_origin = midpoint.(hd(frame.seam), List.last(frame.seam))
reliable_origin = midpoint.(shared_from, shared_toward)

section_cut =
  [
    {"here", reliable_origin, V.add(reliable_origin, V.scale(here_v, 4))},
    {"stage", reliable_origin, V.add(reliable_origin, V.scale(stage_v, 4))},
    {"monitor", reliable_origin, V.add(reliable_origin, V.scale(monitor_v, 4))},
    {"seated_upper", seated_origin, midpoint.(c_upper, d_upper)},
    {"seated_lower", seated_origin, midpoint.(a_lower, b_lower)}
  ]
  |> Map.new(fn {name, from, toward} ->
    true = abs(V.norm(V.sub(toward, from)) - 4) < 1.0e-12
    {name, [pair.(from), pair.(toward)]}
  end)

body_a = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
body_b = EmbodiedRegarding.read(0, "monitorPlane", nil, "B")

rays =
  for key <- ~w(eye sacralRay light), into: %{} do
    a = body_a[key]
    b = body_b[key]
    true = close?.(a["origin"], to_a.(b["origin"]))
    true = close?.(vector_b.(a["direction"]), b["direction"])
    {key, %{a: a, b: b}}
  end

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
build = "29bc8b90bd4423037b66eda384acda5275f75f7d"

context = %{
  build: build,
  geometry_revision: scene.geometry_revision,
  standing: %{elected_locality: nil}
}

command = fn cards, operation, data ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "synthetic"))
  next
end

base = CardMotor.initial()
seated = command.(base, "inaugural_seat", %{})
within = command.(seated, "inaugural_within", %{"direction" => 1})
door = InauguralComingAboard.prepared()
roomed = command.(within, "inaugural_rooming", %{"door" => door})
[pocket | _] = InauguralComingAboard.pockets(door)

{:ok, lock} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

confirmed = command.(roomed, "inaugural_confirm", %{"lock" => lock})
true = AtRestStringing.authorized?(confirmed, "synthetic")
false = AtRestStringing.authorized?(confirmed, "different")
false = AtRestStringing.authorized?(base, "synthetic")
sources = Map.new(scene.things, &{&1.id, &1})
occasion = FurnishingSurface.ordinary_occasion(confirmed)
draft_request = %{"text" => "G", "target" => "nextApproachingCeiling", "occasion" => occasion}

{:ok, prospect} = AtRestStringing.ceiling_prospect(confirmed, sources, "synthetic", draft_request)
{:error, _} = AtRestStringing.ceiling_prospect(confirmed, sources, "different", draft_request)

{:error, _} =
  AtRestStringing.ceiling_prospect(
    confirmed,
    sources,
    "synthetic",
    Map.put(draft_request, "occasion", "stale")
  )

nil = prospect.receipt
nil = prospect.closure
true = FurnishingSurface.read(confirmed)["text"] == ""

true =
  Enum.zip_with(prospect.section.path, prospect.section.path_b, fn a, b ->
    close?.(a, to_a.(b))
  end)
  |> Enum.all?()

draft_args = %{"text" => "G", "turn" => "0", "expected_occasion" => occasion}
{:ok, draft} = FurnishingSurface.ordinary_draft(confirmed, draft_args)
{:error, _} = FurnishingSurface.ordinary_draft(draft, draft_args)
true = TheatreStanding.current_turn(draft) == TheatreStanding.current_turn(confirmed)
true = FurnishingSurface.ordinary_occasion(draft) != occasion

proposal = FurnishingSurface.ordinary_proposal(draft)
road = FurnishingSurface.road_registration(proposal)
measure = Computatorium.ordinary_road_measures(road)
[a, origin, b] = measure.re_step.points
true = abs(V.norm(V.sub(a, origin)) - 0.5) < 1.0e-12
true = abs(V.norm(V.sub(origin, b)) - 0.5) < 1.0e-12

initial = ResponsiveApproach.initial()

waistband =
  for station <- [-5, 0, 5] do
    next =
      ResponsiveApproach.command(initial, "bar-regarding", %{"station" => to_string(station)})

    read = TransverseRegarding.waistband(Computatorium.reference(), next, proposal)
    Map.take(read, [:station, :fold, :held, :grip, :developed, :remaining])
  end

^initial = ResponsiveApproach.command(initial, "bar-regarding", %{"station" => "6"})

ordinary = command.(base, "ordinary_aboard", %{})
text = command.(ordinary, "ordinary_text", %{"text" => "G", "turn" => "0"})
chosen = command.(text, "ordinary_square", %{"index" => 3})
token = FurnishingSurface.token(chosen, FurnishingSurface.ordinary_proposal(chosen))
stock_fixture = command.(chosen, "surface_open", %{"token" => token})

oag_source =
  UpstandingRegarding.source(
    stock_fixture,
    ResponsiveApproach.restore(stock_fixture["native"]["A"])
  )

grip = fn state, delta ->
  UpstandingRegarding.apply(oag_source, state, "grip", %{
    "token" => oag_source["token"],
    "delta" => delta
  })
end

oag_start = UpstandingRegarding.initial()
minus = grip.(oag_start, -90)
plus = minus |> grip.(90) |> grip.(90)
^plus = grip.(plus, 91) |> Map.put(:events, plus.events)
true = plus.sweep - minus.sweep == 180
oag_return = UpstandingRegarding.apply(oag_source, plus, "return", %{})
true = oag_return.sweep == oag_start.sweep
oag_before = UpstandingRegarding.read(oag_source, oag_start)
oag_after = UpstandingRegarding.read(oag_source, oag_return)
true = oag_before["identity"] == oag_after["identity"]
true = oag_before["table"] == oag_after["table"]

case_letters =
  for index <- [1, 18, 19, 25] do
    id = "inscription-letter-" <> to_string(index)
    cage = InscriptionResolution.curved_cage(id)

    params = %{
      "id" => id,
      "chart" => "A",
      "revision" => build,
      "geometry_revision" => scene.geometry_revision
    }

    {:ok, read_a} = PrimitiveRegistration.read(params, context)
    {:ok, read_b} = PrimitiveRegistration.read(Map.put(params, "chart", "B"), context)
    true = read_a.digest == read_b.digest
    false = read_a.consequential.approved_by_this_read

    {:error, :stale_geometry_revision} =
      PrimitiveRegistration.read(Map.put(params, "geometry_revision", "stale"), context)

    {:error, :stale_revision} =
      PrimitiveRegistration.read(Map.put(params, "revision", "stale"), context)

    Map.take(cage, ~w(id word letter index source allocation interval))
    |> Map.put("sides", Enum.map(~w(from toward), &cage["native"][&1]))
    |> Map.put("reading_digest", read_a.digest)
  end

intersection = fn [[a, b], [c, d]], corners ->
  u = V.sub(b, a)
  v = V.sub(d, c)
  normal = V.cross(u, v)
  denominator = V.dot(normal, normal)
  true = denominator > 1.0e-12
  t = V.dot(V.cross(V.sub(c, a), v), normal) / denominator
  s = V.dot(V.cross(V.sub(c, a), u), normal) / denominator
  p = V.add(a, V.scale(u, t))
  q = V.add(c, V.scale(v, s))
  residual = V.norm(V.sub(p, q))
  true = residual < 1.0e-12 and t > 0 and t < 1 and s > 0 and s < 1

  plane =
    ProjectioningManifold.incidence(
      corners,
      V.add(p, V.unit(normal)),
      V.scale(V.unit(normal), -1)
    )

  true = plane.inside and close?.(plane.point, p)

  %{
    point: p,
    residual: residual,
    parameters: [t, s],
    degrees: angle.(u, v, V.unit(normal)),
    branches: [[a, b], [c, d]],
    directed_axes: [V.unit(u), V.unit(v)],
    plane_normal: V.unit(normal),
    branch_lengths: [V.norm(u), V.norm(v)]
  }
end

cross = sources["projectioning-crossing"]
[a, b, c, d] = cross.registration["corners"]
civic = CivicInstrument.source()["cross"]
[rim, span, rise] = civic["paths"]
waist = AtRestBodilySection.waistband()
instrument = AtRestOnOn.instrument(sources)

x_witnesses =
  for {id, branches, corners} <- [
        {cross.id, [[a, c], [b, d]], [a, b, c, d]},
        {"civic-projectioning-cross", [span, rise], Enum.take(rim, 4)},
        {"waistband", waist.crossing,
         [
           List.first(hd(waist.crossing)),
           List.first(List.last(waist.crossing)),
           List.last(hd(waist.crossing)),
           List.last(List.last(waist.crossing))
         ]}
      ],
      into: %{} do
    a = intersection.(branches, corners)

    b =
      intersection.(
        Enum.map(branches, fn branch -> Enum.map(branch, to_b) end),
        Enum.map(corners, to_b)
      )

    true = close?.(to_a.(b.point), a.point)
    true = abs(a.degrees - b.degrees) < 1.0e-12
    {id, %{a: a, b: b}}
  end

bar_to_seventh =
  case AtRestOnOn.begin(draft, sources, "synthetic", "synthetic-revision") do
    {:ok, onset} ->
      reads =
        for side <- ["A", "B"], station <- [-5, 5] do
          params = %{
            "token" => onset.token,
            "operation" => "move",
            "station" => station,
            "source" => onset.instrument.bar.source,
            "point" => onset.instrument.bar.center,
            "side" => side
          }

          {:ok, moved, %{reading: reading}} = AtRestOnOn.operate(onset, onset.revision, params)
          {:error, _} = AtRestOnOn.operate(moved, "stale", params)

          {:error, _} =
            AtRestOnOn.operate(
              moved,
              moved.revision,
              Map.merge(params, %{
                "token" => moved.token,
                "station" => -station,
                "side" => if(side == "A", do: "B", else: "A")
              })
            )

          {:ok, returned, _} =
            AtRestOnOn.operate(moved, moved.revision, %{
              "token" => moved.token,
              "operation" => "return"
            })

          true = returned.approach == onset.approach
          true = reading.return_residual < 1.0e-12

          Map.take(reading, [
            :station,
            :fold,
            :contact,
            :side,
            :section,
            :chart_section,
            :return_residual,
            :receivers,
            :seven,
            :subject
          ])
        end

      for station <- [-5, 5] do
        a = Enum.find(reads, &(&1.side == "A" and &1.station == station))
        b = Enum.find(reads, &(&1.side == "B" and &1.station == station))

        true =
          Enum.zip_with(a.chart_section, b.chart_section, &close?.(&1, to_a.(&2))) |> Enum.all?()

        true = a.subject == b.subject
      end

      %{reads: reads, stale_and_side_change_refused: true, exact_return: true}

    {:error, reason} ->
      %{refusal: reason}
  end

angle_transport = %{a: [180, angle_a], b: [180, angle_b]}

preserved_residuals =
  Enum.zip_with(angle_transport.a, angle_transport.b, &abs(&1 - &2))

swapped_residuals =
  Enum.zip_with(angle_transport.a, Enum.reverse(angle_transport.b), &abs(&1 - &2))

true = Enum.all?(preserved_residuals, &(&1 < 1.0e-12))
true = Enum.all?(swapped_residuals, &(abs(&1 - 45) < 1.0e-12))
true = abs(180 - angle_a - 45) < 1.0e-12

bodily = AtRestBodilySection.read()
pointing = bodily.pointing
origin = pointing["origin"]
outgoing = pointing["outComparison"]
returning = pointing["reciprocalComparison"]
true = hd(outgoing) == hd(returning)
out_axis = V.unit(V.sub(List.last(outgoing), origin))
opposite = V.unit(V.sub(List.last(returning), origin))
true = close?.(out_axis, V.scale(opposite, -1))

pointing_test =
  for {name, corners} <- [
        {"reliable-monitor", reliable["monitor"]["corners"]},
        {"historical-crossing", cross.registration["corners"]}
      ],
      into: %{} do
    a = ProjectioningManifold.incidence(corners, origin, out_axis)

    b =
      ProjectioningManifold.incidence(Enum.map(corners, to_b), to_b.(origin), vector_b.(out_axis))

    true = close?.(a.point, to_a.(b.point))
    true = abs(a.parameter - b.parameter) < 1.0e-12
    {name, %{a: a, b: b}}
  end

named_pinning = AtRestBodilySection.pinning()

result = %{
  build: build,
  geometry: shell.revision,
  crossing: %{
    native_branches: x_witnesses,
    on_on_instrument: instrument,
    on_on_to_seventh: bar_to_seventh,
    reciprocal_ninth: NinthPerch.reciprocal_regard(),
    sixth_roof: Enum.at(shell.line.rail, 6),
    finished_table_half: AtRestTableGauge.signed_half(),
    transported_references: angle_transport,
    same_order_residual_degrees: preserved_residuals,
    swapped_order_residual_degrees: swapped_residuals,
    roles_exchanged_by_chart: false,
    supplementary_degrees: 180 - angle_a
  },
  pointing: %{
    id: sources["pointingable"].id,
    source: pointing["source"],
    origin: pair.(origin),
    out: Enum.map(outgoing, pair),
    reciprocal: Enum.map(returning, pair),
    out_axis_a: out_axis,
    out_axis_b: vector_b.(out_axis),
    extent: pointing["extent"],
    elevation: pointing["outElevationDegrees"],
    angle_from_seated_eye: pointing["outAngleFromSeatedEyeDegrees"],
    cob: pair.(bodily.cob),
    tenth_mount: pointing["tenthSeamMount"],
    tests: pointing_test,
    pinning:
      Map.take(named_pinning, [:half, :translated, :translation, :there, :inverse_residual])
  },
  transverse: %{
    shared: Enum.map(reliable["seam"], pair),
    sections: sections,
    cut_at_a_x3_b_x6: section_cut,
    degrees_a: angle_a,
    degrees_b: angle_b,
    here_to_stage_inverse_degrees: -angle_a,
    seated_upper_lower_degrees: abs(angle.(upper_v, lower_v, axis)),
    seated_seam: Enum.map(frame.seam, pair),
    seated_fold_step: seated_rotated.pivot,
    reliable_here_to_monitor_degrees: angle.(here_v, monitor_v, axis),
    relations: waistband
  },
  rays: %{
    seated: rays,
    neutral: Map.take(body_a, ~w(seat sacral cross camera residual rayParameters)),
    independent: rays["eye"].a["origin"] != rays["light"].a["origin"]
  },
  measures: %{
    appointed_native_values: Computatorium.measures(),
    ground: measure.re_step,
    cob: measure.cob
  },
  oag: %{
    scope: "separate synthetic ordinary SEVEN reference",
    endpoints: [minus.sweep, plus.sweep],
    return_sweep: oag_return.sweep,
    origin_retained: true
  },
  letters: %{
    road: InscriptionResolution.road_identity(),
    count: length(InscriptionResolution.letters()),
    examples: case_letters,
    unknown_refuses: is_nil(InscriptionResolution.curved_cage("inscription-letter-26"))
  },
  draft: %{
    scope: "pure native synthetic fixture; no Repo save",
    stale_and_wrong_holding_refused: true,
    target: prospect.target,
    revision: prospect.revision,
    path: prospect.section.path,
    path_b: prospect.section.path_b,
    acquired_turn_unchanged: true,
    closure: prospect.closure,
    receipt: prospect.receipt
  }
}

IO.puts(Jason.encode!(result))
