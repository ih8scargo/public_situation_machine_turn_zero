alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCornering, AtRestEmbodiedCob, AtRestScene, CardRelationings, ClaspedSections,
  Computatorium, FurnishingSurface, NinthPerch, ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

near = fn a, b -> true = abs(a - b) < 1.0e-9 end
evidence_path = "docs/engineering/hardening-appliance-hallway/earline-tail-cr201-replay.json"
{archived, 0} = System.cmd("git", ["show", "24583fef27b775a9ad92aa4801c33da3ea7bfee5:" <> evidence_path])
stages = Jason.decode!(archived)["authorized_hailing_center_return"]["stages"]
[a, b] = for chart <- ~w(A B) do
  center = stages[chart]["center"]["point"]
  corners = stages[chart]["center"]["corners"]
  [p, q, r, s] = corners
  u = unit(sub(q,p))
  v = unit(sub(s,p))
  normal = cross(u,v)
  lengths = [norm(sub(q,p)),norm(sub(r,q)),norm(sub(s,r)),norm(sub(p,s))]
  Enum.each(lengths, &near.(&1,4))
  near.(dot(u,v),0)
  midpoint = scale(Enum.reduce(corners, [0,0,0], &add/2), 0.25)
  near.(norm(sub(midpoint, center)), 0)
  tip = fn extent -> add(center,scale(u,extent)) end
  plus = tip.(2)
  minus = tip.(-2)
  near.(norm(sub(center,sub(plus,scale(u,2)))),0)
  near.(norm(sub(plus,minus)),4)
  %{center: center, corners: corners, edges: lengths, basis: [u,v,normal],
    zero: tip.(0), extent_bound: [-2,2], opposed_edge_midpoints: [minus,plus]}
end
sign = &CardRelationings.point(&1,"B")
native = &CardRelationings.native_point(&1,"B")
for {p,q} <- Enum.zip([a.center|a.corners],[b.center|b.corners]) do
  near.(norm(sub(sign.(p),q)),0)
  near.(norm(sub(native.(q),p)),0)
end

sources = Map.new(AtRestScene.read().things, &{&1.id,&1})
params = %{"target"=>"cob","chart"=>"A","side"=>"left","pose"=>"filed","pivot"=>0}
local = AtRestEmbodiedCob.read(sources,%{},params)
nil = AtRestEmbodiedCob.read(sources,%{},%{params | "target"=>"own-two-center"})
^local = AtRestEmbodiedCob.read(sources,%{},Map.merge(params,%{"registration"=>"synthetic-comparison","center"=>a.center}))
^local = AtRestEmbodiedCob.read(sources,%{},Map.merge(params,%{"registration"=>"different-reference","center"=>[0,0,0]}))
five = FurnishingSurface.fifth_projection("A")
true = norm(sub(five.point,a.center)) > 1
monitor = ProjectioningManifold.reliable()["monitor"]["corners"]
ptr = local.pointer.tip
cut = fn from, toward ->
  hit = ProjectioningManifold.incidence(monitor,from,sub(toward,from))
  Map.take(hit,[:point,:uv,:parameter,:inside])
end
forward = cut.(a.center,ptr)
reverse = cut.(ptr,a.center)
false = forward.inside
false = reverse.inside
near.(forward.parameter+reverse.parameter,1)
near.(norm(sub(forward.point,reverse.point)),0)

perch = NinthPerch.read()
table = Computatorium.registration().optics.structural_table
eye = perch.groundward.eye
native_in = sub(table,eye)
optical = unit(native_in)
above = [0,1,0]
origin = sub(table,scale(optical,1.5))
trial = fn direction ->
  tip = add(table,scale(direction,1.5))
  whole = norm(sub(tip,origin))
  length_a = norm(sub(table,origin))
  length_b = norm(sub(tip,table))
  angle = :math.acos(max(-1.0,min(1.0,dot(optical,direction))))*180/:math.pi()
  for {p,q} <- [{origin,table},{table,tip}] do
    near.(norm(sub(sign.(q),sign.(p))),1.5)
  end
  near.(norm(sub(native.(sign.(tip)),tip)),0)
  %{from: origin, division: table, tip: tip, direction_in: optical, direction_out: direction,
    signed_components: %{in_y: Enum.at(optical,1), out_y: Enum.at(direction,1)},
    lengths: [length_a,length_b], developed: length_a+length_b, chord: whole, bend_degrees: angle,
    reciprocal: Enum.map([origin,table,tip],sign)}
end
straight = trial.(optical)
up = trial.(above)
stock = AtRestCornering.water_table("A")
table_profile = ClaspedSections.table("A")
bore = table_profile.bore
radius = table_profile.radius
levels = Enum.map([stock.lower.plane,stock.upper.plane], &Enum.at(&1,1))
[table_foot, table_middle, table_root, finished] = stock.support.points
near.(norm(sub(table_middle, table_foot)),1.5)
near.(norm(sub(table_root, table_middle)),1.5)
near.(norm(sub(finished, table_root)),0.02)
aperture_margin = bore * :math.cos(:math.pi()/32)

crossings = for y <- levels do
  t = (y-Enum.at(table,1))/Enum.at(optical,1)
  p = add(table,scale(optical,t))
  r = norm([hd(p)-hd(table),List.last(p)-List.last(table)])
  true = r < bore
  %{plane_y: y,point: p,radial: r,bore_clearance: bore-r, minimum_filed_polygon_clearance: aperture_margin-r}
end
v = sub(local.wrist.from,local.sleeve.exit)
axial = dot(v,local.sleeve.axis)
nil = local.sleeve.radius
nil = local.wrist.sleeve_clearance

IO.puts(Jason.encode!(%{
  served: "83f6d13de4b16155d486600b68b6d30a748a1427",
  harbor: %{a: a,b: b,area: 16, structural_five: five.point, center_monitor_forward: forward,
    center_monitor_reverse: reverse, reciprocal_miss_point: sign.(forward.point),
    valid_local_source: local.receiving.source, unsupported_center_target_refused: true,
    local_receiving_ignores_unjoined_registration: true},
  wrist: %{groundward: perch.groundward.origin, seat: perch.groundward.seat,eye: eye,
    lengths_to_table: %{eye: norm(native_in),seat: norm(sub(table,perch.groundward.seat)),
      groundward: norm(sub(table,perch.groundward.origin))},
    native_table_support: stock.support, native_optical_out: %{from: table,direction: optical,extent: 1.5,tip: straight.tip},
    hypothetical_straight: straight,hypothetical_up: up,
    table_stock: %{outer_radius: radius,bore: bore,levels: levels,trial_cuts: crossings},
    sleeve: Map.drop(local.sleeve,[:reference]), wrist: local.wrist.from,
    axial_past_exit: axial, radial_off_axis: norm(sub(v,scale(local.sleeve.axis,axial)))}
}, pretty: true))
