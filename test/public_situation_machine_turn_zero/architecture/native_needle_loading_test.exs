defmodule PublicSituationMachineTurnZero.Architecture.NativeNeedleLoadingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, NativeNeedleLoading}

  test "an unauthenticated or absent native occurrence refuses without inventing a loading value" do
    result =
      NativeNeedleLoading.read(
        CardMotor.initial(),
        nil,
        nil,
        [%{id: "prepared-o", letter: "O"}]
      )

    assert result.standing == "refused"
    assert result.refusal =~ "Current same-Holding authored File"
    assert result.registered_extent == nil
    assert result.issuing == nil
    assert result.material_transfer == nil
  end
end
