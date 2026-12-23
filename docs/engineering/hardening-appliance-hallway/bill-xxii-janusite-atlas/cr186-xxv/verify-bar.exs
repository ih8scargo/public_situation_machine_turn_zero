alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings, TheatreStanding}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{_, vars} = Code.eval_file(System.fetch_env!("CR186_BAR_FIXTURE"))
get = &Keyword.fetch!(vars, &1)
"4f57a6c6bb1191b55a23b8592b8563c667c591d2" = build = get.(:build)

auth = fn profile ->
  {:ok, token} =
    PublicSituationMachineTurnZero.Grounding.CoStewardingProfile.authenticate(
      profile.name,
      "synthetic-private-passphrase",
      preserve_standing: true
    )

  %{profile | token: token}
end

a = auth.(get.(:a))
b = auth.(get.(:b))
foreign = get.(:foreign)
row = get.(:row)
cards = get.(:cards)
before = {row.(a), row.(b), row.(foreign)}

reads =
  for {profile, hailing} <- [{a, get.(:at_a)}, {b, get.(:at_b)}] do
    native = cards.(profile)
    turn = TheatreStanding.current_turn(native)
    %{"index" => 1, "reciprocalSuccession" => %{"isolatedExtent" => %{"issued" => 1}}} = turn

    for chart <- ~w(A B), ordinal <- 0..9 do
      role = if chart == "A", do: :ft, else: :tf
      {:ok, selected} = CardMotor.command(native, role, "card", %{"ordinal" => ordinal})
      ^turn = TheatreStanding.current_turn(selected)
      view = CardMotor.view(selected, chart)
      ^ordinal = view.card["ordinal"]
      reference = CardMotor.originating_bar(selected, chart, nil)
      baseline = CardMotor.originating_bar(native, chart, nil)
      true = reference.one == baseline.one and reference.zero == baseline.zero
      true = reference.bar == baseline.bar and reference.five == baseline.five
      {:ok, positive} = CardMotor.regard_bar(selected, reference, "1")
      {:ok, negative} = CardMotor.regard_bar(selected, reference, "-1")
      {:error, :unregistered_bar_station} = CardMotor.regard_bar(selected, reference, "6")
      true = positive.curve.held == negative.curve.held
      true = positive.curve.degrees == -negative.curve.degrees
      true = abs(positive.curve.degrees) == 9

      %{
        ordinal: ordinal,
        chart: chart,
        held: positive.curve.held,
        angles: [positive.curve.degrees, negative.curve.degrees],
        registered_bar_center: reference.bar.center,
        working_bar: reference.bar.working.endpoints,
        structural_five: reference.five.point,
        own_two: hailing.charts[chart].own_two
      }
    end
  end

^before = {row.(a), row.(b), row.(foreign)}

for owner <- reads, {a_face, b_face} <- Enum.zip(Enum.take(owner, 10), Enum.drop(owner, 10)) do
  true =
    norm(
      sub(
        a_face.registered_bar_center,
        CardRelationings.native_point(b_face.registered_bar_center, "B")
      )
    ) < 1.0e-9

  true = norm(sub(a_face.own_two, CardRelationings.native_point(b_face.own_two, "B"))) < 1.0e-9
end

get.(:write).("xxv-bar.json", %{
  executable: build,
  two_owners: true,
  exercised_faces: 20,
  connected: get.(:result),
  native_reads: reads,
  unchanged_authoritative_rows: true
})

IO.puts("CR-186 inherited Bar breakthrough independently verified")
