# Read-only on 08831383 or the separately labeled a59491c6 CR-157 checkpoint.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestConjoint,
  AtRestFootings,
  AtRestScene,
  AtRestTableGauge,
  Bearingings,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  EmbodiedRegarding,
  HelicalNext,
  InscriptionResolution,
  ResponsiveApproach,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Floatationing.Diorama
alias PublicSituationMachineTurnZero.Workshop.{LayeringZero, MaterialRibbon, SnailBody}
import MaterialRibbon, only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

chart_point = &CardRelationings.point/2
vector = fn v, chart -> sub(chart_point.(v, chart), chart_point.([0, 0, 0], chart)) end
coordinates = fn point, origin, axes -> Enum.map(axes, &dot(sub(point, origin), &1)) end

restore = fn limbs, origin, axes ->
  Enum.zip(limbs, axes) |> Enum.reduce(origin, fn {n, v}, p -> add(p, scale(v, n)) end)
end

incident = fn p, d, origin, ru, rv, normal ->
  divisor = dot(d, normal)

  if abs(divisor) < 1.0e-12 do
    %{state: "parallel", signed_separation: dot(sub(p, origin), normal)}
  else
    t = dot(sub(origin, p), normal) / divisor
    cut = add(p, scale(d, t))
    [u, v, _] = coordinates.(cut, origin, [ru, rv, normal])
    edge = 2 - max(abs(u), abs(v))

    %{
      parameter: t,
      point: cut,
      local: [u, v],
      normal_incidence: divisor,
      finite_margin: edge,
      forward_finite: t >= 0 and edge >= 0,
      through_center: norm([u, v, 0]) < 1.0e-12
    }
  end
end

curvature = fn points ->
  [a, b, c] = points
  2 * norm(cross(sub(b, a), sub(c, a))) / (norm(sub(b, a)) * norm(sub(c, b)) * norm(sub(c, a)))
end

scene = AtRestScene.read()
cards = CardMotor.initial()
build = System.fetch_env!("CR158_BUILD")
sources = Map.new(scene.things, &{&1.id, &1})
helix = HelicalNext.reference()
ground = helix.groundward
axis_center = ground["center"]
axes = [ground["u"], ground["v"], ground["normal"]]

context =
  BoundedStageOne.context(build, scene.geometry_revision, "personal", %{turn: 0}, cards)

layer = LayeringZero.model()
[coil] = Enum.find(layer.pieces, &(&1.id == "snail:coil")).paths
native = SnailBody.reference_arc()
bodily = AtRestBodilySection.read()
civic = CivicInstrument.source()
civic_cob = civic["registration"]["cob"]["point"]
crossing = civic["cross"]["point"]
oag_state = UpstandingRegarding.source(cards, ResponsiveApproach.initial())
nil = oag_state

{eye, light} =
  EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
  |> then(&{&1["eye"], &1["light"]})

human_axes = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]

comparison_axes = [
  %{
    id: "eye-centered-comparison",
    a_origin: eye["origin"],
    a_basis: human_axes,
    source:
      "EmbodiedRegarding.read(0, monitorPlane, nil, A) · Eye origin and native UP/right/forward comparator"
  },
  %{
    id: ground["id"],
    a_origin: axis_center,
    a_basis: axes,
    source: "HelicalNext.reference/0.groundward · ReciprocalRegistration’s finite grounded-HERE"
  }
]

rays = %{
  "from_upper_eye_center_comparison" => {eye["origin"], scale(ground["normal"], -1)},
  "from_ground_up_reverse_comparison" => {axis_center, ground["normal"]},
  "actual_eye" => {eye["origin"], eye["direction"]},
  "independent_light" => {light["origin"], light["direction"]},
  "off_center" => {add(eye["origin"], [0.10, 0, 0]), scale(ground["normal"], -1)},
  "beyond_finite_edge" => {add(eye["origin"], [2.05, 0, 0]), scale(ground["normal"], -1)},
  "wrong_sign" => {eye["origin"], ground["normal"]},
  "cross_to_bodily_cob" => {crossing, unit(sub(bodily.cob, crossing))}
}

bunting = Diorama.build().bunting
cages = InscriptionResolution.curved_cages()

