defmodule PublicSituationMachineTurnZero.Architecture.SeventhReferenceTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CageCensus,
    CardMotor,
    CardThreshold,
    FiniteRibbonClosure,
    FurnishingSurface,
    ResponsiveApproach,
    SeventhReference,
    StandingLandinging,
    TerminalBearinging,
    TheatreStanding,
    UpstandingRegarding
  }

  alias PublicSituationMachineTurnZero.Grounding.SteeringAccount
  alias PublicSituationMachineTurnZeroWeb.Endpoint

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, scale: 2]

  test "reciprocal ZERO recovers the ordered reference and preserves the material remainder" do
    %{"A" => a, "B" => b} = SeventhReference.registered_zero(CardMotor.initial())
    assert a.zero.qualified && b.zero.qualified
    assert b.zero.residual < 1.0e-12
    assert a.cubical.up == [0, 1, 0]
    assert b.cubical.up == [0, 0, -1]
    assert_in_delta a.cubical.elevation, 35.264389682754654, 1.0e-12
    assert_in_delta a.remainder["available"], 0.13896390092121758, 1.0e-12
    assert b.remainder == a.remainder

    native = a.bar.points
    refute SeventhReference.ordered_zero(0, Enum.reverse(native), native).qualified
    refute SeventhReference.ordered_zero(1, native, native).qualified
    displaced = List.update_at(native, 0, fn [x, y, z] -> [x + 0.01, y, z] end)
    refute SeventhReference.ordered_zero(0, displaced, native).qualified
  end

  test "all EIGHT cells expose opposing local charts and stable reciprocal interfaces" do
    cells = CageCensus.inventory()
    assert length(Enum.uniq_by(cells, & &1["id"])) == 512
    assert Enum.all?(cells, &(&1["center"] == &1["inverseToA"] && length(&1["faces"]) == 6))
    refute CageCensus.resolve("EIGHT/8/0/0")
    assert CageCensus.resolve("EIGHT/7/7/7")["center"] == [8.0, 7.5, 1.0]

    faces = Enum.flat_map(cells, & &1["faces"])
    grouped = Enum.group_by(faces, & &1["interface"])

    assert Enum.frequencies_by(grouped, fn {_, group} -> length(group) end) == %{
             1 => 384,
             2 => 1344
           }

    for {_, sides} <- grouped do
      case sides do
        [face] ->
          assert face["opposite"] == nil

        [one, two] ->
          assert one["opposite"] == two["id"]
          assert two["opposite"] == one["id"]
          assert one["origin"] == two["origin"]
          assert MapSet.new(one["corners"]) == MapSet.new(two["corners"])
          assert one["forward"] == two["inverse"]
          assert List.last(one["basis"]) == scale(List.last(two["basis"]), -1)

          assert Enum.all?(one["corners"], fn corner ->
                   local = CardThreshold.chart(corner, one["origin"], one["basis"])
                   toward = Enum.map(one["forward"], &dot(&1, local))
                   CardThreshold.resolve(toward, two["origin"], two["basis"]) == corner
                 end)
      end
    end
  end

  test "a prepared reference reads signed Bar variance independently of two exact material acts" do
    prepared = CardMotor.initial()
    middle = read(prepared)
    ready = middle.seventh_reference
    assert ready["acquired"] == nil
    assert ready["cageOccupancy"]["draftHead"] == nil
    assert middle.finite_closure["firstUnmet"] == nil
    assert ready["three"]["carrier"]["width"] == 0.12
    assert_in_delta ready["four"]["carrier"]["width"], 0.36, 1.0e-9
    assert [25, 26] == Enum.map(ready["inscriptions"], & &1["letters"])

    minus = read(prepared, -5).seventh_reference
    plus = read(prepared, 5).seventh_reference
    assert minus["bar"]["degrees"] == -45.0
    assert plus["bar"]["degrees"] == 45.0
    assert ready["bar"]["degrees"] == 0.0
    assert ready["bar"]["approaching"] == Enum.reverse(ready["bar"]["returning"])
    assert ready["bar"]["seatedToFold"]["origin"] == ready["bar"]["seatedToFold"]["toward"]

    first_state =
      prepared
      |> command("ordinary_aboard")
      |> draft("G · first synthetic String", 0)
      |> acquire()

    first_turn = TheatreStanding.current_turn(first_state)
    assert first_turn["index"] == 1

    staged = draft(first_state, "U · go down 37 degrees", 1)
    assert TheatreStanding.current_turn(staged) == first_turn
    prospect = read(staged).seventh_reference
    assert prospect["cageOccupancy"]["draftHead"] == "U"
    assert prospect["cageOccupancy"]["acquiredHead"] == "G"
    assert prospect["acquired"]["turn"] == 1
    assert prospect["prospect"]["bearing"] == first_turn["bearing"]

    staged_token = FurnishingSurface.token(staged, FurnishingSurface.ordinary_proposal(staged))
    second_state = acquire(staged)
    second_turn = TheatreStanding.current_turn(second_state)
    assert second_turn["index"] == 2
    assert second_state["piece"]["text"] == "U · go down 37 degrees"
    assert second_turn["bearing"] == first_turn["bearing"]
    assert second_turn["reciprocalSuccession"]["predecessor"]["turn"] == 1

    assert {:error, _} =
             CardMotor.command(second_state, :ft, "surface_open", %{
               "holding" => "test",
               "token" => staged_token
             })

    second = read(second_state)
    assert second.seventh_reference["bearingDelta"] == 0.0

    assert second.seventh_reference["preceding"]["revision"] ==
             first_turn["reciprocalSuccession"]["revision"]

    assert second.finite_closure["firstUnclosed"] == "P1"
    refute second.finite_closure["closed"]

    assert {:error, _} =
             FiniteRibbonClosure.probe(
               second.finite_closure,
               middle.finite_closure["token"],
               "P8"
             )

    identity = %{
      "door" => "ROOMING/01",
      "material" => second_turn["reciprocalSuccession"]["material"],
      "turn" => 2
    }

    account = %{
      "closure" => second.finite_closure,
      "seventh" => %{"reference" => second.seventh_reference, "cages" => CageCensus.summary()}
    }

    assert {:ok, documents} = SteeringAccount.snapshot(Endpoint, identity, account, "primary")
    assert documents["furnishments"] =~ "seventh/EIGHT"
    assert documents["relationings"] =~ "seventh/working-Table/relation"
    assert {:ok, returned} = SteeringAccount.restore(Endpoint, identity, documents, "primary")
    assert get_in(returned, ["operation", "seventh", "reference", "acquired", "turn"]) == 2
    assert get_in(returned, ["operation", "seventh", "reference", "preceding", "turn"]) == 1
  end

  test "terminal Bearinging follows exact consecutive receipts and inverts in both charts" do
    first =
      CardMotor.initial()
      |> command("ordinary_aboard")
      |> draft("FIRST · synthetic String", 0)
      |> acquire()

    next = draft(first, "SECOND · synthetic String", 1)
    stable = acquire(next) |> TerminalBearinging.read()
    assert %{terminal: %{"turn" => 1}, head: %{"turn" => 2}} = stable

    bearing = TheatreStanding.current_turn(first)["bearing"] - 1.25
    proposal = FurnishingSurface.ordinary_proposal(next, bearing)

    current =
      command(next, "surface_open", %{
        "token" => FurnishingSurface.token(next, proposal),
        "bearing" => bearing
      })

    assert %{terminal: terminal, head: head, charts: %{"A" => a, "B" => b}} =
             TerminalBearinging.read(current)

    assert terminal["turn"] == 1 && head["turn"] == 2
    assert_in_delta stable.charts["A"].signed_degrees, 0, 1.0e-9
    assert_in_delta abs(a.signed_degrees), 1.25, 1.0e-9
    assert_in_delta a.signed_degrees, b.signed_degrees, 1.0e-9
    assert a.return_residual < 1.0e-12 && b.return_residual < 1.0e-12
    assert TerminalBearinging.read(first) == nil

    [prior_turn, current_turn] = current["traversaling_purchase"]["turns"]

    assert %{
             incoming: %{
               inscription: "THIS ONE BEARINGING ARCHWAY",
               direction: "XT TOWARD YT TOWARD OVER ACROSS THERE",
               relation: "HERE OVER ACROSS HERE",
               receipt: %{"turn" => 1}
             },
             outgoing: %{
               inscription: "THIS ONE OTHER BEARINGING ARCHWAY",
               direction: "YT TOWARD YT TOWARD HERE",
               relation: "OVER ACROSS FROM HERE TOWARD THERE",
               receipt: %{"turn" => 2}
             }
           } =
             TerminalBearinging.archway(
               current_turn["reciprocalSuccession"],
               TerminalBearinging.read(current)
             )

    assert %{incoming: nil} = TerminalBearinging.archway(prior_turn["reciprocalSuccession"], nil)

    forged =
      put_in(current_turn, ["reciprocalSuccession", "needles", "from", "address"], [
        0,
        "other",
        [0, 0]
      ])

    assert TerminalBearinging.between("test", prior_turn, forged) == nil

    stale = put_in(current_turn, ["reciprocalSuccession", "revision"], "older draft")
    assert TerminalBearinging.between("test", prior_turn, stale) == nil
    assert TerminalBearinging.between("other", prior_turn, current_turn) == nil
  end

  defp draft(cards, text, turn) do
    cards
    |> command("ordinary_text", %{"text" => text, "turn" => to_string(turn)})
    |> command("ordinary_square", %{"index" => 3})
  end

  defp acquire(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    command(cards, "surface_open", %{"token" => FurnishingSurface.token(cards, proposal)})
  end

  defp command(cards, operation, params \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "test"))

    next
  end

  defp read(cards, station \\ 0) do
    approach =
      cards
      |> get_in(["native", "A"])
      |> ResponsiveApproach.restore()
      |> ResponsiveApproach.command("bar-regarding", %{"station" => to_string(station)})
      |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
      |> Map.put(:finite_closure, true)
      |> Map.put(:seventh_reference, true)

    StandingLandinging.read(cards, approach, FurnishingSurface.ordinary_proposal(cards), "A")
  end
end
