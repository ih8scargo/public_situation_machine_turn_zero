alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGalleryNav,
  AuthoredMarkAddresses,
  AtRestDrawbridge,
  CardMotor,
  CardThreshold,
  FurnishingSurface,
  HeadTailRegistration,
  TheatreStanding
}

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)

reg =
  HeadTailRegistration.read(
    proposal,
    FurnishingSurface.road_registration(proposal),
    TheatreStanding.current_turn(cards)
  )

source = %{"descriptor" => %{"revision" => "synthetic-1"}, "path" => ["synthetic"]}
region = %{"holding" => "own", "turn" => 0, "predecessor" => nil, "pocket" => "one"}
d = AuthoredMarkAddresses.revise("IYT", nil, region, source)
[a, b, c] = d["marks"]

probe = fn ledger ->
  candidate = put_in(cards, ["furnishing_surface"], %{"authoredMarks" => ledger, "text" => "IYT"})
  AtRestGalleryNav.ordered_marks(candidate, source, "own", "one") != nil
end

tests = %{
  baseline: d,
  other_turn: put_in(d, ["region", "turn"], 1),
  other_predecessor: put_in(d, ["region", "predecessor"], "other"),
  other_holding: put_in(d, ["region", "holding"], "other"),
  other_pocket: put_in(d, ["region", "pocket"], "other"),
  other_path: put_in(d, ["source", "path"], ["other"]),
  wrong_revision: put_in(d, ["source", "descriptor", "revision"], "old"),
  reordered: %{d | "marks" => [c, b, a]},
  duplicate: %{d | "marks" => [a, Map.put(b, "identity", a["identity"]), c]},
  exchanged: %{
    d
    | "marks" => [Map.put(a, "identity", b["identity"]), Map.put(b, "identity", a["identity"]), c]
  },
  old_text: AuthoredMarkAddresses.revise("I", nil, region, source)
}

accepted = Map.new(tests, fn {k, v} -> {k, probe.(v)} end)
IO.inspect(accepted)
{:ok, seated} = CardMotor.command(cards, :ft, "inaugural_seat", %{"holding" => "own"})
touch = get_in(seated, ~w(inaugural_coming_aboard firstTouch))
gallery = CardThreshold.gallery_rotation("ROOMING/02")

rows =
  for chart <- ~w(A B),
      direction <- ~w(here across),
      p <- [
        1169,
        1170,
        1190,
        1230,
        1240,
        1245,
        1249,
        1255,
        1260,
        1265,
        1272,
        1275,
        1280,
        1320,
        1321
      ] do
    packet = %{
      "holding" => "own",
      "occasion" => touch["occasion"],
      "chart" => chart,
      "station" => 26,
      "operation" => "preview",
      "elevation" => p / 1000,
      "direction" => direction
    }

    case AtRestDrawbridge.read(seated, "owner", "own", gallery, packet) do
      {:ok, r} when p in 1170..1320 ->
        nil = r.actual
        nil = r.material_step
        nil = r.receiving_face

        [
          chart,
          direction,
          p,
          Map.take(r, [:reference, :preview, :signed_delta, :authored_i, :seat, :bar, :actual])
        ]

      {:error, reason} when p in [1169, 1321] ->
        [chart, direction, p, reason]
    end
  end

alias PublicSituationMachineTurnZero.Architecture.{ProjectioningLaw, InscriptionResolution}
u = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, InscriptionResolution.letters()).u13

data = %{
  u: Map.take(u, [:id, :center, :zeroeth, :tines, :civic_cage, :normalized_center]),
  helper: accepted,
  bridge: rows,
  charts: Map.new(~w(A B), fn k -> {k, HeadTailRegistration.interim_strings(reg, k)} end),
  head: reg["head"],
  tail: reg["tail"],
  receiver: reg["receiving"],
  circle: reg["circle"],
  seam: reg["seam"],
  yt: AtRestDrawbridge.bellows_slices("A", 0.005, true)
}

IO.puts("CONTROL " <> Jason.encode!(data))
