alias PublicSituationMachineTurnZero.Architecture.{
  AtRestApertureFacing,
  AtRestHarbor,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CageCensus,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  CollarRegistration,
  ConstitutionalAlignment,
  FirstXtLineage,
  FurnishingSurface,
  HarborMouthing,
  HeadTailRegistration,
  HelicalNext,
  InauguralComingAboard,
  NinthPerch,
  SameMaterialSource,
  OperativeStringing,
  ProjectioningLaw,
  ProjectioningManifold,
  RibbonSection,
  SeamContacts,
  TheatreStanding,
  ZerothIssuing
}

alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[original, output] = System.argv()
base = Jason.decode!(File.read!(original))
point = &CardRelationings.point/2
vector = &ClaspedSections.vector/2
eps = 1.0e-8
near = fn a, b -> true = abs(a - b) < eps end
near_point = fn a, b -> true = norm(sub(a, b)) < eps end

{_, profiles} =
  Code.eval_file(Path.join(File.cwd!(), "test/browser/gobbs_here_engaging_fixture.exs"))

owners =
  for {profile, label} <- [{profiles[:first], "A"}, {profiles[:second], "B"}] do
    {:ok, state} = Grounding.read(profile.token)
    binding = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    opening_a = Grounding.here_engaging(profile.token, "personal", binding, "A")
    opening_b = Grounding.here_engaging(profile.token, "personal", binding, "B")
    nil = Grounding.here_engaging(profile.token, "foreign-holding", binding, "A")
    %{cards: cards} = Grounding.diorama_standing(profile.token)
    nil = TheatreStanding.current_turn(cards)
    nil = SameMaterialSource.read(cards)
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    head_tail = HeadTailRegistration.read(proposal, road, nil)

    string =
      OperativeStringing.read(
        proposal,
        road,
        head_tail,
        FurnishingSurface.read(cards)["draftSource"]
      )

    prepared = AtRestRestep.read(cards, "personal", nil)
    authored = FurnishingSurface.read(cards)
    marks = authored["authoredMarks"]["marks"] || []
    true = length(marks) == prepared.prepared.mark_count
    true = is_binary(proposal["draftDigest"])
    nil = prepared.acquired
    nil = opening_a.material_receipt
    nil = opening_a.holding_zeroes.tail.actual_pinning
    0 = opening_a.new_occupancy
    nil = HarborMouthing.candidate(cards)
    %{} = FirstXtLineage.issuing_origin(cards, "personal")

    %{} =
      issuance =
      ZerothIssuing.read(cards, "personal", state["scope"], fn _, _, _ -> :unavailable end)

    true = map_size(issuance) == 0
    head = RibbonSection.head(proposal["plane"]["center"], nil)
    nil = string["stringing"]["physicalIssue"]
    nil = string["chaining"]["physicalSecuring"]
    nil = HarborMouthing.read(cards, "A")["occasion"]
    near_point.(opening_b.receiver.origin, point.(opening_a.receiver.origin, "B"))

    data = %{
      owner: label,
      turn: 0,
      exact_receiver_charts: true,
      road_same_as_prior: road["path"] == base["locative"]["old_road"],
      prepared_mark_count: prepared.prepared.mark_count,
      synthetic_file: Map.take(opening_a.file, ~w(id revision)),
      authored_revision: proposal["draftDigest"],
      ordered_mark_addresses: Enum.map(marks, & &1["address"]),
      region: Map.take(authored["draftRegion"], ~w(turn pocket holding)),
      condition: "seated prepared scope; no carried SEVENTH or upper-passage appointment",
      seventh_A: opening_a.seventh,
      seventh_B: opening_b.seventh,
      fifth_A: Map.take(opening_a.fifth, [:source, :entry, :exit, :receiving_pair]),
      fifth_B: Map.take(opening_b.fifth, [:source, :entry, :exit, :receiving_pair]),
      appointment_extent: string["stringing"]["extent"],
      road_extent: road["developed"],
      pocket: proposal["pocket"],
      signed_address: proposal["address"],
      same_local_reference_through_charts: opening_a.reference == opening_b.reference,
      own_here: %{A: opening_a.here.point, B: opening_b.here.point},
      holding_zeroes_A: [opening_a.holding_zeroes.head.point, opening_a.holding_zeroes.tail.point],
      holding_zeroes_B: [opening_b.holding_zeroes.head.point, opening_b.holding_zeroes.tail.point],
      seat_and_cage:
        Map.take(head["bodilyOrigin"], ~w(seat sacral mouth neck rearCup slate exactOrigin)),
      cage:
        Map.take(
          head,
          ~w(cageSource voiceSource civicSource opening openingCenter voiceTerminus qualification needle)
        ),
      physical_issue: nil,
      physical_securing: nil,
      acquired_harbor_event: nil,
      material_receipt: nil,
      occupancy: 0
    }

    {opening_a, cards, data}
  end

