# Isolated loopback only. Keep the ordinary File and its credentials out of evidence.
path = System.fetch_env!("PSM_CR089_FIXTURE_FILE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", System.fetch_env!("PSM_DEV_DATABASE"))
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias PublicSituationMachineTurnZero.Grounding

alias PublicSituationMachineTurnZero.Architecture.{
  FurnishingSurface,
  SameMaterialSource,
  TheatreStanding
}

alias CR058HarborFixture, as: Fixture

defmodule CR089Profile do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  alias PublicSituationMachineTurnZero.Architecture.{
    InauguralComingAboard,
    ResponsiveApproach
  }

  def profile do
    owner = Ecto.UUID.generate()
    name = "cr089-course-" <> String.slice(owner, 0, 8)
    {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [_, pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    for {operation, data} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}},
          {"ordinary_aboard", %{}}
        ] do
      {:ok, _} = CR058HarborFixture.event(owner, operation, data)
    end

    {:ok, token} =
      CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    %{name: name, token: token, owner: owner}
  end
end

prepare = fn crossed ->
  %{name: name, token: token} = if crossed, do: Fixture.profile(), else: CR089Profile.profile()

  event = fn operation, data ->
    {:ok, cards} = Fixture.event(token, operation, data)
    cards
  end

  acquire = fn text, n, bearing ->
    {:ok, _, file} =
      Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", n)

    event.("ordinary_text", %{
      "turn" => to_string(n),
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })

    cards = event.("ordinary_square", %{"index" => 3})

    cards =
      if n == 0 and not crossed do
        event.("ordinary_regarding", %{
          "occasion" => FurnishingSurface.ordinary_occasion(cards),
          "action" => "point",
          "along" => 0,
          "pivot" => 0
        })
      else
        cards
      end

    proposal =
      if n == 0 and not crossed,
        do: FurnishingSurface.ordinary_proposal(cards),
        else: FurnishingSurface.ordinary_proposal(cards, bearing)

    event.("surface_open", %{
      "token" => FurnishingSurface.token(cards, proposal),
      "bearing" => proposal["bearing"]
    })
  end

  first = acquire.("FIRST · synthetic String", 0, 0)

  if crossed do
    event.("ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(first),
      "action" => "point",
      "along" => 1,
      "pivot" => 0,
      "address" => [0, 0]
    })
  end

  second =
    acquire.(
      "R SECOND · synthetic String",
      1,
      TheatreStanding.current_turn(first)["bearing"] - 1.25
    )

  %{binding: %{turn: 2} = binding} = SameMaterialSource.read(second)
  %{cards: restored} = Grounding.diorama_standing(token)
  %{binding: %{term: term}} = SameMaterialSource.read(restored)
  true = binding.term == term
  alias PublicSituationMachineTurnZero.Architecture.{SameMaterialCourse, SameMaterialGeometry}
  read = SameMaterialCourse.read(second, "B", binding.token, 1)
  m = SameMaterialGeometry.mount(second, "A")

  true = read.staging.phase == "re-seated"
  true = is_nil(read.presentation) == crossed
  true = abs(m.collar.separation - if(crossed, do: 1.728035085, else: 0)) < 1.0e-9
  true = read.crossing.inverse < 1.0e-9
  name
end

File.write!(path, Jason.encode!(%{name: prepare.(false), crossed: prepare.(true)}))
