# Same synthetic CR130 authors, exchange their assignments before a second issue.
# Extend the predecessor's exact receipt and keep its before/after assertions.
prior = File.read!(Path.join(__DIR__, "earline-seated-xxv.exs"))
anchor = "true = table.path == start.path"
[left, right] = String.split(prior, anchor)
Code.eval_string(left <> anchor <> ~S'''

    alias PublicSituationMachineTurnZero.Architecture.{AtRestWall,CardThreshold}
    alias PublicSituationMachineTurnZero.Workshop.{WedgingGeometry,ComingAboardAppliance}
    alias PublicSituationMachineTurnZero.Architecture.{AtRestOnOn,TransverseRegarding}
    case AtRestOnOn.begin(local,sources,holding,7) do
      {:error,why} -> IO.inspect({record.turn,why},label: "guard")
      {:ok,state0} ->
        [lt,rt] = state0.instrument.bar.endpoints
        base = state0.approach.bar_scan
        orig = state0.subject.receiver["corners"]
        fit = fn k ->
          TransverseRegarding.move_section(%{seam: state0.prepared_seam},%{state0.approach|bar_scan: k},orig)
        end
        limit = TransverseRegarding.limit()
        5 = limit
        seq = for i <- -5..5, h <- -5..5, do: {i,h}
        for side <- ~w(A B), order <- [seq,Enum.reverse(seq)], {i,h} <- order do
          data = %{"source"=>state0.instrument.bar.source,"token"=>state0.token,"side"=>side,
            "contacts"=>[%{"id"=>11,"point"=>lt,"delta"=>i-base},%{"id"=>22,"point"=>rt,"delta"=>h-base}]}
          {:ok,^state0,%{pair: pair}} = AtRestOnOn.preview_pair(state0,7,local,holding,data)
          true = pair.subject.pocket == state0.subject.pocket and pair.subject.turn == state0.subject.turn
          l = fit.(i)
          r = fit.(h)
          [a,_,_,d] = l.points
          [_,b,c,_] = r.points
          true = pair.corners == [a,b,c,d] and pair.prior == fit.(base).points
          for half <- [l,r], {x,y} <- Enum.zip(half.inverse,orig), do: true = norm(sub(x,y)) < 1.0e-9
          if i == base, do: true = [a,d] == Enum.take_every(pair.prior,3)
          if h == base, do: true = [b,c] == Enum.slice(pair.prior,1,2)
        end
        {:ok,returned,%{returned: true}} = AtRestOnOn.operate(state0,7,%{"token"=>state0.token,"operation"=>"return"})
        true = returned.approach == state0.prior and returned.token != state0.token and is_nil(returned.contact)
        IO.inspect({record.turn,base,state0.subject.turn,state0.prepared_seam,orig},label: "paired")
    end
    neutral = %{state | table_tilt: 0}
    rims = ResponsiveApproach.table_boundaries(neutral,room)
    true = rims.source == room.table_source
    true = norm(sub(hd(rims.upper.outer),hd(ResponsiveApproach.table_section(neutral,room).path))) < 1.0e-9
    collect = fn bounds -> Enum.map([bounds.upper,bounds.lower],&[&1.outer,&1.inner]) |> Enum.concat() end
    path = for tilt <- 0..90//15 do
      position = ResponsiveApproach.command(neutral,"tip-table",%{"delta"=>tilt})
      ^neutral = ResponsiveApproach.command(position,"tip-table",%{"delta"=> -tilt})
      collect.(ResponsiveApproach.table_boundaries(position,room))
    end
    alias PublicSituationMachineTurnZero.Architecture.{AtRestStorybooking,AnchoredProjectioning}
    ref = AtRestStorybooking.cob(local,"A")
    if record.turn == 1 do
      %{turn: 1,first_xt_lineage: lineage,reference: receiver} = ref
      cc = TheatreStanding.current_turn(local)
      purchase = cc["reciprocalSuccession"]["fifth"]["purchase"]
      IO.inspect({is_map(lineage),is_map(purchase),purchase && purchase["fifthPoint"],receiver},label: "opened")
      field = List.last(CardRelationings.source()["squares"])["boundary"] |> Enum.take(4)
      false = receiver == field
      if lineage, do: true = is_nil(lineage.fold)
      path = cc["reciprocalSuccession"]["road"]["path"]
      for pos <- -5..5 do
        d = Enum.chunk_every(path,2,1,:discard) |> Enum.map(fn [a,b] -> norm(sub(b,a)) end) |> Enum.sum()
        c = norm(sub(List.last(path),hd(path)))
        variance = AnchoredProjectioning.variance(d,c,abs(pos)/5)
        true = variance["reciprocalResidual"] < 1.0e-9
        if pos == -3, do: IO.inspect({d,c,variance["remaining"]},label: "road")
      end
    else
      nil = ref
    end
    joins = Computatorium.registration().inscriptions |> Map.new(&{&1.id,&1.points})
    public = %{ordered: Map.take(joins,~w(half-here half-across six xt-to-xt)), fifth: FurnishingSurface.fifth_projection().point, turn: record.turn, pivot: start.point, axis: start.axis, paths: path,
      seat: m["seat"], ground: g, fixed: fixed, table: structural, hinge: j,
      scissor: AtRestWall.scissoring(), ray: AtRestWall.seated(sources).outward,
      squares: AtRestWall.seated(sources).binding.squares,
      bellows: CardThreshold.source()["bellows"],
      octagon: Enum.map(WedgingGeometry.outline(), &Tuple.to_list/1),
      doors: ComingAboardAppliance.doors()}
    File.write!(System.fetch_env!("NET_EXPORT"), Jason.encode!(public) <> <<10>>, [:append])
''' <> right)
