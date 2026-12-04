defmodule PublicSituationMachineTurnZero.TenthMaterialTest do
  use ExUnit.Case, async: true

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.Repo
  alias PublicSituationMachineTurnZero.Architecture.Record
  alias PublicSituationMachineTurnZero.Architecture.TenthMaterial.Authorship

  @composition "docs/architecture/inspectioning/one-working-machine/composition.json"
  @expected %{
    "name" => "Garden chair",
    "where" => "Beside the gate",
    "words" => "ROOM",
    "region" => "above"
  }

  setup do
    owner = Sandbox.start_owner!(Repo)
    on_exit(fn -> Sandbox.stop_owner(owner) end)
    fixture = File.read!(@composition) |> Jason.decode!()
    <<digest::binary-size(16), _::binary>> = Base.decode16!(fixture["revision"], case: :lower)
    row = Repo.insert!(%Record{id: Ecto.UUID.load!(digest), standing: fixture})
    %{fixture: fixture, row: row}
  end

  test "keeps exact authorship, signed CI-139 positions, Road index and developed extent", %{
    fixture: fixture
  } do
    assert {:ok, prospect} = Authorship.build(@expected, 1, [])

    assert prospect["fieldside"]["sourcePaths"] ==
             Enum.find(fixture["things"], &(&1["id"] == "chair"))["paths"]

    assert prospect["fieldside"]["region"]["cross"] == [3, 2.9, -1]
    assert prospect["text"] == "ROOM"
    assert prospect["term"] == "rooming:pretend/01/pocketing/01/term/1"
    assert prospect["turn"] == "rooming:pretend/01/TURN/pocket/2"
    assert prospect["sixth"]["center"] == [3, 0, -3]
    assert prospect["seventh"]["source"] == prospect["source"]
    assert prospect["road"]["index"] == [0, 1]
    assert_in_delta prospect["road"]["length"], 4 * :math.sqrt(2), 1.0e-10
    assert_in_delta prospect["placement"]["projected"], 0.2280350850198276, 1.0e-10
    assert_in_delta prospect["placement"]["developed"], 0.2532832971340211, 1.0e-10
    assert prospect["placement"]["head"] == [4.1609359488049815, 1.63, -2.0501433146141057]

    [head | _] = path = prospect["placement"]["path"]
    assert length(path) == 9
    assert head == prospect["placement"]["head"]
    [_, mid_height, _] = Enum.at(path, 4)
    assert_in_delta mid_height, 1.63 + 0.2280350850198276 / 2 * :math.tan(:math.pi() / 8), 1.0e-10
    assert List.last(path) == prospect["placement"]["tail"]
    reservations = prospect["accounts"]["chaining"]["reservations"]
    assert Enum.map(reservations, & &1["character"]) == ["R", "O", "O", "M"]
    assert Enum.at(reservations, 0)["leadingToe"]["road"] == prospect["road"]["from"]

    assert_in_delta List.last(reservations)["interval"] |> List.last(),
                    0.2532832971340211,
                    1.0e-10

    assert prospect["accounts"]["stringing"]["issued"] == nil
    assert prospect["accounts"]["navigation"]["materialCharge"] == nil
  end

  test "qualifies once per prospective source and keeps the preceding TERM on the same TURN" do
    first = expect_prospect(@expected, 1, [])
    assert {:ok, held} = Authorship.qualify(first, [])
    assert held["physicalPassage"]["station"] == 24
    assert held["physicalPassage"]["margin"] == -0.15
    assert held["physicalPassage"]["obstacle"] == "cb:seat"
    assert held["actualAcquisitionDelta"] == 0
    assert held["receipt"] == nil
    assert held["text"] == first["text"]
    assert held["placement"] == first["placement"]
    assert held["accounts"]["chaining"]["disposition"] == "resolved for the same qualified TERM"
    assert {:error, :source} = Authorship.qualify(held, [])

    next = expect_prospect(%{@expected | "words" => "  The same ROOMING  "}, 2, [held])
    assert next["term"] != held["term"] and next["material"] != held["material"]
    assert next["turn"] == held["turn"] and next["pocket"] == held["pocket"]
    assert next["text"] == "  The same ROOMING  "
    assert next["fieldside"]["predecessor"]["term"] == held["term"]
    assert next["accounts"]["road"]["occupied"] > held["accounts"]["road"]["occupied"]

    assert_in_delta(
      hd(next["accounts"]["chaining"]["reservations"])["interval"] |> hd(),
      held["placement"]["developed"],
      1.0e-10
    )
  end

  test "refuses an interior course substitution with unchanged endpoints and another source revision" do
    first = expect_prospect(@expected, 1, [])
    damaged = update_in(first, ["placement", "path"], &List.replace_at(&1, 4, hd(&1)))
    assert {:error, :source} = Authorship.qualify(damaged, [])
    assert {:error, :source} = Authorship.qualify(put_in(first, ["revision"], 2), [])
    assert {:error, :region} = Authorship.build(%{@expected | "region" => "foreign"}, 1, [])
  end

  test "refuses an exhausted Road and refuses a displaced source fixture", %{row: row} do
    long = %{@expected | "words" => String.duplicate("R", 64)}
    first = expect_prospect(long, 1, [])
    assert {:ok, held} = Authorship.qualify(first, [])
    assert {:error, :road_limit} = Authorship.build(long, 2, [held])
    Repo.delete!(row)
    assert {:error, :source} = Authorship.build(@expected, 1, [])
  end

  defp expect_prospect(fields, number, prior) do
    assert {:ok, prospect} = Authorship.build(fields, number, prior)
    prospect
  end
end
