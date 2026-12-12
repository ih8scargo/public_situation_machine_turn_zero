alias PublicSituationMachineTurnZero.Architecture.{BoundedStageOne, OperativeAtRest}

build = "3e6096bb5a6f28c104342c34e4809456c4594b80"
geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
phase = BoundedStageOne.phase_registration(OperativeAtRest.prepare(build).sources)

context = %{
  revision: build,
  geometry_revision: geometry,
  owner_scope: "in-memory",
  turn: 0,
  draft_digest: "test"
}

event = Map.new(context, fn {key, value} -> {Atom.to_string(key), value} end)

event =
  Map.merge(event, %{
    "source" => phase.source,
    "receiver" => phase.receiver,
    "chart" => "A",
    "pending" => true,
    "elected" => true
  })

read = fn changes -> BoundedStageOne.read(Map.merge(event, changes), context, %{phase: phase}) end
{:ok, %{opened: false} = pending} = read.(%{"action" => "pending"})
{:ok, %{opened: false, phase: "opening-refused"} = opening} = read.(%{"action" => "opening"})

{:ok, %{opened: false, phase: "horn-refused"} = horn} =
  read.(%{"action" => "horn", "chart" => "B"})

{:error, :missing_election_or_assent} = read.(%{"action" => "opening", "elected" => false})
{:error, :duplicate_roll} = read.(%{"action" => "horn", "already_rolled" => true})
{:error, :wrong_receiver} = read.(%{"action" => "opening", "receiver" => "ROOMING/02"})
true = phase.closed_eye.a.hit.inside
false = phase.closed_light.a.hit.inside
false = phase.closed_light.b.hit.inside
true = abs(phase.closed_light.a.hit.parameter - 1.51508429275) < 1.0e-9
true = abs(List.last(phase.closed_light.a.hit.uv) - 1.217424691114) < 1.0e-9
true = abs(phase.closed_light.a.hit.parameter - phase.closed_light.b.hit.parameter) < 1.0e-9
false = phase.aimed_light["aperture"]["inside"]
true = phase.aimed_light["aperture"]["parameter"] == 0.0
true = phase.aimed_light["receiving"]["inside"]

IO.puts(
  Jason.encode!(%{native: phase, pending: pending, opening: opening, horn: horn}, pretty: true)
)
