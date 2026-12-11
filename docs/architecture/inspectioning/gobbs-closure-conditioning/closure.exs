alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  ClosingFraming,
  ConjointDiorama,
  FurnishingSurface,
  SeventhReference
}

alias PublicSituationMachineTurnZero.Workshop.{SnailBody, SnailWeave}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
a = ClosingFraming.read("A")
floor = a["floor"]
ceiling = a["acquiredCeiling"]
from_b = &CardRelationings.native_point(CardRelationings.point(&1, "B"), "B")
raw_residual = sub(from_b.(ceiling), ceiling)
displaced = add(ceiling, [0, 0.01, 0])

frame = fn standing, boundary ->
  record = %{"standing" => standing, "floor" => floor, "ceiling" => boundary}
  ConjointDiorama.framing([%{"index" => 1, "wholeFraming" => record}], "A")
end

[] = frame.("prepared", ceiling).completed
[] = frame.("acquired", displaced).completed
registered = frame.("acquired", ceiling)
[%{turn: 1, point: ^ceiling}] = registered.completed
true = registered.floor == a["approachingFloor"]
true = registered.ceiling == a["nextApproachingCeiling"]
true = registered.zero == floor
true = norm(raw_residual) < 1.0e-12

zero = SeventhReference.registered_zero(CardMotor.initial())
ordered = zero["B"].bar.inverse
[head | tail] = ordered
%{qualified: false} = SeventhReference.ordered_zero(0, Enum.reverse(ordered), ordered)
%{qualified: false} = SeventhReference.ordered_zero(0, [add(head, [0, 0.01, 0]) | tail], ordered)
true = zero["A"].zero.qualified && zero["B"].zero.qualified

road =
  CardMotor.initial()
  |> FurnishingSurface.ordinary_proposal()
  |> FurnishingSurface.road_registration()

excess = road["developed"] - road["chord"]
true = excess > 0
arc = SnailBody.reference_arc()

{:ok, woven} =
  SnailWeave.import(File.read!("docs/visual-witnesses/snail-weave/two-woven-turns.json"))

[first, second] = woven["turns"]
[_, terminal] = first["addresses"]
[^terminal, second_terminal] = second["addresses"]
true = first["arc"] == arc.version && second["arc"] == arc.version

record = %{
  build: String.trim(sha),
  source: a["source"]["closure"]["source"],
  zero: floor,
  raw_inverse_residual: raw_residual,
  displaced_residual: sub(displaced, ceiling),
  prepared_refused: true,
  displaced_refused: true,
  ordered_zero: Map.new(zero, fn {face, reference} -> {face, reference.zero} end),
  authored_seventh:
    Map.merge(Map.take(road, ~w(identity developed chord)), %{nonzero_excess: excess}),
  historical_helix: %{
    version: arc.version,
    developed: arc.length,
    boundaries: [terminal, second_terminal],
    remainder: arc.length - second_terminal
  },
  mounted_closure: nil,
  terminal_transport: nil,
  receipt: nil
}

IO.puts(Jason.encode!(record, pretty: true))
