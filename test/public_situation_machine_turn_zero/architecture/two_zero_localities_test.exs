defmodule PublicSituationMachineTurnZero.Architecture.TwoZeroLocalitiesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    TerminalBearinging,
    TheatreStanding,
    TwoZeroLocalities
  }

  test "the two held origins and three transverse extents retain separate signed identities" do
    a = TwoZeroLocalities.read("origins", "A", %{})
    b = TwoZeroLocalities.read("origins", "B", %{})

    assert a.human.landmark.signed == [3, 1.43, -2.96]
    assert_signed(b.human.landmark.signed, [6, 2.06, -1.03])
    assert a.human.issue_point == nil
    assert a.human.embodied_to_axial == nil
    assert a.machine.table_reference.signed == [6, 3.02, -2]
    assert_signed(b.machine.table_reference.signed, [9, 3.02, -2.62])
    assert a.machine.pupil == nil
    assert a.machine.common_mount == nil
    assert a.machine.axial_comparison["referenceRayThroughBore"]
    refute a.machine.axial_comparison["exteriorControl"]
    refute a.machine.axial_comparison["reverseControl"]

    monitor = a.transverse.monitor
    assert monitor.center.native == [3.0, 2.4, -1.0]
    assert monitor.lower_left.native == [1.8, 1.5, -1.0]
    assert_in_delta monitor.offset.extent, 1.5, 1.0e-12
    assert_in_delta a.transverse.pocket.full_two_offset.extent, :math.sqrt(2), 1.0e-12
    assert_in_delta a.transverse.pocket.finite_offset.extent, 0.180277564, 1.0e-9
    assert_in_delta a.transverse.chest_to_cage.extent, 1.580921471, 1.0e-9
    assert b.transverse.cage.center.inverse_residual < 1.0e-12
  end

  test "registered Computering offices do not elect a File or assign a Door" do
    reading = TwoZeroLocalities.read("computering", "A", %{})
    assert reading.real_real.point == nil
    assert reading.real_pretend.point.native == [3, 0.46199999999999986, -3.051999999999999]
    assert reading.pretend_pretend.point.native == [6, 1.5, -2]
    assert reading.door_assignment.standing == "held"
    refute TwoZeroLocalities.pointer(nil)

    assert TwoZeroLocalities.pointer(%{"id" => "file", "revision" => "source"}).material_pinning ==
             "held"

    assert %{refusal: _} = TwoZeroLocalities.read("origins", "substituted", %{})
  end

  test "a signed terminal through Head requires a consecutive authored receipt and receiver" do
    initial = command(CardMotor.initial(), "ordinary_aboard")
    {first, _} = occasion(initial, "first authored", 0)
    assert %{refusal: _} = TwoZeroLocalities.read("succession", "A", first)

    {second, token} = occasion(first, "second authored", 1)

    for chart <- ["A", "B"] do
      transfer = TwoZeroLocalities.read("succession", chart, second)
      assert transfer.terminal["turn"] == 1
      assert transfer.head["turn"] == 2
      assert transfer.standing == "computational"
      assert transfer.frame.return_residual < 1.0e-12
      assert transfer.mounted_terminal == nil
      assert transfer.landing_receipt == nil
    end

    prior = TheatreStanding.current_turn(first)
    current = TheatreStanding.current_turn(second)

    wrong =
      put_in(current, ["reciprocalSuccession", "needles", "toward", "address"], [
        2,
        "substituted aperture",
        [0, 0]
      ])

    refute TerminalBearinging.between("test", prior, wrong)
    refute TerminalBearinging.between("different holding", prior, current)

    assert {:error, _} =
             CardMotor.command(second, :ft, "surface_open", %{
               "token" => token,
               "holding" => "test"
             })
  end

  defp assert_signed(measured, expected) do
    assert length(measured) == 3
    Enum.zip_with(measured, expected, &assert_in_delta(&1, &2, 1.0e-12))
  end

  defp command(cards, operation, params \\ %{}) do
    {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "test"))
    next
  end

  defp occasion(cards, text, turn) do
    prepared =
      cards
      |> command("ordinary_text", %{"text" => text, "turn" => to_string(turn)})
      |> command("ordinary_square", %{"index" => 3})

    bearing = turn * -1.25
    proposal = FurnishingSurface.ordinary_proposal(prepared, bearing)
    token = FurnishingSurface.token(prepared, proposal)
    {command(prepared, "surface_open", %{"token" => token, "bearing" => bearing}), token}
  end
end
