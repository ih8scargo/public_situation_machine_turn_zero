import ExUnit.Assertions
alias PublicSituationMachineTurnZero.Architecture.CardMotor
event = %{"occasion" => 7, "operation" => "fashion", "consequential" => false, "source" => "S"}
piece = %{"occasion" => 7, "id" => "P", "rooming" => %{"here" => "H"}}
track = fn id, e -> CardMotor.groundward_track(%{"events" => [e]}, %{"id" => id}, piece) end
a = track.("A", event)
b = track.("B", event)
assert a.from == "A" and b.from == "B"
assert Map.delete(a, :from) == Map.delete(b, :from)
assert is_nil(track.("A", %{event | "occasion" => 8}))
assert is_nil(track.("A", %{event | "consequential" => true}))
IO.inspect({a,b})
