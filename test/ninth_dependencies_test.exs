defmodule NinthDependenciesTest do
  use ExUnit.Case, async: true
  alias PublicSituationMachineTurnZero.Architecture.NinthDependencies, as: Inquiry

  test "the elected actor, recipient, source, revision and exact proposal must still agree" do
    binding = {:actor, :holding, :source, :scope, :geometry, :receiver, :build}

    {%{ticket: ticket, plate: plate}, session} =
      Inquiry.reply("prepare", %{"purpose" => "solid"}, binding, nil)

    assert Enum.map(plate.packages, &{&1.name, &1.version}) == [
             {"three", "0.184.0"},
             {"paper", "0.12.19"},
             {"manifold-3d", "3.5.5"}
           ]

    params = %{"ticket" => ticket, "purpose" => "solid"}
    assert {%{approved: true}, nil} = Inquiry.reply("confirm", params, binding, session)

    for i <- 0..6 do
      assert {%{refusal: _}, nil} =
               Inquiry.reply("confirm", params, put_elem(binding, i, :different), session)
    end

    for changed <- [
          nil,
          put_elem(session, 2, %{plate | effect: "changed"}),
          put_elem(session, 3, "obsolete")
        ] do
      assert {%{refusal: _}, nil} = Inquiry.reply("confirm", params, binding, changed)
    end

    assert {%{refusal: _}, nil} =
             Inquiry.reply("confirm", %{params | "purpose" => "sky"}, binding, session)
  end

  test "independent and refused elections cannot issue measurement authority" do
    for {purpose, state} <- [
          {"sky", :optional},
          {"sound", :optional},
          {"missing", :missing},
          {"cycle", :cycle},
          {"incompatible", :incompatible}
        ] do
      assert {%{plate: %{state: ^state}}, nil} =
               Inquiry.reply("prepare", %{"purpose" => purpose}, :scope, nil)
    end

    assert [%{name: "tone"}] = Inquiry.read("sound").packages
    assert [%{name: "astronomy-engine"}] = Inquiry.read("sky").packages
    assert {%{refusal: _}, nil} = Inquiry.reply("prepare", %{"purpose" => "unknown"}, :scope, nil)
  end
end
