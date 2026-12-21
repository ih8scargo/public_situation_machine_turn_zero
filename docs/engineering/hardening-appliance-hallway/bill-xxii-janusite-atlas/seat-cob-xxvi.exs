# MIX_ENV=test, a84775c8, in-memory synthetic draft only. Reuse CR-127 fixture definitions.
[path] = System.argv()
{rev, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"a84775c88b0f8630e149a62ee234061ad1bc8dc0" = String.trim(rev)
fixture = Path.join(__DIR__, "lock-xxvi.exs")
[definitions, _] = String.split(File.read!(fixture), "\nalias PublicSituationMachineTurnZero.Architecture.{AtRestScene,", parts: 2)
Code.compile_string(definitions, fixture)
alias PublicSituationMachineTurnZero.Architecture.{AtRestStorybooking, AtRestScene, AtRestOnOn, EncompassingCards}
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
result = for name <- ~w(alpha beta), into: %{} do
  cards = LockXXVI.ready(name) |> LockXXVI.open()
  alias PublicSituationMachineTurnZero.Architecture.FirstXtLineage
  %{} = FirstXtLineage.issuing_origin(cards, "personal")
  nil = FirstXtLineage.issuing_origin(cards, "foreign")
  incomplete = Map.update!(cards, "events", &Enum.reject(&1, fn e -> e["operation"] == "inaugural_confirm" end))
  nil = FirstXtLineage.issuing_origin(incomplete, "personal")
  pending = cards |> LockXXVI.cmd("appoint_needle_from", %{"preceding" => 1}) |> LockXXVI.draft(name, "Later File · retained opening", 1)
  {:ok, state} = AtRestOnOn.begin(pending, sources, "personal", 7)
  {:ok, other} = AtRestOnOn.begin(pending, sources, "personal", 8)
  true = other.revision != state.revision and other.subject == state.subject
  charts = for side <- ~w(A B), into: %{} do
    cob = AtRestStorybooking.cob(cards, side)
    nil = cob.mounting
    nil = cob.release
    seat = EncompassingCards.shared_seat(0,side,cob.turn)
    nil = seat.supported_join
    0 = seat.material_delta
    {side, %{seat: seat, cob: Map.take(cob, ~w(turn preceding opening pin head tail first_xt_lineage second_xt xt_to_xt reference plane inverse mounting release)a)}}
  end
  {name, %{charts: charts, revision: state.revision, file: state.subject.file, source: Map.take(state.subject, [:revision,:pocket,:address,:turn])}}
end
defmodule SignedExport do
  def order(v) when is_map(v) do
    v |> Enum.map(fn {k, a} -> {to_string(k), order(a)} end) |> Enum.sort() |> Jason.OrderedObject.new()
  end
  def order(v) when is_list(v), do: Enum.map(v, &order/1)
  def order(v), do: v
end
File.write!(path, Jason.encode!(SignedExport.order(result), pretty: true) <> "\n")
