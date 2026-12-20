alias PublicSituationMachineTurnZero.Architecture.{HelicalNext, FurnishingSurface, ProjectioningManifold, CardRelationings, UpstandingRegarding}
h = HelicalNext.reference()
p = FurnishingSurface.geometry(2)
r = ProjectioningManifold.reliable()
q = hd(h.stations).point
placed = Enum.map(h.roundabout.spatial, & &1.a)
s = h.eye
faces = %{ground: Enum.take(h.groundward["boundary"],4), lower: p.pivot_lower, mate: p.pivot_upper, raised: r["here"]["corners"]}
runs = for side <- ["A","B"], into: %{} do
  chart = &CardRelationings.point(&1,side)
  cuts = for {key,face} <- faces, into: %{} do
    pair = for {a,b} <- [{s,q},{q,s}] do
      ProjectioningManifold.incidence(Enum.map(face,chart),chart.(a),Enum.zip_with(chart.(b),chart.(a),&Kernel.-/2))
    end
    [f,i] = pair
    true = abs(f.parameter+i.parameter-1) < 1.0e-9
    {key,pair}
  end
  {side,%{eye: chart.(s), tail: chart.(q), cuts: cuts}}
end
alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, AtRestWall, AtRestTableGauge, TransverseRegarding}
src = Map.new(AtRestScene.read().things, &{&1.id, &1})
ex = AtRestWall.seated(src).excursion
nil = ex.installed
wall = FurnishingSurface.geometry(0)
[a,b,c,d] = wall.lower
limit = TransverseRegarding.limit()
poses = for i <- -limit..limit do
  t = TransverseRegarding.move_section(wall,%{bar_scan: i},[a,b,c,d])
  Map.take(t,[:grip,:fold,:points,:inverse])
end
controls = for i <- [96,0] do
  dest = Enum.at(placed,i)
  for face <- [faces.lower,faces.ground] do
    ProjectioningManifold.incidence(face,s,Enum.zip_with(dest,s,&Kernel.-/2))
  end
end
IO.puts(Jason.encode!(%{runs: runs, placed: placed, stations: Enum.map(h.stations,& &1.point), faces: faces, there: UpstandingRegarding.prepared() |> Map.take(["translation","originatingThere","preparedThere"]), controls: controls, poses: poses, preview: ex.wall, lower: wall.lower, seam: wall.seam, bar: wall.bar, gauge: AtRestTableGauge.gauge()}))
