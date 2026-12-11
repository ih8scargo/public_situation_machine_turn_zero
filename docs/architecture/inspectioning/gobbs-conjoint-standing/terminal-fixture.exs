alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  FurnishingSurface,
  TerminalBearinging
}

alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

database = "psm_thirtieth_conjoint_standing"
true = Repo.config()[:database] == database
true = System.get_env("PSM_DEV_DATABASE") == database
true = System.get_env("PSM_THIRTIETH_PORT") == "4388"
store = Path.dirname(System.fetch_env!("PSM_TERMINAL_FIXTURE"))
true = System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT") == Path.join(store, "cabinet")
true = String.starts_with?(store, "/tmp/gobbs-standing.")

Application.put_env(:public_situation_machine_turn_zero, :private_machine,
  presentation: "thirtieth-at-rest"
)

owner = Ecto.UUID.generate()
{:ok, _} = Grounding.open_personal(owner, :ft)

event = fn op, attrs ->
  {:ok, cards} = Grounding.card_event(owner, :ft, op, attrs, CardMotor.initial())
  cards
end

event.("ordinary_aboard", %{})

for {index, bearing} <- [{0, 50.710593}, {1, 49.460593}] do
  event.("ordinary_text", %{
    "text" => "Synthetic computational String #{index + 1}",
    "turn" => to_string(index)
  })

  draft = event.("ordinary_square", %{"index" => 3})

  draft =
    if index == 1 and System.get_env("PSM_TERMINAL_ADJACENT") == "1" do
      event.("ordinary_regarding", %{
        "action" => "point",
        "along" => 1,
        "pivot" => 35,
        "address" => [0.15, 0],
        "occasion" => FurnishingSurface.ordinary_occasion(draft)
      })

      event.("ordinary_text", %{
        "text" => "Synthetic String particularized in Pocketing TWO",
        "turn" => "1"
      })
    else
      draft
    end

  proposal = FurnishingSurface.ordinary_proposal(draft, bearing)

  event.("surface_open", %{
    "token" => FurnishingSurface.token(draft, proposal),
    "bearing" => bearing
  })
end

{:ok, standing} = Grounding.read(owner)

%{head: %{"turn" => 2}, mounted_terminal: nil, landing_receipt: nil} =
  TerminalBearinging.read(standing["cardMotor"])

{:ok, %{files: files}} = Grounding.cabinet(owner, :ft)
true = Enum.count(files, &(&1.status == :verified)) == 2

name = "terminal-" <> Base.encode16(:crypto.strong_rand_bytes(4), case: :lower)
password = Base.url_encode64(:crypto.strong_rand_bytes(24), padding: false)
{:ok, _} = CoStewardingProfile.claim(owner, name, password, preserve_standing: true)

File.write!(
  System.fetch_env!("PSM_TERMINAL_FIXTURE"),
  Jason.encode!(%{name: name, passphrase: password}),
  [:exclusive]
)
