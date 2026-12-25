defmodule PublicSituationMachineTurnZero.Architecture.AtRestFoldSupportTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.AtRestFoldSupport

  test "supported endpoints leave the .45 to .55 adverse gap in both directions" do
    result = AtRestFoldSupport.handover([0, 0.45], [0.55, 1])
    assert result.coverage == "unsupported interval"
    assert_in_delta result.gap, 0.1, 1.0e-12
    assert_in_delta result.reverse.first_out - result.reverse.last_up, result.gap, 1.0e-12
    assert result.load_transfer == nil
  end

  test "touching intervals close arithmetic coverage while load transfer remains held" do
    evidence = AtRestFoldSupport.read()
    assert evidence.touching.coverage == "continuous interval"
    assert evidence.touching.gap == 0
    assert evidence.touching.load_transfer == nil
    assert evidence.actual == nil
    assert evidence.reverse_order == ~w(UP OUT)
    assert AtRestFoldSupport.handover([0, 1.2], [0.55, 1]) == nil
  end
end
