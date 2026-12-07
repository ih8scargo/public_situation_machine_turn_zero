# Read-only native control. Run from the exact Sixth checkout.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  CardMotor,
  Computatorium,
  FurnishingSurface,
  ProjectioningManifold,
  ResponsiveApproach,
  TransverseRegarding,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

medium = TraversalingPurchase.medium()
proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())
path = Enum.map(proposal["wedgings"], & &1["center"])
state = ResponsiveApproach.initial()
reference = Computatorium.reference()

comparisons =
  for lock <- ["from", "toward"], station <- [0, 1, -1] do
    elected =
      state
      |> ResponsiveApproach.command("curvature-lock", %{"reference" => lock})
      |> ResponsiveApproach.command("bar-regarding", %{"station" => Integer.to_string(station)})

    reading = TransverseRegarding.locked_curve(reference, elected, proposal, "A")
    endpoint = if lock == "from", do: hd(path), else: List.last(path)
    assert reading.held == endpoint
    assert reading.station == station

    displacement =
      Enum.zip_with(path, reading.approaching, fn a, b -> norm(sub(a, b)) end)
      |> Enum.max()

    if station == 0 do
      assert reading.approaching == path
      assert reading.road.unscrolled == 0
    else
      assert displacement > 0
    end

    Map.merge(Map.take(reading, [:held, :station, :lock, :degrees, :source]), %{
      maximum_displacement: displacement
    })
  end

tail = ProjectioningManifold.prospective_tail(nil)
assert tail["center"] == [3, 2.4, -1]
assert tail["width"] == 0.12
assert is_nil(tail["actualPinning"])
assert AnchoredProjectioning.variance(2.4, 2.0, 0)["particular"] == 0.0

IO.puts(
  Jason.encode!(
    %{
      medium: Map.take(medium, ~w(standing seat sacral zero groundward)),
      locked_curve: comparisons,
      tail_comparator: tail
    },
    pretty: true
  )
)