bunting_entries =
  Enum.zip([
    bunting.stations,
    bunting.curvature["letters"],
    cages,
    InscriptionResolution.letters()
  ])
  |> Enum.map(fn {steel, trial, cage, filed} ->
    frames = trial["samples"]
    p = Enum.map(frames, & &1["point"])
    [first, middle, last] = Enum.map([0, 4, 8], &Enum.at(frames, &1))
    native_path = cage["native"]["centerline"]
    filed_samples = filed["samples"]
    true = length(frames) == length(filed_samples)

    source_residual =
      Enum.max(
        Enum.zip_with(frames, filed_samples, fn a, b ->
          max(norm(sub(a["point"], b["point"])), norm(sub(a["tangent"], b["tangent"])))
        end)
      )

    true = source_residual < 1.0e-12
    true = steel["index"] == trial["index"] and trial["id"] == cage["id"]
    true = steel["letter"] == trial["letter"] and trial["letter"] == cage["letter"]

    local_frame = fn sample ->
      across = unit(sub(List.last(sample["edges"]), hd(sample["edges"])))

      %{
        origin: sample["point"],
        tangent: sample["tangent"],
        across: across,
        normal: cross(sample["tangent"], across),
        edges: sample["edges"]
      }
    end

    %{
      ordinal: cage["index"],
      letter: cage["letter"],
      word: cage["word"],
      cage_id: cage["id"],
      cage_interval: cage["interval"],
      steeling: steel,
      trial_to_filed_point_tangent_residual: source_residual,
      trial: %{
        source_id: trial["id"],
        first: local_frame.(first),
        middle: local_frame.(middle),
        last: local_frame.(last),
        metrics: Map.take(Bearingings.arc(p, "A"), ~w(chord developed)),
        curvature_midpoint: curvature.(Enum.slice(p, 3, 3))
      },
      civic: %{
        native_first: cage["native"]["from"],
        native_last: cage["native"]["toward"],
        curvature_midpoint:
          curvature.(Enum.slice(native_path, div(length(native_path), 2) - 1, 3)),
        metrics: Map.take(Bearingings.arc(native_path, "A"), ~w(chord developed))
      }
    }
  end)

[_, _, _, _, _, _, _, _, _, _, _, _, u | _] = bunting_entries
[n, m] = Enum.slice(bunting_entries, 17, 2)
true = n.trial.last == m.trial.first
true = length(bunting_entries) == 25 and u.letter == "U" and n.letter == "N" and m.letter == "M"
true = Enum.map(bunting_entries, & &1.ordinal) == Enum.to_list(1..25)

charts =
  Map.new(~w(A B), fn chart ->
    p = &chart_point.(&1, chart)
    v = &vector.(&1, chart)
    [x, y, z] = Enum.map(axes, v)
    c = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, helix, context)
    pair = c.conjoint_zero.paired_extent

    voiced =
      Enum.find(c.axle_regarding.studies, &(&1.id == "03")).evidence.optical_sources.voicing

    tuple = Map.get(c, :tupleship)

    {chart,
     %{
       frames:
         Enum.map(
           comparison_axes,
           &Map.merge(&1, %{origin: p.(&1.a_origin), basis: Enum.map(&1.a_basis, v)})
         ),
       centered_segment: %{
         from_human: [p.(eye["origin"]), p.(axis_center)],
         from_ground: [p.(axis_center), p.(eye["origin"])],
         length: norm(sub(eye["origin"], axis_center)),
         start_in_ground_local: coordinates.(eye["origin"], axis_center, axes)
       },
       ray_tests:
         Map.new(rays, fn {name, {origin, direction}} ->
           {name,
            %{
              origin: p.(origin),
              direction: v.(direction),
              result: incident.(p.(origin), v.(direction), p.(axis_center), x, y, z)
            }}
         end),
       world_boundaries: %{
         ground: Enum.map(ground["boundary"], p),
         axis: Enum.map([layer.center, layer.ceiling], p),
         eye: p.(eye["origin"]),
         seat: p.(bodily.seat),
         body_cob: p.(bodily.cob),
         civic_cob: p.(civic_cob),
         cross: p.(crossing),
         body_cob_comparison: Enum.map(bodily.optical_comparison, p)
       },
       viewpoint: %{
         upper: c.conjoint_zero.upper,
         lower: c.conjoint_zero.lower,
         voicing: voiced,
         voicing_ground_cut: incident.(voiced.origin, voiced.direction, p.(axis_center), x, y, z),
         paired_extent: pair,
         upper_pivot20: EmbodiedRegarding.read(20, "monitorPlane", nil, chart)["eye"]
       },
       current_oag: %{
         authority: c.oag_regarding.authority,
         studies: Enum.map(c.oag_regarding.studies, &Map.take(&1, [:id, :title]))
       },
       bunting_civic_basis:
         for(
           entry <- bunting_entries,
           do: %{
             id: entry.cage_id,
             interval: entry.cage_interval,
             direction: Enum.map(entry.civic.native_first["basis"], v),
             source_local_origin_with_signed_axes: v.(entry.civic.native_first["origin"])
           }
         ),
       candidate_tupleship:
         if(tuple,
           do: %{
             source: tuple.authority,
             state: tuple.state,
             cage_source: tuple.caging.source,
             source_door_joint: tuple.elevator.paired_door,
             owner_source_bound_cage: tuple.caging.detached_author_to_cage_joint
           }
         ),
       prepared: HelicalNext.regarding(helix, chart)
     }}
  end)

