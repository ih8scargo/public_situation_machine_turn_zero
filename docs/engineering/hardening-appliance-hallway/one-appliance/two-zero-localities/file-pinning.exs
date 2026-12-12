alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestNativeIII,
  AtRestStringing,
  CardMotor,
  FurnishingSurface,
  TerminalBearinging,
  TheatreStanding
}

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"ed022d8fb2aca38362112f00965df7c17d71f17c" = build = String.trim(head)
"psm_two_zero_inspection" = Repo.config()[:database]
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", "psm_two_zero_inspection")
:ok = Ecto.Adapters.SQL.Sandbox.checkout(Repo)

owner = to_string(Ecto.UUID.generate())
foreign = to_string(Ecto.UUID.generate())
{:ok, %{"id" => "personal"}} = Grounding.open_personal(owner, :ft)
card = fn -> Grounding.diorama_standing(owner).cards end
chosen = "ROOMING/01"
operate = fn local, fields -> AtRestNativeIII.operate(owner, card.(), local, fields, chosen) end

command = fn operation, params ->
  Grounding.card_event(owner, :ft, operation, params, card.())
end

{:ok, folder, descriptor} =
  Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)

source = %{"descriptor" => descriptor, "path" => ["garden"]}
wrong_digest = put_in(source, ["descriptor", "revision"], "sha256:" <> String.duplicate("0", 64))
wrong_folder = %{source | "path" => ["garden", "plans"]}

{:error, :resource} =
  Grounding.ordinary_resources(foreign, "personal", ["garden"], "garden-notes", 0)

{:error, :resource} =
  Grounding.ordinary_resources(owner, "personal", ["garden", "plans"], "garden-notes", 0)

{:error, :resource} =
  Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0,
    revision: wrong_digest["descriptor"]["revision"]
  )

{:ok, _, nil} = Grounding.ordinary_resources(owner, "personal", ["garden"], nil, 0)
nil = AtRestNativeIII.read(card.(), AtRestNativeIII.initial()).receipt
false = AtRestStringing.authorized?(CardMotor.initial(), "personal")

{:ok, local} = operate.(AtRestNativeIII.initial(), %{"action" => "touch"})
{:ok, _} = command.("inaugural_within", %{"direction" => 1})
{:ok, local} = operate.(local, %{"action" => "door"})
{:error, _} = operate.(local, %{"action" => "pocket", "address" => [8, 8]})
{:ok, local} = operate.(local, %{"action" => "pocket", "address" => [0, 0]})
{:ok, locked} = operate.(local, %{"action" => "lock"})
confirmation = %{"action" => "confirm", "token" => locked.lock.token, "face" => "A"}
{:error, _} = operate.(locked, %{confirmation | "face" => "B"})
{:ok, _} = operate.(locked, confirmation)
{:error, _} = operate.(locked, confirmation)
before = card.()
receipt = AtRestNativeIII.read(before, AtRestNativeIII.initial()).receipt
true = AtRestStringing.authorized?(before, "personal")
false = AtRestStringing.authorized?(before, "work")
initial_turn = TheatreStanding.current_turn(before)

save = fn author, old, words, from ->
  AtRestStringing.save(author, old, %{
    "text" => words,
    "occasion" => FurnishingSurface.ordinary_occasion(old),
    "draft_source" => from
  })
end

{:error, _} = save.(foreign, before, "foreign", source)
{:error, _} = save.(owner, before, "wrong revision", wrong_digest)
{:error, _} = save.(owner, before, "wrong folder", wrong_folder)
{:error, _} = save.(owner, before, "geometry only", %{"pin" => [3.18, 2.3, -1]})
{:ok, empty} = save.(owner, before, "", source)
^initial_turn = TheatreStanding.current_turn(empty)

