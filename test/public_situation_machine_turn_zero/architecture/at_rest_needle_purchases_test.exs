defmodule PublicSituationMachineTurnZero.Architecture.AtRestNeedlePurchasesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestNeedlePurchases, CardMotor}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  test "all twenty selected profiles retain the distinct ordered .01 faces" do
    for ordinal <- 0..9, chart <- ~w(A B) do
      reading =
        AtRestNeedlePurchases.profile(%{CardMotor.initial() | "ordinal" => ordinal}, chart)

      assert [selected, opposite] = reading.faces
      assert selected.id == CardMotor.face(ordinal, chart)["id"]
      refute selected.id == opposite.id
      assert_in_delta selected.width, 0.12, 1.0e-9
      assert_in_delta selected.normal_offset, 0.01, 1.0e-9
      assert_in_delta opposite.normal_offset, -0.01, 1.0e-9
      assert_in_delta reading.separation, 0.02, 1.0e-9
      assert reading.inverse_residual < 1.0e-9
      assert [from, toward] = reading.projected_line
      assert norm(sub(toward, from)) < 1.0e-9
      assert reading.actual_purchases == nil
    end
  end

  test "source comparator keeps two distinct contacts and reverses them without acquisition" do
    for chart <- ~w(A B) do
      reading = AtRestNeedlePurchases.profile(CardMotor.initial(), chart)
      assert %{contacts: [first, second], travel: travel} = reading.finite_pair
      assert travel > reading.separation
      assert first.forward.parameter < second.forward.parameter
      assert [second.face, first.face] == reading.finite_pair.return_order

      assert %{contacts: [reverse_first, reverse_second]} =
               AtRestNeedlePurchases.finite_pair(
                 reading.faces,
                 reading.line.toward,
                 reading.line.from
               )

      assert [reverse_first.face, reverse_second.face] == reading.finite_pair.return_order

      assert nil ==
               AtRestNeedlePurchases.finite_pair(
                 [hd(reading.faces), hd(reading.faces)],
                 reading.line.from,
                 reading.line.toward
               )
    end
  end

  test "parallel, one face only and exterior paths leave the paired result unavailable" do
    faces =
      for {id, z} <- [{"first", -0.01}, {"second", 0.01}] do
        %{id: id, corners: [[-1, -1, z], [1, -1, z], [1, 1, z], [-1, 1, z]]}
      end

    assert AtRestNeedlePurchases.finite_pair(faces, [0, 0, 0], [0, 0, 1]) == nil
    assert AtRestNeedlePurchases.finite_pair(faces, [0, 0, 0], [1, 0, 0]) == nil
    assert AtRestNeedlePurchases.finite_pair(faces, [2, 0, -1], [2, 0, 1]) == nil
  end
end
