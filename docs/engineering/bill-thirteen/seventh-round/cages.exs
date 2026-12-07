# Read-only AT REST audit from the exact Sixth checkout.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Floatationing.Diorama
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

bounds = Computatorium.native_world()["eight"]
[low, high] = bounds
assert sub(high, low) == [8.0, 8.0, 8.0]
assert Diorama.build().eight.bounds == bounds
assert Diorama.build().eight.address_count == 512

cells = for x <- 0..7, y <- 0..7, z <- 0..7, do: Diorama.address([x, y, z])
assert length(Enum.uniq_by(cells, & &1.id)) == 512
assert length(Enum.uniq_by(cells, & &1.center)) == 512
assert is_nil(Diorama.address([-1, 0, 0]))
assert is_nil(Diorama.address([0, 8, 0]))

# Candidate grid interfaces, derived from the unit address intervals. Their
# geometry gives no constitutional face, stitch, or SEAM assignment.
faces =
  for cell <- cells, axis <- 0..2, side <- [0, 1] do
    coordinate = Enum.at(cell.indices, axis) + side
    {{axis, List.replace_at(cell.indices, axis, coordinate)}, {cell.id, side}}
  end
  |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))

assert Enum.all?(faces, fn
         {_, [{_, a}, {_, b}]} -> a != b
         {_, [{_, _}]} -> true
         _ -> false
       end)

boundary = Enum.count(faces, fn {_, occupants} -> length(occupants) == 1 end)
shared = Enum.count(faces, fn {_, occupants} -> length(occupants) == 2 end)
assert boundary == 384
assert shared == 1344

reciprocal_residual =
  Enum.map(cells, fn %{center: native} ->
    shown = CardRelationings.point(native, "B")
    norm(sub(native, CardRelationings.native_point(shown, "B")))
  end)
  |> Enum.max()

assert reciprocal_residual < 1.0e-9

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
assert proposal["bearing"] == 0
assert is_nil(proposal["draftDigest"])
assert length(InscriptionResolution.curved_cages()) == 25
assert length(CardMotor.source()["cages"]) == 25

reference = Computatorium.reference()
state = ResponsiveApproach.initial()

orders =
  for station <- [-3, 0, 1] do
    selection =
      ResponsiveApproach.command(state, "bar-regarding", %{
        "station" => Integer.to_string(station)
      })

    a = TransverseRegarding.read(reference, selection, proposal, "A")
    b = TransverseRegarding.read(reference, selection, proposal, "B")
    assert b["order"] == Enum.reverse(a["order"])

    %{
      station: station,
      fold_degrees: a["foldDegrees"],
      signed_normal: a["signedNormal"],
      order_a: a["order"],
      order_b: b["order"]
    }
  end

assert Enum.map(orders, & &1.order_a) == [
         ["FOUR", "THREE"],
         ["THREE", "FOUR"],
         ["THREE", "FOUR"]
       ]

[seam | _] = CardThreshold.source()["seam"]["halfSections"]
[quarter | _] = CardThreshold.source()["paths"]["c-seam-quarter"]
[opening | _] = CardThreshold.source()["paths"]["c-cage"]

IO.puts(
  Jason.encode!(
    %{
      bounds: bounds,
      addressed_cells: length(cells),
      first_cell: hd(cells),
      last_cell: List.last(cells),
      axis_derived_faces: %{
        side_instances: 6 * length(cells),
        exterior: boundary,
        shared: shared,
        unique: map_size(faces)
      },
      address_center_inverse_residual: reciprocal_residual,
      curved_cage_count: length(InscriptionResolution.curved_cages()),
      source_cage_positions: length(CardMotor.source()["cages"]),
      initial_bearing: proposal["bearing"],
      signed_order_controls: orders,
      first_half_section_anchor: hd(seam["path"]),
      quarter_anchor: hd(quarter),
      cage_opening_witness_first_vertex: hd(opening),
      prepared_tail: ProjectioningManifold.prospective_tail(nil)
    },
    pretty: true
  )
)
