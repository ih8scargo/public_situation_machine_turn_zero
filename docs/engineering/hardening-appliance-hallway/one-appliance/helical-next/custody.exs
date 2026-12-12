alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestNativeIII,
  AtRestStringing,
  FurnishingSurface
}

{_, 0} =
  System.cmd("git", [
    "diff",
    "--quiet",
    "4d1c591cc39bedbd4766af5552883ed8771bec23",
    "HEAD",
    "--",
    "lib",
    "config",
    "priv",
    "assets",
    "mix.exs",
    "mix.lock"
  ])

owner = System.fetch_env!("PSM_HELICAL_FIXTURE_OWNER")
snapshot = System.fetch_env!("PSM_HELICAL_FIXTURE_SNAPSHOT")
"psm_helical_4402_restart" = Repo.config()[:database]
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", "psm_helical_4402_restart")
{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)

cards = fn -> Grounding.diorama_standing(owner).cards end
receipt = fn -> AtRestNativeIII.read(cards.(), AtRestNativeIII.initial()).receipt end
text = "Synthetic authorized Helical NEXT restart witness"
room = "ROOMING/01"
folder_path = ["garden"]
leaf = "garden-notes"

state = fn ->
  {:ok, %{"folder" => %{"id" => holding}}} = Grounding.read(owner)
  {:ok, _, descriptor} = Grounding.ordinary_resources(owner, holding, folder_path, leaf, 0)

  current = cards.()
  authored = FurnishingSurface.read(current)
  true = AtRestStringing.authorized?(current, holding)
  ^text = authored["text"]
  ^descriptor = get_in(authored, ["draftSource", "descriptor"])

  Jason.encode!(%{
    holding: holding,
    file: descriptor["id"],
    revision: descriptor["revision"],
    draft_digest: FurnishingSurface.digest(text),
    receipt: receipt.(),
    source: authored["draftSource"]
  })
end

case System.fetch_env!("PSM_HELICAL_FIXTURE_PHASE") do
  "write" ->
    local = AtRestNativeIII.initial()

    operate = fn local, params ->
      AtRestNativeIII.operate(owner, cards.(), local, params, room)
    end

    {:ok, local} = operate.(local, %{"action" => "touch"})
    {:ok, _} = Grounding.card_event(owner, :ft, "inaugural_within", %{"direction" => 1}, cards.())
    {:ok, local} = operate.(local, %{"action" => "door"})
    {:ok, local} = operate.(local, %{"action" => "pocket", "address" => [0, 0]})
    {:ok, local} = operate.(local, %{"action" => "lock"})

    {:ok, _} =
      operate.(local, %{"action" => "confirm", "face" => "A", "token" => local.lock.token})

    {:ok, _, descriptor} = Grounding.ordinary_resources(owner, "personal", folder_path, leaf, 0)

    {:ok, _} =
      AtRestStringing.save(owner, cards.(), %{
        "text" => text,
        "occasion" => FurnishingSurface.ordinary_occasion(cards.()),
        "draft_source" => %{"descriptor" => descriptor, "path" => folder_path}
      })

    File.write!(snapshot, state.())

  "read" ->
    before = snapshot |> File.read!() |> Jason.decode!()
    ^before = state.() |> Jason.decode!()

    {:error, :resource} =
      Grounding.ordinary_resources(Ecto.UUID.generate(), "personal", folder_path, leaf, 0)

    IO.puts(
      Jason.encode!(%{
        scope: "separate BEAM runs on one isolated migrated PostgreSQL fixture",
        exact_restart: true,
        wrong_holding_refused: true,
        witness: before
      })
    )
end
