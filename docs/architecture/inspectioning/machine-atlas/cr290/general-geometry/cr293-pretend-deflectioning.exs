alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBendingableOne,
  AtRestStringing,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  TraversalingPurchase
}

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
[expected] = System.argv()
true = build == expected
database = Repo.config()[:database]
true = String.starts_with?(database, "psm_thirtieth_station25_deflection_")
true = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB") == database
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)

owner = Ecto.UUID.generate()
{:ok, _} = Grounding.open_personal(owner, :ft)
door = InauguralComingAboard.prepared()
[first | _] = InauguralComingAboard.pockets(door)

{:ok, lock} =
  InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

for {command, input} <- [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}},
      {"inaugural_confirm", %{"lock" => lock}},
      {"ordinary_aboard", %{}}
    ] do
  {:ok, _} = Grounding.card_event(owner, :ft, command, input, CardMotor.initial())
end

{:ok, _, file} = Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)
base = Grounding.diorama_standing(owner).cards
read = fn cards, key -> get_in(cards, ["inaugural_coming_aboard", key]) end
nil = read.(base, "firstHead")
true = is_map(read.(base, "evidence"))
true = is_map(read.(base, "firstTouch"))
true = AtRestStringing.authorized?(base, "personal")
false = AtRestStringing.authorized?(base, "foreign")
fold = AtRestBendingableOne.fold("A", 90)

params = %{
  "text" => "I",
  "occasion" => FurnishingSurface.ordinary_occasion(base),
  "draft_source" => %{"path" => ["garden"], "descriptor" => file}
}

attempt = fn heading ->
  # Repo.rollback/1 retains the redacted witness and restores the same authorized snapshot.
  {:error, result} =
    Repo.transaction(fn ->
      true = Grounding.diorama_standing(owner).cards == base
      true = AtRestBendingableOne.fold("A", 90) == fold
      payload = if is_nil(heading), do: params, else: Map.put(params, "bearing", heading)
      {:error, _} = AtRestStringing.save(owner, base, Map.put(payload, "occasion", "stale"))
      {:ok, _} = AtRestStringing.save(owner, base, payload)
      saved = Grounding.diorama_standing(owner).cards
      true = read.(saved, "evidence") == read.(base, "evidence")
      true = read.(saved, "firstTouch") == read.(base, "firstTouch")
      {:error, _} = AtRestStringing.save(owner, saved, payload)
      true = saved == Grounding.diorama_standing(owner).cards

      Repo.rollback(%{
        bearing_input: heading,
        head: read.(saved, "firstHead"),
        sequence: saved["sequence"]
      })
    end)

  true = Grounding.diorama_standing(owner).cards == base
  Map.put(result, :restored, true)
end

saves = Enum.map([-5.710593137499642, 26.56505117707799, nil], attempt)
[head] = Enum.uniq(Enum.map(saves, & &1.head))
["character", "revision"] = Enum.sort(Map.keys(head))
"I" = head["character"]

medium = TraversalingPurchase.medium()
hips = medium["hips"]
opening = CardThreshold.gallery_rotation(door)

camera =
  ProjectioningManifold.table_camera_regard(
    opening.own_aperture.charts["A"].four,
    opening.selected_plan.door_center,
    "A"
  )

deflection_module =
  Module.concat(PublicSituationMachineTurnZero.Architecture, AtRestDeflectioning)

integrated =
  if Code.ensure_loaded?(deflection_module) do
    apply(deflection_module, :read, [])
  end

IO.puts(
  "DEFLECTION " <>
    Jason.encode!(%{
      build: build,
      integrated_deflectioning: integrated,
      saves: saves,
      first_and_touch_retained: true,
      pre_draft_sequence: base["sequence"],
      touch: Map.take(read.(base, "firstTouch"), ~w(mode physicalOffset measured point)),
      signed_three: %{
        A: %{
          XT: hips["left"],
          YT: hips["right"],
          sacral: medium["sacral"],
          seat: medium["seat"],
          ground: medium["groundward"]
        },
        B:
          Map.new(
            %{
              XT: hips["left"],
              YT: hips["right"],
              sacral: medium["sacral"],
              seat: medium["seat"],
              ground: medium["groundward"]
            },
            fn {name, point} -> {name, CardRelationings.point(point, "B")} end
          )
      },
      table_camera: Map.take(camera, [:source, :parent, :mount, :aimed, :target]),
      aperture: NinthPerch.read().aperture,
      outlet_and_up: Computatorium.axes(),
      fold_depths:
        Map.new([-90, 90], fn angle ->
          {to_string(angle), AtRestBendingableOne.fold("A", angle).upper_right}
        end),
      rails:
        for(
          chart <- ~w(A B),
          ordinal <- 0..9,
          do: CardMotor.nav_regard(ordinal, chart).cob_course
        )
    })
)
