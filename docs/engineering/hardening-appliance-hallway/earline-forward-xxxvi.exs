# mix run --no-start --no-compile from fbdb7ad8
alias PublicSituationMachineTurnZero.Architecture.{Computatorium, TheatreStanding,
  AtRestTableGauge, CardRelationings, ResoundingReadiness}
delta = fn a,b -> Enum.zip_with(a,b,&Kernel.-/2) end
gauge = Jason.decode!(File.read!(AtRestTableGauge.toy_station().source))["returnSection"]
original = TheatreStanding.bar_reference()
current = Computatorium.reference().bar
nil = ResoundingReadiness.bar([3,1.1,-1]).mounting
for {p,q} <- Enum.zip(current,original) do
  [dx,dy,dz] = delta.(p,q)
  true = dx == 0 and dz == 0
  true = abs(dy + 1.3) < 1.0e-9
end
for pair <- [original,current,[gauge["fromThere"],gauge["towardTwo"]]],
    side <- ["A","B"] do
  [a,b] = Enum.map(pair, &CardRelationings.point(&1, side))
  for {p,q} <- Enum.zip(pair,[a,b]) do
    true = Enum.all?(delta.(p, CardRelationings.native_point(q,side)), &(abs(&1)<1.0e-9))
  end
  IO.inspect({side,a,b,delta.(b,a),delta.(a,b)})
end
IO.inspect(Computatorium.table_support_marks())
IO.inspect(AtRestTableGauge.table().finished_table)
