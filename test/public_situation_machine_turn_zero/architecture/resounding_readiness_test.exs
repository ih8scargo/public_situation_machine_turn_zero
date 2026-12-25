defmodule PublicSituationMachineTurnZero.Architecture.ResoundingReadinessTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestPurchasingReferences,
    CardMotor,
    DirectedHarbor,
    ProjectioningLaw,
    CardRelationings,
    ProjectioningManifold,
    ResoundingReceiver,
    ResoundingReadiness
  }

  test "Weighting stands across reciprocal charts independently of placement and Sounding" do
    reference = %{
      side: "A",
      contact: [1, 2, 3],
      subject: %{source: "signed-section", revision: "term"},
      station: 1
    }

    here = AtRestOnOn.weighting(reference)
    there = AtRestOnOn.weighting(%{reference | side: "B", station: 5})

    assert here.reference == %{machine_piece: 3, cob: 1, conjoint: 4}
    assert there.reference == here.reference
    assert there.regarding.bar_contact == CardRelationings.point(here.regarding.bar_contact, "B")
    assert there.regarding.seat == CardRelationings.point(here.regarding.seat, "B")

    assert there.regarding.collar_axis ==
             Enum.map(here.regarding.collar_axis, &CardRelationings.point(&1, "B"))

    assert there.regarding.subject == here.regarding.subject
    assert here.regarding.station == 1
    assert there.regarding.station == 5
    assert here.affordmenting == "PRETEND" and there.affordmenting == "PRETEND"
    assert here.oag_re_reference == nil and there.oag_re_reference == nil
    refute Map.has_key?(here, :operative)

    assert {:ok, sound} =
             AtRestOnOn.comparison(%{"ratio" => 0.5, "eligible" => true}, %{hz: 440, level: 0.0})

    assert sound["endpoint"] == 220
    assert sound["level"] == 0
    assert sound["standing"] == "prospective"
    assert sound["secure"] == nil
  end

  test "the filed reference remains available before ordered cards exist" do
    reading = ResoundingReadiness.read(%{})
    assert reading.cloth.disposition == "filed source comparison"
    assert reading.cloth.receiving == nil
    assert reading.continuity == nil
    refute reading.twist.applied
    assert reading.twist == ResoundingReadiness.twist(%{})
  end

  test "AT REST reads the registered pivot, separate extents and four Cloth purchases" do
    reading = ResoundingReadiness.read(CardMotor.initial())

    assert reading.bar.middle == %{
             id: "inscription-letter-13",
             glyph: "U",
             index: 13,
             interval: [0.48, 0.52]
           }

    assert reading.bar.extents.bar_extents == 26
    assert reading.bar.extents.letter_extents == 25
    assert reading.bar.extents.ordered_signed_measure == nil
    assert reading.bar.opening.address == [18, 19]
    assert reading.bar.mounting == nil
    assert reading.cloth.disposition == "prepared comparison"
    assert length(reading.cloth.receiving["purchases"]) == 4
    assert reading.cloth.receiving["inverseResidual"] < 1.0e-9
    assert reading.cloth.fitted_support == nil
    assert_in_delta reading.cloth.seat_pan_margin, -0.15, 1.0e-9
    assert reading.continuity == nil
    assert reading.pending_unbuttoning =~ "RE-SOUNDING affords"
    assert reading.twist.degrees == 180
    assert reading.twist == ResoundingReadiness.twist(CardMotor.initial())
    assert reading.wharf.seated.seat == [3, 1, -3]
    assert reading.wharf.seated.along_regarding < 0
    refute reading.wharf.seated.eye["origin"] == reading.wharf.seated.light["origin"]
    assert reading.wharf.e.addresses == [3]
    assert reading.wharf.installed_crossing == nil
    assert reading.twist.receiving_axis == nil
    assert reading.centered_receiver.gauge == nil
    assert reading.centered_receiver.five.a != reading.centered_receiver.seventh.a
    assert reading.centered_receiver.mounting == nil
    fitment = reading.centered_receiver.historical_fitment
    assert_in_delta fitment.table_margin, 0.257631487, 1.0e-9
    assert_in_delta fitment.lower_three_occupied, 0.20, 1.0e-9
    assert_in_delta fitment.horn_margin, -0.020827625303, 1.0e-12
    assert reading.centered_receiver.five_comparison.directed_projection == nil
    refute reading.twist.applied
    assert reading.twist.supported_cup == nil
    assert {:error, refusal} = ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})
    assert refusal =~ "duplicate roll"
  end

  test "literal comparison requires the recipient's current elected range and shares no phrase" do
    source = %{id: "own", text: "Cue", extent: 3, file: %{}, pocket: "two", index: 0, phase: nil}

    pick = %{
      "source" => "own",
      "occasion" => "elected",
      "start" => 1,
      "count" => 3,
      "bearing" => "need-for-provision"
    }

    room = %{"harborLooking" => %{"own" => pick}}
    offer = %{particular: "Cue", extent: [5, 7], turn: 2, reference: "private-grant"}

    assert %{same_text: true, own: %{turn: 0, extent: [1, 3]}, offered: %{turn: 2}} =
             reading = DirectedHarbor.literal_comparison(offer, source, room)

    refute inspect(reading) =~ "Cue"

    assert %{same_text: false} =
             DirectedHarbor.literal_comparison(%{offer | particular: "cue"}, source, room)

    assert DirectedHarbor.literal_comparison(offer, %{source | id: "stale"}, room) == nil
    assert DirectedHarbor.literal_comparison(offer, source, %{}) == nil
  end

  test "the appointed Gauge retains both signed sides and rejects other occurrences" do
    center = [5.498361316135508, 1.63, -0.9558861958891294]

    basis = [
      [-0.20594499088573556, 0, -0.9785635701011324],
      [0, 1, 0],
      [0.9785635701011324, 0, -0.20594499088573556]
    ]

    point_b = &CardRelationings.point(&1, "B")

    {b_basis, reciprocal} =
      {Enum.map(basis, fn [x, y, z] -> [x, z, -y] end), point_b.(center)}

    transfer = %{
      charts: %{
        "A" => %{head: center, head_basis: basis},
        "B" => %{head: reciprocal, head_basis: b_basis}
      },
      terminal: %{turn: 1},
      head: %{turn: 2}
    }

    pocket = "rooming:pretend/01/pocketing/02"

    turn = %{
      "aperture" => pocket,
      "address" => [0.0, 0.0],
      "plane" => ProjectioningManifold.square(center, basis, 4.0)
    }

    eye = %{
      "pocket" => pocket,
      "address" => [0.0, 0.0],
      "A" => %{
        "eye" => [2.9726239686179596, 1.63, -3.0021545403958507],
        "direction" => [0.7770005153529663, 0, 0.6294999596038309]
      }
    }

    reading = ResoundingReceiver.read(transfer, turn, eye)
    assert_in_delta reading.gauge.a.signed, -0.198337116880, 1.0e-9
    assert_in_delta reading.gauge.b.signed, reading.gauge.a.signed, 1.0e-9
    assert_in_delta reading.gauge.prior_eye_signed, 0.630702034831, 1.0e-9
    assert reading.gauge.inverse_residual < 1.0e-9
    assert reading.gauge.fixed_normal.a == List.last(basis)
    assert reading.gauge.material_presentation.a.rolled_normal != reading.gauge.fixed_normal.a
    assert reading.mounting == nil
    assert reading.gauge.intermediate_contacts.bump_assignment == nil
    [positive, negative] = reading.gauge.intermediate_contacts.hands
    assert positive.up.parallel and negative.up.parallel
    assert positive.out.within_native_one and negative.out.within_native_one
    assert positive.out.a == negative.out.a
    assert_in_delta positive.out.parameter, 0.805974445386, 1.0e-9
    assert_in_delta positive.out.incidence, -negative.out.incidence, 1.0e-9
    assert reading.original_cup == [3, 1.81, -3.69]
    refute reading.five_comparison.glass.inside
    refute reading.five_comparison.four.inside
    assert_in_delta hd(reading.five_comparison.four.uv), -0.020456860, 1.0e-9
    assert_in_delta reading.gauge.material_presentation.a.positive_mark_depth, -0.32, 1.0e-9
    assert_in_delta reading.gauge.material_presentation.a.negative_mark_depth, 0.32, 1.0e-9
    assert ResoundingReceiver.read(transfer, %{turn | "address" => [1, 0]}, eye).gauge == nil
  end

  test "coincident PRETEND centers retain orientation and mirrored order without acquiring a fit" do
    ft = [[-1, -1, 0], [1, -1, 0], [1, 1, 0], [-1, 1, 0]]

    tf =
      Enum.map(
        ft,
        &PublicSituationMachineTurnZero.Workshop.RoomRibbon.rotate(&1, [0, 1, 0], :math.pi() / 3)
      )

    [a, b, c, d] = tf

    for chart <- ~w(A B) do
      sign = fn face -> Enum.map(face, &CardRelationings.point(&1, chart)) end
      facing = AtRestPurchasingReferences.prepared_angular(sign.(ft), sign.(tf), chart)

      mirrored =
        AtRestPurchasingReferences.prepared_angular(sign.(ft), sign.([a, d, c, b]), chart)

      assert facing.prepared.separation < 1.0e-9
      assert facing.prepared.center_line == nil
      assert_in_delta facing.prepared.unsigned_degrees, 60, 1.0e-9

      assert facing.prepared.ft_normal_incidence.inside ==
               mirrored.prepared.ft_normal_incidence.inside

      assert facing.furnishing_comparison.signed_cross_component ==
               -mirrored.furnishing_comparison.signed_cross_component

      assert facing.elected == nil
      assert facing.locked == nil
      assert facing.resolved == nil
    end
  end
end
