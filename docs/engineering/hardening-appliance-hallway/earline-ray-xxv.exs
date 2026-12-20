# Run via mix test on the pinned native tree. Reuse the original elected-card controls.
Code.require_file("earline-reciprocal-bearing-xxv.exs",__DIR__)
defmodule RayXXV do
  use ExUnit.Case
  alias PublicSituationMachineTurnZero.Architecture.{AtRestClosure,AtRestScene,AtRestWall,CardThreshold,ResponsiveApproach,Computatorium}
  test "distinct closure directions require the elected relation and footing" do
    state = %{arrangement: "within",selected: "first",facet_direction: nil,body_regard: false}
    for d <- ~w(toward135 toward45) do
      command = %{"action"=>"facet","value"=>d}
      assert {:ok,%{facet_direction: ^d}} = AtRestClosure.operate(state,command)
      assert {:error,_} = AtRestClosure.operate(%{state|selected: nil},command)
      assert {:error,_} = AtRestClosure.operate(%{state|arrangement: nil},command)
    end
    for d <- ~w(next third toward90) do
      assert {:error,_} = AtRestClosure.operate(state,%{"action"=>"facet","value"=>d})
    end
  end
  test "export only registered public geometry" do
    sources=Map.new(AtRestScene.read().things,&{&1.id,&1})
    wall=AtRestWall.read(sources,%{charts: %{"A"=>%{pivot: 0, monitor: "monitorPlane"}}},ResponsiveApproach.initial())
    faces=Map.new(wall.faces,fn {k,face}->{k,face} end)
    assert wall.fixed.eye.hit.inside
    refute wall.fixed.light.hit.inside
    public=%{faces: Map.put(faces,:crossing,wall.crossing.corners), rays: wall.rays, fixed: wall.fixed,
      poses: wall.poses,axes: wall.axes,table: wall.table,reciprocal: wall.reciprocal,
      six: Computatorium.native_world()["six"],eight: Computatorium.native_world()["eight"],
      cob: sources["cob"].origin,slate: CardThreshold.source()["slate"]}
    File.write!(System.fetch_env!("RAY_GEOMETRY"),Jason.encode!(public))
  end
end

# Extend the unchanged synthetic fixture in memory, retaining its original cases.
fixture = File.read!("test/gobbs_retained_fifth_test.exs")
marker = "    assert state.prepared_seam == Computatorium.reference().seam"
[before_text,after_text] = String.split(fixture,marker)
Code.compile_string(before_text <> marker <> ~S'''

    alias PublicSituationMachineTurnZero.Architecture.AtRestStorybooking
    for side <- ~w(A B) do
      assert is_nil(AtRestStorybooking.cob(CardMotor.initial(),side))
      for {cards,n} <- [{s.first,1},{s.held,2}] do
        cob = AtRestStorybooking.cob(cards,side)
        assert cob.turn == n
        assert cob.inverse < 1.0e-9
        assert cob.mounting == nil and cob.release == nil
        altered = update_in(cards,["traversaling_purchase","turns",Access.at(-1),"reciprocalSuccession","stringingCustody","chaining","terminal"],fn _ -> [99,99,99] end)
        assert is_nil(AtRestStorybooking.cob(altered,side))
        IO.inspect({side,n,cob.phase,cob.rise,cob.tail},label: "acquired reference")
      end
      {:ok, ^state, %{pair: trial}} = preview.(%{"side"=>side,"contacts"=>contacts.(1,-1)})
      assert trial.common == 0 and trial.differential == -1
      {:ok, reset, %{returned: true}} = AtRestOnOn.operate(state,7,%{"token"=>state.token,"operation"=>"return"})
      assert reset.approach == state.prior and is_nil(reset.contact) and reset.token != state.token
      assert {:error,_} = AtRestOnOn.preview_pair(reset,7,s.draft,@holding,data)
      assert {:error,_} = AtRestOnOn.preview_pair(%{state|regarding_side: side},7,s.draft,@holding,Map.put(data,"side",if(side=="A",do: "B",else: "A")))
    end
''' <> after_text)
