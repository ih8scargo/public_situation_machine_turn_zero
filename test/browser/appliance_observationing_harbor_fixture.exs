defmodule CR058HarborFixture do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach
  }

  def profile do
    owner = Ecto.UUID.generate()
    name = "cr058-harbor-" <> String.slice(owner, 0, 8)
    {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    for {operation, data} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}},
          {"ordinary_aboard", %{}}
        ] do
      {:ok, _} = event(owner, operation, data)
    end

    {:ok, token} =
      CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    %{name: name, token: token, owner: owner}
  end

  def acquire(token, preceding, text) do
    {:ok, _} = event(token, "ordinary_text", %{"text" => text, "turn" => to_string(preceding)})
    {:ok, cards} = event(token, "ordinary_square", %{"index" => 3})
    proposal = FurnishingSurface.ordinary_proposal(cards)

    {:ok, next} =
      event(token, "surface_open", %{"token" => FurnishingSurface.token(cards, proposal)})

    next
  end

  def appoint(token, cards) do
    {:ok, _} = event(token, "appoint_harbor_mouthing", %{"material" => cards["piece"]["id"]})
  end

  def event(owner, action, data),
    do: Grounding.card_event(owner, :ft, action, data, CardMotor.initial())
end

if path = System.get_env("PSM_CR058_FIXTURE_FILE") do
  System.put_env("PSM_COMPOSITION_FIXTURE_DB", System.fetch_env!("PSM_DEV_DATABASE"))
  %{name: name, token: token} = CR058HarborFixture.profile()
  first = CR058HarborFixture.acquire(token, 0, "A filed synthetic Harbor String")
  CR058HarborFixture.appoint(token, first)
  CR058HarborFixture.acquire(token, 1, "The continuing synthetic Harbor String")
  %{name: observer} = CR058HarborFixture.profile()
  File.write!(path, Jason.encode!(%{name: name, observer: observer}))
end
