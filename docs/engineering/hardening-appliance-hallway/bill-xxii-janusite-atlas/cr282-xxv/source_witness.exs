defmodule BillXXVCR282Witness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    CubicalFaceRegistration,
    FurnishingSurface,
    HeadTailRegistration,
    HelicalNext,
    InscriptionResolution,
    ProjectioningLaw,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Floatationing.{CageRegarding, Diorama, FiveBend}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9

  # Call on the production LiveView reply in the exact prior authenticated fixture.
  def verify_centered(clip, stage, optical) do
    read = clip.oag.centered_course
    assert read.chart == stage.chart
    assert read.return == stage.center.corners
    assert read.held_center == stage.center.point
    assert read.material_effect == :none and read.restep == :held

    assert Enum.map(read.sides.sides, & &1.id) == [:within_voice, :across_cage]
    misses = List.last(read.sides.sides).original_through_alongs

    for {ray, expected} <- [
          {misses.regarding, -0.131732728352},
          {misses.projectioning, -0.634146139491}
        ] do
      assert ray.forward.status == :behind_origin
      refute ray.forward.inside
      assert_in_delta ray.forward.parameter, expected, @tolerance
    end

    assert read.optical.actual_occupied_passage == nil
    assert read.table.mounted_support == nil
    assert length(read.table.around_about) == 4
    assert read.table.around_about != read.table.surrounding_square

    fold = read.fold
    assert_in_delta fold.developed, 0.20, @tolerance
    assert_in_delta fold.direct, 0.184775906502, @tolerance
    assert_in_delta fold.signed_axis_dot, :math.sqrt(0.5), @tolerance
    assert_in_delta fold.perpendicular_reference_direct, 0.141421356237, @tolerance
    assert fold.inverse == Enum.reverse(fold.path)
    assert fold.handover.actual == nil
    assert fold.structural_purchase.mounted_receiver == nil
    assert read.remainder.sampled_rounded == 3.21
    assert read.remainder.analytic_rounded == 3.22
    assert read.remainder.matched_table_occurrence == nil
    assert read.elevation.offices == optical.cob.elevation_offices
    assert read.elevation.stanchion.mounted == nil

    for office <- [:near_actual, :down_under_originating_actual, :down_under_upstanding_actual],
        do: assert(read.elevation.offices[office].actual == nil)

    assert [appointment, wall] = read.down_under
    assert appointment.office == :appointmenting and wall.office == :longhouse_gallery_wall
    assert appointment.source != wall.source and appointment.receiver != wall.receiver
    assert appointment.direction.vector != wall.direction.vector

    for course <- read.down_under do
      assert course.actual_incidence == nil
      assert course.out_reading.return == course.out_reading.before
      assert course.out_reading.effect == :none
    end

    assert read.prepared_head.actual_applied == nil
    assert read.prepared_head.own_tail.confirmation == nil

    if optical.selected.id == "center" do
      IO.inspect(
        %{
          chart: read.chart,
          fold: Enum.map(fold.arms, & &1.vector),
          stanchion: Map.take(read.elevation.stanchion, [:groundward_section, :monitor_section]),
          down_under:
            Enum.map(
              read.down_under,
              &Map.take(&1, [:office, :source, :receiver, :direction, :prepared_cut])
            )
        },
        label: "CR-282 exact changed ordinary centered read"
      )
    end
  end

  # Bind the semantic workshop to the actual elected FIVE response. The new
  # role map is an explicit PRETEND comparison, so it cannot issue a receipt.
  def verify_original_offices(five, stage) do
    local = five.purchase_section.station_registration
    head = local.head_first
    assert head.receipt == five.receipt
    assert head.comparison.status == :pretend and head.comparison.degrees == 180
    assert head.comparison.inverse_error < @tolerance
    refute head.head_applied
    assert head.same_pin.own_acquired_tail == nil
    assert head.same_pin.provisional == nil and head.same_pin.confirmed == nil
    assert head.same_pin.next_pin == nil
    live = five.purchase_section.zero_i

    assert [%{glyph: "0", letter: head_id}, %{glyph: "I", letter: tail_id}] = live.offices
    assert {head_id, tail_id} == {"I11", "I16"}
    assert live.receiver == nil and live.lock_receipt == nil

    chart = stage.chart
    sheet = live.charts[chart]
    assert [head, tail] = sheet.endpoints
    assert sheet.reciprocal == [tail, head]
    assert sheet.endpoint_source == stage.station_registration.head_tail.tf_prepared.road
    assert length(sheet.near) == 4 and length(sheet.far) == 4
    assert sheet.near != sheet.far

    assert Enum.map(sheet.filed_toes.ordered, &{&1.letter, &1.office}) == [
             {"inscription-letter-11", "Leading"},
             {"inscription-letter-11", "Trailing"},
             {"inscription-letter-16", "Leading"},
             {"inscription-letter-16", "Trailing"}
           ]

    references = %{
      head_letter: %{codepoint: 0x004F, endpoint: head, source: head_id},
      tail_letter: %{codepoint: 0x0049, endpoint: tail, source: tail_id},
      zero: %{codepoint: 0x0030, refers_to: :head_letter},
      one: %{codepoint: 0x0031, refers_to: :tail_letter},
      plus: %{codepoint: 0x002B, binding: sheet.crossing.lock_receipt}
    }

    for {placeholder, original, point} <- [
          {:zero, :head_letter, head},
          {:one, :tail_letter, tail}
        ] do
      assert references[placeholder].refers_to == original
      assert references[original].endpoint == point
      refute Map.has_key?(references[placeholder], :endpoint)
    end

    assert references.plus.binding == nil
    assert live.toes.ordered == nil
    assert sheet.crossing.opposite_receiver == nil
    assert five.purchase_section.engaging_menting.material_point == nil
    assert stage.station_registration.actual_datum.knowledge == :unknown
    assert stage.turn == 0
  end

  def verify_ordered_road(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    registration = HeadTailRegistration.read(proposal, road, nil)
    terminal = registration["roadTerminal"] || registration
    tail = terminal["tail"]
    points = Enum.take(Enum.dedup(road["path"]), -3)
    assert [incoming, bend, outgoing] = points
    bpoints = Enum.map(points, &CardRelationings.point(&1, "B"))
    [a, b, c] = bpoints
    u = unit(sub(b, a))
    v = unit(sub(c, b))
    angle = :math.atan2(norm(cross(u, v)), dot(u, v)) * 180 / :math.pi()
    assert_in_delta angle, tail["precedingBendDegrees"], @tolerance
    assert norm(sub(b, tail["charts"]["B"]["from"])) < @tolerance
    assert norm(sub(c, tail["charts"]["B"]["point"])) < @tolerance
    assert norm(sub(CardRelationings.native_point(a, "B"), incoming)) < @tolerance
    assert norm(sub(CardRelationings.native_point(b, "B"), bend)) < @tolerance
    assert norm(sub(CardRelationings.native_point(c, "B"), outgoing)) < @tolerance
    assert TheatreStanding.current_turn(cards) == nil
    assert {:error, refusal} = HelicalNext.onward(cards)
    assert refusal =~ "acquired source"

    IO.inspect(%{a: points, b: bpoints, bend_degrees: angle},
      label: "CR-282 prepared ordered Road bend"
    )
  end

  test "B half approach, native chart and finite reversal retain their own scopes" do
    assert %{cubical: 6, contiguous_square: 4, re_step_here: 0.5, re_step_over_across: 0.5} =
             Computatorium.measures()

    # Exact source direction and duration are not promoted to a mounted move.
    for chart <- ~w(B A) do
      up = ClaspedSections.vector([0, 1, 0], chart)
      out = ClaspedSections.vector([0, 0, 1], chart)
      approaching = RoomRibbon.rotate(out, up, :math.pi())
      assert norm(add(approaching, out)) < @tolerance
      assert norm(sub(RoomRibbon.rotate(approaching, up, -:math.pi()), out)) < @tolerance
      if chart == "B", do: assert(up == [0, 0, -1])

      valve = ClaspedSections.valve_partition(ClaspedSections.valve(), [0.0, 0.01, 0.04])
      [from, toward] = valve.endpoints
      [a, b] = Enum.map([from, toward], &CardRelationings.point(&1, chart))

      for cut <- valve.cuts do
        assert_in_delta cut.forward + cut.returning, 1, @tolerance
        signed = CardRelationings.point(cut.point, chart)
        assert norm(sub(add(a, scale(sub(b, a), cut.forward)), signed)) < @tolerance
        assert norm(sub(add(b, scale(sub(a, b), cut.returning)), signed)) < @tolerance
      end

      assert valve.mounted == nil
    end
  end

  test "the pre-existing O/ZERO and I trials keep codepoint-independent exact geometry" do
    marks = FiveBend.marks()

    for chart <- ~w(B A) do
      read = marks.charts[chart]
      refute read.letter_o == read.numeral
      assert_in_delta read.common_height, 0, @tolerance
      assert_in_delta read.height_miss, 0.01, @tolerance
      assert read.nominal.inside and read.nominal.down
      refute read.lateral_miss.inside
      refute read.backwards.down
    end

    assert Enum.map(["O", "0", "I", "1", "+"], fn <<cp::utf8>> -> cp end) ==
             [0x004F, 0x0030, 0x0049, 0x0031, 0x002B]
  end

  test "original civic Cage, native EIGHT and Helical station are separate and keep exact refusals" do
    ref = CageRegarding.reference(Diorama.build())
    civic = InscriptionResolution.curved_cage("inscription-letter-18")
    assert civic["id"] == "inscription-letter-18"
    assert n = civic["native"]["leadingToe"]
    b = CardRelationings.point(n, "B")
    assert norm(sub(CardRelationings.native_point(b, "B"), n)) < @tolerance

    helix = HelicalNext.reference()
    station_a = HelicalNext.regarding_station(helix, "A", 13)
    station_b = HelicalNext.regarding_station(helix, "B", 13)
    assert station_b.stations == Enum.to_list(0..16)
    assert station_b.station.index == 13

    assert norm(
             sub(
               CardRelationings.native_point(station_b.station.point.regarded, "B"),
               station_a.station.point.a
             )
           ) < @tolerance

    for chart <- ~w(B A) do
      registration = CubicalFaceRegistration.read(civic, chart)
      assert registration.toes.leading.face == "inscription-letter-18/leading-rim"
      assert registration.toes.trailing.face == "inscription-letter-18/trailing-rim"
      assert registration.toes.leading.point == CardRelationings.point(n, chart)
      assert [rim] = Enum.filter(registration.faces, &(&1.id == registration.toes.leading.face))
      assert length(rim.ordered_four) == 4 and rim.inverse_residual < @tolerance

      request = %{
        "census" => ref.summary["sourceDigest"],
        "chart" => chart,
        "address" => "EIGHT/0/0/0",
        "face" => "EIGHT/0/0/0/face/X/1",
        "direction" => "reciprocal"
      }

      assert %{status: :ok, out_reading: paired} = CageRegarding.read_with_return(request, ref)
      assert paired.before == paired.after and paired.before == paired.return
      assert paired.effect == :none

      assert %{status: :boundary, out_reading: exterior} =
               CageRegarding.read_with_return(%{request | "face" => "EIGHT/0/0/0/face/X/-1"}, ref)

      assert exterior.disposition.knowledge == :known
      assert exterior.after == nil and exterior.return == exterior.before

      substitute = %{request | "face" => "inscription-letter-18/leading-rim"}
      refute match?(%{status: :ok}, CageRegarding.read_with_return(substitute, ref))

      read = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
      assert %{obligations: obligations} = ProjectioningLaw.requirement_status(read, chart)
      assert length(obligations) == 5
      assert Enum.all?(obligations, &(&1.installed == :unbound))
      assert {:error, reasons} = ProjectioningLaw.require_integrated(read)
      assert length(reasons) == 5
    end

    assert {:error, reason} = HelicalNext.onward(CardMotor.initial())
    assert reason =~ "acquired source"
  end
end
