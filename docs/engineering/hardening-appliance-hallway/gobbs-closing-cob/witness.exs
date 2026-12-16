# Run from the repository root with MIX_ENV=test mix run --no-start.
# Replay the existing synthetic Motor setup without using a database or writing material.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  CollarRegistration,
  ConjointDiorama,
  FurnishingSurface,
  InauguralComingAboard,
  ResponsiveApproach,
  SameMaterialSource,
  SeventhStaging,
  TheatreStanding,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

fixture_path = "test/cr143_framing_test.exs"

{:defmodule, _, [_, [do: {:__block__, _, forms}]]} =
  fixture_path |> File.read!() |> Code.string_to_quoted!(file: fixture_path)

{:setup_all, _, [[do: setup]]} = Enum.find(forms, &match?({:setup_all, _, _}, &1))
{fixture, _} = Code.eval_quoted(setup, [], __ENV__)
turn = &TheatreStanding.current_turn/1
native = &CardRelationings.native_point(&1, "B")
close = fn x, y -> norm(sub(x, y)) < 1.0e-9 end

read = fn cards ->
  %{binding: binding, turn: current} = SameMaterialSource.read(cards)
  %{phase: phase, mounting: nil, release: nil} = a = AtRestStorybooking.cob(cards, "A")
  %{phase: ^phase, mounting: nil, release: nil} = b = AtRestStorybooking.cob(cards, "B")
  %{turn: index, predecessor: prior, material: material, term: term} = binding
  %{office: office, carried: fraction} = phase

  %{"center" => center, "basis" => basis, "corners" => ordered} = current["plane"]
  election = current["regarding"]

  {^fraction, %{"corners" => source}, source_local, axes, partition, carried} =
    TraversalingPurchase.seventh_transfer(center, basis, election)

  true = carried == a.seventh and ordered == a.reference
  true = Enum.map(b.seventh, native) |> Enum.zip_with(a.seventh, close) |> Enum.all?()
  true = Enum.map(b.reference, native) |> Enum.zip_with(ordered, close) |> Enum.all?()
  true = close.(native.(b.pin), a.pin) and close.(native.(b.tail), a.tail)
  true = close.(native.(List.last(b.yt_toward_yt)), List.last(a.yt_toward_yt))
  {:ok, %{"inverse" => residual}} = AtRestStorybooking.replay(current)

  opening =
    CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], current, "A")

  %{
    turn: index,
    predecessor: prior,
    opening: a.opening,
    phase: phase,
    material: material,
    term: term,
    file: binding.file,
    folder: binding.folder,
    accepted_count: binding.reservation.extent,
    pin: a.pin,
    head: a.head,
    tail: a.tail,
    screen: %{center: center, basis: basis, ordered: ordered},
    seventh: %{
      office: office,
      fraction: fraction,
      source: source,
      source_local: source_local,
      axes: axes,
      signed_depth: get_in(election, ["surfacing", "depth"]),
      partition: partition,
      carried: carried,
      inverse: residual
    },
    collar: %{
      ordered_yt: a.yt_toward_yt,
      ordered_xt: a.xt_toward_yt,
      cup_source: opening["cupToCollar"]["sailclothSource"],
      inverse: opening["cupToCollar"]["inverseResidual"],
      matched_attachment: opening["valve"]["matchedAttachment"]
    },
    offsets: a.plane,
    inverse: max(a.inverse, b.inverse)
  }
end

first = read.(fixture.first)
retained = read.(fixture.paired)
fresh = read.(fixture.whole)
true = first.opening == retained.opening and fresh.opening == fresh.turn
true = first.tail == retained.pin and retained.tail == fresh.pin
true = first.seventh.carried == retained.seventh.carried
true = first.collar.ordered_yt == retained.collar.ordered_yt
true = Enum.all?([first, retained, fresh], &is_nil(&1.seventh.partition))

# A live pose can move or lose the Tip after acquisition while the held source,
# carried boundaries and Collar stay the same. Give the coordinate-preserving
# control a different valid Pointer direction and origin, without minting a receipt.
pointed = fixture.observe.(fixture.ready, "point", %{"x" => 180, "y" => 250})
pivoted = fixture.observe.(pointed, "tip-table", %{"delta" => 30})
drafted = fixture.draft.(pivoted, "THIRD · synthetic String", 2)
pose = ResponsiveApproach.restore(get_in(pointed, ["native", "A"]))
%{pointer: %{tip: [x, y, z], extent: extent, cob: origin} = pointer} = pose
new_origin = [x - extent, y, z]
false = origin == new_origin

substituted = put_in(pointed, ["native", "A"], %{pose | pointer: %{pointer | cob: new_origin}})
absent = put_in(pointed, ["native", "A"], %{pose | pointer: nil})
true = Enum.all?([pivoted, drafted, substituted, absent], &(turn.(&1) == turn.(pointed)))