[{owner_a, _, _}, {owner_b, cards, _}] = owners
true = owner_a.frame != owner_b.frame and owner_a.file["id"] != owner_b.file["id"]
here = owner_b.here.point
two = owner_b.receiver.origin
saved_face = owner_b.receiver.corners
road = base["locative"]["old_road"]
helix = HelicalNext.reference()

# A single finite-segment predicate reuses the exact native ordered rectangle evaluator.
trace = fn path, face, chart ->
  target = Enum.map(face, &point.(&1, chart))

  path
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.with_index()
  |> Enum.map_reduce(0.0, fn {[a, b], i}, s ->
    length = norm(sub(b, a))
    hit = ProjectioningManifold.incidence(target, point.(a, chart), vector.(sub(b, a), chart))

    row =
      if hit do
        [u, v] = hit.uv
        finite = hit.parameter > eps and hit.parameter <= 1 + eps
        edge = finite and min(u, v) >= -eps and max(u, v) <= 1 + eps and not hit.inside

        Map.merge(hit, %{
          segment: i,
          extent: s + hit.parameter * length,
          forward_interior: finite and hit.inside and hit.signed > eps,
          finite_edge: edge,
          on_segment: finite
        })
      end

    {row, s + length}
  end)
  |> elem(0)
end

passing = fn rows -> Enum.filter(rows, &(&1 && &1.forward_interior)) end

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
harbor = AtRestHarbor.read(sources)
phase = BoundedStageOne.phase_registration(sources)
law = ProjectioningLaw.read(phase)
{:error, holds} = ProjectioningLaw.require_integrated(law)
harbor_law = ProjectioningLaw.harbor_mouthing(harbor, phase, cards)
{inlet_source, beginning, inlet} = HarborMouthing.inlet_mark()

face_frame = fn [a, b, _, d] ->
  u = sub(b, a)
  v = sub(d, a)
  %{origin: a, axes: Enum.map([u, v, cross(u, v)], &unit/1), extents: [norm(u), norm(v)]}
end

common_monitor = ProjectioningManifold.reliable()["monitor"]["corners"]
extended = road ++ [add(two, scale(unit(sub(two, Enum.at(road, -2))), 0.15))]
seam_endpoints = FurnishingSurface.geometry(0).seam

paths = [
  chord: [here, two],
  road: road,
  comparison_eye: [helix.eye, two],
  separate_light: [helix.light, two],
  reverse_road: Enum.reverse(road),
  detached_tail_extension: extended,
  seam_control: [[3, 1.10, -2], [3, 1.10, 0]]
]

pivots =
  for index <- -1..1 do
    geometry = FurnishingSurface.geometry(index)
    [upper_a, lower_a] = [geometry.pivot_upper, geometry.pivot_lower]
    true = geometry.seam == seam_endpoints
    upper = face_frame.(upper_a)
    lower = face_frame.(lower_a)
    near_point.(List.last(upper.axes), List.last(lower.axes))
    Enum.each(upper.extents ++ lower.extents, &near.(&1, 4))

    native_faces = %{
      upper: upper_a,
      lower: lower_a,
      saved_TWO: saved_face,
      fixed_monitor: common_monitor,
      Harbor_FOUR: harbor.harbor.four.face
    }

    charts =
      Map.new(["A", "B"], fn chart ->
        faces =
          Map.new(native_faces, fn {key, corners} ->
            {key, Enum.map(corners, &point.(&1, chart))}
          end)

        rays =
          Map.new(paths, fn {name, path} ->
            candidates =
              Map.new(native_faces, fn {key, corners} -> {key, trace.(path, corners, chart)} end)

            {name, Map.put(candidates, :points, Enum.map(path, &point.(&1, chart)))}
          end)

        {chart,
         %{
           faces: faces,
           rays: rays,
           seam: Enum.map(geometry.seam, &point.(&1, chart)),
           upper_frame: face_frame.(faces.upper),
           lower_frame: face_frame.(faces.lower)
         }}
      end)

    Enum.each(paths, fn {name, _} ->
      for key <- Map.keys(native_faces) do
        Enum.zip_with(charts["A"].rays[name][key], charts["B"].rays[name][key], fn a, b ->
          if a && b do
            near_point.(point.(a.point, "B"), b.point)
            near.(a.parameter, b.parameter)
            true = a.forward_interior == b.forward_interior
            true = a.finite_edge == b.finite_edge
          else
            true = a == b
          end
        end)
      end
    end)

    # Verify that the installed consumer remains a lower-wall-only producer.
    cards_at_pivot = put_in(cards, ["furnishing_surface", "pivot"], index)

    plane = %{
      plane: %{"corners" => saved_face, "center" => two},
      here: here,
      phase: owner_b.seventh.phase
    }

    actual =
      AtRestApertureFacing.read(
        cards_at_pivot,
        plane,
        %{"path" => road, "registration" => "prepared isolated road", "bearing" => 0},
        nil,
        "A"
      )

    nil = actual.authored.aperture.through_along
    nil = actual.inter_ship_passage

    for name <- [:chord, :road] do
      [] = passing.(charts["A"].rays[name].lower)
    end

    %{
      degrees: geometry.pivot,
      charts: charts,
      lower_producer_join: actual.authored.aperture.through_along,
      native_upper_lower_member_of_common_plane: true
    }
  end

