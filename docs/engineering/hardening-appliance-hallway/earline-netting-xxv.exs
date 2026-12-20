# Same synthetic CR130 authors, exchange their assignments before a second issue.
# Extend the predecessor's exact receipt and keep its before/after assertions.
prior = File.read!(Path.join(__DIR__, "earline-seated-xxv.exs"))
anchor = "true = table.path == start.path"
[left, right] = String.split(prior, anchor)
Code.eval_string(left <> anchor <> ~S'''

    alias PublicSituationMachineTurnZero.Architecture.{AtRestWall,CardThreshold}
    alias PublicSituationMachineTurnZero.Workshop.{WedgingGeometry,ComingAboardAppliance}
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
    public = %{turn: record.turn, pivot: start.point, axis: start.axis, paths: path,
      seat: m["seat"], ground: g, fixed: fixed, table: structural, hinge: j,
      scissor: AtRestWall.scissoring(), ray: AtRestWall.seated(sources).outward,
      squares: AtRestWall.seated(sources).binding.squares,
      bellows: CardThreshold.source()["bellows"],
      octagon: Enum.map(WedgingGeometry.outline(), &Tuple.to_list/1),
      doors: ComingAboardAppliance.doors()}
    File.write!(System.fetch_env!("NET_EXPORT"), Jason.encode!(public) <> <<10>>, [:append])
''' <> right)
