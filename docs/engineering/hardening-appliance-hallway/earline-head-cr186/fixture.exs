checkpoint = "c50dfe2fc12098bfe97c19097be160b720f2d4a8"
path = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr182/native.exs"
{fixture, 0} = System.cmd("git", ["show", checkpoint <> ":" <> path])
Code.require_file("native-readback.exs", __DIR__)

cut = ~S"""
  ^before_head = cards.(profile)
  exercise = EarlineCR186Readback.staging(cards.(profile), head, current)
"""

at_sea = ~S"""
retained_origin = fn profile ->
  get_in(cards.(profile), ["inaugural_coming_aboard", "evidence"])
end
first_origins = {retained_origin.(a), retained_origin.(b)}
true = Enum.all?(Tuple.to_list(first_origins), &is_map/1)
"""

continuous = ~S"""
reissued_reverse = invite.(b, a)
returned_reverse = receive_hailing.(b, a, reissued_reverse)
true = returned_reverse.issuing == 2 and returned_reverse.receiving == 1
^first_origins = {retained_origin.(a), retained_origin.(b)}
^furnished = EarlineCR186Readback.source(cards.(a))
received_sources =
  [zero, one_reverse, one_forward, two]
  |> Enum.map(&EarlineCR186Readback.hailing/1)

[zero_read, _reverse_read, one_read, two_read] = received_sources
true = zero_read.here_reference == one_read.here_reference and one_read.here_reference == two_read.here_reference
true = zero_read.own_two == one_read.own_two and one_read.own_two == two_read.own_two

b_source = EarlineCR186Readback.source(cards.(b))
true = b_source.material != furnished.material
true = b_source.path != furnished.path
true = b_source.file != furnished.file and b_source.folder != furnished.folder
true = b_two.pin == b_one.tail_point
true = b_two.xt["origin"] == b_one.xt["origin"]
true = b_one.exercise.camera == b_two.exercise.camera
true = b_one.exercise.workshop == b_two.exercise.workshop

a_file = row.(a)
b_file = row.(b)
foreign_file = row.(foreign)
"""

browser_fixtures = ~S"""
write.("browser-fixture.json", %{
  a: %{name: a.name, invitation: reissued_reverse, registration: returned_reverse.registration, turn: 1, issuer_turn: 2},
  b: %{name: b.name, invitation: two_invitation, registration: two.registration, turn: 2, issuer_turn: 1},
  build: build
})

"""

# Use distinct File descriptors in the two fixture owners' authorized Folders.
fixture =
  fixture
  |> String.replace(
    ~s|  {:ok, _, file} =\n    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)|,
    ~S|  {path, descriptor} =
    if profile.owner == a.owner, do: {["garden"], "garden-notes"}, else: {["garden", "plans"], "garden-log"}

  {:ok, _, file} = Grounding.ordinary_resources(profile.token, holding, path, descriptor, 0)|
  )
  |> String.replace(
    ~s|%{"path" => ["garden"], "descriptor" => file}|,
    ~s|%{"path" => path, "descriptor" => file}|
  )
  |> String.replace(
    "  prior = turn.(profile)\n",
    "  prior = turn.(profile)\n  before_head = cards.(profile)\n"
  )
  |> String.replace(
    ~s|  true = is_nil(staged["record"]["election"])|,
    ~s|  true = is_nil(staged["record"]["election"])| <> "\n" <> cut
  )
  |> String.replace(
    "    replay_refused: true",
    ~s|    exercise: exercise,| <>
      "\n" <> ~s|    tail_point: result["plane"]["center"],| <> "\n    replay_refused: true"
  )
  |> String.replace("place.(b)\n", "place.(b)\n" <> at_sea)
  |> String.replace(
    "zero_invitation = invite.(a, b)",
    "furnished = EarlineCR186Readback.source(cards.(a))\nzero_invitation = invite.(a, b)"
  )
  |> String.replace(
    "[1, 2] = [index.(a), index.(b)]",
    "[1, 2] = [index.(a), index.(b)]\n" <> continuous
  )
  |> String.replace(~r/write\.\("browser-fixture\.json", %\{.*?\}\)\n\n/s, browser_fixtures)
  |> String.replace(
    ~s|%{"turn" => 2, "equal" => true} = browser|,
    ~s|%{"results" => [%{"turn" => 1, "exact_reload" => true}, %{"turn" => 2, "exact_reload" => true}]} = browser|
  )
  |> String.replace("^b_file = row.(b)", "^b_file = row.(b)\n^a_file = row.(a)
b_file = row.(b)
foreign_file = row.(foreign)")
  |> String.replace("  exact_connected_reload: browser", """
  exact_connected_reload: browser,
  retained_origins: true,
  retained_furnishing_source_path_and_bearing: true,
  distinct_owner_sources: true,
  exact_rows_after_read: true,
  comparison: received_sources,
  workshop_after_turn_two: EarlineCR186Readback.workshop()
  """)

Code.eval_string(fixture, [], file: path)
