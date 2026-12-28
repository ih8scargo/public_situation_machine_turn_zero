defmodule PublicSituationMachineTurnZero.Architecture.AtRestFoldedSquareTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFoldedSquare,
    CardMotor,
    CardRelationings
  }

  test "one ROUNDABOUT pose transports both charts and returns to the same ordered fold" do
    cards = CardMotor.initial()
    start = AtRestFoldedSquare.read(cards, "ROOMING/01", 0)
    preview = AtRestFoldedSquare.read(cards, "ROOMING/01", 27.123456789)
    wrapped = AtRestFoldedSquare.read(cards, "ROOMING/01", 360)

    assert preview.degrees == 27.123456789
    assert start.charts["A"].ordered != preview.charts["A"].ordered
    assert start.charts["A"].pivot == preview.charts["A"].pivot
    assert start.charts["A"].five == preview.charts["A"].five
    assert start.charts["A"].screen_center == preview.charts["A"].screen_center
    assert preview.charts["B"].tip == CardRelationings.point(preview.charts["A"].tip, "B")

    assert preview.charts["B"].ordered ==
             Enum.map(preview.charts["A"].ordered, &CardRelationings.point(&1, "B"))

    assert preview.inverse_residual < 1.0e-12
    assert wrapped.inverse_residual < 1.0e-12
    assert preview.charts["A"].receiver == nil
  end

  test "sixteen relations and ten Cards leave foreign or missing FIRST unqualified" do
    cards = CardMotor.initial()
    report = AtRestFoldedSquare.read(cards, "ROOMING/05", -135)

    assert report.control.sum_of_squares == 25
    assert report.control.five == 5
    assert report.i_restraint == 135
    assert length(report.relations["A"]) == 16
    assert length(report.relations["B"]) == 16
    assert Enum.map(report.motor_cards, & &1.ordinal) == Enum.to_list(0..9)
    assert report.directed_head == nil
    assert report.directed_restep == nil
    refute report.owns_first
    assert report.refused =~ "own directed FIRST"
    assert AtRestFoldedSquare.read(cards, "ROOMING/05", 361) == nil
  end
end