words = "FIRST · authorized isolated Stringing witness"
{:ok, signed} = save.(owner, empty, words, source)
%{"draftSource" => ^source, "text" => ^words} = FurnishingSurface.read(signed)
{:error, _} = save.(owner, empty, words, source)
{:ok, seated} = command.("ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(seated)
token = FurnishingSurface.token(seated, proposal)
{:error, _} = command.("surface_open", %{"token" => token, "ordinary_source" => wrong_digest})
{:ok, opened} = command.("surface_open", %{"token" => token, "ordinary_source" => source})
{:error, _} = command.("surface_open", %{"token" => token, "ordinary_source" => source})
first = TheatreStanding.current_turn(opened)
^descriptor = first["reciprocalSuccession"]["ordinaryResource"]

words_later = "SECOND · recognized successor Stringing witness"
{:ok, current} = save.(owner, opened, words_later, source)
{:ok, second_square} = command.("ordinary_square", %{"index" => 3})
bearing = first["bearing"] - 1.25
later_proposal = FurnishingSurface.ordinary_proposal(second_square, bearing)
later_token = FurnishingSurface.token(second_square, later_proposal)

{:ok, latest} =
  command.("surface_open", %{
    "token" => later_token,
    "bearing" => bearing,
    "ordinary_source" => source
  })

later = TheatreStanding.current_turn(latest)
^descriptor = later["reciprocalSuccession"]["ordinaryResource"]
transfer = TerminalBearinging.read(latest)
nil = TerminalBearinging.between("work", first, later)

changed_receiver =
  put_in(later, ["reciprocalSuccession", "needles", "toward", "address"], [
    later["index"],
    "wrong-XT",
    [0, 0]
  ])

nil = TerminalBearinging.between("personal", first, changed_receiver)

{:ok, %{"id" => "personal"}} = Grounding.open_personal(foreign, :ft)

ground = fn action, fields ->
  {:ok, state} = Grounding.read(foreign)

  Grounding.command(
    foreign,
    :ft,
    Map.merge(fields, %{"expected" => state["revision"], "action" => action})
  )
end

{:ok, _} = ground.("navigate", %{"folder" => "garden"})
pin = %{"file" => "garden-notes", "bearing" => "XT TOWARD YT"}
{:error, :pittoning_bearing} = ground.("appoint_pittoning", %{pin | "bearing" => "wrong-XT"})
{:ok, appointed} = ground.("appoint_pittoning", pin)
{:error, :same_pittoning} = ground.("appoint_pittoning", pin)
first_pin = appointed["pittoning"]

placement = %{
  "pittoning" => first_pin["id"],
  "u" => "0.18",
  "v" => "-0.10",
  "operativeFoot" => "right",
  "lanterning" => "Little ROUNDING Footing /24"
}

{:ok, first_placement} = ground.("appoint_reference", placement)
prior_reference = first_placement["particularReference"]
{:ok, next_placement} = ground.("appoint_reference", %{placement | "u" => "-0.25"})
later_reference = next_placement["particularReference"]
true = later_reference["predecessor"] == prior_reference["id"]
{:ok, later_appointment} = ground.("appoint_pittoning", %{pin | "bearing" => "OVER ACROSS"})
later_pin = later_appointment["pittoning"]
true = later_pin["predecessor"] == first_pin["id"]
{:error, :reference_origin} = ground.("appoint_reference", placement)
file_digest = descriptor["revision"]
^file_digest = first_pin["file"]["revision"]
^file_digest = later_pin["file"]["revision"]

keep_turn = fn turn ->
  %{
    turn: turn["index"],
    bearing: turn["bearing"],
    needles: get_in(turn, ["reciprocalSuccession", "needles"]),
    ordinaryFile: get_in(turn, ["reciprocalSuccession", "ordinaryResource"]),
    road: get_in(turn, ["reciprocalSuccession", "road", "registration"])
  }
end

IO.puts(
  Jason.encode!(%{
    build: build,
    fixture: "isolated disposable signed owners and public Garden Notes fixture",
    folder: Map.take(folder, ~w(id label parent)),
    file: Map.take(descriptor, ~w(id folder label revision scope source)),
    receipt: receipt,
    authored: [words, words_later],
    draft_revisions: [
      FurnishingSurface.digest(FurnishingSurface.read(signed)["text"]),
      FurnishingSurface.digest(FurnishingSurface.read(current)["text"])
    ],
    turns: [keep_turn.(first), keep_turn.(later)],
    historical_groundward_office: %{
      pinning:
        Enum.map(
          [first_pin, later_pin],
          &Map.take(&1, ~w(id predecessor revision folder file bearing disposition))
        ),
      references:
        Enum.map(
          [prior_reference, later_reference],
          &Map.take(&1, ~w(id predecessor revision address anchor hereHere authority pittoning))
        )
    },
    transport: Map.take(transfer || %{}, [:terminal, :head, :mounted_terminal, :landing_receipt]),
    refused:
      ~w(wrong-owner wrong-folder wrong-file-revision empty-material geometric-pointer-only wrong-xt wrong-receiver duplicate-confirm replayed-save replayed-surface foreign-holding)
  })
)
