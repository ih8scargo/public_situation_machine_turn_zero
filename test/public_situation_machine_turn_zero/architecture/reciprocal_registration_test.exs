defmodule PublicSituationMachineTurnZero.Architecture.ReciprocalRegistrationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.ReciprocalRegistration, as: Registration
  alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach
  alias PublicSituationMachineTurnZero.Architecture.MorphologicalInspectioning

  test "TAMP OUT retains the addressed Square axes and Bow sample and advances only the appointed comparison" do
    for plane <- ["grounded-HERE", "constitutional:HERE"] do
      state = Registration.command(Registration.initial(), "plane", %{"plane" => plane})
      initial = Registration.read(state)
      tamped = Registration.command(state, "pose", %{"pose" => "tamp"}) |> Registration.read()

      for axis <- [:u, :v, :normal], do: assert(tamped.tamping[axis] == initial.tamping[axis])
      {center, offset} = {initial.tamping.where, initial.tamping.v}
      assert tamped.tamping.where == Enum.zip_with(center, offset, &Kernel.+/2)
      assert tamped.tamping.where != initial.tamping.where
      assert tamped.bow == initial.bow
      assert_in_delta tamped.bow.rise, 0.12, 1.0e-12
      assert tamped.bow.sample == Registration.source()["bow"]["points"]
      assert List.last(tamped.bow.sample) != tamped.bow.up
    end
  end

  test "every Door receives the same finite signed law and retains its own jamb and dimensions" do
    for door <- Registration.source()["doors"] do
      state = Registration.command(Registration.initial(), "door", %{"id" => door["id"]})
      approaching = Registration.read(state)

      withdrawn =
        Registration.command(state, "presence", %{"presence" => "withdrawn"})
        |> Registration.read()

      [low, _, high, _] = door["points"]
      assert approaching.point_toward == Enum.zip_with(low, high, &((&1 + &2) / 2))
      assert approaching.receiving_threshold == door["threshold"]
      assert approaching.pointer.extent == 0.5

      assert_in_delta :math.sqrt(
                        Enum.zip_with(
                          approaching.pointer.cob,
                          approaching.pointer.tip,
                          &((&1 - &2) ** 2)
                        )
                        |> Enum.sum()
                      ),
                      0.5,
                      1.0e-12

      assert approaching.door == ResponsiveApproach.articulation(door, approaching.pointer)
      assert approaching.door.jamb == door["jamb"]
      assert approaching.door.width == door["width"]
      assert abs(approaching.door.angle) > 0
      assert abs(approaching.door.angle) <= 45
      assert withdrawn.door.angle == 0
      assert Registration.read(state) == approaching
    end
  end

  test "one pose and material read through separate charts, and neither Regard crosses a custody boundary" do
    initial = Registration.initial()
    paired = Registration.command(initial, "pose", %{"pose" => "alongside"})
    read = Registration.read(paired)
    assert read.landings.a == [3, 0, -3] and read.landings.b == [3, 0, 1]
    assert Registration.reflect(read.landings.b) == read.landings.a
    assert read.cob.b == read.landings.b
    assert read.authority == "HELD"
    assert read.material == Registration.read(initial).material
    assert Enum.map(read.landings.a_path, &Registration.reflect/1) != read.landings.a_path

    regarding =
      Registration.command(paired, "regard", %{"side" => "A", "yaw" => -20, "distance" => 0.2})

    assert regarding.views["B"] == paired.views["B"]
    assert Registration.read(regarding) == read

    refute Registration.project(read.landings.a_path, "A", regarding.views["A"], "alongside") ==
             Registration.project(read.landings.a_path, "B", regarding.views["B"], "alongside")

    assert Registration.command(regarding, "return-view", %{"side" => "A"}) == paired
    assert Registration.command(regarding, "return", %{}) == initial

    for operation <- ["re-step", "receive", "acquire", "valve", "transport"],
        do: assert(Registration.command(paired, operation, %{}) == paired)
  end

  test "the current protected form and the historically received deformation stay legible" do
    assert %{"form" => "tuple ship", "status" => "protected"} =
             MorphologicalInspectioning.recognize("tuple ship", "")

    assert %{"received" => "Tupleship", "form" => "tuple ship", "status" => "recognized"} =
             MorphologicalInspectioning.recognize("Tupleship", "")
  end
end
