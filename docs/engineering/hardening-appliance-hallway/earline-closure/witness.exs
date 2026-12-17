# Run at the named executable root with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestScene,
  AtRestStorybooking,
  AtRestSuccessor,
  CardMotor,
  CardThreshold,
  FurnishingSurface,
  InauguralComingAboard,
  ResponsiveApproach,
  SeventhStaging,
  TheatreStanding
}

{:defmodule, _, [_, [do: {:__block__, _, forms}]]} =
  "test/cr143_framing_test.exs" |> File.read!() |> Code.string_to_quoted!()

{:setup_all, _, [[do: setup]]} = Enum.find(forms, &match?({:setup_all, _, _}, &1))
{fixture, _} = Code.eval_quoted(setup, [], __ENV__)

command = fn cards, operation, data ->
  CardMotor.command(cards, :ft, operation, Map.put_new(data, "holding", "test"))
end

current = &TheatreStanding.current_turn/1
section = &AtRestStorybooking.cob/2

token = fn cards ->
  FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards))
end

prior = fixture.paired
pointed = fixture.observe.(fixture.ready, "point", %{"x" => 180, "y" => 250})
pivot = fixture.observe.(pointed, "tip-table", %{"delta" => 30})
returned = fixture.observe.(pivot, "return", %{})
true = current.(prior) == current.(pivot)
true = current.(prior) == current.(returned)

for side <- ~w(A B) do
  original = section.(prior, side)
  prospective = section.(pivot, side)
  true = original.following.table != prospective.following.table
  signed = ~w(turn opening reference seventh two three pin head tail yt_toward_yt)a
  true = Map.take(original, signed) == Map.take(prospective, signed)
  nil = prospective.following.debit
end

{:error, _} =
  command.(pivot, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(pivot),
    "action" => "pretend-miss",
    "pivot" => 0,
    "along" => 0
  })

tongues =
  for side <- ~w(A B), index <- 0..2 do
    {:ok, sampled, _, reading} =
      CardThreshold.change(prior, side, "tongue_sample", %{"index" => index})

    true = Map.delete(sampled, "views") == Map.delete(prior, "views")
    true = current.(sampled) == current.(prior)
    true = reading == Enum.at(CardThreshold.source()["tongue"]["chartSamples"], index)
    {side, index}
  end

{:error, _} = CardThreshold.change(prior, "A", "tongue_sample", %{"index" => 3})

{:ok, on} = AtRestOnOn.begin(fixture.third, fixture.sources, "test", 1)
{:error, _} = AtRestOnOn.begin(fixture.third, fixture.sources, "foreign", 1)

sound = fn state -> AtRestOnOn.sound(state, 1, %{"token" => state.token}) end
{:error, _} = sound.(on)

movement = %{
  "operation" => "move",
  "station" => 1,
  "point" => on.instrument.bar.center,
  "source" => on.instrument.bar.source,
  "side" => "A",
  "token" => on.token
}

{:ok, moved, %{selectioning: %{sound: "THUMP/CLUNK"}}} = AtRestOnOn.operate(on, 1, movement)
{:error, _} = AtRestOnOn.operate(moved, 1, movement)
{:error, _} = AtRestOnOn.sound(moved, 1, %{"token" => on.token})
{:ok, ^moved, %{sound: comparison}} = sound.(moved)
{:ok, ^moved, %{sound: ^comparison}} = sound.(moved)
1 = comparison["station"]
true = comparison["ratio"] > 0
true = comparison["source"] == moved.subject.source
true = comparison["revision"] == moved.subject.revision

closure = fn state, cards, action, value ->
  AtRestOnOn.closure(state, 1, cards, "test", %{
    "token" => state.token,
    "action" => action,
    "value" => value
  })
end

{:ok, opened, opening} = closure.(moved, fixture.third, "begin", nil)
[:closure, :token] = opening |> Map.keys() |> Enum.sort()
{:error, _} = sound.(opened)

footings =
  for relation <- ~w(within alongside), which <- ~w(first second) do
    {:ok, chosen, _} = closure.(opened, fixture.third, "arrange", relation)
    {:ok, fitted, result} = closure.(chosen, fixture.third, "fit", which)
    [:closure, :token] = result |> Map.keys() |> Enum.sort()
    ^relation = result.closure.sequence.arrangement
    nil = result.closure.sequence.receipt
    {:error, _} = closure.(fitted, fixture.third, "entry", nil)
    {:error, _} = closure.(fitted, fixture.whole, "half", nil)
    {:error, _} = sound.(fitted)
    [relation, which]
  end

pose = ResponsiveApproach.restore(prior["native"]["A"])

{:ok, staged} =
  command.(prior, "stage_seventh", %{
    "token" => SeventhStaging.token(prior, pose),
    "regarding" => pose
  })

stage = SeventhStaging.current(staged)
stage_id = SeventhStaging.id(stage)
2 = current.(staged)["index"]
true = current.(staged) == current.(prior)
{:ok, declined} = command.(staged, "release_seventh", %{"staging" => stage_id})
nil = SeventhStaging.current(declined)
true = current.(declined) == current.(prior)

draft = fixture.draft.(staged, "THIRD · elected synthetic String", 2)
attrs = %{"token" => token.(draft), "regarding" => pose}
{:error, _} = command.(draft, "surface_open", attrs)
{:error, _} = command.(draft, "surface_open", Map.put(attrs, "staging", "stale"))
attrs = Map.put(attrs, "staging", stage_id)
{:ok, elected} = command.(draft, "surface_open", attrs)
nil = SeventhStaging.current(elected)
receipt = SeventhStaging.acquired(elected)
^stage = receipt["staged"]
nil = receipt["sound"]
3 = current.(elected)["index"]
{:error, _} = command.(elected, "surface_open", attrs)
serialized = elected |> Jason.encode!() |> Jason.decode!()
3 = current.(serialized)["index"]

true =
  current.(elected)["reciprocalSuccession"] |> Jason.encode!() |> Jason.decode!() ==
    current.(serialized)["reciprocalSuccession"]

%{acquired: false} = AtRestSuccessor.read(fixture.whole, "test")

IO.inspect(%{
  table: :signed_mark_and_current_turn_retained_in_a_and_b,
  tongue_samples: length(tongues),
  movement: "THUMP/CLUNK",
  comparison: Map.take(comparison, ~w(station ratio)),
  footings: footings,
  staging: %{held: 2, declined: 2, elected: 3, duplicate: :refused},
  closure: :sounding_not_emitted
})
