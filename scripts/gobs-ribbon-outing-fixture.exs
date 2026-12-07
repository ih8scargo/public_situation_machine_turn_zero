alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  RibbonSection,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, scale: 2, sub: 2, unit: 1]

database = Repo.config()[:database]
fixture = System.fetch_env!("PSM_OUTING_WITNESS_DIR")
checkpoint = System.fetch_env!("EIGHTEENTH_EXPECT_BUILD")
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])

unless Mix.env() == :dev &&
         database == System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB") &&
         String.starts_with?(database, "psm_eighteenth_candidate_") &&
         String.trim(head) == checkpoint &&
         Path.type(fixture) == :absolute do
  raise "Use the exact disposable Gobs fixture."
end

file = Path.join(fixture, "synthetic-outing.json")

fingerprint = fn owner ->
  standing = Repo.get!(Standing, owner, log: false)
  :crypto.hash(:sha256, :erlang.term_to_binary(standing.standing)) |> Base.encode16(case: :lower)
end

case System.argv() do
  ["prepare"] ->
    owner = Ecto.UUID.generate()
    {:ok, _} = Grounding.open_personal(owner, :ft)

    for {operation, params} <- [
          {"ordinary_aboard", %{}},
          {"ordinary_text", %{"text" => if(System.get_env("PSM_FIFTH_WITNESS") == "true", do: "G", else: "Synthetic outgoing Ribbon section"), "turn" => "0"}},
          {"ordinary_square", %{"index" => 3}}
        ] do
      {:ok, _} = Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())
    end

    cards = Grounding.diorama_standing(owner).cards
    proposal = FurnishingSurface.ordinary_proposal(cards)
    token = FurnishingSurface.token(cards, proposal)
    {:ok, acquired} = Grounding.card_event(owner, :ft, "surface_open", %{"token" => token}, cards)
    material = acquired["piece"]["id"]

    {:ok, _} =
      Grounding.card_event(owner, :ft, "appoint_harbor_mouthing", %{"material" => material}, acquired)

    {:ok, %{files: [%{entry: cabinet}]}} = Grounding.cabinet(owner, :ft)
    {:ok, _} = Grounding.command(owner, :ft, %{"action" => "ground", "scope" => "work", "expected" => 1})
    {:ok, _} = Grounding.card_event(owner, :ft, "ordinary_aboard", %{}, CardMotor.initial())
    {:ok, _} = Grounding.cabinet(owner, :ft, "consent", nil, "work")

    receipt = TheatreStanding.current_turn(acquired)["reciprocalSuccession"]
    cap =
      RibbonSection.section(receipt["road"])["native"]["faces"]
      |> hd()
      |> Enum.map(&CardRelationings.point(&1, "B"))

    [a, b, c | _] = cap
    front = unit(cross(sub(b, a), sub(c, b)))
    side = unit(sub(b, a))
    forward = scale(front, -1)
    up = unit(cross(forward, side))
    center = cap |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)

    comparison = %{
      "source" => "synthetic-outing-fixture/common/1",
      "eye" => add(center, scale(front, 2)),
      "basis" => [side, up, forward],
      "occluders" => []
    }

    standing = Repo.get!(Standing, owner, log: false)

    scoped =
      put_in(standing.standing, ["lanes", "work", "outing_frames"], %{
        "personal" => %{"comparison" => comparison}
      })

    Repo.update!(Ecto.Changeset.change(standing, standing: scoped), log: false)
    name = "synthetic-outing-" <> Base.encode16(:crypto.strong_rand_bytes(4), case: :lower)
    password = Base.url_encode64(:crypto.strong_rand_bytes(24))
    {:ok, _} = CoStewardingProfile.claim(owner, name, password)

    payload =
      Jason.encode!(%{
        owner: owner,
        name: name,
        password: password,
        reference: cabinet["reference"],
        revision: receipt["revision"],
        fingerprint: fingerprint.(owner)
      })

    File.write!(file, payload, [:exclusive])
    File.chmod!(file, 0o600)

  ["verify"] ->
    record = file |> File.read!() |> Jason.decode!()

    unless fingerprint.(record["owner"]) == record["fingerprint"] do
      raise "Regarding changed the synthetic pair's Groundward Standing."
    end

    IO.puts("Both scoped custody records retained their exact readback across Projectioning.")
end
