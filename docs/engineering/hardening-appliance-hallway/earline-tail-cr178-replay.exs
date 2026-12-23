# Run with MIX_ENV=test mix run --no-start on the cited Gobbs checkout.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestHarbor,
  AtRestScene,
  BoundedStageOne,
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  HelicalNext,
  ProjectioningLaw,
  ProjectioningLawU13,
  ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
cells = CageCensus.inventory()
assert length(cells) == 512
assert shell.addresses == 512
assert Enum.map(shell.cells, & &1["id"]) == Enum.map(cells, & &1["id"])

faces = cells |> Enum.flat_map(& &1["faces"])
by_id = Map.new(faces, &{&1["id"], &1})
interfaces = Enum.group_by(faces, & &1["interface"])
assert length(faces) == 3_072
assert Enum.frequencies_by(interfaces, fn {_, sides} -> length(sides) end) == %{1 => 384, 2 => 1_344}
assert CageCensus.resolve("EIGHT/8/0/0") == nil

for {index, plane} <- [{0, 4.5}, {2, -2.5}] do
  {here, there} = Enum.split_with(cells, &(Enum.at(&1["center"], index) < plane))
  assert length(here) == 256
  assert length(there) == 256

  cut =
    interfaces
    |> Map.values()
    |> Enum.filter(fn sides ->
      length(sides) == 2 and
        Enum.all?(sides, fn side ->
          Enum.at(side["origin"], index) == plane and
            Enum.all?(side["corners"], &(Enum.at(&1, index) == plane))
        end)
    end)

  assert length(cut) == 64
  IO.puts("Plane #{index} at #{plane}: 256 + 256 cells across 64 paired interfaces")
end

[eye, target] = CardThreshold.source()["bellows"] |> Enum.at(3) |> Map.fetch!("sight")
slice = Enum.at(CardThreshold.source()["bellows"], 3)

trace = fn from, toward, chart ->
  signed = &CardRelationings.point(&1, chart)
  from_signed = signed.(from)
  direction = sub(signed.(toward), from_signed)

  faces
  |> Enum.flat_map(fn face ->
    result =
      face["corners"]
      |> Enum.map(signed)
      |> ProjectioningManifold.incidence(from_signed, direction)

    case result do
      %{inside: true, signed: sign, parameter: position}
      when sign > 0 and position > 0 and position < 1 ->
        [{face, result}]

      _ ->
        []
    end
  end)
  |> Enum.sort_by(fn {_, result} -> result.parameter end)
end

forward = trace.(eye, target, "A")
reciprocal = trace.(target, eye, "B") |> Enum.reverse()
assert length(forward) == 3
assert length(reciprocal) == length(forward)

for {{face, hit}, {opposite_face, inverse_hit}} <- Enum.zip(forward, reciprocal) do
  assert opposite_face == Map.fetch!(by_id, face["opposite"])
  assert opposite_face["opposite"] == face["id"]
  assert hit.signed > 0 and inverse_hit.signed > 0
  assert_in_delta hit.parameter + inverse_hit.parameter, 1, 1.0e-12
  assert norm(sub(hit.point, CardRelationings.native_point(inverse_hit.point, "B"))) < 1.0e-12
  [u, v] = hit.uv
  [inverse_u, inverse_v] = inverse_hit.uv
  assert_in_delta u, inverse_u, 1.0e-12
  assert_in_delta v + inverse_v, 1, 1.0e-12

  IO.puts(
    "#{face["id"]} -> #{opposite_face["id"]} at #{hit.parameter}, " <>
      "A #{inspect(hit.point)}, UV #{inspect(hit.uv)}, reciprocal #{inverse_hit.parameter}"
  )
end

direction = sub(target, eye)
monitor = ProjectioningManifold.incidence(Enum.take(slice["opening"], 4), eye, direction)
end_section = ProjectioningManifold.incidence(Enum.take(slice["section"], 4), eye, direction)
assert monitor.inside
assert_in_delta monitor.parameter, 0.7979128437810149, 1.0e-12
assert norm(sub(monitor.point, slice["nativeOcclusion"])) < 1.0e-12
assert_in_delta end_section.parameter, 1, 1.0e-12
assert Enum.all?(forward, fn {_, hit} -> hit.parameter < monitor.parameter end)
refute Enum.any?(forward, fn {face, _} -> face["origin"] |> Enum.at(2) == -0.5 end)
IO.puts("Filed Monitor obstruction #{monitor.parameter}; section comparison #{end_section.parameter}")