for row <- pivots do
  expected = if row.degrees == -45, do: 1, else: 0

  for name <- [:chord, :road, :comparison_eye] do
    ^expected = length(passing.(row.charts["A"].rays[name].upper))
  end

  for name <- [:separate_light, :reverse_road, :seam_control] do
    [] = passing.(row.charts["A"].rays[name].upper)
  end

  true = Enum.any?(row.charts["A"].rays.seam_control.upper, & &1.finite_edge)
end

# Check both complete closed address boxes analytically for the height floor, and
# sample the two-parameter incidences at the full edges and interior on a 21 × 21 grid.
[pocket_one, pocket_two] =
  pockets = InauguralComingAboard.pockets(InauguralComingAboard.prepared())

departure = hd(road)

make_road = fn target ->
  Enum.map(
    ProjectioningManifold.wedging(%{"center" => departure, "extent" => 4}, target),
    & &1["center"]
  )
end

Enum.zip_with(make_road.(two), road, near_point)

for p <- pockets, v <- [-0.47, 0.47] do
  [_, y, _] = CardThreshold.pocket_reference(p, [0, v], "A")["point"]
  near.(y, 1.63 + 0.20 * v)
end

false = SeventeenthReference.bounded_address?([0, -0.48])

domains =
  for {pocket, label} <- [{pocket_one, 1}, {pocket_two, 2}], pivot <- -1..1 do
    geometry = FurnishingSurface.geometry(pivot)

    rows =
      for i <- -10..10, j <- -10..10 do
        address = Enum.map([i, j], &Float.round(0.047 * &1, 3))
        true = SeventeenthReference.bounded_address?(address)
        target = CardThreshold.pocket_reference(pocket, address, "A")["point"]
        path = make_road.(target)
        floor = path |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
        true = floor >= 1.536 - eps
        upper = passing.(trace.(path, geometry.pivot_upper, "A"))
        lower = passing.(trace.(path, geometry.pivot_lower, "A"))
        [] = lower
        reverse = passing.(trace.(Enum.reverse(path), geometry.pivot_upper, "A"))
        receiver = passing.(trace.(path, saved_face, "A"))

        %{
          address: address,
          target: target,
          upper: upper != [],
          reverse_upper: reverse != [],
          fixed_TWO: receiver != [],
          ordered:
            upper != [] and receiver != [] and
              hd(upper).extent < hd(receiver).extent - eps
        }
      end

    %{
      pocket: label,
      degrees: geometry.pivot,
      grid_cases: length(rows),
      upper_count: Enum.count(rows, & &1.upper),
      reverse_upper_count: Enum.count(rows, & &1.reverse_upper),
      fixed_TWO_count: Enum.count(rows, & &1.fixed_TWO),
      ordered_count: Enum.count(rows, & &1.ordered),
      corners_and_center:
        Enum.filter(
          rows,
          &(&1.address in [[0.0, 0.0], [-0.47, -0.47], [-0.47, 0.47], [0.47, -0.47], [0.47, 0.47]])
        ),
      same_owner_saved_address: if(label == 2, do: owner_b.two.address)
    }
  end

collar_proposal = FurnishingSurface.ordinary_proposal(cards)

collar =
  Map.new(["A", "B"], fn chart ->
    read =
      CollarRegistration.prospective(
        collar_proposal,
        ConstitutionalAlignment.read(cards, chart),
        chart
      )

    {chart, Map.take(read, ~w(xtToXt xtTowardYt ytTowardYt ytToXt cupToCollar valve))}
  end)

nil = collar["A"]["valve"]["matchedAttachment"]

issuing_ref = Map.new(["A", "B"], &{&1, AtRestHarbor.issuing_reference(sources, &1)})
nil = issuing_ref["A"].fitted_contact
nil = harbor.harbor.screen_mount
cage_cell = HeadTailRegistration.selected_cell(CageCensus.resolve("EIGHT/0/0/0"))
nil = cage_cell["latticeToCarrier"]

