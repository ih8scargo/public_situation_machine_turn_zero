defmodule PublicSituationMachineTurnZero.Architecture.BoundedStageOneTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    ApplianceShell,
    AtRestScene,
    BoundedStageOne,
    CardMotor
  }

  setup_all do
    scene = AtRestScene.read()
    shell = ApplianceShell.read(scene)
    source = BoundedStageOne.registration("exact", shell, Map.new(scene.things, &{&1.id, &1}))

    context =
      BoundedStageOne.context(
        "exact",
        shell.revision,
        "test-owner",
        %{turn: 0},
        CardMotor.initial()
      )

    query =
      context
      |> Map.new(fn {k, value} -> {Atom.to_string(k), value} end)
      |> Map.merge(%{
        "chart" => "A",
        "receiver" => source.phase.receiver,
        "elected" => true,
        "pending" => true,
        "source" => source.phase.source
      })

    %{source: source, context: context, query: query}
  end

  test "closed finite rays, prepared Seating, and the local arc retain independent source offices",
       %{source: source} do
    assert_in_delta source.phase.margin, -0.15, 1.0e-12
    assert source.phase.mounted_actuation == nil

    for chart <- [:a, :b] do
      assert source.phase.closed_eye[chart].hit.inside
      refute source.phase.closed_light[chart].hit.inside
    end

    assert_in_delta source.phase.closed_light.a.hit.parameter, 1.515084293, 1.0e-8
    assert source.seat.point.a == [3.0, 1.0, -3.0]
    assert source.seat.structural_table.a == [6, 3.0, -2]
    assert source.seat.finished_table.a == [6, 3.02, -2]
    assert source.seat.reference_camera.a == [6, 6, -2]
    assert Enum.map(source.alongside.stations, & &1.index) == [96, 108, 120]
    assert source.alongside.purchases == 6

    for sample <- source.alongside.stations do
      assert Enum.map(sample.wheel_contacts, & &1.id) == [
               "rear-left",
               "rear-right",
               "front-left",
               "front-right"
             ]

      assert sample.local_camera.origin.a != sample.point
    end

    [n, m] = source.alongside.letter_rail
    assert List.last(n["interval"]) == hd(m["interval"])
    assert source.alongside.camera.installed_transform == nil
    [from, toward] = source.alongside.interval
    assert from < toward
  end

  test "explicit phase election carries no material release and must retain scoped draft and turn",
       %{source: s, context: c, query: q} do
    assert {:ok, %{phase: "pending", opened: false, draft_digest: digest}} =
             BoundedStageOne.read(Map.put(q, "action", "pending"), c, s)

    for {action, phase} <- [{"opening", "opening-refused"}, {"horn", "horn-refused"}] do
      assert {:ok, %{phase: ^phase, opened: false, rolled: false, draft_digest: ^digest, turn: 0}} =
               BoundedStageOne.read(Map.put(q, "action", action), c, s)
    end

    requested = Map.put(q, "action", "opening")

    for {key, value, refusal} <- [
          {"revision", "old", :stale_revision},
          {"geometry_revision", "old", :stale_geometry_revision},
          {"turn", -1, :stale_turn},
          {"draft_digest", "earlier", :stale_draft},
          {"owner_scope", "foreign", :foreign_owner},
          {"receiver", "other", :wrong_receiver},
          {"elected", false, :missing_election_or_assent}
        ] do
      assert {:error, ^refusal} = BoundedStageOne.read(Map.put(requested, key, value), c, s)
    end
  end
end
