defmodule PublicSituationMachineTurnZero.Architecture.SensoryRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CageCensus,
    CardMotor,
    FurnishingSurface,
    ResponsiveApproach,
    SensoryRegarding,
    StandingLandinging,
    TheatreStanding
  }

  test "SEVEN keeps the selected extent, signed coordinates and dimensionless ratio distinct" do
    assert %{"ratio" => 1.0, "eligible" => false} = SensoryRegarding.ratio(2, 2.5, 0)
    assert %{"ratio" => 0.8, "eligible" => true} = SensoryRegarding.ratio(2, 2.5, 0.5)
    assert SensoryRegarding.ratio(0, 2, 0) == nil
    assert SensoryRegarding.ratio(2, 1, 0) == nil
    assert SensoryRegarding.ratio(2, 3, 1.1) == nil
    assert SensoryRegarding.ratio(2, 3, -0.1) == nil
  end

  test "browser availability, native sounding election and vector proposal preserve material" do
    cards = command(CardMotor.initial(), "ordinary_aboard")
    initial = SensoryRegarding.initial()
    prepared = read(cards, initial, 0)
    assert prepared["sounding"]["election"] == nil
    assert prepared["jacket"]["acquired"] == []
    assert prepared["table"]["contourLength"] > 0
    assert prepared["table"]["inverseResidual"] < 1.0e-9
    assert length(prepared["table"]["middleTrace"]) == 3

    state = elect(initial, prepared, "profile", %{"hz" => "220", "level" => "0"})
    state = elect(state, prepared, "browser", %{"available" => true})
    assert read(cards, state, 0)["sounding"]["election"] == nil

    deformation = read(cards, state, -3)
    next = elect(state, deformation, "sound", %{"source" => "bar"})
    signed = read(cards, next, -3)
    assert signed["sounding"]["election"] == "bar"
    assert signed["sounding"]["mappings"]["bar"]["station"] == -3
    assert signed["sounding"]["mappings"]["bar"]["degrees"] == -27.0
    assert read(cards, next, 0)["sounding"]["election"] == nil
    assert read(cards, initial, -3)["sounding"]["election"] == nil

    vector = %{"point" => "0", "x" => -1.0, "y" => 1.0, "depth" => 0}
    assert elect(next, signed, "vector", vector).vector["acquisition"] == "refused"
    assert elect(next, signed, "vector", %{vector | "depth" => 0.2}).vector == nil
    assert elect(next, signed, "vector", %{vector | "point" => %{"wrong" => true}}).vector == nil

    assert SensoryRegarding.elect(next, signed, "vector", Map.put(vector, "token", "old")).vector ==
             nil

    assert TheatreStanding.current_turn(cards) == nil
  end

  test "the authoritative Motor links acquired Jacket stitches and retains both eligible Lanterning targets" do
    prepared = command(CardMotor.initial(), "ordinary_aboard")
    cards = prepared |> draft("G original", 0) |> acquire()
    [first] = SensoryRegarding.stitches(cards)
    assert first["turn"] == 1
    assert first["predecessor"] == nil

    staged = draft(cards, "U staged", 1)
    before = read(staged, SensoryRegarding.initial(), 0)
    prospect = before["jacket"]["prospect"]
    assert prospect["predecessor"] == first["id"]
    revision = prospect["revision"]

    staged =
      command(staged, "ordinary_station", %{
        "count" => 3,
        "predicate" => "seated",
        "revision" => revision
      })

    staged =
      command(staged, "sounding_attention", %{"target" => first["id"], "revision" => revision})

    staged =
      command(staged, "sounding_attention", %{"target" => prospect["id"], "revision" => revision})

    assert get_in(staged, ["theatre_standing", "sensory_attention", "targets"]) |> map_size() == 2

    sound =
      command(staged, "sounding_profile", %{
        "turn" => 1,
        "draft" => revision,
        "hz" => 220,
        "level" => 0
      })

    assert SensoryRegarding.stitches(sound) == [first]
    next = acquire(sound)
    [^first, second] = SensoryRegarding.stitches(next)
    assert second["predecessor"] == first["id"]
    assert second["turn"] == 2
    returned = read(next, SensoryRegarding.initial(), 0)
    assert returned["profile"]["hz"] == 220
    assert returned["sounding"]["election"] == nil
    persisted = returned["sounding"]["held"]
    inherited = before["sounding"]["held"]
    assert persisted["geometry"]["bearing"] == inherited["geometry"]["bearing"]

    assert persisted["signature"] == inherited["signature"] ==
             (persisted["geometry"]["road"] == inherited["geometry"]["road"])
  end

  defp read(cards, state, station) do
    approach =
      cards
      |> get_in(["native", "A"])
      |> ResponsiveApproach.restore()
      |> ResponsiveApproach.command("bar-regarding", %{"station" => to_string(station)})
      |> Map.put(:seventh_reference, true)

    model =
      StandingLandinging.read(cards, approach, FurnishingSurface.ordinary_proposal(cards), "A")

    SensoryRegarding.read(
      cards,
      model.seventh_reference,
      nil,
      %{"sourceDigest" => "fixture EIGHT"},
      CageCensus.resolve([0, 0, 0]),
      state
    )
  end

  defp elect(state, reading, action, data),
    do: SensoryRegarding.elect(state, reading, action, Map.put(data, "token", reading["token"]))

  defp draft(cards, text, turn) do
    cards
    |> command("ordinary_text", %{"text" => text, "turn" => to_string(turn)})
    |> command("ordinary_square", %{"index" => 3})
  end

  defp acquire(cards) do
    token = FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards))
    command(cards, "surface_open", %{"token" => token})
  end

  defp command(cards, operation, args \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(args, "holding", "test"))

    next
  end
end
