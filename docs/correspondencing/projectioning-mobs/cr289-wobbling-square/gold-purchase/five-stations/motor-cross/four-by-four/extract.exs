# Read-only detached trial on 7f76d47d. No server, account, private receipt or camera.
alias PublicSituationMachineTurnZero.Architecture.{AtRestNativeIII, AtRestGoldRing, AtRestBendingableOne, AtRestWobblingSquare, AtRestBilateralPurchasing, AtRestCenterThrough, CardMotor, InauguralComingAboard, CardRelationings, CageCensus, AtRestStagePlate, NinthPerch, ProjectioningManifold}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, dot: 2, norm: 1]
[dest] = System.argv()
door = "ROOMING/01"
{:ok, c, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
{:ok, c, _, _} = InauguralComingAboard.within(c, 1)
{:ok, c, _, _} = InauguralComingAboard.elect_rooming(c, %{"door" => door})
act = fn state, fields ->
 {:ok, next} = AtRestNativeIII.operate("owner", c, state, fields, door)
 next
end
read = &AtRestNativeIII.read(c, &1, "owner", door)
preview = fn state, chart, addr -> act.(state,%{"action"=>"bar-preview","door"=>door,"chart"=>chart,"address"=>addr}) end
a=preview.(AtRestNativeIII.initial(),"B",[0.125,-0.10])
ticket=read.(a).bar.ticket
back=Enum.reduce(~w(bar-lock bar-cross bar-return),a,fn action,s -> act.(s,%{"action"=>action,"ticket"=>ticket}) end)
s=preview.(back,"A",[0.25,-0.125])
%{bar: bar, bar_cross: cross, receipt: nil}=r=read.(s)
true = cross.occasion == bar.occasion and bar.pocket == cross.pocket
test_owner=AtRestNativeIII.read(c,s,"not-the-owner",door)
true = is_nil(test_owner[:bar_cross])
example=read.(preview.(back,"A",[0.23,-0.105]))
cage=CageCensus.resolve([3,1,4])
top=Enum.at(cage["faces"],3)
points=[cross.native_point,bar.native_inverse]
depths=for p <- points do
 true=Enum.all?(Enum.zip(p,cage["center"]),fn {x,y}->abs(x-y)<0.5 end)
 dot(sub(top["origin"],p),List.last(top["basis"]))
end
perch=NinthPerch.read()
opt=perch.optics
monitor=AtRestStagePlate.first_touch_monitor()
trim = fn row -> update_in(row, [:trial], &Map.drop(&1, [:datum])) end
w=for chart <- ~w(A B), into: %{} do
 pt=&CardRelationings.point(&1,chart)
 card=AtRestGoldRing.card_purchase(r,chart)
 alt=AtRestGoldRing.card_purchase(example,chart)
 target=AtRestCenterThrough.five_targets(%{center: card.reference,corners: card.face.four})
 both=AtRestBilateralPurchasing.centered(card.reference,target,%{source: "local comparison"},chart)
 small=fn v -> Map.take(v,[:parameter,:point,:uv,:inside,:status]) end
 cut=fn face,a,b -> small.(AtRestBilateralPurchasing.bounded_cut(face,a,b)) end
 sides=for side<-both.sides do
  %{name: side.id,origin: side.from, face: side.face.corners, targets: Enum.map(side.arms,fn arm -> [arm.target,arm.forward.status,arm.reciprocal.status] end),p: [cut.(side.face.corners,side.from,card.point),cut.(side.face.corners,card.point,side.from)]}
 end
 rays=for {key, source} <- [eye: opt.eye, light: opt.aimed_light],into: %{}, do: {key,%{source: "NinthPerch",origin: source.from,direction: sub(source.toward,source.from)}}
 lens=ProjectioningManifold.aperture_widths(rays.eye,rays.light,chart)
 faces=Map.merge(Map.new(lens.faces,fn {id,face}->{id,face.corners} end),%{cage: List.last(sides).face})
 trace=for {id,ray}<-rays, aim<-[:upper,:monitor,:held] do
  p=pt.(ray.origin)
  q=case aim do
   :upper->pt.(opt.eye.toward)
   :monitor->pt.(monitor.center)
   :held->card.point
  end
  %{origin: p,target: q,ray: id,aim: aim,cuts: Map.new(faces,fn {k,v}->{k,[cut.(v,p,q),cut.(v,q,p)]} end)}
 end
 walls=for deg<-[0,30] do
  wall=AtRestBendingableOne.fold(chart,deg)
  cells=for cell <- wall.cells do
   patches=Enum.map(cell.faces,&Map.take(&1,[:side,:ordered_vertices,:normal]))
   Map.put(Map.take(cell,[:id,:side,:center,:edges,:vertices]),:patches,patches)
  end
  %{frame: wall.frame, origin: wall.origin,basis: wall.basis, deg: deg,axis: wall.diagonals.b.axis,vertices: Enum.map(wall.vertices,&Map.take(&1,[:id,:point,:inverse_residual])),cells: cells,edges: Enum.map(wall.edges,& &1.id),hinge: wall.mounted_hinge}
 end
 slots=for t<-[0,0.5,1] do
  q=[0.075,-0.025+t*(0.025-0.075*7/23),0]
  row=AtRestGoldRing.locality(%{native_point: cross.native_point,native_center: CardRelationings.native_point(cross.center,cross.chart), native_ordinates: [0.0375,-0.02,0],native_four: Enum.map(card.face.four,&CardRelationings.native_point(&1,chart)),native_line: Enum.map(card.line,&CardRelationings.native_point(&1,chart)),pocket: cross.pocket},chart,%{datum: %{ordinates: q}})
  images=for sense<-[-1,0,1], uv<-[[0.0375,-0.020,0],q] do
    im=AtRestWobblingSquare.fold_image(uv,chart,sense)
    [u,v,d]=im.local.folded_point
    %{angle: im.angle_degrees,point: [u,v,d],canvas: [304+37*u+14*v,174-27*v-140*d]}
  end
  %{t: t,q: q,line: row.line_comparison,distance: norm(sub([0.0375,-0.020,0],q)),views: images}
 end
 {chart,%{walls: walls, lines: slots, sides: sides, traces: trace, faces: faces, card: Map.take(trim.(card),[:point,:trial,:reference,:offset,:residual,:line,:face,:first_missing]),alt: Map.take(trim.(alt),[:line_comparison,:trial])}}
end
unit=[[0,0,0],[1,0,0],[1,1,0],[0,1,0]]
boundary=for [x,y]<-[[0,0.5],[0,0],[1.01e-9,0.5],[0.99e-9,0.5],[-1.01e-9,0.5]] do
 h=AtRestBilateralPurchasing.bounded_cut(unit,[x,y,1],[x,y,-1])
 Map.take(h,[:inside,:parameter,:status,:uv,:point])
end
File.write!(dest,Jason.encode!(%{charts: w, boundary: boundary,cell: cage["id"],depths: depths,owner_refusal: true,region: bar.pocket,receipt: nil, seat: perch.groundward.seat, station: Enum.at(PublicSituationMachineTurnZero.Architecture.AtRestPipeFaces.points(),6), held_chart: cross.held.chart, trial_chart: bar.chart, maximum: bar.wobbling.five_stations.maximum, center: monitor.center,seal: "64983e81ab3400968c7188bbe9fe644629b33551"})<>"\n")

