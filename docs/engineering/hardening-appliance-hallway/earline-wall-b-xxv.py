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

# For each successor, compare deterministic complete Stringing terms in separate
# VMs. Count calls only in the serial test process, with the source already loaded.
if len(sys.argv) > 3:
    point = '    assert next.section == first.section'
    comparison = """
    alias PublicSituationMachineTurnZero.Architecture.RibbonSection
    mfa = {RibbonSection, :section, 1}
    stale = put_in(s.held, ["traversaling_purchase","turns",Access.at(-1),
                           "reciprocalSuccession","ribbonSection","revision"], "stale")
    for {label, cards, holding} <- [
      {"draft",s.draft,@holding}, {"pivot",s.pivot,@holding},
      {"held",s.held,@holding}, {"foreign",s.held,"foreign"}, {"stale",stale,@holding}
    ] do
      1 = :erlang.trace_pattern(mfa, true, [:call_count])
      result = AtRestStringing.read(cards,sources,holding)
      {:call_count, count} = :erlang.trace_info(mfa,:call_count)
      :erlang.trace_pattern(mfa,false,[:call_count])
      if label in ["foreign","stale"], do: assert(is_nil(result.returned_section))
      digest = :crypto.hash(:sha256,:erlang.term_to_binary(result, [:deterministic]))
      IO.puts("WITNESS #{label} #{count} #{Base.encode16(digest)}")
    end
"""
    with Path(sys.argv[3]).open("x") as output:
        output.write(source.replace(point, comparison+point))

# Optional isolated seam-only arm. The production module remains loaded unchanged.
if len(sys.argv) > 4:
    original = Path("lib/public_situation_machine_turn_zero/architecture/at_rest_on_on.ex").read_text()
    rename = "PublicSituationMachineTurnZero.Architecture.AtRestOnOn"
    assert original.count(rename) == 1
    prefix, body = original.split("  def preview_pair(", 1)
    assert body.count("      reference = Computatorium.reference()\n") == 1
    altered = prefix.replace(rename, "EarlineSeamOnly") + "  def preview_pair(" + body.replace(
        "      reference = Computatorium.reference()\n",
        "      reference = %{seam: Process.get(:earline_test_seam)}\n")
    sample = source.replace("AtRestOnOn.preview_pair(", "compare_preview(")
    helper = """
  defp compare_preview(state, revision, cards, holding, data) do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestOnOn,Computatorium}
    unless Process.get(:earline_test_seam), do: Process.put(:earline_test_seam, Computatorium.reference().seam)
    actual = AtRestOnOn.preview_pair(state, revision, cards, holding, data)
    trial = EarlineSeamOnly.preview_pair(state, revision, cards, holding, data)
    assert actual === trial
    IO.puts(if elem(actual,0) == :ok, do: "MATCH ok", else: "MATCH refused")
    actual
  end
"""
    at = sample.rindex("\nend")
    with Path(sys.argv[4]).open("x") as output:
        output.write(altered + "\n" + sample[:at] + helper + sample[at:])
