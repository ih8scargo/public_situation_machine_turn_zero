alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestOnOn,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  NinthPerch,
  TerminalBearinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

holding = "synthetic CR-090 Holding"

command = fn cards, operation, data ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(data, "holding", holding))
  next
end

draft = fn cards, text, turn ->
  cards
  |> command.("ordinary_text", %{"text" => text, "turn" => to_string(turn)})
  |> command.("ordinary_square", %{"index" => 3})
end

confirm = fn cards, bearing ->
  proposal = FurnishingSurface.ordinary_proposal(cards, bearing)
  token = FurnishingSurface.token(cards, proposal)
  command.(cards, "surface_open", %{"token" => token, "bearing" => proposal["bearing"]})
end

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()

basis =
  Map.put(
    basis,
    :conjoint_references,
    AtRestConjoint.reference_reads(basis.roundabout, NinthPerch.read())
  )

read = fn cards, chart ->
  turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

  context =
    BoundedStageOne.context("fixture", scene.geometry_revision, holding, %{turn: turn}, cards)

  AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)
end

initial = CardMotor.initial()
prepared = read.(initial, "A")

first =
  initial |> command.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic", 0) |> confirm.(0)

first_turn = TheatreStanding.current_turn(first)

regarded =
  command.(first, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(first),
    "action" => "point",
    "along" => 1,
    "pivot" => 0,
    "address" => [0, 0]
  })

^first_turn = TheatreStanding.current_turn(regarded)
second = regarded |> draft.("R SECOND · synthetic", 1) |> confirm.(first_turn["bearing"] - 1.25)

%{"index" => 2, "aperture" => "rooming:pretend/01/pocketing/02"} =
  turn = TheatreStanding.current_turn(second)

a = read.(second, "A")
b = read.(second, "B")
^a = read.(second, "A")
true = a.material.identity == b.material.identity
true = a.material.material_receipt == b.material.material_receipt
true = a.needle_mixing.cushion.plan_separation == prepared.needle_mixing.cushion.plan_separation
[xt, yt, normal] = turn["plane"]["basis"]
[line_start, line_end] = a.collar["xtTowardYt"]
line = V.unit(V.sub(line_end, line_start))
[terminal_start, terminal_end] = a.collar["ytTowardYt"]
true = V.norm(V.sub(V.unit(V.sub(terminal_end, terminal_start)), yt)) < 1.0e-10
true = V.norm(V.sub(terminal_start, turn["plane"]["center"])) < 1.0e-10
transport = TerminalBearinging.read(second)
nil = transport.mounted_terminal
nil = transport.landing_receipt
true = transport.charts["A"].return_residual < 1.0e-10
true = transport.charts["B"].return_residual < 1.0e-10
true = V.norm(V.sub(line, yt)) < 1.0e-10
true = abs(V.dot(line, xt)) < 1.0e-10
true = abs(V.dot(line, normal)) < 1.0e-10

b_point = &CardRelationings.point(&1, "B")
restore = &CardRelationings.native_point(&1, "B")
probe = a.workshop_fitment.active_fitment.conjoint_investigation.support
probe_b = b.workshop_fitment.active_fitment.conjoint_investigation.support
true = probe.inside_cushion_face
false = probe.inside_projected_support
nil = probe.actual_contact

edge_margins = fn [p, q, r] = boundary, point ->
  surface_normal = V.unit(V.cross(V.sub(q, p), V.sub(r, p)))

  Enum.zip(boundary, tl(boundary) ++ [p])
  |> Enum.map(fn {from, toward} ->
    edge_inward = V.unit(V.cross(surface_normal, V.sub(toward, from)))
    V.dot(V.sub(point, from), edge_inward)
  end)
end

margins_a = edge_margins.(probe.projected_support, probe.point)
margins_b = edge_margins.(Enum.map(probe.projected_support, b_point), probe_b.point)
true = Enum.count(margins_a, &(&1 < 0)) == 2
true = Enum.zip_with(margins_a, margins_b, &abs(&1 - &2)) |> Enum.max() < 1.0e-10
true = V.norm(V.sub(restore.(probe_b.point), probe.point)) < 1.0e-10
true = a.ray_line.regarding.origin != a.ray_line.projectioning.origin
true = a.ray_line.regarding.hit.inside
false = a.ray_line.projectioning.hit.inside

for reading <- [prepared, a, b] do
  nil = Map.fetch!(reading.conjoint_zero.upper, :mounted_ray_origin)
  nil = Map.fetch!(reading.conjoint_zero.lower, :originating_pinning)
  nil = Map.fetch!(reading.ray_line, :mounted_common_pittoning)
  nil = Map.fetch!(reading.ray_line.line, :mounted_transfer)
  nil = Map.fetch!(reading.needle_mixing.cushion, :fitted_contact)
  nil = Map.fetch!(reading.needle_mixing.cushion, :fitted_support)
  nil = Map.fetch!(reading.needle_mixing.origin.first_xt, :mounted)
  nil = Map.fetch!(reading.needle_mixing.origin.second_xt, :mounted)
end

support_phase = a.workshop_fitment.active_fitment.support_phases
[over, around] = support_phase.phases
true = Enum.any?(over.carried, &(&1 < 0))
true = Enum.all?(over.vertical_control, &(&1 > 0))
true = Enum.any?(around.carried, &(&1 < 0))
true = support_phase.order_difference > 0
true = support_phase.inverse < 1.0e-10

last_section = List.last(a.workshop_fitment.active_fitment.support_sections)
[pittons, _cushion] = last_section.faces
false = pittons.contains
nil = AtRestOnOn.instrument(sources).piton.mount

IO.puts(
  Jason.encode!(
    %{
      turn: turn["index"],
      aperture: turn["aperture"],
      return_exact: true,
      shaft_plan_gap_through_acquisition: a.needle_mixing.cushion.plan_separation,
      grounded_sacral_trial: %{
        A: probe.point,
        B: probe_b.point,
        parameter: probe.parameter,
        A_edges: margins_a,
        B_edges: margins_b
      },
      axes: %{
        xt: xt,
        yt: yt,
        receipt_normal: normal,
        collar: [line_start, line_end],
        collar_terminal_line: [terminal_start, terminal_end],
        terminal_transport_returns: [
          transport.charts["A"].return_residual,
          transport.charts["B"].return_residual
        ],
        receipt_center: turn["plane"]["center"],
        collar_start_to_receiver: V.norm(V.sub(line_start, turn["plane"]["center"]))
      },
      finite_pitton_edge_clearance: Enum.map(pittons.edges, & &1.clearance),
      phases: %{
        up_over: Map.take(over, [:carried, :vertical_control]),
        around: Map.take(around, [:carried, :vertical_control]),
        order_difference: support_phase.order_difference,
        inverse: support_phase.inverse
      },
      sacral: a.conjoint_zero.lower.bodily.sacral,
      separate_origins: %{
        eye: a.ray_line.regarding.origin,
        light: a.ray_line.projectioning.origin
      },
      held_mount_fields_in_prepared_and_acquired: 8,
      on_on_r62_mount: nil
    },
    pretty: true
  )
)