poses =
  for {name, cards} <- [
        pointed: pointed,
        pivoted: pivoted,
        drafted: drafted,
        substituted: substituted,
        absent: absent
      ],
      into: %{} do
    a = AtRestStorybooking.cob(cards, "A")
    b = AtRestStorybooking.cob(cards, "B")
    true = a.seventh == retained.seventh.carried and a.yt_toward_yt == retained.collar.ordered_yt
    nil = a.mounting
    nil = a.release
    nil = a.following.debit
    true = is_nil(a.following.tip) or close.(native.(b.following.tip), a.following.tip)
    {name, %{tip: a.following.tip, fifth: a.following.fifth, table_degrees: a.following.degrees}}
  end

true = poses.pointed.tip == poses.substituted.tip
nil = poses.absent.tip
true = poses.pivoted.table_degrees == 30

mutations = [
  material: fn t -> put_in(t, ~w(reciprocalSuccession material), "substitute") end,
  term: fn t -> put_in(t, ~w(reciprocalSuccession stringingCustody term), "substitute") end,
  turn: fn t -> Map.update!(t, "index", &(&1 + 1)) end,
  phase: fn t -> update_in(t, ~w(deformation fraction), &(&1 + 0.001)) end,
  winding: fn t -> update_in(t, ~w(deformation carried), &Enum.reverse/1) end,
  predecessor: fn t -> put_in(t, ~w(reciprocalSuccession predecessor material), "substitute") end,
  tail: fn t -> put_in(t, ~w(reciprocalSuccession headTail tail point), [0, 0, 0]) end,
  file: fn t ->
    put_in(t, ~w(reciprocalSuccession authoredMarks source descriptor revision), "substitute")
  end
]

for {_, change} <- mutations, face <- ~w(A B) do
  cards = update_in(fixture.paired, ["traversaling_purchase", "turns", Access.at(-1)], change)
  nil = AtRestStorybooking.cob(cards, face)
end

for face <- ~w(A B) do
  start = ConjointDiorama.framing(fixture.paired, face)
  true = ConjointDiorama.framing(fixture.ordinary, face).floor == start.floor
  true = ConjointDiorama.framing(fixture.whole, face).floor == start.ceiling
end

# The existing Bar fold is actually staged, admitted and stored on the next
# TURN. Reverse its signed station in two isolated runs of the same draft.
staged_folds =
  for station <- [-3, 3] do
    cards = fixture.observe.(fixture.ready, "roundabout", %{"delta" => -1.25})
    cards = fixture.observe.(cards, "bar-regarding", %{"station" => to_string(station)})
    responsive = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    token = SeventhStaging.token(cards, responsive)
    true = is_binary(token)

    {:ok, staged} =
      CardMotor.command(cards, :ft, "stage_seventh", %{
        "holding" => "test",
        "token" => token,
        "regarding" => responsive
      })

    reading = SeventhStaging.current(staged)
    true = turn.(staged) == turn.(cards)
    true = reading["inherited"]["turn"] == retained.turn
    true = reading["inherited"]["material"] == retained.material
    true = reading["station"] == station
    false = reading["readings"]["A"]["valve"]["matched"]
    false = reading["readings"]["B"]["valve"]["matched"]

    drafted = fixture.draft.(staged, "THIRD · synthetic String", 2)
    proposal = FurnishingSurface.ordinary_proposal(drafted, responsive.yaw)

    args = %{
      "holding" => "test",
      "bearing" => responsive.yaw,
      "token" => FurnishingSurface.token(drafted, proposal),
      "staging" => SeventhStaging.id(reading)
    }

    {:error, _} = CardMotor.command(drafted, :ft, "surface_open", %{args | "staging" => "0"})
    {:ok, opened} = CardMotor.command(drafted, :ft, "surface_open", args)
    %{"staged" => ^reading} = SeventhStaging.acquired(opened)
    %{seventh: seventh, opening: opening} = read.(opened)
    true = opening == 3

    %{
      station: station,
      bearing: responsive.yaw,
      fold_degrees: reading["foldDegrees"],
      stage_fraction: reading["fraction"],
      stage_occasion: reading["occasion"],
      inherited_turn: reading["inherited"]["turn"],
      admitted_turn: turn.(opened)["index"],
      valve_attached: false,
      seventh: seventh
    }
  end

[left_fold, right_fold] = staged_folds
true = left_fold.fold_degrees == -right_fold.fold_degrees
true = left_fold.stage_fraction == right_fold.stage_fraction
true = left_fold.seventh == right_fold.seventh

IO.puts(
  Jason.encode!(%{
    openings: [first, retained, fresh],
    staged_folds: staged_folds,
    poses: poses,
    refused_in_both_charts: Keyword.keys(mutations),
    equal_coordinate_substitution_keeps_separate_pointer: true,
    original_whole_only: true
  })
)
