defmodule PublicSituationMachineTurnZero.Architecture.AtRestTableGaugeTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestTableGauge, CardRelationings}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, sub: 2, scale: 2]

  test "the filed equal-parameter adverse point does not arrive at the Gauge" do
    [o, s] = AtRestTableGauge.gauge().section
    common_parameter = 40 / 49
    road_point = [5.039479, 1.63, -1.331336]
    gauge_point = add(s, scale(sub(o, s), common_parameter))

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      read = AtRestTableGauge.station_reference(sign.(road_point), chart)
      assert read.control.endpoints == [sign.(o), sign.(s)]
      assert read.distance > 2.6
      assert norm(sub(sign.(road_point), sign.(gauge_point))) > 2.7
      assert read.inverse_residual < 1.0e-12
      refute read.station_binding
      refute read.station_arrival

      coincident = AtRestTableGauge.station_reference(sign.(gauge_point), chart)
      assert_in_delta coincident.control.reciprocal_parameter, common_parameter, 1.0e-12
      assert coincident.distance < 1.0e-12
      refute coincident.station_binding
      refute coincident.station_arrival
    end
  end

  test "the Gauge uses its finite endpoint beyond the filed section" do
    [from, toward] = AtRestTableGauge.gauge().section
    beyond = add(toward, sub(toward, from))
    read = AtRestTableGauge.station_reference(beyond, "A")
    assert_in_delta read.control.parameter, 2.0, 1.0e-12
    assert read.control.finite_parameter == 1.0

    for {actual, expected} <- Enum.zip(read.control.point, toward) do
      assert_in_delta actual, expected, 1.0e-12
    end

    assert read.distance > 0
    refute read.station_arrival
  end
end
