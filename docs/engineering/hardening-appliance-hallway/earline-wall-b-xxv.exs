# MIX_ENV=test mix run --no-start from the detached candidate.
alias PublicSituationMachineTurnZero.Architecture.{AnchoredProjectioning, CardMotor, CardRelationings, VolumetricStanding}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
wall = CardMotor.source()["wall"]
[p,q] = path = wall["path"]
true = abs(V.norm(V.sub(q,p))-4*:math.sqrt(2)) < 1.0e-12
nil = wall["alignment"]
[_,nil,nil] = Enum.map(wall["legs"], & &1["knownExtent"])
stock = VolumetricStanding.registration()
land = stock["landinging"]
axial = stock["axial"]
true = axial["referenceRayThroughBore"]
false = axial["exteriorControl"]
false = axial["reverseControl"]
nil = axial["commonMount"]
nil = land["mountedGroundwardBinding"]
IO.inspect({land["base"],land["post"],axial["stock"],land["postOffset"],land["axisB"]})
for pt <- path ++ land["post"] ++ axial["stock"] do
  [x,y,z] = pt
  b = CardRelationings.point(pt,"B")
  true = V.norm(V.sub(b,[x+3,z+5.02,0.4-y])) < 1.0e-12
  true = V.norm(V.sub(CardRelationings.native_point(b,"B"),pt)) < 1.0e-12
end
for i <- 0..9 do
  {:ok,s} = CardMotor.command(CardMotor.initial(), :ft,"card",%{"ordinal"=>i})
  [a,b] = for side <- ["A","B"] do
    view = CardMotor.view(s,side)
    paths = for {"wall",points} <- CardMotor.geometry(view), do: points
    true = paths == if(i==6, do: [[path]], else: [])
    view
  end
  true = a.card["returnTo"] == b.card["id"] and b.card["returnTo"] == a.card["id"]
  true = a.from.seat == b.from.seat and a.from.purchase == b.from.purchase
  true = a.from.eye != b.from.eye
  if i == 6 do
    IO.inspect({a.from,b.from})
    pa = CardMotor.project(path,"A",a)
    pb = CardMotor.project(path,"B",b)
    true = pa != pb
    {:ok,moved} = CardMotor.command(s,:ft,"regard",%{"delta"=>15})
    true = CardMotor.project(path,"A",CardMotor.view(moved,"A")) != pa
    true = CardMotor.project(path,"B",CardMotor.view(moved,"B")) == pb
    {:ok,back} = CardMotor.command(moved,:ft,"regard",%{"delta"=>-15})
    true = CardMotor.project(path,"A",CardMotor.view(back,"A")) == pa
    IO.inspect({pa,pb})
  end
end
for v <- [-10,-0.125,0,0.125] do
  r = AnchoredProjectioning.calibrationing([0,v,0])
  true = r["success"]
  true = r["credited"] == min(max(-v,0),r["target"]-r["medium"])
  IO.inspect({v,r["medium"],r["target"],r["credited"],r["available"],r["overrun"]})
end
world = PublicSituationMachineTurnZero.Architecture.Computatorium.native_world()
[[3,0,-2],foot,[3,1,-3]] = world["fixed"]["zero_one"]
true = foot == hd(land["post"]) and foot == hd(axial["stock"])
true = abs(land["postOffset"] - :math.sqrt(2.5)) < 1.0e-12
for v <- world["fixed"]["wall"]["points"], do: true = v |> List.last() == -3.06
medium = PublicSituationMachineTurnZero.Architecture.TraversalingPurchase.medium()
%{"left" => left, "right" => right} = medium["hips"]
for p <- [left,right,medium["sacral"],medium["seat"],medium["eye"],medium["projectioning"]] do
  [x,y,z] = p
  b = CardRelationings.point(p,"B")
  true = V.norm(V.sub(b,[x+3,z+5.02,0.4-y])) < 1.0e-12
end
IO.inspect(Map.take(medium,~w(hips sacral seat eye projectioning)))
alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface
neutral = FurnishingSurface.geometry(0)
for i <- [-1,1,0] do
  frame = FurnishingSurface.geometry(i)
  true = frame.body == neutral.body and frame.camera == neutral.camera
  true = frame.seam == neutral.seam and frame.axis == [1,0,0]
  [_,y,z] = frame.seam_center
  angle = frame.pivot * :math.pi()/180
  for {original,actual} <- Enum.zip(neutral.upper ++ neutral.lower,frame.pivot_upper ++ frame.pivot_lower) do
    [x,h,k] = original
    expected = [x,y + (h-y)*:math.cos(angle) - (k-z)*:math.sin(angle),
                z + (h-y)*:math.sin(angle) + (k-z)*:math.cos(angle)]
    true = V.norm(V.sub(expected,actual)) < 1.0e-10
    b = CardRelationings.point(actual,"B")
    true = V.norm(V.sub(CardRelationings.native_point(b,"B"),actual)) < 1.0e-10
  end
  IO.inspect({i,frame.pivot,frame.seam_center,hd(frame.pivot_lower)})
end
