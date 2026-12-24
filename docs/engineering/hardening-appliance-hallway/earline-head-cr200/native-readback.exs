alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestSensory,
  CardRelationings,
  EmbodiedRegarding,
  InauguralComingAboard,
  OperativeAtRest,
  OriginatingStanding,
  ResponsiveApproach,
  TheatreStanding,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

"psm_thirtieth_restep_gobbs_bars_yt_earline_cr200" = Repo.config()[:database]
scratch = System.fetch_env!("EARLINE_CR200_SCRATCH")
path = &Path.join(scratch, &1)
fixture = path.("entering-fixture.json") |> File.read!() |> Jason.decode!()
build = System.fetch_env!("THIRTIETH_EXPECT_BUILD")
turn = fn cards -> (TheatreStanding.current_turn(cards) || %{})["index"] || 0 end
point = &CardRelationings.point/2
origins = TraversalingPurchase.medium()
pointing = OriginatingStanding.read()["pointing"]
0.5 = pointing["extent"]
nil = pointing["tenthSeamMount"]
true = abs(norm(sub(List.last(pointing["outComparison"]), pointing["origin"])) - 0.5) < 1.0e-12

%{invariant_basis: %{cell: cell}, census: census} = OperativeAtRest.prepare(build)

bodies =
  Map.new([{"a", "A"}, {"b", "B"}], fn {role, chart} ->
    {:ok, token} = CoStewardingProfile.authenticate(fixture[role], "synthetic-private-passphrase")
    cards = Grounding.diorama_standing(token).cards
    1 = turn.(cards)
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    a = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
    same_owner = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, chart)
    fields = ~w(seat sacral)
    for key <- fields do
      true = same_owner[key] == point.(a[key], chart)
      true = norm(sub(CardRelationings.native_point(same_owner[key], chart), a[key])) < 1.0e-12
    end
    for hand <- ~w(left right) do
      true = same_owner["hips"][hand] == point.(a["hips"][hand], chart)
    end
    true = same_owner["hips"]["left"] != same_owner["hips"]["right"]

    cob = Enum.find(AtRestScene.read().things, &(&1.id == "cob"))
    incoming_from = point.(cob.origin, chart)
    groundward = point.(origins["groundward"], chart)
    read = EmbodiedRegarding.toward_sacral(same_owner, incoming_from, chart)
    true = read.toward == same_owner["sacral"]
    true = abs(read.extent - norm(sub(a["sacral"], cob.origin))) < 1.0e-12
    true = norm(sub(read.inverse_a.from, cob.origin)) < 1.0e-12

    {:ok, table} = AtRestSensory.table(cards, "personal", {build, role}, census, cell)
    params = %{"token" => table["token"], "point" => "0", "x" => "0.02", "y" => "-0.03", "depth" => "0"}
    {:ok, sensory} = AtRestSensory.lift(table, params)
    "refused" = sensory["acquisition"]
    {:error, stale} = AtRestSensory.lift(table, Map.put(params, "token", "stale"))
    {:error, overrun} = AtRestSensory.lift(table, Map.put(params, "depth", "0.2"))
    {:error, wrong_holding} = AtRestSensory.table(cards, "foreign-holding", {build, role}, census, cell)

    {role, %{sensory_comparison: Map.drop(sensory, ["token", "context"]),
      sensory_refusals: %{stale: stale, overrun: overrun, wrong_holding: wrong_holding},
      chart: chart, turn: turn.(cards), groundward: groundward,
      body: Map.take(same_owner, ~w(seat sacral hips eye light hipRegistration)),
      incoming_comparison: %{from_id: cob.id, from_source: cob.source, receiver: "local sacral comparison",
        signed: read.direction, toward: read.toward, from: read.from, extent: read.extent,
        inverse: read.inverse_a, mounted_wrist_receiver: nil}}}
  end)

fresh_owner = Ecto.UUID.generate()
{:ok, _} = Grounding.open_personal(fresh_owner, :ft)
fresh_name = "cr200-entry-" <> String.slice(fresh_owner, 0, 8)
{:ok, fresh_token} =
  CoStewardingProfile.claim(fresh_owner, fresh_name, "synthetic-private-passphrase", preserve_standing: true)
fresh_cards = fn -> Grounding.diorama_standing(fresh_token).cards end
"rest" = InauguralComingAboard.phase(fresh_cards.())
0 = turn.(fresh_cards.())
{:error, door_refusal} = InauguralComingAboard.elect_rooming(fresh_cards.(), %{"door" => "ROOMING/01"})
{:error, within_refusal} = InauguralComingAboard.within(fresh_cards.())
File.write!(path.("fresh-profile"), fresh_name)
File.write!(path.("body.json"), Jason.encode!(%{build: build, owners: bodies, pointer: pointing,
  before_seating_door_refusal: door_refusal, before_seating_locative_refusal: within_refusal}, pretty: true))

# Reuse the sealed CR-199 reader for two exact before/after rows and its finite regressions.
System.put_env("EARLINE_CR199_SCRATCH", scratch)
prior = Path.expand("../earline-head-cr199/native-readback.exs", __DIR__)
prior |> File.read!()
|> String.replace("psm_thirtieth_restep_gobbs_bars_yt_earline_cr199", "psm_thirtieth_restep_gobbs_bars_yt_earline_cr200")
|> Code.eval_string([], file: prior)

fresh = fresh_cards.()
0 = turn.(fresh)
phase = InauguralComingAboard.phase(fresh)
nil = InauguralComingAboard.elected_rooming(fresh)
%Standing{} = Repo.get!(Standing, fresh_owner, log: false)
File.write!(path.("fresh-confirmed"), Jason.encode!(%{native_auth_read_phase: phase, material_turn: 0, rooming: nil}))
