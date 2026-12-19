# Insert after the last repeated read in the reciprocal trial, after B reappointed.
id = x["id"]
withdraw = %{"id" => id, "pupil" => a.name, "occurrence" => first["id"]}

for wrong <- [
      %{withdraw | "id" => y["id"]},
      %{withdraw | "occurrence" => repeat["id"]},
      %{withdraw | "pupil" => c.name}
    ] do
  assert {:error, _} = call.(b, "four-a-withdraw", wrong)
end

assert {:error, _} = call.(c, "four-a-withdraw", withdraw)

assert {:error, _} =
         Grounding.situation_pathway(b.token, "personal", previous, "four-a-withdraw", withdraw)

assert frozen == snapshot.()

# The paired transaction resolves the originating owner's current room.
command_local.(a, "navigate", %{"folder" => "garden"})
away = snapshot.()
assert {:error, _} = call.(b, "four-a-withdraw", withdraw)
assert away == snapshot.()
command_local.(a, "navigate", %{"folder" => "personal"})
assert {:ok, %{four_a: ^x}} = call.(a, "four-a-read", %{"id" => id})
harbors = {state.(a)["harbor"], state.(b)["harbor"]}
before_cards = {cards(a.token), cards(b.token)}
assert {:ok, %{withdrawn: ^id}} = call.(b, "four-a-withdraw", withdraw)
after_once = snapshot.()
assert {:ok, %{withdrawn: ^id}} = call.(b, "four-a-withdraw", withdraw)
assert {:error, _} = call.(a, "four-a-read", %{"id" => id})
assert {:ok, room} = call.(a, "read", %{})
refute Map.has_key?(room, :four_a_results)
assert {:ok, %{four_a: ^y}} = call.(b, "four-a-read", %{"id" => y["id"]})
assert after_once == snapshot.()
assert harbors == {state.(a)["harbor"], state.(b)["harbor"]}
assert before_cards == {cards(a.token), cards(b.token)}
command_local.(a, "navigate", %{"folder" => "garden"})
command_local.(a, "navigate", %{"folder" => "personal"})
assert {:error, _} = call.(a, "four-a-read", %{"id" => id})
assert {:ok, %{four_a: ^y}} = call.(b, "four-a-read", %{"id" => y["id"]})
