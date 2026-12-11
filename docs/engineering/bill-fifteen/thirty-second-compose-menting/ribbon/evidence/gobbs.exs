alias PublicSituationMachineTurnZero.Architecture.{
  AtRestNativeIII,
  AtRestScene,
  CardMotor,
  FurnishingSurface,
  InauguralComingAboard,
  InscriptionResolution,
  NinthInscription,
  ResponsiveApproach,
  TheatreStanding
}

command = fn cards, action, payload ->
  CardMotor.command(cards, :ft, action, Map.put(payload, "holding", "detached-gobbs-thirty-first"))
end

initial = CardMotor.initial()
{:error, _} = command.(initial, "inaugural_within", %{"direction" => 1})
{:ok, seated} = command.(initial, "inaugural_seat", %{})
{:ok, inside} = command.(seated, "inaugural_within", %{"direction" => 1})
door = InauguralComingAboard.prepared()
{:ok, roomed} = command.(inside, "inaugural_rooming", %{"door" => door})
[pocket | _] = InauguralComingAboard.pockets(door)
address = [0, 0]
{:ok, lock} = InauguralComingAboard.prospect(door, pocket["key"], address, ResponsiveApproach.initial())
{:error, _} = InauguralComingAboard.prospect(door, pocket["key"], [4, 4], ResponsiveApproach.initial())
{:ok, confirmed} = command.(roomed, "inaugural_confirm", %{"lock" => lock})
{:error, _} = command.(confirmed, "inaugural_confirm", %{"lock" => lock})
nil = confirmed["piece"]
nil = TheatreStanding.current_turn(confirmed)
read = AtRestNativeIII.read(confirmed, AtRestNativeIII.initial())

flat = NinthInscription.read()
true = NinthInscription.allowed?(flat.initial)
true = NinthInscription.allowed?([0, 0])
false = NinthInscription.allowed?([0.45, 0.26])
false = NinthInscription.allowed?([0.22, 0.53])

cages = InscriptionResolution.curved_cages()
words = cages |> Enum.chunk_by(& &1["word"]) |> Enum.map(&Enum.map_join(&1, fn cage -> cage["letter"] end))
["THE", "PUBLIC", "SITUATION", "MACHINE"] = words
25 = length(cages)
%{things: things} = AtRestScene.read()
cob = Enum.find(things, &(&1.id == "cob"))
globular = Enum.find(cob.shapes, &(&1.kind == :globe))

{:ok, drafted} = CardMotor.command(confirmed, :ft, "ordinary_text", %{"text" => "T", "turn" => "0"})
draft_revision = FurnishingSurface.digest("T")
image_digest = FurnishingSurface.digest("detached image identity control")
{:error, _} = CardMotor.command(drafted, :ft, "ordinary_image", %{
  "revision" => FurnishingSurface.digest("stale"), "image_digest" => image_digest
})
{:ok, appointed} =
  CardMotor.command(drafted, :ft, "ordinary_image", %{
    "revision" => draft_revision, "image_digest" => image_digest
  })
nil = appointed["piece"]
nil = TheatreStanding.current_turn(appointed)
IO.puts(Jason.encode!(%{
  compared: "3ba1646e7e8c73204ba45cf7cd2f8f0a827f09d3",
  nativeIII: Map.take(read, [:phase, :receipt]),
  material: confirmed["piece"],
  materialTurn: TheatreStanding.current_turn(confirmed),
  flat: flat,
  inscription: %{
    words: words,
    ordered: Enum.map(cages, fn cage ->
      native = cage["native"]
      %{id: cage["id"], letter: cage["letter"], from: native["from"], toward: native["toward"]}
    end),
    nativeShape: globular
  },
  image: FurnishingSurface.read(appointed)["image"],
  rejected: ["SWIRL before Seat", "address [4,4]", "reused confirmation", "Flat outside the permitted displacement"],
  scope: "Detached native Motor and geometry. The source-served status was verified separately."
}, pretty: true))
