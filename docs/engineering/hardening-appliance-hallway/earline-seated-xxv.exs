# From a8bf0714 in a disposable synthetic CR130 development harness.
course = File.read!("test/browser/cr130_fixture.exs")
[setup, rest] = String.split(course, "true = issuer.owner != approaching.owner", parts: 2)
[through_receipt,_] = String.split(rest, "# Optional inspection of this exact pair", parts: 2)
for reverse <- [false,true] do
  order = if reverse, do: "{issuer,approaching} = {approaching,issuer}", else: ""
  Code.eval_string(setup <> "\n" <> order <> "\ntrue = issuer.owner != approaching.owner\n" <> through_receipt <> ~S"""

  alias PublicSituationMachineTurnZero.Architecture.{AtRestScene,CardRelationings,ProjectioningManifold,ReciprocalOptics,ResponsiveApproach,TraversalingPurchase}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2, norm: 1, scale: 2, unit: 1, cross: 2, dot: 2]
  a_before = cards.(issuer)
  alias PublicSituationMachineTurnZero.Architecture.{SituatedCamera,Computatorium}
  scene = AtRestScene.read()
  sources = Map.new(scene.things,&{&1.id,&1})
  six = Computatorium.measures().cubical
  pointing = sources["pointingable"].registration
  IO.inspect(Map.take(pointing,[:from,:toward,:axis]),label: "native pointing")
  crossing = Enum.find(scene.things,&(&1.id == "projectioning-crossing"))
  m = TraversalingPurchase.medium()
  g = m["groundward"]
  s = m["eye"]
  k = m["sacral"]
  monitor = ProjectioningManifold.reliable()["monitor"]
  [l,r,_,_] = face = monitor["corners"]
  w = scale(add(l,r),0.5)
  d = sub(w,s)
  n = List.last(monitor["basis"])
  true = norm(sub(w,[3,2.4,-1])) < 1.0e-9
  true = abs(norm(d)-:math.sqrt(4+0.77*0.77)) < 1.0e-9
  for {start,delta,t} <- [{s,d,1},{w,scale(d,-1),0},{s,scale(d,-1),-1}] do
    hit = ProjectioningManifold.incidence(face,start,delta)
    false = hit.inside
    true = abs(hit.parameter-t)<1.0e-9 and norm(sub(hit.point,w))<1.0e-9
    IO.inspect({hit.uv,t,dot(delta,n),:math.atan2(dot(delta,n),norm(cross(delta,n)))*180/:math.pi()},label: "directed")
  end
  nil = ProjectioningManifold.incidence(face,s,[1,0,1.0e-11])
  IO.inspect({norm(d),norm(sub(l,k)),norm(sub(r,k)),norm(cross(sub(l,k),sub(r,k)))/2},label: "extent limbs area")
  1 = receipt.issuing.turn
  0 = receipt.receiving.turn
  nil = receipt.receiving.acquired_tail
  alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface
  structural = Computatorium.registration().optics.structural_table
  fixed = ResponsiveApproach.source()["table"]["point"]
  true = abs(norm(sub(fixed,structural))-0.02)<1.0e-9
  [j1,j2] = seam = FurnishingSurface.geometry(0).seam
  j = scale(add(j1,j2),0.5)
  for step <- [-1,1] do
    wall = FurnishingSurface.geometry(step)
    ^seam = wall.seam
    true = wall.pivot_lower != FurnishingSurface.geometry(0).pivot_lower
  end
  ^seam = FurnishingSurface.geometry(0).seam
  for {record,local} <- [{receipt.issuing,a_before},{receipt.receiving,b_before}] do
    tamp = SituatedCamera.tamping_reference(local,sources,holding)
    {:ok,"tamp"} = SituatedCamera.tamping_step(tamp,"square","away")
    {:ok,"square"} = SituatedCamera.tamping_step(tamp,"tamp","toward")
    pose = ResponsiveApproach.restore(get_in(local,["native","A"]))
    table = ReciprocalOptics.local(local,pose)
    state = %{pose | locality: table.door}
    room = ResponsiveApproach.rooming_section(state)
    start = ResponsiveApproach.table_section(state,room)
    true = table.path == start.path
    step = if state.table_tilt > 45, do: -15, else: 15
    moved = ResponsiveApproach.command(state,"tip-table",%{"delta"=>step})
    tipped = ResponsiveApproach.table_section(moved,room)
    true = start.point == tipped.point and start.path != tipped.path
    ^state = ResponsiveApproach.command(moved,"tip-table",%{"delta"=> -step})
    ^start = ResponsiveApproach.table_section(state,room)
    true = record.seams.table_pivot == CardRelationings.point(start.point,record.chart)
    f = start.point
    rotate = fn point,angle -> add(f,RoomRibbon.rotate(sub(point,f),start.axis,angle*:math.pi()/180)) end
    for {p,q} <- Enum.zip(start.path,tipped.path), do: true = norm(sub(rotate.(p,step),q)) < 1.0e-9
    for side <- ~w(A B) do
      course = ProjectioningManifold.crossing_regard(crossing,side)
      nil = course.installed_crossing
      nil = course.common_square_binding
      4 = length(course.native_squares)
      true = hd(course.circuit)==List.last(course.circuit)
      boundaries = for sq <- CardRelationings.source()["squares"], key <- ~w(sourceBoundary boundary), sq[key], do: Enum.take(sq[key],4)
      5 = length(boundaries)
      sq = SituatedCamera.tamping_comparison(tamp,"square",side)
      away = SituatedCamera.tamping_comparison(tamp,"tamp",side)
      true = sq.center != away.center
      true = sq == SituatedCamera.tamping_comparison(tamp,"square",side)
      # Independent reference turns. Never couple the Wall seam to the Table pivot.
      points = [structural,fixed,j,m["zero"],pointing.from,pointing.toward, sq.native_center,away.native_center,g,m["seat"],s,k,w,l,r,monitor["center"],m["projectioning"],f] ++ Enum.concat(boundaries)
      course_points = [s,w,j,f,g,k,l,r,w,s]
      for [from,to] <- Enum.chunk_every(course_points,2,1,:discard) do
        vector = sub(CardRelationings.point(to,side),CardRelationings.point(from,side))
        true = norm(vector) <= six
        back = sub(CardRelationings.point(to,side),vector)
        true = norm(sub(CardRelationings.native_point(back,side),from))<1.0e-9
      end
      residual = for pt <- points do
        tipped_pt = rotate.(pt,step)
        signed = CardRelationings.point(tipped_pt,side)
        inv = rotate.(CardRelationings.native_point(signed,side),-step)
        norm(sub(sub(inv,g),sub(pt,g)))
      end
      true = Enum.max(residual)<1.0e-9
      # Re-aim a finite SIX from each joint and invert the same address.
      for target <- points, target != s do
        offset = sub(target,s)
        u = norm(offset)/six
        rod = scale(unit(offset),six)
        true = norm(sub(add(s,scale(rod,u)),target)) < 1.0e-9
        true = norm(sub(sub(target,scale(rod,u)),s)) < 1.0e-9
        signed = CardRelationings.point(target,side)
        origin = CardRelationings.point(s,side)
        true = abs(norm(sub(signed,origin))-six*u)<1.0e-9
        if u>1, do: IO.inspect({target,u},label: "beyond SIX")
      end
      IO.inspect({record.turn,side,f,step,Enum.max(residual)},label: "local return")
    end
    ^a_before = cards.(issuer)
    ^b_before = cards.(approaching)
  end
  IO.puts("both snapshots retained")
  """)
end
