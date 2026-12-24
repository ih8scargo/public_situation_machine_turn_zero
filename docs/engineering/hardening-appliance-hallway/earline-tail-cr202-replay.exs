# Read immutable synthetic receipts and native geometry without starting the application.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodiedCob,
  AtRestScene,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  NinthPerch,
  ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[receipt_file, continuation_file, output_file] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"83f6d13de4b16155d486600b68b6d30a748a1427" = build = String.trim(head)
contents = File.read!(receipt_file)
prior = Jason.decode!(contents)["authorized_hailing_center_return"]
continuation = continuation_file |> File.read!() |> Jason.decode!()
registration = "d51901bef115afb2b41f867952aafabdea509c4cab38a8cf4bc428182bf1ec4b"
^registration = prior["exact_hailing"]
^registration = prior["native_return"]["exact_receipt_registration"]
^registration = continuation["immutable_prior"]["receipt_registration"]
"returned" = prior["native_return"]["response"]
[1, 0] = prior["before_and_after_turns"]
true = prior["native_return"]["same_material_cards"]
tol = 1.0e-9
near = fn left, right -> norm(sub(left, right)) < tol end

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
monitor = ProjectioningManifold.reliable()["monitor"]["corners"]

charts =
  Map.new(~w(A B), fn chart ->
    stage = prior["stages"][chart]
    ^registration = stage["exact_directed_receipt"]
    nil = stage["acquisition"]
    center = stage["center"]["point"]
    [c0, c1, c2, c3] = corners = stage["center"]["corners"]
    [e0, e1, e2, e3] = Enum.zip_with(corners, [c1, c2, c3, c0], &sub(&2, &1))
    edges = Enum.map([e0, e1, e2, e3], &norm/1)
    true = Enum.all?(edges, &(abs(&1 - 4.0) < tol))
    true = abs(dot(e0, e1)) < tol
    true = near.(scale(Enum.reduce(corners, &add/2), 0.25), center)
    normal = unit(cross(e0, e1))

    bar = stage["bar"]
    delta = sub(center, bar["from"])
    true = near.(delta, bar["direction"])
    true = near.(bar["toward"], center)
    true = near.(add(bar["from"], delta), center)
    true = near.(add(center, scale(delta, -1)), bar["from"])

    basis = [unit(e0), unit(e1), normal]
    signed_bar_in_basis = Enum.map(basis, &dot(delta, &1))

    signed_center_checks =
      Map.new([-1, 0, 1], fn sense ->
        comparison = scale(delta, sense)
        tip = add(center, comparison)
        true = near.(sub(tip, comparison), center)
        {Integer.to_string(sense), %{displacement: comparison, comparison_tip: tip}}
      end)

    params = %{
      "target" => "projectioning-crossing",
      "chart" => chart,
      "side" => "left",
      "pose" => "filed",
      "pivot" => 0
    }

    visual = AtRestEmbodiedCob.read(sources, %{}, params)
    :visual_regarding = visual.receiving.modality
    nil = AtRestEmbodiedCob.read(sources, %{}, %{params | "target" => "center"})
    nil = AtRestEmbodiedCob.read(sources, %{}, %{params | "target" => "hailing"})
    ^visual = AtRestEmbodiedCob.read(sources, %{}, Map.put(params, "registration", registration))
    five = FurnishingSurface.fifth_projection(chart)
    false = near.(center, five.point)
    true = near.(five.point, visual.outbound.toward)
    face = Enum.map(monitor, &CardRelationings.point(&1, chart))
    incoming = ProjectioningManifold.incidence(face, center, sub(visual.receiving.via, center))
    false = incoming.inside
    previous = continuation["charts"][chart]["candidate_only"]["from_center_to_pointer"]
    true = near.(previous["point"], incoming.point)
    true = abs(previous["plane_parameter"] - incoming.parameter) < tol

    wrists =
      for {side, pose, pivot} <- [{"left", "filed", 0}, {"right", "forearm", 9}] do
        body =
          AtRestEmbodiedCob.read(sources, %{}, %{
            params
            | "side" => side,
              "pose" => pose,
              "pivot" => pivot
          })

        nil = body.sleeve.radius
        nil = body.wrist.sleeve_clearance
        gap = sub(body.wrist.from, body.sleeve.exit)
        advance = dot(gap, body.sleeve.axis)
        radial = norm(sub(gap, scale(body.sleeve.axis, advance)))
        true = abs(advance - 0.4) < tol
        true = abs(radial - :math.sqrt(0.175 ** 2 + 0.27 ** 2)) < tol
        %{wrist: body.wrist, sleeve: body.sleeve, past_exit: advance, radial_offset: radial}
      end

    {chart,
     %{
       center: center,
       screen: stage["center"]["screen"],
       corners: corners,
       edge_extents: edges,
       basis: basis,
       area: norm(cross(e0, e1)),
       ordered_normal: normal,
       signed_bar: %{
         origin: bar["from"],
         displacement: delta,
         extent: norm(delta),
         components_in_receiver_basis: signed_bar_in_basis,
         reverse_displacement: scale(delta, -1),
         returned_origin: add(center, scale(delta, -1))
       },
       center_only_comparison: signed_center_checks,
       six: stage["six"]["cut"]["hit"],
       structural_five: five,
       actual_visual: visual.receiving,
       candidate_monitor_cut: incoming,
       wrists: wrists
     }}
  end)

