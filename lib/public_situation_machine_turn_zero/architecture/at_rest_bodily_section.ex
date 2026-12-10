defmodule PublicSituationMachineTurnZero.Architecture.AtRestBodilySection do
  @moduledoc "The named bodily comparison and its unresolved supports, with no operationing effect."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardMotor,
    CardThreshold,
    CollarRegistration,
    Computatorium,
    FurnishingSurface,
    OriginatingStanding,
    ProjectioningManifold,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @authority "199f5e34a5354eaaef663561bc6de62da796a9a5"
  @body "Bodily Standing · " <> @authority <> " · specifications"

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
