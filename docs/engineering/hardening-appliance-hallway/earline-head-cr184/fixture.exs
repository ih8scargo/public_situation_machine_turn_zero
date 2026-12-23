# Reuse the disposable paired-owner and material acquisition setup.
checkpoint = "99b5a6b5afd259f9c576fa87e88804e50661cff5"
path = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr183/native.exs"
{fixture, 0} = System.cmd("git", ["show", checkpoint <> ":" <> path])
Code.require_file("native-readback.exs", __DIR__)

check = ~S"""
directions = %{outgoing: "outward", approaching: "inward"}

select = fn owner, peer, chart, direction, ordinal, extra ->
  motor.(owner, peer, chart, ordinal,
    Map.merge(%{"direction" => Map.fetch!(directions, direction)}, extra))
end

check_owner = fn owner, peer, own ->
  for {direction, line, other} <- [
        {:outgoing, own.outward, own.inward},
        {:approaching, own.inward, own.outward}
      ],
      chart <- ~w(A B),
      into: %{} do
    {:ok, %{motor: %{resolution: %{law: %{}, occurrence: occurrence}} = read}} =
      select.(owner, peer, chart, direction, 6, %{"receipt" => line.receipt})

    true = occurrence.receipt == line.receipt
    {:ok, %{motor: %{refusal: _}}} =
      select.(owner, peer, chart, direction, 6, %{"receipt" => other.receipt})

    {:ok, %{motor: %{refusal: _}}} =
      select.(owner, peer, chart, direction, 6, %{"term" => other.term})

    {{direction, chart}, read}
  end
end

{:ok, %{motor: %{refusal: _}}} =
  select.(a, b, "A", :outgoing, 6, %{"direction" => "unknown"})

{:ok, %{motor: %{refusal: _}}} =
  select.(a, b, "C", :outgoing, 6, %{})

{:error, :unauthorized_pathway} =
  select.(foreign, a, "A", :outgoing, 6, %{})

{:error, :unauthorized_pathway} =
  Grounding.situation_pathway(a.token, "work", guard.(a), "region", %{
    "pupil" => b.name,
    "purpose" => "paired-eighth",
    "motor" => %{"chart" => "A", "ordinal" => 6, "direction" => directions.outgoing}
  })

{:ok, %{motor: %{resolution: %{refusal: _}}}} =
  select.(a, b, "A", :outgoing, 7, %{})

{:ok, %{motor: %{resolution: %{refusal: _}}}} =
  select.(a, b, "B", :approaching, 7, %{})

head = check_owner.(a, b, from_a)
tail = check_owner.(b, a, from_b)

# Existing A/B controls default to the authorized approaching relation.
for {chart, read} <- Enum.zip(~w(A B), hd(readings)) do
  true = read.resolution == Map.fetch!(head, {:approaching, chart}).resolution
end

other_faces =
  for ordinal <- 0..9, ordinal != 6, chart <- ~w(A B) do
    for direction <- [:outgoing, :approaching] do
      {:ok, %{motor: %{card: %{"id" => id}, resolution: %{refusal: reason}}}} =
        select.(a, b, chart, direction, ordinal, %{})
      %{id: id, direction: direction, refusal: reason}
    end
  end
  |> List.flatten()

earline =
  EarlineCR184Readback.read(head, tail, from_a, from_b, cards.(a), cards.(b))
  |> Map.put(:other_faces, other_faces)
"""

browser = ~S"""
write.("browser-fixture.json", %{
  a: a.name, b: b.name, tuple_ships: from_a, build: build, directions: directions
})
"""

fixture =
  fixture
  |> String.replace("GOBBS_SIX_", "EARLINE_DIRECTIONS_")
  |> String.replace(
    "acquire = fn profile, text ->",
    "acquire = fn profile, text, path, id, pivot ->"
  )
  |> String.replace(~s|["garden"], "garden-notes", 0|, "path, id, 0")
  |> String.replace(
    ~s|%{"path" => ["garden"], "descriptor" => file}|,
    ~s|%{"path" => path, "descriptor" => file}|
  )
  |> String.replace("holding, 9)", "holding, pivot)")
  |> String.replace(
    ~s|acquire.(a, "Inspect the registered finite Gate and retain its stop.")|,
    ~s|acquire.(a, "Inspect the registered finite Gate and retain its stop.", ["garden"], "garden-notes", 9)|
  )
  |> String.replace(
    ~s|acquire.(b, "The finite Gate was inspected. The stop remains at its registered address.")|,
    ~s|acquire.(b, "The finite Gate was inspected. The stop remains at its registered address.", ["garden", "plans"], "garden-log", 17)|
  )
  |> String.replace(
    ~s|readings = [rows_for.(a, b, ba["id"]), rows_for.(b, a, ab["id"])]|,
    ~s|readings = [rows_for.(a, b, ba["id"]), rows_for.(b, a, ab["id"])]| <>
      "\n" <> check
  )
  |> String.replace(
    ~s|write.("browser-fixture.json", %{a: a.name, b: b.name, tuple_ships: from_a, build: build})|,
    browser
  )
  |> String.replace("  browser: result,", "  browser: result,\n  earline: earline,")

Code.eval_string(fixture, [], file: path)
