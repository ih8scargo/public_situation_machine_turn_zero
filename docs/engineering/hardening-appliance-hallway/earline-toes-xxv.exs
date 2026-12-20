# Run via mix run -r test/test_helper.exs on the pinned native root.
fixture = File.read!("test/gobbs_retained_fifth_test.exs") |> String.trim_trailing()

extra = ~S"""
  test "Toe boundaries and current signed subject", s do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestOnOn, InscriptionResolution, RibbonSection}
    alias PublicSituationMachineTurnZero.Workshop.JanusiteInheritance
    assert_raise FunctionClauseError, fn -> JanusiteInheritance.model(%{text: "THEPUBLICSITUATIONMACHINE", hypothetical?: false}) end
    h = JanusiteInheritance.model(%{text: String.duplicate("A",24), hypothetical?: false})
    assert h.inheritance.two_cursor == h.inheritance.returning_string.endpoint
    assert h.inheritance.next_material_points == []
    refute h.inheritance.cursor_furnishes_length
    assert h.inheritance.next_xt_origin == nil
    assert h.inheritance.actual_landing == nil
    assert h.inheritance.yt_toward_yt.material_points == []
    cancelled = regard(s.pivot, %{"action"=>"return"})
    assert current(cancelled) == current(s.first)
    assert receipt(cancelled)["pinning"] == receipt(s.first)["pinning"]
    assert cancelled["traversaling_purchase"]["turns"] == s.first["traversaling_purchase"]["turns"]
    assert current(s.held)["index"] == current(cancelled)["index"] + 1
    proposal = FurnishingSurface.ordinary_proposal(s.draft)
    road = FurnishingSurface.road_registration(proposal)
    letters = InscriptionResolution.transport(road["path"], road["developed"], 2, road["projection"])
    assert length(letters) == 25
    assert RibbonSection.identity(road)["sourceInterval"] == hd(letters)["interval"]
    cages = InscriptionResolution.cages(letters,road["fromFrame"]["basis"])
    assert length(cages) == 25
    distance = fn a,b -> Enum.zip_with(a,b,fn x,y -> (x-y)*(x-y) end) |> Enum.sum() |> :math.sqrt() end
    gaps = for [a,b] <- Enum.chunk_every(cages,2,1,:discard), do: distance.(a["native"]["trailingToe"],b["native"]["leadingToe"])
    assert Enum.count(gaps, & (&1 > 1.0e-10)) == 7
    IO.inspect(Enum.with_index(gaps,1) |> Enum.filter(fn {g,_} -> g>1.0e-10 end))
    IO.inspect({:native_gaps,Enum.min_max(gaps),Enum.count(gaps, & (&1 > 1.0e-10)),hd(gaps)})
    IO.inspect({:first_toe_to_boundary,distance.(hd(cages)["native"]["trailingToe"],List.last(hd(letters)["samples"])["point"])})
    assert length(h.letters) == 24
    for [a,b] <- Enum.chunk_every(letters,2,1,:discard) do
      assert List.last(a["interval"]) == hd(b["interval"])
      assert_in_delta List.last(a["samples"])["address"], hd(b["samples"])["address"], 1.0e-12
      assert List.last(a["samples"])["point"] == hd(b["samples"])["point"] or
        Enum.zip(List.last(a["samples"])["point"],hd(b["samples"])["point"]) |> Enum.all?(fn {x,y} -> abs(x-y)<1.0e-10 end)
    end
    for [u,v] <- Enum.chunk_every(h.letters,2,1,:discard) do
      [_, trailing] = u.toes
      [leading, _] = v.toes
      assert_in_delta leading.address - trailing.address, 1/60, 1.0e-12
      refute leading.point == trailing.point
    end
    sources = Map.new(PublicSituationMachineTurnZero.Architecture.AtRestScene.read().things, &{&1.id, &1})
    {:ok, state} = AtRestOnOn.begin(s.draft, sources, @holding, 7)
    subject = state.subject
    assert subject.source == RibbonSection.identity(road)
    assert subject.section == hd(RibbonSection.section(road)["native"]["faces"])
    assert subject.turn == 1
    assert subject.tail["direction"]
    assert subject.file["revision"] == "file-rev"
    IO.inspect({subject.source,subject.turn,subject.tail["direction"]})
    [l,r] = state.instrument.bar.endpoints
    data = %{"source"=>state.instrument.bar.source,"token"=>state.token,"side"=>"A",
      "contacts"=>[%{"id"=>11,"point"=>l,"delta"=>1},%{"id"=>22,"point"=>r,"delta"=> -1}]}
    assert {:ok,^state,_} = AtRestOnOn.preview_pair(state,7,s.draft,@holding,data)
    for altered <- [put_in(state,[:subject,:file,"revision"],"foreign"),
      put_in(state,[:subject,:source,"roadRegistration"],"other"),
      put_in(state,[:subject,:turn],0),put_in(state,[:subject,:section],nil)] do
      assert {:error,_} = AtRestOnOn.preview_pair(altered,7,s.draft,@holding,data)
    end
    assert :ok == AtRestOnOn.check_subject(s.draft,@holding,subject)
    for key <- [:source,:revision,:turn,:receiver,:tail,:file,:section,:address] do
      assert {:error,_} = AtRestOnOn.check_subject(s.draft,@holding,Map.replace!(subject,key,nil))
    end
    assert {:error,_} = AtRestOnOn.check_subject(s.draft,"foreign",subject)
    assert FurnishingSurface.ordinary_proposal(s.draft) == proposal
  end
"""

Code.compile_string(String.replace_suffix(fixture, "end", extra <> "\nend"))
