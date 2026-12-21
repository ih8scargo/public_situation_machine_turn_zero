# Exact warranted CR-158 6ade4796. Source reads and finite comparisons only.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestOnOn,
  AtRestOutreading,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CollarRegistration,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  ProjectioningManifold,
  TransverseCircuit,
  TwoZeroLocalities
}

alias PublicSituationMachineTurnZero.Floatationing.Diorama
alias PublicSituationMachineTurnZero.Workshop.CoBuilding

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, dot: 2, cross: 2, norm: 1, unit: 1]

build = "6ade4796f4df9cd747c0fe9d24fc82b7b48200a4"
scene = AtRestScene.read()
cards = CardMotor.initial()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
context = BoundedStageOne.context(build, scene.geometry_revision, "personal", %{turn: 0}, cards)
proposal = FurnishingSurface.ordinary_proposal(cards)
native_pin = ProjectioningManifold.reliable()["here"]["center"]
align = %{"nativePin" => native_pin}
collar = CollarRegistration.prospective(proposal, align, "A")
cup = collar["cupToCollar"]
center = cup["collar"]
axes = cup["collarBasis"]
[u, v, w] = axes
sign = &CardRelationings.point/2
diff = fn dir, chart -> sub(sign.(dir, chart), sign.([0, 0, 0], chart)) end
point = fn local -> CardThreshold.resolve(local, center, axes) end
local = fn world -> CardThreshold.chart(world, center, axes) end
half = 0.02
normal_local = fn n, bas -> CardThreshold.resolve(n, [0, 0, 0], bas) end

# Use the same six outward face orders as the inherited finite SEAM cube.
corners =
  for z <- [-half, half],
      {x, y} <- [{-half, -half}, {half, -half}, {half, half}, {-half, half}],
      do: [x, y, z]

face_order = [
  {"W-", [0, 3, 2, 1], [0, 0, -1]},
  {"W+", [4, 5, 6, 7], [0, 0, 1]},
  {"V-", [0, 1, 5, 4], [0, -1, 0]},
  {"U+", [1, 2, 6, 5], [1, 0, 0]},
  {"V+", [2, 3, 7, 6], [0, 1, 0]},
  {"U-", [3, 0, 4, 7], [-1, 0, 0]}
]

edges =
  for {_, order, _} <- face_order,
      pair <- Enum.zip(order, tl(order) ++ [hd(order)]),
      do: pair |> Tuple.to_list() |> Enum.sort()

edges = Enum.uniq(edges)
true = length(edges) == 12 and length(corners) == 8

# Intersect a directed finite segment with one face in its own local coordinates.
cut = fn p, q, normal ->
  d = sub(q, p)
  denom = dot(d, normal)

  if abs(denom) < 1.0e-12 do
    %{standing: "parallel", signed_distance: dot(p, normal) - half}
  else
    t = (half - dot(p, normal)) / denom
    hit = add(p, scale(d, t))

    margin =
      half - Enum.max(Enum.zip_with(hit, normal, fn a, b -> if b == 0, do: abs(a), else: 0 end))

    %{
      standing: "cut",
      t: t,
      point_local: hit,
      signed_incidence: dot(unit(d), normal),
      edge_margin: margin,
      within_finite_segment: t >= 0 and t <= 1 and margin >= -1.0e-12
    }
  end
end

comparisons =
  [
    axial: [[0, 0, -0.06], [0, 0, 0.06]],
    reversed: [[0, 0, 0.06], [0, 0, -0.06]],
    transverse: [[-0.06, 0, 0], [0.06, 0, 0]],
    off_center: [[0.021, 0, -0.06], [0.021, 0, 0.06]],
    face_rim: [[0.02, 0, -0.06], [0.02, 0, 0.06]],
    past_end: [[0, 0, -0.06], [0, 0, -0.025]]
  ]
  |> Map.new(fn {name, [a, b]} ->
    {name,
     %{
       local_segment: [a, b],
       a_segment: Enum.map([a, b], point),
       faces: Map.new(face_order, fn {id, _, n} -> {id, cut.(a, b, n)} end)
     }}
  end)

true = comparisons.axial.faces["W-"].within_finite_segment
true = comparisons.axial.faces["W+"].within_finite_segment
true = not comparisons.off_center.faces["W-"].within_finite_segment
true = not comparisons.past_end.faces["W-"].within_finite_segment
true = comparisons.transverse.faces["W-"].standing == "parallel"
true = abs(comparisons.face_rim.faces["W-"].edge_margin) < 1.0e-12
true = abs(comparisons.axial.faces["W-"].t + comparisons.reversed.faces["W-"].t - 1) < 1.0e-12

section = Enum.map(cup["transported"], local)
[p0, p1, _, p3] = section
sizes = [norm(sub(p1, p0)), norm(sub(p3, p0))]
section_center = section |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)
native_axis_local = Enum.map(axes, &dot(cup["nativeCollarAxis"], &1))
angle = :math.acos(dot(cup["nativeCollarAxis"], w)) * 180 / :math.pi()
axis_before = scale(native_axis_local, -0.06)
axis_after = scale(native_axis_local, 0.06)

native_axis_probe =
  Map.new(face_order, fn {id, _, n} -> {id, cut.(axis_before, axis_after, n)} end)

