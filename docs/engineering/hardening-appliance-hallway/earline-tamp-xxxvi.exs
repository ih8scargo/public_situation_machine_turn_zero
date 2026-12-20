# From a matching build with mix run --no-start --no-compile
alias PublicSituationMachineTurnZero.Architecture.{ReciprocalRegistration, SituatedCamera}
alias ReciprocalRegistration, as: R
delta = fn a,b -> Enum.zip_with(a,b,&-/2) end
dot = fn a,b -> Enum.zip_with(a,b,&*/2) |> Enum.sum() end
near = fn a,b -> true = abs(a-b) < 1.0e-9 end
for {id,v} <- [{"grounded-HERE",[0,0,-1]}, {"constitutional:HERE",[0,0.5130441023431512,0.8583622481510413]}] do
  start = R.command(R.initial(),"plane",%{"plane"=>id})
  out = R.command(start,"pose",%{"pose"=>"tamp"})
  first = R.read(start)
  last = R.read(out)
  ^first = R.read(R.command(out,"pose",%{"pose"=>"square"}))
  true = first.bow == last.bow
  a = first.tamping
  b = last.tamping
  true = {a.u,a.v,a.normal} == {b.u,b.v,b.normal}
  near.(dot.(v,b.normal),0)
  near.(dot.(v,[1,0,0]),0)
  near.(dot.(v,v),1)
  for {p,q} <- Enum.zip([a.where|a.boundary],[b.where|b.boundary]) do
    Enum.zip(delta.(q,p),v) |> Enum.each(fn {x,y} -> near.(x,y) end)
  end
  for [p,q] <- Enum.chunk_every(a.boundary,2,1,:discard) do
    d=delta.(p,q)
    near.(dot.(d,d),16)
  end
  IO.inspect({id,a.where,b.where,last.bow.rise})
end
for {p,action} <- [{"square","toward"},{"tamp","away"}] do
  {:error,_} = SituatedCamera.tamping_step(%{out_is_away: true},p,action)
end
