defmodule CR173.Native do
  @moduledoc false
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    CageCensus,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    ResponsiveApproach,
    SensoryRegarding,
    StandingLandinging,
    TheatreStanding,
    TransverseRegarding,
    UpstandingRegarding
  }

  defp command(cards, operation, args \\ %{}) do
    {:ok, next} =
      CardMotor.command(cards, :ft, operation, Map.put(args, "holding", "cr173-fixture"))

    next
  end

  defp acquire(cards, ordinal, letter) do
    ready =
      cards
      |> command("ordinary_text", %{"text" => letter, "turn" => to_string(ordinal)})
      |> command("ordinary_square", %{"index" => 3})

    token = FurnishingSurface.token(ready, FurnishingSurface.ordinary_proposal(ready))
    command(ready, "surface_open", %{"token" => token})
  end

  defp approach(cards, face, station) do
    cards
    |> get_in(["native", face])
    |> ResponsiveApproach.restore()
    |> ResponsiveApproach.command("bar-regarding", %{"station" => to_string(station)})
    |> Map.put(:seventh_reference, true)
  end

  defp read(cards, face, station, upstanding) do
    pose = approach(cards, face, station)
    model = StandingLandinging.read(cards, pose, FurnishingSurface.ordinary_proposal(cards), face)
    ref = model.seventh_reference

    result =
      SensoryRegarding.read(
        cards,
        ref,
        upstanding,
        %{"sourceDigest" => "CR-173 synthetic EIGHT"},
        CageCensus.resolve([0, 0, 0]),
        SensoryRegarding.initial()
      )

    bar = ref["bar"]
    approaches = bar["approaching"]
    true = bar["returning"] == Enum.reverse(approaches)
    mapping = result["sounding"]["mappings"]
    var = mapping["bar"]
    true = abs(var["entered"] - var["chord"] * (1 / var["ratio"] - 1)) < 1.0e-9
    true = is_nil(result["sounding"]["election"])

    %{
      face: face,
      bar: var,
      bar_ends: [hd(approaches), List.last(approaches)],
      held: bar["held"],
      axis: bar["axis"],
      prospective_terminal: List.last(approaches),
      gauge: mapping["gauge"],
      current_turn:
        TheatreStanding.current_turn(cards) && TheatreStanding.current_turn(cards)["index"]
    }
  end

  defp gaze(cards, station) do
    reference = UpstandingRegarding.source(cards, approach(cards, "A", station))
    start = UpstandingRegarding.initial()
    grip = UpstandingRegarding.apply(reference, start, "grip", %{"token" => reference["token"]})
    election = UpstandingRegarding.apply(reference, grip, "elect", %{"wedging" => "SEVEN"})
    preview = UpstandingRegarding.read(reference, election)
    q = preview["gauge"]["available"] / 2

    positive =
      UpstandingRegarding.apply(reference, election, "gauge", %{"extent" => to_string(q)})

    on_a = UpstandingRegarding.apply(reference, positive, "face", %{"face" => "A"})
    gauge_a = UpstandingRegarding.read(reference, on_a)
    gauge_b = UpstandingRegarding.read(reference, positive)

    ends = [
      List.last(gauge_a["gauge"]["enVizionizing"]),
      List.last(gauge_b["gauge"]["enVizionizing"])
    ]

    [a, b] = ends
    true = CardRelationings.point(a, "B") == b
    zero = UpstandingRegarding.apply(reference, election, "gauge", %{"extent" => "0"})
    zero_readback = UpstandingRegarding.read(reference, zero)
    zero_map = read(cards, "A", station, zero_readback).gauge
    true = zero_map["ratio"] == 1 and zero_map["eligible"] == false

    # Source-substitution control is fed only to the readback. It changes no card or receipt.
    foreign = put_in(gauge_a, ["gauge", "source"], "detached-other-road-and-owner")
    matched_a = read(cards, "A", station, gauge_a)
    matched_b = read(cards, "B", station, gauge_b)
    true = matched_a.gauge["ratio"] == matched_b.gauge["ratio"]
    true = is_nil(read(cards, "A", station, foreign).gauge)
    true = is_nil(read(cards, "A", station, preview).gauge)
    denied = UpstandingRegarding.apply(reference, positive, "gauge", %{"extent" => "-1"})
    true = denied.value == positive.value and is_binary(denied.refusal)
    returned = UpstandingRegarding.apply(reference, positive, "return", %{})
    after_return = UpstandingRegarding.read(reference, returned)
    before = UpstandingRegarding.read(reference, start)
    true = after_return["identity"] == before["identity"]
    true = after_return["table"] == before["table"]
    true = is_nil(after_return["gauge"])

    %{
      A: matched_a,
      B: matched_b,
      gauge_ends: ends,
      zero_gauge_end_B: List.last(zero_readback["gauge"]["enVizionizing"]),
      reference_identity: Map.take(reference["identity"], ~w(turn road door pocket address)),
      exact_return: read(cards, "A", 0, after_return),
      zero: zero_map,
      refused_foreign: true,
      refused_preview_without_extent: true,
      refused_negative: true
    }
  end

  def run do
    standing = command(CardMotor.initial(), "ordinary_aboard")

    at_rest =
      for chart <- ["A", "B"], station <- [0, 3, -3], do: read(standing, chart, station, nil)

    first = acquire(standing, 0, "G")
    next = acquire(first, 1, "U")
    fixture = gaze(first, 3)
    successor = gaze(next, 3)
    true = fixture[:A].current_turn == 1 and successor[:A].current_turn == 2
    prior_gauge = fixture[:A].gauge

    stale = %{
      "gauge" => %{
        "source" => prior_gauge["road"],
        "entered" => prior_gauge["entered"],
        "particular" => %{
          "three" => %{"reliable" => prior_gauge["chord"]},
          "four" => %{"developed" => prior_gauge["developed"]}
        }
      }
    }

    true = is_nil(read(next, "A", 3, stale).gauge)
    true = is_nil(Enum.find(at_rest, &(&1.face == "A" and &1.bar["station"] == 0)).gauge)
    nil = SensoryRegarding.ratio(0, 2, 0)
    nil = SensoryRegarding.ratio(2, 1, 0)
    nil = SensoryRegarding.ratio(2, 3, 1.1)
    nil = SensoryRegarding.ratio(2, 3, -0.1)
    clipped = SensoryRegarding.ratio(2, 3, 1.0000000005)
    true = clipped["entered"] == 1.0
    same_ratio_small = SensoryRegarding.ratio(2, 3, 0.5)
    same_ratio_large = SensoryRegarding.ratio(4, 6, 1.0)
    true = same_ratio_small["ratio"] == same_ratio_large["ratio"]
    fixed = AtRestTableGauge.gauge()

    output = %{
      limit: TransverseRegarding.limit(),
      at_rest: at_rest,
      first: fixture,
      successor: successor,
      fixed: Map.take(fixed, [:source, :fixed, :section, :stock]),
      tolerance_control: clipped,
      equal_ratio_control: [same_ratio_small, same_ratio_large],
      refused_prior_road_on_successor: true
    }

    IO.puts(Jason.encode!(output))
  end
end

CR173.Native.run()