a = charts["A"]
b = charts["B"]

point_align = fn a_point, b_point ->
  near.(a_point, CardRelationings.native_point(b_point, "B"))
end

true = point_align.(a.center, b.center)
true = Enum.all?(Enum.zip(a.corners, b.corners), fn {pa, pb} -> point_align.(pa, pb) end)
true = point_align.(a.six["point"], b.six["point"])
true = abs(a.six["parameter"] + b.six["parameter"] - 1) < tol
true = abs(a.six["signed"] + b.six["signed"]) < tol
true = a.six["inside"] and b.six["inside"]

signed_bar_same =
  near.(ClaspedSections.vector(a.signed_bar.displacement, "B"), b.signed_bar.displacement)

perch = NinthPerch.read()
table = Computatorium.registration().optics.structural_table
axis = unit(sub(table, perch.groundward.eye))
entry = sub(table, scale(axis, 1.5))
exit = perch.optics.five_control.from
first = sub(table, entry)
second = sub(exit, table)
true = abs(norm(first) - 1.5) < tol
true = abs(norm(second) - 1.5) < tol
true = near.(first, second)
true = abs(norm(sub(exit, entry)) - 3.0) < tol

stock = ClaspedSections.table("A")

table_faces =
  Map.new([top: stock.top, underside: stock.underside], fn {face, level} ->
    parameter = (level - Enum.at(entry, 1)) / Enum.at(sub(exit, entry), 1)
    point = add(entry, scale(sub(exit, entry), parameter))
    [tx, _, tz] = stock.center
    radial = norm(sub(point, [tx, level, tz]))
    true = parameter >= 0 and parameter <= 1

    {face,
     %{
       point_a: point,
       point_b: CardRelationings.point(point, "B"),
       parameter: parameter,
       reversed_parameter: 1 - parameter,
       radial: radial,
       inside_bore: radial < stock.bore,
       on_annulus: radial >= stock.bore and radial <= stock.radius
     }}
  end)

b_reversed = Enum.map([exit, table, entry], &CardRelationings.point(&1, "B"))
[be, bt, bi] = b_reversed
true = near.(sub(bt, be), ClaspedSections.vector(scale(second, -1), "B"))
true = near.(sub(bi, bt), ClaspedSections.vector(scale(first, -1), "B"))

true =
  Enum.all?(Enum.zip([exit, table, entry], b_reversed), fn {pa, pb} -> point_align.(pa, pb) end)

true = File.read!(receipt_file) == contents

result = %{
  build: build,
  immutable_receipt: continuation["immutable_prior"],
  exact_input_sha256: Base.encode16(:crypto.hash(:sha256, contents), case: :lower),
  receipt_outcome: prior["native_return"],
  charts: charts,
  chart_transport_matches_local_bar_origins: signed_bar_same,
  center_comparison_scope:
    "Use the observed incoming bar vector at the held CENTER for zero and opposite-sign arithmetic checks. Neither displaced comparison tip is an authorized clip.",
  optical_comparison: %{
    scope:
      "Collinear native NINTH optical comparison only. The first origin is constructed and carries no Wrist authorization.",
    a: [entry, table, exit],
    b_reciprocal_reversed: b_reversed,
    directed_legs_a: [first, second],
    directed_legs_b: [sub(bt, be), sub(bi, bt)],
    a_lateral: [Enum.at(first, 0), Enum.at(first, 2)],
    a_vertical: Enum.at(first, 1),
    directed_deflection_degrees: 0.0,
    developed_legs: [norm(first), norm(second)],
    chord: norm(sub(exit, entry)),
    stock_table: Map.take(stock, [:center, :radius, :bore, :top, :underside]),
    table_faces: table_faces,
    independent_footing:
      Map.take(Computatorium.measures(), [:footing, :footing_here, :footing_there])
  },
  joined_visual_authorization: nil,
  fitted_wrist: nil,
  mounted: nil,
  material_turn: nil
}

File.write!(output_file, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