[ux, uy, uz] = axes
h_origin = eye["origin"]
g_local = coordinates.(h_origin, axis_center, axes)
h_local = coordinates.(axis_center, h_origin, human_axes)
true = norm(sub(h_origin, restore.(g_local, axis_center, axes))) < 1.0e-12
true = norm(sub(axis_center, restore.(h_local, h_origin, human_axes))) < 1.0e-12
true = charts["A"].ray_tests["from_upper_eye_center_comparison"].result.through_center
true = not charts["A"].ray_tests["off_center"].result.through_center
true = not charts["B"].ray_tests["beyond_finite_edge"].result.forward_finite
true = not charts["B"].ray_tests["wrong_sign"].result.forward_finite

footings = AtRestFootings.read(cards)
[f1, f2] = footings.footings

true =
  f1.trial.entrance == f2.trial.entrance and
    footings.interference.reason == :occupied_common_aperture_contact

radius = norm(sub(hd(coil), axis_center))
pitch = Enum.at(Enum.at(coil, 96), 1) - Enum.at(hd(coil), 1)
a = pitch / (2 * :math.pi())
local = Enum.slice(coil, 95, 3)
world_to_plan = fn p -> [dot(p, ux), dot(p, uy), 0] end
world_to_elevation = fn p -> [dot(p, ux), dot(p, uz), 0] end

packet = %{
  executable: build,
  geometry_revision: scene.geometry_revision,
  turn: cards["sequence"],
  events: cards["events"],
  charts: charts,
  frame_relation: %{
    eye_in_grounded_coordinates: g_local,
    ground_in_eye_coordinates: h_local,
    inverse: "eye [u,w−1.63,−v] from grounded [u,v,w]",
    commissioned_exact_bunting_joint: nil
  },
  cob: %{
    bodily_down_comparison: bodily.down,
    unmounted_pointing: bodily.pointing,
    bodily_center_to_cross_length: norm(sub(bodily.cob, crossing)),
    civic_minus_body: sub(civic_cob, bodily.cob),
    native_figure_center_election: nil
  },
  table: %{
    marks: AtRestTableGauge.table_marks(),
    gauge: AtRestTableGauge.gauge(),
    acquired_oag_source_at_ordinary_zero: oag_state
  },
  coil: %{
    native_source: native.version,
    native_samples: length(native.samples),
    native_length: native.length,
    native_station_96: Enum.at(native.samples, 96),
    placed_samples: length(coil),
    placed_radius: radius,
    axial_pitch: pitch,
    placed_developed: Bearingings.arc(coil, "A")["developed"],
    selected_section: local,
    intrinsic_curvature: radius / (radius * radius + a * a),
    intrinsic_polygon_95_96_97: curvature.(local),
    ground_plan_analytic_curvature: 1 / radius,
    ground_plan_polygon: curvature.(Enum.map(local, world_to_plan)),
    monitor_parallel_analytic_curvature: radius / (a * a),
    monitor_parallel_polygon: curvature.(Enum.map(local, world_to_elevation)),
    placed_to_closed_footing_transform: nil
  },
  footing_trials: %{
    first: Map.drop(f1.trial, [:points]),
    second: Map.drop(f2.trial, [:points]),
    apertures: [f1.aperture, f2.aperture],
    interference: footings.interference
  },
  bunting: %{
    up: bunting.upward,
    return: bunting.return,
    source: bunting.curvature["version"],
    geometry: bunting.curvature["geometry"],
    twist: bunting.curvature["twist"],
    entries: bunting_entries,
    sample_correspondence_count: 225,
    world_center_transform: nil,
    authored_receipt: nil
  }
}

File.write!(System.fetch_env!("CR158_WITNESS"), Jason.encode_to_iodata!(packet, pretty: true))
