alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.Standing
alias PublicSituationMachineTurnZero.Architecture.TheatreStanding

"psm_thirtieth_restep_earline_cr180_" <> _ = Repo.config()[:database]
fixture_path = System.fetch_env!("PSM_CR180_FIXTURE")
output = Path.dirname(fixture_path)
System.delete_env("PSM_CR058_FIXTURE_FILE")
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

command = fn owner, action, fields ->
  {:ok, before} = Grounding.read(owner)
  packet = Map.merge(fields, %{"action" => action, "expected" => before["revision"]})
  {:ok, after_command} = Grounding.command(owner, :ft, packet)
  after_command
end

prepare = fn text ->
  %{token: token} = profile = CR058HarborFixture.profile()
  {:ok, _, file} = Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

  {:ok, _} =
    CR058HarborFixture.event(token, "ordinary_text", %{
      "text" => text,
      "turn" => "0",
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })

  for locality <- ~w(one two) do
    {:ok, room} = Grounding.rooming_fashion(token, "personal", "read", nil)

    {:ok, _} =
      Grounding.rooming_operation(token, :ft, "personal", nil, %{
        "action" => "save",
        "frame" => room["frame"]["identity"],
        "expected" => room["revision"],
        "locality" => locality,
        "digest" => room["stringRevision"]
      })
  end

  command.(token, "ground", %{"scope" => "personal"})
  command.(token, "navigate", %{"folder" => "garden"})

  pit =
    command.(token, "appoint_pittoning", %{
      "file" => "garden-notes",
      "bearing" => "XT TOWARD YT"
    })["pittoning"]

  pin =
    command.(token, "appoint_reference", %{
      "pittoning" => pit["id"],
      "u" => "0.18",
      "v" => "-0.10",
      "operativeFoot" => "right",
      "lanterning" => "Little ROUNDING Footing /24"
    })["particularReference"]

  true = is_map(pin)
  command.(token, "navigate", %{"folder" => "plans"})

  command.(token, "appoint_fountain", %{"resource" => "garden-meter", "bearing" => "XT TOWARD YT"})

  command.(token, "outgoing", %{"open" => true})
  command.(token, "navigate", %{"folder" => "garden"})
  command.(token, "navigate", %{"folder" => "personal"})
  profile
end

profiles = %{
  teacher: prepare.("Head A. Return the synthetic Garden Meter reading at threshold six."),
  pupil:
    prepare.("Reciprocal HERE. Return the synthetic Garden Meter reading at threshold seven."),
  other: CR058HarborFixture.profile()
}

rows = fn ->
  Map.new(profiles, fn {label, profile} ->
    {label, Repo.get!(Standing, profile.owner, log: false)}
  end)
end

lane = fn row -> get_in(row.standing, ["lanes", "personal"]) end
motor = fn row -> lane.(row)["cardMotor"] end
before = rows.()

for label <- [:teacher, :pupil, :other] do
  nil = TheatreStanding.current_turn(motor.(before[label]))
  nil = lane.(before[label])["isolatedExtent"]
end

names = Map.new(profiles, fn {label, profile} -> {label, profile.name} end)
File.write!(fixture_path <> ".new", Jason.encode!(names))
File.chmod!(fixture_path <> ".new", 0o600)
File.rename!(fixture_path <> ".new", fixture_path)

Enum.reduce_while(1..900, nil, fn _, _ ->
  if File.exists?(Path.join(output, "browser.json")) do
    {:halt, :ok}
  else
    Process.sleep(500)
    {:cont, nil}
  end
end) || raise "The connected replay did not complete."

after_rows = rows.()
true = before.other == after_rows.other

%{"reports" => [forward, reciprocal]} =
  Path.join(output, "browser.json") |> File.read!() |> Jason.decode!()

returned_work = %{teacher: reciprocal, pupil: forward}

participants =
  Map.new([:teacher, :pupil], fn label ->
    earlier = lane.(before[label])
    later = lane.(after_rows[label])
    true = earlier["cardMotor"] == later["cardMotor"]
    true = earlier["isolatedExtent"] == later["isolatedExtent"]
    true = earlier["folder"] == later["folder"]
    nil = TheatreStanding.current_turn(later["cardMotor"])
    previous_roomings = earlier["roomingFashion"]
    roomings = later["roomingFashion"]

    for {frame, original} <- previous_roomings do
      true = original["one"] == get_in(roomings, [frame, "one"])
      true = original["two"] == get_in(roomings, [frame, "two"])
    end

    work = returned_work[label]

    local_results =
      Enum.filter(later["harbor"], &(get_in(&1, ["fourA", "occurrence"]) == work["occurrence"]))

    [retained] =
      Enum.filter(local_results, fn entry ->
        Map.take(entry["output"], ~w(value turn unit)) == work["result"]
      end)

    true = retained["fourA"]["term"] == work["term"]

    {label,
     %{
       material_turn: 0,
       motor_sequence: later["cardMotor"]["sequence"],
       motor_unchanged: true,
       saved_strings_unchanged: true,
       folder_unchanged: true,
       extent_unchanged: true,
       local_samples: length(local_results),
       exact_granted_result_in_local_record: true
     }}
  end)

File.write!(
  Path.join(output, "database.json"),
  Jason.encode!(
    %{
      participants: participants,
      distinct_owners: before.teacher.id != before.pupil.id,
      unrelated_whole_row_unchanged: true
    },
    pretty: true
  ) <> "\n"
)
