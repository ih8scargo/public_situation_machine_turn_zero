defmodule PublicSituationMachineTurnZero.Floatationing.FiveBendTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.CardRelationings
  alias PublicSituationMachineTurnZero.Floatationing.GlassIncidence
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  test "the translated Eye hits a chosen PRETEND FIVE and turns right in the finite Glass frame" do
    read = GlassIncidence.read()
    refute read.filed_eye.finite_glass_hit
    refute read.filed_eye.meeting
    refute read.eye_bar.mounted
    assert read.stop["id"] == "cb:monitor/face/0"
    assert [center, control] = read.bend.candidates
    assert center.id == "center" and control.id == "control"
    assert center.hit.inside and center.hit.parameter > 0
    assert center.section_hit.inside and control.section_hit.inside
    assert center.section_hit.parameter > center.hit.parameter
    assert_in_delta dot(sub(center.pivot, center.hit.point), center.normal), 0.0045, 1.0e-9
    assert_in_delta dot(sub(control.pivot, control.hit.point), control.normal), 0.0045, 1.0e-9
    assert center.pivot != control.pivot
    assert read.bend.signed_angle == -45

    for chart <- ["A", "B"] do
      reference = center.signed[chart]
      assert_in_delta dot(reference.incoming, reference.outgoing), :math.sqrt(0.5), 1.0e-9

      assert norm(sub(CardRelationings.native_point(reference.pivot, chart), center.pivot)) <
               1.0e-9
    end

    assert [short, neutral, long] = center.here
    assert [short.extent, neutral.extent, long.extent] == [0.25, 0.5, 0.75]
    assert neutral.inside
    refute long.inside
    assert Enum.find(center.across, &(&1.extent == 0.5)).inside
    refute Enum.find(control.here, &(&1.extent == 0.5)).inside
  end

  test "Light, filed Eye and aimed PRETEND Ray carry separate finite native course records" do
    %{courses: courses, stop: stop, aimed_i: aimed} = GlassIncidence.read()
    assert length(courses.light) == 6
    assert length(courses.aimed) == 4
    assert courses.filed_eye != courses.aimed
    assert List.last(courses.light).toward == stop["point"]
    assert List.last(courses.aimed).toward == aimed.cut.point

    for [first, second] <- Enum.chunk_every(courses.aimed, 2, 1, :discard) do
      assert first.toward == second.from
      assert first.exit["interface"] == second.entry["interface"]
      assert first.exit["opposite"] == second.entry["id"]
      assert second.entry["opposite"] == first.exit["id"]
    end
  end
end
