# Run alongside earline-tail-oag-xxxvi.exs and its Python check on 308797dc.
alias PublicSituationMachineTurnZero.Workshop.CoBuilding, as: C
alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, ReciprocalRegistration, SituatedCamera}
alias ReciprocalRegistration, as: R
diff = fn p,q -> Enum.zip_with(p,q,&-/2) end
near = fn p,q -> true = Enum.all?(diff.(p,q), &(abs(&1)<1.0e-9)) end
stocks = fn s ->
  Map.new(for p <- C.model(s).parts, p.id in ["cb:wedge-A","cb:wedge-B"] do
    false = p.acquired
    false = p.closed_physical_join
    {p.id,p.vertices}
  end)
end
start = C.new()
original = stocks.(start)
{:ok, trial} = C.change(start,0,{:wedge,90})
{:error,:stale} = C.change(trial,0,{:wedge,0})
{:error,_} = C.change(trial,1,{:wedge,91})
turned = stocks.(trial)
true = original["cb:wedge-A"] == turned["cb:wedge-A"]
{:ok, back} = C.change(trial,1,{:wedge,0})
^original = stocks.(back)
true = Enum.all?(back.trace, &(&1.acquired_delta == 0))
pairs = Enum.zip(original["cb:wedge-B"],turned["cb:wedge-B"])
true = length(pairs) == length(original["cb:wedge-B"]) and length(pairs)>0
for side <- ["B","A"] do
  chart = &CardRelationings.point(&1,side)
  for {[x,y,z]=p,t} <- pairs do
    near.(chart.(t),chart.([2.92+y-0.16,0.16-(x-2.92),z]))
    [u,v,w] = CardRelationings.native_point(chart.(t),side)
    near.([2.92-(v-0.16),0.16+u-2.92,w],p)
  end
  s = R.command(R.initial(),"plane",%{"plane"=>"constitutional:HERE"})
  out = R.command(s,"pose",%{"pose"=>"tamp"})
  a = R.read(s)
  b = R.read(out)
  ^a = R.read(R.command(out,"pose",%{"pose"=>"square"}))
  axis = diff.(chart.(b.tamping.where),chart.(a.tamping.where))
  for {p,t} <- Enum.zip(a.tamping.boundary,b.tamping.boundary) do
    near.(CardRelationings.native_point(diff.(chart.(t),axis),side),p)
  end
  IO.inspect({side,length(pairs),axis})
end
{:error,_} = SituatedCamera.tamping_step(%{out_is_away: false},"square","away")
