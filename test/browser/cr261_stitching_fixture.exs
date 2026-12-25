# Run only with the isolated synthetic Thirtieth launcher and a disposable Cabinet.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CageCensus,
  FurnishingSurface,
  RoomingFashion
}

alias PublicSituationMachineTurnZero.Grounding.Standing

true = AtRestRestep.synthetic?()
"psm_thirtieth_restep_cr222" = Repo.config()[:database]
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

path = ["garden", "plans"]
holding = "personal"
report = System.fetch_env!("PSM_CR261_FIXTURE_FILE")

expected = fn owner ->
  {:ok, row} = Grounding.read(owner.token)
  [row["scope"], row["revision"], row["cardMotor"]["sequence"]]
end

office = %{
  "office" => "HOLDING THE LINE",
  "source" =>
    "twenty-sixth-seven-re-referencing.md#final-pre-issuance-appointmenting--at-rest-three-four-and-512-cages"
}

faces = [
  {"FT", "EIGHT/3/3/3", "EIGHT/3/3/3/face/X/-1"},
  {"TF", "EIGHT/2/3/3", "EIGHT/2/3/3/face/X/1"}
]

prepared =
  for {relation, address, id} <- faces do
    owner = Fixture.profile()
    {:ok, _, parent} = Grounding.ordinary_resources(owner.token, holding, path, "garden-log", 0)
    text = "CR-261 bounded issued descendant " <> relation

    {:ok, _} =
      Fixture.event(owner.token, "ordinary_text", %{
        "text" => text,
        "turn" => "0",
        "draft_source" => %{"path" => path, "descriptor" => parent}
      })

    {:ok, _} =
      Fixture.event(owner.token, "ordinary_station", %{
        "count" => 2,
        "predicate" => "seated",
        "effect" => "unbutton",
        "revision" => FurnishingSurface.digest(text)
      })

    {:ok, offer} = Grounding.pocketing_offer(owner.token, holding, path, parent, expected.(owner))
    {:ok, issued} = Grounding.furnish_pocketing(owner.token, :ft, offer)
    child_path = path ++ [issued["folder"]["id"]]

    {:ok, _, child} =
      Grounding.ordinary_resources(owner.token, holding, child_path, issued["file"]["id"], 0)

    selection = %{"path" => child_path, "descriptor" => child}

    %{turn: 0, owner_scope: scope, files: %{comparison: %{ancestry: [issued_line]}}} =
      Grounding.groundward_registration(owner.token, holding, expected.(owner), selection)

    true = issued_line.receipt == issued["receipt"]
    cards = Grounding.diorama_standing(owner.token).cards
    {:ok, frame} = RoomingFashion.frame(cards, holding, scope)
    face = Enum.find(CageCensus.resolve(address)["faces"], &(&1["id"] == id))

    appointment = %{
      face: face,
      office: office,
      stitch: "CR-261 isolated signed face-to-issued-File read",
      relation: relation,
      selection: selection,
      authored: child["revision"],
      frame: frame["identity"],
      receipt: issued["receipt"],
      extent: 1,
      assented: true
    }

    {owner, id, appointment}
  end

control = Fixture.profile()
owners = Enum.map(prepared, fn {owner, _, _} -> owner.owner end) ++ [control.owner]
before = Enum.map(owners, &Repo.get!(Standing, &1))

appointments =
  Map.new(prepared, fn {owner, id, appointment} -> {owner.owner, %{id => appointment}} end)

Application.put_env(
  :public_situation_machine_turn_zero,
  :cr261_synthetic_face_appointments,
  appointments
)

report_rows = Enum.map(prepared, fn {owner, id, _} -> %{name: owner.name, face: id} end)
File.write!(report, Jason.encode!(report_rows ++ [%{name: control.name, face: nil}]))

spawn(fn ->
  Enum.reduce_while(1..180, nil, fn _, _ ->
    if File.exists?(report <> ".read") do
      true = before == Enum.map(owners, &Repo.get!(Standing, &1))

      File.write!(
        report <> ".verified",
        "Exact native Standing and CardMotor snapshots unchanged."
      )

      {:halt, :ok}
    else
      Process.sleep(1_000)
      {:cont, nil}
    end
  end)
end)