reference = HelicalNext.reference()
first = Enum.at(reference.stations, 0)
one_winding = Enum.at(reference.stations, 8)
assert length(reference.stations) == 17
assert first.sample == one_winding.sample
assert first.degrees == 0 and one_winding.degrees == 360
assert norm(sub(sub(one_winding.point, first.point), reference.next_pitch)) < 1.0e-12
assert reference.gauge_station_binding == nil
IO.puts("Helix 0 -> 8: #{inspect(first.point)} -> #{inspect(one_winding.point)}")

sources = Map.new(scene.things, &{&1.id, &1})
phase = BoundedStageOne.phase_registration(sources)
law = ProjectioningLaw.read(phase)
assert ProjectioningLawU13.registered?(law.u13)
assert law.u13.id == "inscription-letter-13"
assert law.u13.normalized_center == 0.5
assert law.u13.locking.remainder == 45
assert {:error, _} = ProjectioningLaw.require_integrated(law)
assert {:error, _} = ProjectioningLaw.require_integrated(%{law | u13: %{refusal: "wrong source"}})

harbor = ProjectioningLaw.harbor_mouthing(AtRestHarbor.read(sources), phase, CardMotor.initial())
for chart <- ["A", "B"] do
  result = Map.fetch!(harbor.charts, chart)
  assert result.regarding.available
  assert_in_delta result.regarding.finite_four.forward_parameter, 1, 1.0e-12
  assert result.passage.standing == "REFUSED"
end
IO.puts("U13 native registration and signed Harbor Regarding pass. Integrated Law still returns refusal.")

alias PublicSituationMachineTurnZero.Architecture.{ContinuityProduction, PrimitiveRegistration}

{raw_build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(raw_build)
context = %{
  build: build,
  geometry_revision: scene.geometry_revision,
  shell: shell,
  things: sources,
  standing: %{holding: false, sequence: 0, turn: 0, elected_locality: nil},
  cards: CardMotor.initial()
}
query = %{"revision" => build, "geometry_revision" => scene.geometry_revision, "chart" => "B"}
for {{face, _}, {opposite, _}} <- Enum.zip(forward, reciprocal) do
  for source_face <- [face, opposite] do
    assert {:ok, read} = PrimitiveRegistration.read(Map.put(query, "id", source_face["id"]), context)
    assert read.geometry["interface"] == face["interface"]
    assert read.frame.selected.origin == source_face["originB"]
    assert read.held_here == context.standing
    refute read.consequential.approved_by_this_read
  end
end
assert {:error, :unregistered_cell_or_face} =
         PrimitiveRegistration.read(Map.put(query, "id", "EIGHT/8/0/0"), context)

for ordinal <- 0..9 do
  for {chart, reciprocal_chart} <- [{"A", "B"}, {"B", "A"}] do
    current = CardMotor.face(ordinal, chart)
    line = ContinuityProduction.navigation(context.cards, ordinal, chart)
    assert line.toward["id"] == current["id"]
    assert line.reciprocal["id"] == current["returnTo"]
    assert line.station == nil
    request = %{"from" => current["id"], "return" => current["returnTo"]}
    assert ContinuityProduction.valid?(request, ordinal, chart)
    refute ContinuityProduction.valid?(request, ordinal, reciprocal_chart)
  end
end
IO.puts("Native B registration resolves all six encountered directed faces. Twenty Card Returns pass; a substituted chart refuses.")

evidence =
  "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr174-yt-evidence.json"
  |> File.read!()
  |> Jason.decode!()

[first_turn, second_turn, exhausted] = evidence["chain"]["steps"]
for {step, expected_turn} <- [{first_turn, 1}, {second_turn, 2}] do
  receipt = step["receipt"]
  assert step["roomRevisions"] == [2, 3, 4]
  assert step["head"]["comparisonReceipt"] == step["tail"]["headComparison"]
  assert receipt["turn"] == expected_turn
  assert receipt["revision"] == step["account"]["term"]
  assert step["account"]["issued"] == 1
  assert step["account"]["remaining"] == 2 - expected_turn
  for {a, b} <- Enum.zip(receipt["faceA"], receipt["faceB"]) do
    assert norm(sub(a, CardRelationings.native_point(b, "B"))) < 1.0e-12
  end
end
assert exhausted["account"] == second_turn["account"]
assert second_turn["accountBefore"] == first_turn["account"]
IO.puts("Filed same-owner reference: HEAD precedes matching TAIL twice, exact signed faces, one debit per whole, exhaustion unchanged.")