perch = NinthPerch.read()
reciprocal = NinthPerch.reciprocal_regard()
negative_pivot = hd(pivots).charts["A"]
[road_cross] = passing.(negative_pivot.rays.road.upper)
eye_trial = [perch.origin, road_cross.point]
rail_trial = [reciprocal.from, add(reciprocal.from, sub(reciprocal.toward, reciprocal.away))]
light_trial = [perch.optics.aimed_light.from, perch.optics.aimed_light.toward]
regarding = unit(sub(List.last(eye_trial), hd(eye_trial)))
light_direction = unit(sub(List.last(light_trial), hd(light_trial)))
near_point.(perch.origin, reciprocal.from)

trial_sections = %{
  seventh: owner_b.seventh.corners,
  saved_TWO: saved_face,
  upper: negative_pivot.faces.upper,
  lower: negative_pivot.faces.lower,
  Harbor_FOUR: harbor.harbor.four.face,
  native_NINTH_near: hd(perch.aperture),
  native_NINTH_far: List.last(perch.aperture),
  native_EIGHT: perch.eighth
}

ninth_trials =
  Map.new(["A", "B"], fn chart ->
    trials = [
      rail_reference_aim: rail_trial,
      mathematical_NINTH_aim_at_Road: eye_trial,
      separate_native_light: light_trial
    ]

    {chart,
     Map.new(trials, fn {name, path} ->
       {name,
        %{
          path: Enum.map(path, &point.(&1, chart)),
          finite:
            Map.new(trial_sections, fn {label, face} -> {label, trace.(path, face, chart)} end)
        }}
     end)}
  end)

result = %{
  application: "dc240e4bfe4e21a0bb9faaf75564796b52e3bd3d",
  geometry: pivots,
  address_domain: %{
    address_bounds: [[-0.47, 0.47], [-0.47, 0.47]],
    y_floor: 1.536,
    target_y_high: 1.724,
    lower_clearance: 0.436,
    filed_clearance: 0.53,
    source_stations_and_corners: base["natural_source"],
    native_grid: domains
  },
  owners: Enum.map(owners, &elem(&1, 2)),
  named_Harbor: %{
    source: inlet_source,
    path_start: beginning,
    inlet_A: inlet,
    inlet_B: point.(inlet, "B"),
    tangent_A: HarborMouthing.inlet_direction(),
    tangent_B: vector.(HarborMouthing.inlet_direction(), "B"),
    prepared_native_stock: harbor.harbor,
    named_passaging_plane: nil,
    optical_law: harbor_law,
    issuing_reference: issuing_ref,
    road_distance_to_inlet:
      Enum.min(
        for [a, b] <- Enum.chunk_every(road, 2, 1, :discard) do
          d = sub(b, a)
          fraction = max(0, min(1, dot(sub(inlet, a), d) / dot(d, d)))
          norm(sub(inlet, add(a, scale(d, fraction))))
        end
      )
  },
  cup_and_cloth: collar,
  ninth_and_seventh: %{
    perch:
      Map.take(perch, [
        :source,
        :origin,
        :readable,
        :supports,
        :plate,
        :aperture,
        :eighth,
        :optics,
        :reciprocal
      ]),
    reference_rail: reciprocal,
    local_holder_views: [
      %{owner: "A", native: owner_a.ninth, seventh: owner_a.seventh},
      %{owner: "B", native: owner_b.ninth, seventh: owner_b.seventh}
    ],
    cloth_elevations: %{prepared: 45.0, appointed: 35.264389683},
    mounted_camera: nil,
    owner_ray_to_seventh_binding: nil,
    same_occurrence_light_along_ray: nil,
    trial_referral: %{
      chart_A: ninth_trials["A"],
      chart_B: ninth_trials["B"],
      independent_light_dot_regarding: dot(light_direction, regarding),
      independent_light_origin_offset: norm(cross(sub(hd(light_trial), perch.origin), regarding))
    }
  },
  distinct_table:
    ClaspedSections.table("A") |> Map.take([:center, :top, :underside, :bore, :radius]),
  bar: SeamContacts.finite_course(FurnishingSurface.geometry(0).bar, road, "A"),
  law: %{
    opened: phase.opened_yt_toward_yt,
    closed_eye: phase.closed_eye,
    closed_light: phase.closed_light,
    opening: law.opening,
    half_turn: law.half_turn,
    extent_correspondence: law.extent_correspondence,
    held: holds
  },
  cage_lattice: cage_cell,
  state: %{
    distinct_prepared_owners: true,
    physical_issuing: nil,
    contact: nil,
    acquisition: nil,
    occupancy: 0
  }
}

File.write!(output, Jason.encode!(result, pretty: true) <> "\n")
