# Load in the isolated CR130 development harness with synthetic RE-STEP only.
path = Path.join(__DIR__, "earline-annex-xxv.exs")
marker = "    [r, other] = seat.receivers"
check = ~S'''
    alias PublicSituationMachineTurnZero.Architecture.{Computatorium,TraversalingPurchase}
    %{across: x, up: y, out: z} = Computatorium.axes()
    for choice <- seat.receivers do
      {:ok, result} = AtRestSeatBack.elect(c,sources,holding,choice.key)
      r0 = result.reference
      point = seat.from_here |> V.add(V.scale(x,r0.across)) |> V.add(V.scale(y,r0.up_by)) |> V.add(V.scale(z,r0.out_by))
      true = V.norm(V.sub(point,choice.target)) < 1.0e-9
      false = r0.mounted or r0.acquired
      nil = r0.monitor_depth
      for side <- ["A","B"] do
        chart = r0.charts[side]
        true = chart.eye["receiving"]["inside"]
        true = V.norm(V.sub(chart.inverse,point)) < 1.0e-9
      end
      medium = TraversalingPurchase.medium()
      IO.inspect({choice.key,r0.source,point,r0.charts["A"].eye_range,r0.across,r0.up_by,r0.out_by,V.norm(V.sub(point,medium["soundCup"]))},label: "elect",limit: :infinity)
      ^seat = AtRestSeatBack.read(cards.(p),sources)
    end
'''
[before_text, after_text] = String.split(File.read!(path),marker)
Code.eval_string(before_text <> marker <> "\n" <> check <> after_text)
