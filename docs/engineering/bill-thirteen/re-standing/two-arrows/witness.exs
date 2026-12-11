# Run from c810f1e7214b1aece0d82a61c4e559bd07200ee3:
# MIX_ENV=test mix run --no-start /absolute/path/to/witness.exs

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  HeadTailRegistration,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]
import ExUnit.Assertions

command = fn cards, operation, params ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "personal"))
  next
end

initial = CardMotor.initial()

draft =
  initial
  |> command.("ordinary_aboard", %{})
  |> command.("ordinary_text", %{"text" => "G", "turn" => "0"})
  |> command.("ordinary_square", %{"index" => 3})

proposal = FurnishingSurface.ordinary_proposal(draft)
token = FurnishingSurface.token(draft, proposal)
acquired = command.(draft, "surface_open", %{"token" => token})
preceding = TheatreStanding.current_turn(acquired)
successor = FurnishingSurface.ordinary_proposal(acquired)
center = successor["plane"]["center"]

collapse = fn row -> Map.replace!(row, "center", center) end
zero = Map.update!(successor, "wedgings", &Enum.map(&1, collapse))

cases = [
  {"AT REST", FurnishingSurface.ordinary_proposal(initial), nil},
  {"staged", proposal, nil},
  {"native successor", successor, preceding},
  {"ZERO control", zero, preceding}
]

readings =
  for {label, candidate, prior} <- cases, into: %{} do
    road = FurnishingSurface.road_registration(candidate)
    registration = HeadTailRegistration.read(candidate, road, prior)
    plane = candidate["plane"]
    line = plane["materialTowardHERE"]

    residual =
      Enum.max(
        Enum.map(line, fn point ->
          returned = point |> CardRelationings.point("B") |> CardRelationings.native_point("B")
          norm(sub(point, returned))
        end)
      )

    assert residual < 1.0e-9

    reading = %{
      "line" => line,
      "frame" => Map.take(plane, ~w(center basis)),
      "tailComparator" => registration["tail"],
      "purchaseComparator" => registration["receiving"]["signedTailPurchase"],
      "road" => Map.take(road, ~w(path developed chord projection)),
      "predecessor" => registration["predecessor"],
      "lineRoundTripResidual" => residual
    }

    {label, reading}
  end

staged = readings["staged"]
successor = readings["native successor"]
zero = readings["ZERO control"]

assert_in_delta staged["purchaseComparator"]["A"], 64.586987244, 1.0e-9
assert staged["tailComparator"]["point"] == hd(staged["line"])
assert successor["road"]["developed"] > 0
assert zero["road"]["developed"] == 0
assert zero["road"]["chord"] == 0
assert zero["road"]["projection"]["presented"] == 0
assert zero["frame"] == successor["frame"]
assert zero["line"] == successor["line"]
assert zero["predecessor"]["turn"] == 1
assert zero["tailComparator"]["direction"] == nil
assert zero["purchaseComparator"] == nil

IO.puts(Jason.encode!(readings, pretty: true))
