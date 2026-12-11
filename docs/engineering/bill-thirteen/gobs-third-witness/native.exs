import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  FurnishingSurface,
  InauguralComingAboard,
  ResponsiveApproach,
  SeatEqualization,
  TheatreStanding
}

command = fn cards, operation, fields ->
  CardMotor.command(cards, :ft, operation, Map.put(fields, "holding", "third-round-synthetic"))
end

approach = ResponsiveApproach.initial()
door = "ROOMING/01"
pocket = "rooming:pretend/01/pocketing/02"
address = [0.22, 0.18]
assert length(ResponsiveApproach.source()["doors"]) == 8
assert length(InauguralComingAboard.pockets(door)) == 2
assert InauguralComingAboard.pockets("ROOMING/02") == []
assert {:ok, lock} = InauguralComingAboard.prospect(door, pocket, address, approach)
assert {:error, _} = InauguralComingAboard.prospect(door, pocket, [2, 0], approach)
assert {:error, _} = command.(CardMotor.initial(), "inaugural_within", %{})
assert {:ok, seated} = command.(CardMotor.initial(), "inaugural_seat", %{})
assert SeatEqualization.read(seated)["taken"]
assert {:error, _} = command.(seated, "inaugural_confirm", %{"lock" => lock})
assert {:ok, within} = command.(seated, "inaugural_within", %{})
assert is_nil(within["rooming"]) and is_nil(within["pocket"])

assert {:error, _} =
         command.(within, "inaugural_confirm", %{"lock" => Map.put(lock, "bearing", 0)})

assert {:ok, confirmed} = command.(within, "inaugural_confirm", %{"lock" => lock})
assert {:error, _} = command.(confirmed, "inaugural_confirm", %{"lock" => lock})
assert is_nil(TheatreStanding.current_turn(confirmed))
assert is_nil(confirmed["piece"])
assert get_in(confirmed, ["inaugural_coming_aboard", "evidence"]) == lock
assert get_in(confirmed, ["pocket_reference", "address"]) == lock["address"]

assert {:ok, draft} =
         command.(confirmed, "ordinary_text", %{
           "text" => "Synthetic third-round String",
           "turn" => "0"
         })

assert get_in(draft, ["inaugural_coming_aboard", "authored"])
assert is_nil(TheatreStanding.current_turn(draft))
assert get_in(draft, ["inaugural_coming_aboard", "evidence"]) == lock
proposal = FurnishingSurface.ordinary_proposal(draft)
assert proposal["pocket"] == pocket and proposal["address"] == address

assert {:ok, elected} = command.(draft, "ordinary_square", %{"index" => 3})
eligible = FurnishingSurface.ordinary_proposal(elected)

assert {:ok, acquired} =
         command.(elected, "surface_open", %{
           "token" => FurnishingSurface.token(elected, eligible)
         })

turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
assert turn["address"] == address
assert turn["aperture"] == pocket
assert get_in(acquired, ["inaugural_coming_aboard", "evidence"]) == lock

report = %{
  phases:
    Enum.map([CardMotor.initial(), seated, within, confirmed], &InauguralComingAboard.phase/1),
  within_rooming: within["rooming"],
  within_material_turn: TheatreStanding.current_turn(within),
  confirmed_material_turn: TheatreStanding.current_turn(confirmed),
  confirmed_address: lock["address"],
  confirmed_bearing: lock["bearing"],
  first_draft: Map.take(proposal, ~w(pocket address bearing)),
  first_material: Map.take(turn, ~w(index address aperture bearing)),
  retained_confirmed_record: true
}

IO.puts(Jason.encode!(report, pretty: true))
