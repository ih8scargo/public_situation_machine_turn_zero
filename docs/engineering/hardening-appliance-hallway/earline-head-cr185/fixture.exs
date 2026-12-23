# Reuse the actual qualified synthetic acquisition and current TWO Harbor setup.
# Take full-row baselines after the two deliberate Hailing receipts have been accepted.
checkpoint = "c50dfe2fc12098bfe97c19097be160b720f2d4a8"
path = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr182/native.exs"
{fixture, 0} = System.cmd("git", ["show", checkpoint <> ":" <> path])
Code.require_file("native-readback.exs", __DIR__)

[setup, rest] = String.split(fixture, "\nplace.(a)\n")
[_, writer] = String.split(rest, "\nwrite = fn file, payload ->")
[writer, _] = String.split(writer, ~s|write.("browser-fixture.json", %{|)
writer = "\nwrite = fn file, payload ->" <> writer

exercise = ~S"""
place.(a)
place.(b)
prepare.(a, "Head A synthetic origin and Bar")
prepare.(b, "Peer synthetic origin and Bar")
a_one = acquire.(a)
b_one = acquire.(b)
{:ok, _} = Fixture.appoint(a.token, cards.(a))
{:ok, _} = Fixture.appoint(b.token, cards.(b))
prepare.(a, "Head A continuing own TWO")
prepare.(b, "Peer continuing own TWO")

to_a = invite.(b, a)
received_a = receive_hailing.(b, a, to_a)
to_b = invite.(a, b)
received_b = receive_hailing.(a, b, to_b)
true = received_a.registration != received_b.registration

rows = {row.(a), row.(b), row.(foreign)}
retained = EarlineCR185Readback.read(cards.(a), cards.(b), [received_a, received_b])
"""

connected = ~S"""
write.("browser-fixture.json", %{
  a: %{name: a.name, invitation: to_a, registration: received_a.registration},
  b: %{name: b.name, invitation: to_b, registration: received_b.registration},
  build: build
})

done = Path.join(scratch, "browser-done.json")
result =
  Enum.reduce_while(1..950, nil, fn _, _ ->
    case File.read(done) do
      {:ok, encoded} -> {:halt, Jason.decode!(encoded)}
      {:error, :enoent} -> Process.sleep(300); {:cont, nil}
    end
  end)

%{"results" => [%{"turn" => 1}, %{"turn" => 1}]} = result
^rows = {row.(a), row.(b), row.(foreign)}

write.("evidence.json", %{
  build: build,
  browser: result,
  retained: retained,
  exact_rows_after_read: true,
  accounts: [Map.take(a_one, [:turn, :prior, :balance]), Map.take(b_one, [:turn, :prior, :balance])],
  hailing: for entry <- [received_a, received_b] do
    %{
      issuing_turn: entry.issuing,
      receiving_turn: entry.receiving,
      has_finite_following: is_map(entry.finite_following),
      same_held_source: true,
      distinct_roomings: entry.projected_hailing.from.rooming != entry.projected_hailing.toward.rooming
    }
  end
})
"""

Code.eval_string(setup <> "\n" <> exercise <> writer <> connected, [], file: path)
