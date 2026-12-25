defmodule PublicSituationMachineTurnZero.Floatationing.ThroughingSectionTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Floatationing.{
    DimensionalRegarding,
    Diorama,
    ThroughingSection
  }

  test "one interior point and two native detached contacts preserve distinct signed provenance" do
    reading = DimensionalRegarding.read(Diorama.build())
    section = reading.throughing
    assert section.point.native == [6.20, 3.0, -2.0]
    assert section.point.inverse < 1.0e-12
    refute Map.has_key?(section, :line)
    assert section.obstruction.parameter == 0
    assert_in_delta section.obstruction.signed_clearance, -0.019615705608, 1.0e-12
    assert_in_delta section.table_bore_margin, 0.093624134274, 1.0e-12
    assert section.mounted_maximum == nil

    [lower, upper] = section.trials
    assert lower.face == "cb:pivot-three/face/4"
    assert upper.face == "cb:pivot-three/face/3"
    assert lower.charts["A"].forward == [[6.20, 2.80, -2.0], [6.20, 2.94, -2.0]]
    assert upper.charts["A"].forward == [[6.20, 3.08, -2.0], [6.20, 3.06, -2.0]]
    assert lower.direction["B"] == [0.0, 0.0, -1.0]
    assert upper.direction["B"] == [0.0, 0.0, 1.0]
    assert lower.normal["A"] == [0, -1, 0]
    assert upper.normal["A"] == [0, 1, 0]
    assert_in_delta lower.extent, 0.140, 1.0e-12
    assert_in_delta upper.extent, 0.020, 1.0e-12
  end

  test "raw chart operands cannot create a segment" do
    a = %{source: "B68", chart: "A", point: [6.20, 3.0, -2.0]}
    b = %{a | chart: "B", point: [9.20, 3.02, -2.60]}
    assert {:error, :mixed_source_or_chart} = ThroughingSection.detached_segment(a, b)
    assert {:error, :mixed_source_or_chart} = ThroughingSection.detached_segment(b, b)
    assert {:error, :coincident_endpoints} = ThroughingSection.detached_segment(a, a)
  end
end
