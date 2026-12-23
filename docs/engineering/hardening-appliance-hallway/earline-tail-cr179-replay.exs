# Run with MIX_ENV=test mix run --no-start on the exact served source named in the Return.
Code.require_file("earline-tail-cr178-replay.exs", __DIR__)

import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestTableGauge,
  BoundedStageOne,
  CardRelationings,
  CardThreshold,
  ProjectioningLaw,
  SeamContacts
}

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
law = sources |> BoundedStageOne.phase_registration() |> ProjectioningLaw.read()
assert {:ok, a} = ProjectioningLaw.workshop_projection(law, "A")
assert {:ok, b} = ProjectioningLaw.workshop_projection(law, "B")
assert a.id == b.id and b.id == "inscription-letter-13"
assert a.source == b.source

for {here, across} <- Enum.zip(a.return_toward_here, b.return_toward_here) do
  assert norm(sub(here, CardRelationings.native_point(across, "B"))) < 1.0e-12
end

assert_in_delta b.forward.parameter, 0.6, 1.0e-12
assert_in_delta b.reverse.parameter, 0.4, 1.0e-12
assert_in_delta b.forward.signed, 5, 1.0e-12
assert_in_delta b.reverse.signed, -5, 1.0e-12
assert {:error, _} = ProjectioningLaw.workshop_projection(law, "foreign")
foreign = put_in(law, [:u13, :id], "inscription-letter-5")
assert {:error, _} = ProjectioningLaw.workshop_projection(foreign, "B")
assert {:error, [first | _]} = ProjectioningLaw.require_integrated(law)
assert first =~ "signed 26-to-25"
IO.puts("U13 native B Return: #{inspect(b.return_toward_here)}. First installed-law refusal: #{first}")

evidence_ref = "26022c89c944466db1dc123e92c45fc3edbb51f7"
evidence_path =
  "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr178-road-gauge/evidence.json"

{bytes, 0} = System.cmd("git", ["show", evidence_ref <> ":" <> evidence_path])
evidence = Jason.decode!(bytes)
before = evidence["before"]
acquisition = evidence["orderedAcquisition"]
gauge = evidence["gauge"]
tick = gauge["tick"]
source = tick["source"]
rooming = acquisition["savedRooming"]
receipt = acquisition["receipt"]

assert [before["turn"], before["sequence"], before["authored"]["count"]] == [0, 7, 10]
assert is_binary(before["gauge"]["refusal"])
assert acquisition["head"]["comparisonReceipt"] == acquisition["tail"]["headComparison"]
assert rooming["head"] == acquisition["head"]["comparisonReceipt"]
assert rooming["frame"] == acquisition["head"]["roomingFrame"]
assert rooming["address"] == before["address"]
assert rooming["authoredRevision"] == receipt["revision"]
assert source["authored_revision"] == receipt["revision"]
assert source["holding"] == evidence["holding"]
assert source["road_revision"] == evidence["road"]["registration"]
assert acquisition["replayRefused"]
assert receipt["turn"] == 1 and gauge["reload"] == %{"turn" => 1, "sequence" => 9}
assert Map.take(receipt["isolatedExtent"], ~w(opening issued remaining)) ==
         %{"opening" => 2, "issued" => 1, "remaining" => 1}

for key <- ~w(ticketIssued exactReadback returned duplicateRefused foreignTicketRefused scrubRefused staleReceiverRefused) do
  assert gauge[key]
end

assert evidence["fullStandingEqualAfterGauge"]
assert tick["station_arrival"] == nil
assert evidence["helicalGaugeStationBinding"] == nil
assert_in_delta tick["realized"]["displacement"], 0.00003125, 1.0e-12

native_gauge = AtRestTableGauge.gauge()
gauge_pose = tick["gauge_pose"]
assert gauge_pose["section"] == native_gauge.section
interval = [tick["road_pose"]["origin"], tick["realized_pose"]["origin"]]

for {path, key} <- [{interval, "effectiveInterval"}, {evidence["road"]["path"], "wholeAcquiredRoad"}] do
  at_a = SeamContacts.finite_course(native_gauge.section, path, "A")
  at_b = SeamContacts.finite_course(native_gauge.section, path, "B")

  for {chart, read} <- [{"a", at_a}, {"b", at_b}] do
    assert read["distinctContacts"] == 0
    assert_in_delta read["nearest"].residual, evidence[key][chart]["nearest"]["residual"], 1.0e-12
  end

  for field <- [:from, :toward, :point, :closest] do
    assert norm(sub(at_a["nearest"][field], CardRelationings.native_point(at_b["nearest"][field], "B"))) <
             1.0e-12
  end

  nearest = at_a["nearest"]
  offset = sub(nearest.point, nearest.closest)
  gauge_basis = Enum.map(~w(tangent side up), &Map.fetch!(gauge_pose, &1))
  [du, dv, dn] = CardThreshold.chart(offset, [0, 0, 0], gauge_basis)
  assert_in_delta du, 0, 1.0e-12
  assert_in_delta dv, 0, 1.0e-12
  assert_in_delta dn, 0.7569923073808846, 1.0e-12
end

IO.puts("Saved HEAD/TAIL, one receipt and one debit agree with acquired Road and reload. The executed finite tick misses in both charts: +0.756992307 EX-TENT.")

mark_evidence =
  "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr176/evidence.json"
  |> File.read!()
  |> Jason.decode!()
  |> get_in(["gauge", "baseline"])

from = get_in(mark_evidence, ["marks", "PARTICULAR", "point"])
toward = get_in(mark_evidence, ["marks", "SIX", "point"])
prior_from = get_in(mark_evidence, ["marks", "FROM", "point"])
assert prior_from == [3, 1.63, -3]
a_basis = [[1, 0, 0], [0, 1, 0], [0, 0, -1]]
origin = CardRelationings.point([0, 0, 0], "B")
b_basis = Enum.map(a_basis, &sub(CardRelationings.point(&1, "B"), origin))
a_components = CardThreshold.chart(sub(toward, from), [0, 0, 0], a_basis)
b_displacement = sub(CardRelationings.point(toward, "B"), CardRelationings.point(from, "B"))
b_components = CardThreshold.chart(b_displacement, [0, 0, 0], b_basis)
assert norm(sub(a_components, b_components)) < 1.0e-12
assert norm(sub(a_components, Enum.map(~w(across up out), &mark_evidence["components"][&1]))) <
         1.0e-12
IO.puts("Archived reciprocal Particular/SIX components #{inspect(b_components)}; original FROM retained.")
