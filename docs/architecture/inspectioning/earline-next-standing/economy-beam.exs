alias PublicSituationMachineTurnZero.Architecture.{AtRestConjoint, CardMotor, EncompassingCards, OperativeAtRest}
build = "60d3d13a1cc4c29c2e8e7605cb8a57dcff49e706"
stock = OperativeAtRest.prepare(build)
cards = CardMotor.initial()
context = %{revision: build, geometry_revision: stock.scene.geometry_revision, scope: "test-scope",
            owner_scope: "test-owner", turn: 0, draft_digest: nil}
params = %{"revision" => build,"geometry_revision" => context.geometry_revision,
  "scope" => context.scope,"owner_scope" => context.owner_scope,"turn" => 0,"draft_digest" => nil,
  "ordinal" => 0,"chart" => "A","source" => CardMotor.face(0,"A")["id"],"mode" => "thing","elected" => true}
read_card = fn -> {:ok, res} = EncompassingCards.read(params,context,stock.sources); res end
groundward = %{folder: nil,file: nil,acquired_file: nil,comparison: nil,provenance: nil,
  standing: "Recover the authorized Groundward Holding."}
basis=stock.invariant_basis.helical
read_ninth=fn chart -> AtRestConjoint.read(cards,stock.sources,chart,groundward,basis,context) end
card=read_card.()
a=read_ninth.("A")
b=read_ninth.("B")
for {key,v,error} <- [
  {"revision","older",:stale_revision},{"geometry_revision","older",:stale_geometry_revision},
  {"scope","other",:foreign_receiver},{"owner_scope","other",:foreign_owner},
  {"turn",1,:stale_turn},{"draft_digest","older",:stale_draft},{"elected",false,:missing_election},
  {"source","other",:wrong_source}
] do
  {:error,^error}=EncompassingCards.read(Map.put(params,key,v),context,stock.sources)
end
pct = fn values,p -> values |> Enum.sort() |> Enum.at(ceil(length(values)*p)-1) end
measure=fn n,fun ->
  for _ <- 1..6, do: fun.()
  samples=for _ <- 1..n do
    {:reductions,before}=Process.info(self(),:reductions)
    {:memory,initial}=Process.info(self(),:memory)
    {us,result}=:timer.tc(fun)
    {:reductions,after_r}=Process.info(self(),:reductions)
    {:memory,after_m}=Process.info(self(),:memory)
    {:erlang.phash2(result),us,after_r-before,after_m-initial}
  end
  %{
    n: n,
    microseconds: for({name,q} <- [p50: 0.50,p95: 0.95], into: %{},do: {name,pct.(Enum.map(samples,&elem(&1,1)),q)}),
    reductions: for({name,q} <- [p50: 0.50,p95: 0.95], into: %{},do: {name,pct.(Enum.map(samples,&elem(&1,2)),q)}),
    process_memory_delta_bytes: for({name,q} <- [p50: 0.50,p95: 0.95], into: %{},do: {name,pct.(Enum.map(samples,&elem(&1,3)),q)})
  }
end
result=%{build: build, fixture: "compiled stock, anonymous immutable TURN zero, no DB or renderer",
 adverse_card_guards_passed: 8, sample_results: %{
   card_validation_incidental_derivation: measure.(180,read_card),
   card_encoding: measure.(180,fn -> Jason.encode!(card) end),
   ninth_a_derivation: measure.(48,fn -> read_ninth.("A") end),
   ninth_b_derivation: measure.(48,fn -> read_ninth.("B") end),
   ninth_a_encoding: measure.(120,fn -> Jason.encode!(a) end),
   ninth_b_encoding: measure.(120,fn -> Jason.encode!(b) end)
 }}
IO.puts(Jason.encode!(result,pretty: true))
