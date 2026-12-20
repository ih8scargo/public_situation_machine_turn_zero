# Run from the detached native root with MIX_ENV=test mix run -r test/test_helper.exs
fixture = File.read!("test/gobbs_retained_fifth_test.exs")
marker = "    assert state.prepared_seam == Computatorium.reference().seam"
[_,_] = String.split(fixture,marker)
extra = ~S"""
    alias PublicSituationMachineTurnZero.Architecture.{ResoundingReadiness,TraversalingPurchase,ResoundingReceiver,CardThreshold}
    medium = TraversalingPurchase.medium()
    IO.inspect(Map.take(medium,~w(zero groundward seat sacral soundCup)),label: "datums")
    prepared = ResoundingReadiness.cupping(s.held,2)
    assert prepared.prepared.cup == CardThreshold.source()["tongue"]["cup"]["center"]
    assert prepared.qualified_resounding == nil
    assert ResoundingReadiness.cupping(s.held,1).retained == []
    IO.inspect(prepared.retained,label: "retained",limit: 10)
    receiver = ResoundingReceiver.read(nil,nil,nil)
    assert receiver.original_cup == prepared.prepared.cup
    assert is_nil(receiver.mounting) and is_nil(receiver.gauge)
    for changed <- [put_in(state,[:subject,:receiver,"corners"],Enum.reverse(state.subject.receiver["corners"])),
                    put_in(state,[:subject,:file,"revision"],"stale"),
                    put_in(state,[:subject,:turn],0),
                    %{state|regarding_side: "B"}] do
      assert {:error,_} = AtRestOnOn.preview_pair(changed,7,s.draft,@holding,data)
    end
    assert {:ok,^state,original} = preview.(%{})
    for patch <- [%{"cup"=>[99,99,99]},%{"receiver"=>"foreign"}] do
      assert {:ok,^state,^original} = preview.(patch)
    end
    reversed = %{state|prepared_seam: Enum.reverse(state.prepared_seam)}
    moving = %{data|"contacts"=>contacts.(1,-1)}
    assert {:ok,^state,%{pair: good}} = preview.(moving)
    assert {:ok,^reversed,%{pair: flipped}} = AtRestOnOn.preview_pair(reversed,7,s.draft,@holding,moving)
    refute good.corners == flipped.corners
    assert {:ok,^state,%{pair: ^good}} = preview.(Map.put(moving,"prepared_seam",reversed.prepared_seam))
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    [o,x,opposite,y] = state.subject.receiver["corners"]
    u = V.sub(x,o)
    v = V.sub(y,o)
    assert V.norm(V.sub(V.add(x,v),opposite)) < 1.0e-10
    normal = V.unit(V.cross(u,v))
    for key <- ~w(zero groundward seat sacral soundCup) do
      offset = V.sub(medium[key],o)
      d = V.dot(offset,normal)
      assert abs(d) > 1.0e-9
      IO.inspect({key,d,V.dot(offset,u)/V.dot(u,u),V.dot(offset,v)/V.dot(v,v)})
    end
    IO.inspect({V.norm(u),V.norm(v),V.norm(V.sub(opposite,o))},label: "face measures")
    assert {:ok,fresh} = AtRestOnOn.begin(s.draft,sources,@holding,7)
    assert fresh.token != state.token and fresh.prepared_seam == state.prepared_seam
    assert {:error,_} = AtRestOnOn.preview_pair(fresh,7,s.draft,@holding,moving)
    assert {:ok,^fresh,%{pair: again}} = AtRestOnOn.preview_pair(fresh,7,s.draft,@holding,%{moving|"token"=>fresh.token})
    assert again.corners == good.corners
    assert Enum.map(prepared.retained,& &1.turn) == [1,2]
    assert Enum.map(prepared.retained,& &1.opened_at) == [1,1]
    assert length(Enum.uniq(Enum.map(prepared.retained,& &1.sail_cloth))) == 1
    assert medium["zero"] != medium["groundward"]
    assert medium["groundward"] != medium["seat"]
    assert receiver.seventh.historical_seam_fraction > 1
    assert state.instrument.piton.mount == nil
    IO.inspect({state.prepared_seam,state.subject.receiver["corners"]},label: "signed subject")
"""
Code.compile_string(String.replace(fixture,marker,extra <> "\n" <> marker))

# Separate synthetic identity checks of the local readback, with no acquired cards.
alias PublicSituationMachineTurnZero.Architecture.AtRestSeamAccounts
id = %{pocket: "P", address: [0,0], draft_revision: "r", preceding: 1}
r = %{chart: "A", identity: id, phase: "prepared"}
read = fn chart, turn, step, receiver ->
  AtRestSeamAccounts.local_roots(chart,turn,step,receiver).optics.local_plane
end
step = %{prepared: id}
"current prepared plane" = read.("A",1,step,r)
nil = read.("B",1,step,%{r|chart: "B"})
nil = read.("A",2,step,r)
for bad <- [%{id|pocket: "X"},%{id|address: [1,0]},%{id|draft_revision: "old"}] do
  nil = read.("A",1,step,%{r|identity: bad})
end
held = Map.merge(id,%{turn: 2,material: "M"})
for chart <- ~w(A B) do
  next = %{chart: chart, identity: held, phase: "acquired"}
  prior = %{acquired: held}
  "retained local receipt plane" = read.(chart,2,prior,next)
  nil = read.(chart,2,prior,%{next|phase: "prepared"})
  nil = read.(chart,2,prior,put_in(next,[:identity,:material],"foreign"))
end
IO.puts("Local phase and receiver controls passed")
