defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjointTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HelicalNext,
    NinthPerch,
    TheatreStanding
  }

  @holding "disposable signed Groundward Holding"

  test "the prepared double passage retains the same Door and separate signed phase addresses" do
    a = AtRestConjoint.roundabout_passage("A")
    b = AtRestConjoint.roundabout_passage("B")
    assert a.door == b.door
    assert a.door == "gallery-door:1"
    assert a.course == b.course
    assert a.central_corridor_clear && b.central_corridor_clear
    assert a.four_point_furnishing == nil
    assert a.material_receipt == nil

    assert Enum.map(a.phases, & &1.source) == ~w(double-outward double-around double-return)
    [outward, around, returning] = a.phases
    assert outward.toward == around.from
    assert around.toward == returning.from
    assert outward.inside != []
    assert returning.inside != []

    for {left, right} <- Enum.zip(a.phases, b.phases) do
      assert left.source == right.source
      assert CardRelationings.point(left.from, "B") == right.from
      assert Enum.map(left.inside, &CardRelationings.point(&1, "B")) == right.inside
    end
  end

  test "ordinary NINTH reuses native geometry without releasing the registered refusals" do
    cards = CardMotor.initial()
    a = read(cards, "A")
    b = read(cards, "B")

    assert %{opened: false, return: "PENDING UN-BUTTONING"} = a.phase.pending
    assert_in_delta a.phase.pan_margin, -0.15, 1.0e-12
    assert a.computing.real_real.point == nil
    assert a.workshop.course.endpoint_gap == 0
    assert a.workshop.course.loop_collision
    refute a.workshop.course.attached
    assert a.workshop.offset.terminal_four == nil
    assert a.workshop.offset.projection.scope == :projection_only
    [four, three] = a.workshop.offset.events
    assert_in_delta four.parameter_degrees, 90, 1.0e-10
    assert_in_delta four.reference_gap, 0.4, 1.0e-10
    assert_in_delta three.parameter_degrees, 270, 1.0e-10
    assert_in_delta three.reference_gap, 0.6, 1.0e-10
    assert Enum.map(a.workshop.passage.incidence, &length(&1.inside_opening)) == [4, 0, 4]
    assert a.workshop.passage.quadranglementing.appointed_four_points == nil
    assert a.workshop.passage.acquired == nil

    assert b.computing.real_pretend.point.signed ==
             CardRelationings.point(a.computing.real_pretend.point.native, "B")

    assert a.sections == read(cards, "A").sections

    for {chart, expected} <- [{"A", a}, {"B", b}] do
      assert read(cards, chart, true) == expected
    end

    Enum.zip(a.sections, b.sections)
    |> Enum.each(fn {here, across} ->
      assert here.id == across.id

      Enum.zip(here.geometry, across.geometry)
      |> Enum.each(fn {native, reciprocal} ->
        assert native.points == reciprocal.points
        assert reciprocal.signed == Enum.map(native.points, &CardRelationings.point(&1, "B"))
      end)
    end)

    assert Enum.find(a.held, &(&1.office == "Fourth Leg and Foot-Restinging")).evidence.contacts
           |> Enum.all?(&is_nil(&1.contact))
  end

  test "signed Collar, material receipt and purchase belong to the entered acquired TURN through A-B-A" do
    {:ok, seated} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => @holding})

    first = issue(seated, "THIS ONE MACHINE FOUR EVERY ONE", 0, 0)
    current = TheatreStanding.current_turn(first)
    second = issue(first, "THIS ONE MACHINE FOR EVERY ONE", 1, current["bearing"] - 1.25)

    a = read(second, "A")
    b = read(second, "B")
    returned = read(second, "A")
    assert a == returned
    assert a == read(second, "A", true)
    assert b == read(second, "B", true)
    assert a.material.identity["turn"] == 2
    assert a.material.identity == b.material.identity
    assert a.material.material_receipt == b.material.material_receipt
    assert a.material.native_bearing == b.material.native_bearing
    cloth_a = a.collar["cupToCollar"]
    cloth_b = b.collar["cupToCollar"]
    assert_in_delta cloth_a["signedDegrees"], cloth_b["signedDegrees"], 1.0e-10
    assert length(cloth_a["transported"]) == 4

    Enum.zip(cloth_a["transported"], cloth_b["transported"])
    |> Enum.each(fn {point, reciprocal} ->
      Enum.zip(CardRelationings.point(point, "B"), reciprocal)
      |> Enum.each(fn {expected, actual} -> assert_in_delta expected, actual, 1.0e-10 end)
    end)

    assert a.collar["valve"]["matchedAttachment"] == nil

    assert a.collar["valve"]["nativeThrough"]["collarPlane"]["finite"] == false or
             a.collar["valve"]["nativeThrough"]["collarPlane"]["parameter"] == nil

    assert {:error, _} = HelicalNext.onward(second)
  end

  defp read(cards, chart, reuse \\ false) do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

    context =
      BoundedStageOne.context("fixture", scene.geometry_revision, @holding, %{turn: turn}, cards)

    basis = HelicalNext.reference()

    basis =
      if reuse do
        Map.put(
          basis,
          :conjoint_references,
          AtRestConjoint.reference_reads(basis.roundabout, NinthPerch.read())
        )
      else
        basis
      end

    AtRestConjoint.read(
      cards,
      sources,
      chart,
      %{folder: nil, file: nil},
      basis,
      context
    )
  end

  defp issue(cards, text, turn, bearing) do
    {:ok, typed} =
      CardMotor.command(cards, :ft, "ordinary_text", %{"text" => text, "turn" => to_string(turn)})

    {:ok, table} = CardMotor.command(typed, :ft, "ordinary_square", %{"index" => 3})
    proposal = FurnishingSurface.ordinary_proposal(table, bearing)

    data = %{
      "holding" => @holding,
      "bearing" => proposal["bearing"],
      "token" => FurnishingSurface.token(table, proposal)
    }

    assert {:error, _} = CardMotor.command(table, :tf, "surface_open", data)
    {:ok, issued} = CardMotor.command(table, :ft, "surface_open", data)
    issued
  end
end
