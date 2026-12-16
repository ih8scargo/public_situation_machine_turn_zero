# Run from the repository root with MIX_ENV=test mix run --no-start.
# These synthetic comparisons leave the ordinary source and receipt producers intact.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  ConjointDiorama,
  FurnishingSurface,
  InauguralComingAboard,
  ProjectioningManifold,
  ResponsiveApproach,
  SameMaterialSource,
  TheatreStanding,
  TwoZeroLocalities
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{:defmodule, _, [_, [do: {:__block__, _, forms}]]} =
  "test/cr143_framing_test.exs" |> File.read!() |> Code.string_to_quoted!()

{:setup_all, _, [[do: setup]]} = Enum.find(forms, &match?({:setup_all, _, _}, &1))
{fixture, _} = Code.eval_quoted(setup, [], __ENV__)

current = &TheatreStanding.current_turn/1

command = fn cards, operation ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, %{"holding" => "test"})
  next
end

seated = CardMotor.initial() |> command.("take_seat") |> command.("puff_seat")
nil = current.(seated)
origins = Enum.map(~w(A B), &TwoZeroLocalities.read("origins", &1, seated))

Enum.each(origins, fn source ->
  %{seat_taking: %{half_extent: 0.5, current_puff: true}, issuing_comparison: issue} = source
  %{actual_issuing_point: nil, actual_issuing_basis: nil, installed_receiver: nil} = issue
end)

[_, pocket | _] = InauguralComingAboard.pockets(InauguralComingAboard.prepared())
fresh = current.(fixture.whole)
prior = fresh["precedingPlane"]
address = fresh["address"]
election = fresh["regarding"]
expected = fresh["plane"]
true = pocket["key"] == fresh["aperture"]

# Change one earlier operand at a time. Keep the elected Pocketing and bearing.
rotated_basis =
  Enum.map(prior["basis"], &RoomRibbon.rotate(&1, [1.0, 0, 0], 37 * :math.pi() / 180))

rotated = ProjectioningManifold.square(prior["center"], rotated_basis, prior["extent"])
shifted = ProjectioningManifold.square([2.75, 5.25, -1.75], prior["basis"], prior["extent"])
ordinary = ConjointDiorama.receiving(pocket, address, election, prior)
ordinary_rotated = ConjointDiorama.receiving(pocket, address, election, rotated)
ordinary_shifted = ConjointDiorama.receiving(pocket, address, election, shifted)

max_gap = fn a, b ->
  Enum.zip_with(a, b, fn x, y -> norm(sub(x, y)) end) |> Enum.max()
end

ordinary_delta = max_gap.(ordinary["corners"], ordinary_rotated["corners"])
true = max_gap.(ordinary["corners"], expected["corners"]) < 1.0e-9
true = ordinary_delta < 1.0e-9
false = ordinary["basisFromPreceding"] == ordinary_rotated["basisFromPreceding"]
true = ordinary["corners"] == ordinary_shifted["corners"]
false = ordinary["from"] == ordinary_shifted["from"]

# Exercise the existing prepared conjoint geometry as a positive sensitivity control.
pin = hd(origins).seat_taking.axial_zero.native

conjoint =
  Map.put(election, "conjoint", %{
    "pin" => pin,
    "purchase" => %{"axis" => [0, 1, 0], "signedDegrees" => 0}
  })

a = ConjointDiorama.receiving(pocket, address, conjoint, prior)
b = ConjointDiorama.receiving(pocket, address, conjoint, rotated)
delta = max_gap.(a["corners"], b["corners"])
true = delta > 1.0e-6
true = a["center"] == b["center"] and a["from"] == b["from"]
true = a["needle"]["axis"] == b["needle"]["axis"]

# The acquired readers consume these synthetic snapshots through their usual read paths.
replace = fn cards, path, value ->
  put_in(cards, ["traversaling_purchase", "turns", Access.at(-1) | path], value)
end

borrowed =
  replace.(fixture.whole, ["plane", "corners"], current.(fixture.first)["plane"]["corners"])

false = fresh["plane"]["corners"] == current.(fixture.first)["plane"]["corners"]
nil = SameMaterialSource.read(borrowed)

earlier_basis_only = replace.(fixture.whole, ["precedingPlane", "basis"], rotated_basis)
before = SameMaterialSource.read(fixture.whole)
after_basis = SameMaterialSource.read(earlier_basis_only)

ancestry_metadata = %{
  accepts_changed_preceding_basis: not is_nil(after_basis),
  binding_token_unchanged: after_basis && before.binding.token == after_basis.binding.token
}

reads =
  Enum.map([fixture.first, fixture.paired, fixture.whole], fn cards ->
    %{binding: bound} = SameMaterialSource.read(cards)
    a = AtRestStorybooking.cob(cards, "A")
    b = AtRestStorybooking.cob(cards, "B")
    true = a.turn == b.turn and a.phase == b.phase

    [:seventh, :reference, :second_xt]
    |> Enum.each(fn key ->
      native = Enum.map(b[key], &CardRelationings.native_point(&1, "B"))
      true = max_gap.(a[key], native) < 1.0e-9
    end)

    %{
      turn: a.turn,
      opening: a.opening,
      phase: a.phase,
      term: bound.term,
      material: bound.material,
      pin: a.pin,
      tail: a.tail,
      live_tip: a.following.tip,
      fifth_to_second_yt: norm(sub(a.plane.fifth, a.plane.second_yt)),
      inverse: max(a.inverse, b.inverse)
    }
  end)

# The candidate carries actual time-ordered inaugural and opening events.
# Legacy readbacks still provide their held receiver with no such lineage.
first_xt = fn cards, chart ->
  case AtRestStorybooking.cob(cards, chart) do
    nil -> nil
    read -> Map.get(read, :first_xt_lineage)
  end
end

lineage =
  Enum.map([fixture.first, fixture.paired, fixture.whole], fn cards ->
    case first_xt.(cards, "A") do
      nil ->
        nil

      a ->
        b = first_xt.(cards, "B")
        true = a.seat_occasion < a.confirmation and a.confirmation < a.receiver_occasion
        true = a.fold == nil and b.fold == nil
        true = a.receiver_corners == AtRestStorybooking.cob(cards, "A").reference
        true = b.receiver_corners == AtRestStorybooking.cob(cards, "B").reference
        true = Enum.map(a.first_xt, &CardRelationings.point(&1, "B")) == b.first_xt
        true = Enum.map(a.zero_to_one, &CardRelationings.point(&1, "B")) == b.zero_to_one
        Map.take(a, [:seat_occasion, :confirmation, :receiver_occasion, :fold])
    end
  end)

# A changed preceding frame can no longer sustain the candidate lineage
# even when the older ordinary material read still accepts the held receiver.
nil = first_xt.(earlier_basis_only, "A")
nil = first_xt.(earlier_basis_only, "B")

[one, two, three] = reads
true = one.opening == two.opening and three.opening == 3
true = one.tail == two.pin and two.tail == three.pin

IO.puts(
  Jason.encode!(%{
    originating_seat_turn: 0,
    direction: hd(origins).seat_taking.prospective_needle,
    occupied_displacement: hd(origins).seat_taking.cushion.occupied_displacement,
    ordinary_rotation_max_corner_gap: ordinary_delta,
    ordinary_shift_max_corner_gap: max_gap.(ordinary["corners"], ordinary_shifted["corners"]),
    prepared_conjoint_max_corner_gap: delta,
    borrowed_receiver_refused: true,
    ancestry_metadata: ancestry_metadata,
    first_xt_lineage: lineage,
    apertures: reads
  })
)