true =
  native_axis_probe["V-"].within_finite_segment and native_axis_probe["V+"].within_finite_segment

true =
  not native_axis_probe["W-"].within_finite_segment and
    not native_axis_probe["W+"].within_finite_segment

co = CoBuilding.model(CoBuilding.new())
seg = CoBuilding.selected(co, "cb:segmentation")
world = Diorama.build()
true = length(world.facets) == 32
ref = Computatorium.reference()
bounds = proposal["plane"]["corners"]
eye = basis.eye

wings =
  for {l, r} <- [{0, 0}, {-2, -2}, {0, 1}, {1, 0}, {1, -1}] do
    reading = AtRestOnOn.wall_registration(ref, l, r, bounds, eye)

    %{
      stations: [l, r],
      corners: reading.corners,
      reversed: reading.inverse,
      registration: reading.registration
    }
  end

charts =
  Map.new(~w(A B), fn chart ->
    p = &sign.(&1, chart)
    q = &diff.(&1, chart)
    c = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)
    ctr = c.tupleship.center
    signed_collar = CollarRegistration.prospective(proposal, align, chart)
    vertices = Enum.map(corners, &p.(point.(&1)))

    faces =
      for {id, ids, normal} <- face_order do
        [a, b, _, d] = face = Enum.map(ids, &Enum.at(vertices, &1))

        true =
          norm(sub(unit(cross(sub(b, a), sub(d, a))), q.(normal_local.(normal, axes)))) < 1.0e-12

        %{
          name: id,
          ordered_corner_indices: ids,
          corners: face,
          normal: q.(normal_local.(normal, axes))
        }
      end

    quadrangling =
      ProjectioningManifold.corner_regard(
        %{
          origin: proposal["plane"]["center"],
          source: "ordinary PRETEND proposal",
          registration: proposal["plane"]
        },
        "lower-left",
        chart
      )

    {chart,
     %{
       center: p.(center),
       axes: Enum.map(axes, q),
       corners: vertices,
       faces: faces,
       groundward: TwoZeroLocalities.read("computering", chart, cards),
       collar:
         Map.take(
           signed_collar,
           ~w(cupToCollar pinning xtToXt xtTowardYt ytTowardYt ytToXt valve)
         ),
       valve_to_collar: CollarRegistration.ordered_comparison(collar, chart),
       center_oag: %{
         frames: ctr.frames,
         controls: ctr.controls,
         coil: ctr.coil,
         paired_first: hd(ctr.paired.stations),
         bunting: Map.drop(ctr.bunting, [:letters, :glyphs])
       },
       prepared_squares: AtRestOutreading.face_references(chart),
       corner_circuit: Map.take(quadrangling, [:source, :circuit, :legs]),
       ordered_ordinary_transverse: TransverseCircuit.ordinary(chart, "forward"),
       reciprocal_transverse: TransverseCircuit.ordinary(chart, "reverse"),
       helical_ordinals: HelicalNext.regarding(basis, chart).stations,
       underfold: ctr.coil.underfold_control
     }}
  end)

packet = %{
  executable: build,
  geometry_revision: scene.geometry_revision,
  turn: cards["sequence"],
  events: cards["events"],
  appointed_physical_receiver: nil,
  cube: %{
    edge: 0.04,
    half: half,
    area: 0.0016,
    volume: 0.000064,
    local_corners: corners,
    local_edge_pairs: edges,
    sensitivity_other_edge: 0.08,
    comparisons: comparisons,
    placement:
      "Prepared Collar origin and receiving basis · CR-158 addendum dimensional comparison"
  },
  collar: %{
    native_axis_local: native_axis_local,
    angle_to_prepared_w: angle,
    prepared_basis_determinant: dot(cross(u, v), w),
    transported_face_local: section,
    face_extents: sizes,
    face_center_local: section_center,
    native_axis_probe: native_axis_probe,
    hourglass_waist: nil,
    opposite_flares: nil
  },
  charts: charts,
  paired_wings: wings,
  segmentation: %{
    wedging:
      Map.take(seg, [
        :id,
        :name,
        :source_hash,
        :children,
        :interior_sections,
        :closed_physical_join
      ]),
    yt_pipe_facets:
      Enum.map(world.facets, fn f ->
        b_face = Enum.map(f.face, &sign.(&1, "B"))

        inverse_error =
          Enum.zip_with(f.face, b_face, fn a, b ->
            norm(sub(a, CardRelationings.native_point(b, "B")))
          end)
          |> Enum.max()

        true = inverse_error < 1.0e-12

        Map.merge(f, %{
          b_face: b_face,
          b_frame: %{
            origin: sign.(f.frame.origin, "B"),
            u: diff.(f.frame.u, "B"),
            v: diff.(f.frame.v, "B"),
            normal: diff.(f.frame.normal, "B")
          },
          a_b_a_inverse_residual: inverse_error
        })
      end),
    tuple_same_occurrence_address: nil
  },
  authority: %{
    real_real: "CI-093",
    grounding_folder: "CI-096",
    file_file: "CI-097",
    owner_local_folder_descriptor: nil,
    owner_local_file_descriptor: nil
  }
}

File.write!(
  System.fetch_env!("CR158_HOURGLASS_WITNESS"),
  Jason.encode_to_iodata!(packet, pretty: true)
)
