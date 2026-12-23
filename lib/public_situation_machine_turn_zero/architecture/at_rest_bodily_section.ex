defmodule PublicSituationMachineTurnZero.Architecture.AtRestBodilySection do
  @moduledoc "The named bodily comparison and its unresolved supports, with no operationing effect."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardMotor,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    FurnishingSurface,
    OriginatingStanding,
    ProjectioningManifold,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "199f5e34a5354eaaef663561bc6de62da796a9a5"
  @body "Bodily Standing · " <> @authority <> " · specifications"
  @witness "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  @witness_path Path.expand("../../../" <> @witness, __DIR__)
  @external_resource @witness_path
  @archive File.read!(@witness_path) |> Jason.decode!()

  @doc "Compare both archived limbs to the same existing TAMPING target."
  def bilateral(target, face, chart) when chart in ~w(A B) do
    sign = &CardRelationings.point(&1, chart)

    %{
      source: @witness,
      scope: @archive["scope"],
      originating_eye: sign.(@archive["landmarks"]["eye"]),
      target: sign.(target),
      left: hand("L", target, face, chart),
      right: hand("R", target, face, chart),
      installed_seat_to_wrist: nil,
      contact: nil
    }
  end

  defp hand(side, target, face, chart) do
    names = ~w(shoulder elbow wrist fingers)
    landmarks = Enum.map(names, &@archive["landmarks"][side <> &1])
    [shoulder, elbow, wrist, tip] = landmarks
    arm = sub(elbow, shoulder)
    forearm = sub(wrist, elbow)
    hand_axis = sub(tip, wrist)
    extent = norm(hand_axis)
    across = unit(cross(forearm, hand_axis))
    forward = unit(hand_axis)
    extension = unit(forearm)
    up = unit(cross(forward, across))
    axes = [across, up, forward]
    transported = Enum.map(landmarks, &CardRelationings.point(&1, chart))
    returned = Enum.map(transported, &CardRelationings.native_point(&1, chart))
    reach = @archive["hands"]["grip to held Needle"]["outer_reach"]

    %{
      landmarks: Map.new(Enum.zip(names, transported)),
      direction_basis: Enum.map(axes, &ClaspedSections.vector(&1, chart)),
      segment_extents: Enum.map([arm, forearm, hand_axis], &norm/1),
      forearm_comparison_degrees:
        :math.acos(max(-1, min(1, dot(forward, extension)))) * 180 / :math.pi(),
      archive_reach: reach,
      shoulder_to_target: norm(sub(target, shoulder)),
      reach_margin: reach - norm(sub(target, shoulder)),
      inverse_residual: Enum.zip_with(landmarks, returned, &norm(sub(&1, &2))) |> Enum.max(),
      index_origin: nil,
      digit_articulation: nil,
      poses: %{
        filed: aim(wrist, forward, extent, face, chart),
        forearm: aim(wrist, extension, extent, face, chart)
      }
    }
  end

  # FOREARM extends the archived forearm direction by the filed hand extent.
  # This is a bounded PRETEND comparator. The wrist origin never moves.
  defp aim(wrist, axis, extent, face, chart) do
    sign = &CardRelationings.point(&1, chart)
    tip = add(wrist, scale(axis, extent))
    cut = ProjectioningManifold.incidence(face, wrist, axis)

    %{
      origin: sign.(wrist),
      endpoint: sign.(tip),
      direction: ClaspedSections.vector(axis, chart),
      extent: extent,
      cut:
        if(cut,
          do: %{
            point: sign.(cut.point),
            parameter: cut.parameter,
            inside: cut.inside,
            finite: cut.inside and cut.parameter >= 0 and cut.parameter <= extent
          }
        )
    }
  end

  def read do
    table = Computatorium.registration().optics.structural_table
    [x, y, z] = table
    cob = [x, y + 1, z]
    seat = [3, 1, -3]
    foot = [3, 0, -3]
    offset = sub(seat, cob)
    key = add(cob, [0.16, 0, 0])
    a = [table, cob, key]
    down = Enum.map(a, &add(&1, offset))
    b = Enum.map(down, &CardRelationings.point(&1, "B"))
    returned = Enum.map(b, &sub(CardRelationings.native_point(&1, "B"), offset))
    pointing = OriginatingStanding.read()["pointing"]

    %{
      source: @body,
      table: table,
      cob: cob,
      seat: seat,
      foot: foot,
      chord: [table, cob],
      axial_comparison: [foot, seat],
      a: a,
      down: down,
      b: b,
      inverse_residual: Enum.zip_with(a, returned, &norm(sub(&1, &2))) |> Enum.max(),
      optical_comparison: [cob, pointing["origin"]],
      pointing: pointing,
      feet: for(index <- 1..4, do: %{obligation: index, contact: nil})
    }
  end

  def pinning do
    reliable = ProjectioningManifold.reliable()
    seat = get_in(OriginatingStanding.read(), ~w(charts A landmarks seatedSupport))
    opening = FurnishingSurface.geometry(0).seam_center
    into = scale(List.last(reliable["monitor"]["basis"]), -1)
    seat_end = add(seat, scale(into, 0.5))
    translation = sub(opening, seat_end)
    half = [seat, seat_end]
    working_half = Enum.map(half, &add(&1, translation))
    proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())

    tail =
      CollarRegistration.prospective(proposal, %{"nativePin" => reliable["here"]["center"]}, "A")

    [pocket | _] = CardThreshold.source()["pockets"]
    center = CardThreshold.pocket_reference(pocket, [0, 0], "A")["point"]
    basis = pocket["basis"]
    purchase = CardThreshold.resolve([-1, -1, 0], center, basis)

    face =
      Enum.map(
        [[-1, -1, 0], [1, -1, 0], [1, 1, 0], [-1, 1, 0]],
        &CardThreshold.resolve(&1, center, basis)
      )

    [yt | _] = tail["ytTowardYt"]
    [_x, table_height, _z] = Computatorium.registration().optics.finished_table
    difference = table_height - Enum.max(Enum.map(face, &Enum.at(&1, 1)))
    original = half ++ working_half ++ [purchase] ++ tail["ytTowardYt"]
    signed = Enum.map(original, &CardRelationings.point(&1, "B"))
    restored = Enum.map(signed, &CardRelationings.native_point(&1, "B"))

    %{
      half: half,
      translated: working_half,
      translation: translation,
      purchase: purchase,
      radial_extent: norm(sub(purchase, center)),
      face: face,
      normal: List.last(basis),
      receiver_extent: [0.30, 0.20],
      there: tail["ytTowardYt"],
      earlier: tail["xtTowardYt"],
      chord: norm(sub(opening, yt)),
      stations: Enum.map(0..3, &Float.round(difference * &1 / 3, 10)),
      signed: signed,
      inverse_residual: Enum.zip_with(original, restored, &norm(sub(&1, &2))) |> Enum.max()
    }
  end

  def waistband do
    cards = CardMotor.initial()
    proposal = FurnishingSurface.ordinary_proposal(cards)
    state = %{bar_scan: 0, curvature_lock: "from"}
    TransverseRegarding.waistband(Computatorium.reference(), state, proposal)
  end
end
