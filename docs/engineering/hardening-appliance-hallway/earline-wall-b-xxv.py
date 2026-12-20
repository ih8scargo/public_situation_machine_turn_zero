"""Write an augmented native test outside the candidate. Run from the candidate root."""
from pathlib import Path
import sys

source = Path("test/gobbs_retained_fifth_test.exs").read_text()
marker = '    assert next.section == first.section'
assert source.count(marker) == 1
probe = """
    alias PublicSituationMachineTurnZero.Architecture.{AnchoredProjectioning,TerminalBearinging}
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    [earlier,later] = s.held["traversaling_purchase"]["turns"]
    ship = earlier["ship"]
    link = TerminalBearinging.between(ship,earlier,later)
    assert link && link == TerminalBearinging.read(s.held)
    assert is_nil(link.landing_receipt) and is_nil(link.mounted_terminal)
    for chart <- ~w(A B) do
      assert link.charts[chart].terminal == next.charts[chart].inherited_from
      assert link.charts[chart].return_residual < 1.0e-10
      IO.inspect({chart,link.charts[chart].terminal,link.charts[chart].return_residual})
    end
    for bad <- [Map.put(later,"ship","foreign"), Map.put(later,"preceding",0),
                put_in(later,~w(reciprocalSuccession needles from point),[0,0,0]),
                put_in(later,~w(reciprocalSuccession ribbonSection revision),"stale")] do
      refute TerminalBearinging.between(ship,earlier,bad)
    end
    for turn <- [earlier,later] do
      road = turn["reciprocalSuccession"]["road"]
      path = road["path"]
      d = Enum.chunk_every(path,2,1,:discard) |> Enum.sum_by(fn [p,q] -> V.norm(V.sub(p,q)) end)
      c = V.norm(V.sub(hd(path),List.last(path)))
      assert_in_delta d, road["developed"], 1.0e-10
      for f <- [0,0.25,0.5,0.75,1] do
        chart = AnchoredProjectioning.lettering_chart(path,f)
        delta = AnchoredProjectioning.lettering_variance(path,d,chart)
        assert_in_delta chart["presented"], c + f*(d-c), 1.0e-9
        assert V.norm(V.sub(delta["returnedA"],delta["currentA"])) < 1.0e-10
        IO.inspect({turn["index"],f,d,c,chart["presented"],chart["weight"]})
      end
    end
"""
with Path(sys.argv[1]).open("x") as output:
    output.write(source.replace(marker, probe + marker))

if len(sys.argv) > 2:
    theatre = Path("test/public_situation_machine_turn_zero/architecture/theatre_standing_test.exs").read_text()
    anchor = '    opened = run(poised, "open_pocket", after_data)'
    assert theatre.count(anchor) == 1
    control = """
    e = poised["theatre_standing"]["election"]
    assert e["from"] == 7
    assert e["preceding"] == TheatreStanding.current_turn(poised)["anchored"]["index"]
    assert e["fraction"] == 0.5
    changed = put_in(poised, ["views","A","interpolation"], 0.75)
    assert {:error, _} = CardMotor.command(changed, :ft, "open_pocket", after_data)
    IO.inspect(e)
"""
    with Path(sys.argv[2]).open("x") as output:
        output.write(theatre.replace(anchor, control+anchor))
