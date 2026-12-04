defmodule PublicSituationMachineTurnZero.Architecture.CardRelationingsTest do
  use ExUnit.Case, async: true
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings}

  test "every face holds the same seat, keeps its reciprocal and restricts passage" do
    records = CardRelationings.source()["cards"]
    assert length(records) == 20

    for record <- records do
      assert Enum.find(records, &(&1["id"] == record["reciprocal"]))["reciprocal"] == record["id"]
      assert record["from"] == CardRelationings.source()["pivot"]
    end

    start = CardMotor.initial()
    assert {:error, _} = CardMotor.command(start, :ft, "apron", %{})
    assert {:error, _} = CardMotor.command(start, :tf, "fashion", %{"text" => "other authority"})
    assert {:error, _} = CardMotor.command(start, :ft, "re-step", %{})
    assert {:ok, next} = CardMotor.command(start, :ft, "next", %{})
    assert next["ordinal"] == 1
    assert next["events"] |> hd() |> Map.fetch!("consequential") == false
    assert CardMotor.view(next, "A").from.seat == CardMotor.view(next, "B").from.seat
  end

  test "the same Machine Piece pivots its upper and lower parts separately, from fixed support" do
    start = CardMotor.initial()
    {:ok, lower} = CardMotor.command(start, :ft, "waist", %{"delta" => 90})
    {:ok, upper} = CardMotor.command(lower, :ft, "cross", %{"delta" => 45})
    a = fn s -> Map.new(CardRelationings.piece(s["views"]["A"])) end
    assert a.(start)["piece-seat"] == a.(upper)["piece-seat"]
    refute a.(start)["piece-lower"] == a.(lower)["piece-lower"]
    assert a.(start)["piece-upper"] == a.(lower)["piece-upper"]
    refute a.(lower)["piece-upper"] == a.(upper)["piece-upper"]
    assert a.(lower)["piece-lower"] == a.(upper)["piece-lower"]
  end

  test "four original boundaries and a one-tenth comparison stay differentiable" do
    source = CardRelationings.source()
    assert length(Enum.uniq_by(source["squares"], & &1["center"])) == 4
    field = List.last(source["squares"])

    assert Enum.map(field["sourceBoundary"], &CardRelationings.point(&1, "B")) ==
             field["boundary"]

    assert_in_delta source["foot"]["delta"], 0.1, 1.0e-10
    assert source["threshold"]["pan"]["margin"] == -0.15
  end

  test "the appointed 25 degree Regarding and source Projectioning are independent of both body pivots" do
    initial = CardMotor.initial()
    start = CardMotor.view(initial, "A")
    {:ok, looked} = CardMotor.command(initial, :ft, "regard", %{"delta" => -15})
    {:ok, lower} = CardMotor.command(looked, :ft, "waist", %{"delta" => 90})
    {:ok, upper} = CardMotor.command(lower, :ft, "cross", %{"delta" => 45})
    viewed = CardMotor.view(looked, "A")
    folded = CardMotor.view(upper, "A")
    assert start.regarding.bearing == 25
    assert viewed.regarding.bearing == 10
    assert folded.regarding.bearing == 10
    assert CardMotor.view(upper, "B").regarding.bearing == 25
    assert start.regarding.references == folded.regarding.references
    assert CardMotor.geometry(start) == CardMotor.geometry(viewed)
    source = Map.new(CardMotor.geometry(start))

    assert Map.take(
             Map.new(CardMotor.geometry(folded)),
             ~w(at-rest-projection at-rest-curvature at-rest-cage cross four piece-seat)
           ) ==
             Map.take(
               source,
               ~w(at-rest-projection at-rest-curvature at-rest-cage cross four piece-seat)
             )

    points = hd(source["at-rest-projection"])
    refute CardMotor.project(points, "A", start) == CardMotor.project(points, "A", viewed)
    assert CardMotor.project(points, "A", viewed) == CardMotor.project(points, "A", folded)
    refute folded.regarding.body_eye == start.regarding.body_eye
    assert hd(upper["events"])["reading"]["axis"] == [1, 0, 0]
    assert hd(upper["events"])["reading"]["heldValue"] == 90
    assert {:error, _} = CardMotor.command(initial, :ft, "regard", %{"delta" => 95})
  end

  test "reference Return restores Regarding but retains both purchases and earlier material" do
    {:ok, first} =
      CardMotor.command(CardMotor.initial(), :ft, "fashion", %{"text" => "Held TERM"})

    {:ok, elected} = CardMotor.command(first, :ft, "square", %{"index" => 1})
    {:ok, locked} = CardMotor.command(elected, :ft, "re_reference", %{})
    assert CardMotor.view(locked, "A").regarding.center == CardRelationings.center()
    assert {:ok, tilted} = CardMotor.command(locked, :ft, "regard", %{"delta" => 20})
    assert {:ok, upper} = CardMotor.command(tilted, :ft, "cross", %{"delta" => -45})
    assert {:ok, returned} = CardMotor.command(upper, :ft, "return_reference", %{})

    assert CardMotor.view(returned, "A").regarding.center ==
             CardMotor.view(elected, "A").regarding.center

    assert CardMotor.view(returned, "A").regarding.bearing == 25
    assert returned["views"]["A"]["cross"] == -45
    assert returned["piece"] == first["piece"]
    assert {:ok, reciprocal} = CardMotor.command(returned, :tf, "reciprocal", %{})
    witness = hd(reciprocal["events"])["reading"]
    assert witness["purchase"]["wedgingCenter"] == [3, 2.4, -1]
    assert witness["chart"] == [6, 4.02, -2]
    refute witness["purchase"]["commonSacral"] == witness["purchase"]["wedgingCenter"]
    assert {:error, _} = CardMotor.command(returned, :ft, "return_reference", %{})

    assert {:error, _} =
             CardMotor.command(returned, :ft, "joint", %{"id" => "substitute carrier"})
  end

  test "the supported receiving reference stands with its native Footing and Pan refusal" do
    continuation = CardRelationings.continuing()
    foot = continuation["foot"]
    assert_in_delta foot["extent"], 0.1, 1.0e-12
    assert foot["station"] == 12 and foot["phase"] == -45
    assert foot["contact"] == CardRelationings.source()["foot"]["coil"]["contact"]
    assert foot["centerDistance"] > 2.85
    assert %{"station" => 24, "margin" => -0.15} = foot["occupiedPan"]

    {:ok, inspected} =
      CardMotor.command(CardMotor.initial(), :ft, "joint", %{"id" => "footing-join"})

    geometry = CardMotor.geometry(CardMotor.view(inspected, "A")) |> Map.new()
    assert geometry["footing-tenth"] == [[foot["native"], foot["one"]]]
    opened = CardRelationings.joint("field-side")
    assert opened["appointment"] =~ "THIS ONE CONSTITUTIONING HUMAN"
    assert opened["remaining"] =~ "finite body-to-field"
    assert {:error, _} = CardMotor.command(inspected, :ft, "re-step", %{})
  end
end
