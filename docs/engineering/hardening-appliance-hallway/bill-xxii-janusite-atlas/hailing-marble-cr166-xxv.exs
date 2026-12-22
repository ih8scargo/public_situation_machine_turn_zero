alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  NinthPerch,
  TheatreStanding
}

[geometry, private_fixture] = System.argv()

# Only seed ordinary authoring in the isolated, already migrated synthetic Cabinet.
"psm_thirtieth_restep_" <> _ = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_DEV_DATABASE")
false = AtRestRestep.synthetic?()
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
teacher = CR058HarborFixture.profile()
pupil = CR058HarborFixture.profile()
other = CR058HarborFixture.profile()

for {profile, text} <- [
      {teacher, "One synthetic Hailing toward B"},
      {pupil, "Independent synthetic Hailing toward A"}
    ] do
  cards = Grounding.diorama_standing(profile.token).cards
  binding = InauguralComingAboard.successor_candidate(cards)

  {:ok, prospect} =
    InauguralComingAboard.successor_prospect(
      cards,
      Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
    )

  {:ok, _} =
    CR058HarborFixture.event(profile.token, "inaugural_successor", %{
      "lock" => prospect,
      "face" => "A",
      "expected_sequence" => cards["sequence"],
      "expected_holding" => "personal"
    })

  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, "personal", ["garden"], "garden-notes", 0)

  {:ok, _} =
    CR058HarborFixture.event(profile.token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })

  for locality <- ~w(one two) do
    {:ok, current} = Grounding.rooming_fashion(profile.token, "personal", "read", nil)

    {:ok, _} =
      Grounding.rooming_operation(profile.token, :ft, "personal", nil, %{
        "action" => "save",
        "frame" => current["frame"]["identity"],
        "expected" => current["revision"],
        "locality" => locality,
        "digest" => current["stringRevision"]
      })
  end

  nil = TheatreStanding.current_turn(Grounding.diorama_standing(profile.token).cards)
end

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
fifth = FurnishingSurface.geometry(0).fifth
perch = NinthPerch.read()
helical = HelicalNext.reference()

File.write!(
  geometry,
  Jason.encode!(%{
    build: String.trim(build),
    five: fifth,
    perch: perch.origin,
    seat: perch.groundward.seat,
    eye: perch.groundward.eye,
    chart: CardRelationings.source()["chart"],
    wharf: AtRestRestep.wharf_receiving(),
    helical_rail: helical.roundabout.rail,
    helical_roundabout: Enum.map(helical.roundabout.spatial, & &1.a)
  })
)

File.write!(
  private_fixture,
  Jason.encode!(%{
    teacher: teacher.name,
    pupil: pupil.name,
    other: other.name
  })
)

File.chmod!(private_fixture, 0o600)
