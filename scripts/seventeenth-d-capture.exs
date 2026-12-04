alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Architecture.TenthMaterial
alias TenthMaterial.Passage

database = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB")

prefix =
  case System.get_env("SEVENTEENTH_CAPTURE_SCOPE", "d") do
    "d" -> "psm_seventeenth_d_candidate_"
    "e" -> "psm_seventeenth_e_candidate_"
    "f" -> "psm_seventeenth_f_candidate_"
  end

unless Mix.env() == :dev and database == System.fetch_env!("PSM_DEV_DATABASE") and
         database == Repo.config()[:database] and
         database != System.get_env("PSM_TEST_DATABASE") and
         String.starts_with?(database, prefix) do
  raise "Use the separate disposable fixture database for this Seventeenth capture scope."
end

owner = Ecto.UUID.generate()
pose = %{phase: :pocketing, room: "ROOMING/01"}

ground = fn action, fields ->
  {:ok, current} = Grounding.read(owner)
  command = Map.merge(fields, %{"action" => action, "expected" => current["revision"]})
  {:ok, next} = Grounding.command(owner, :ft, command)
  next
end

ground.("ground", %{"scope" => "personal"})
ground.("navigate", %{"folder" => "garden"})

origin =
  ground.("appoint_pittoning", %{"file" => "garden-notes", "bearing" => "XT TOWARD YT"})

reference =
  ground.("appoint_reference", %{
    "pittoning" => origin["pittoning"]["id"],
    "u" => 0.18,
    "v" => -0.10,
    "operativeFoot" => "left",
    "lanterning" => "Little ROUNDING Footing /12"
  })

{:ok, rest} = TenthMaterial.read(owner)
ground.("appoint_fountain", %{"resource" => "garden-notes"})
ground.("incoming", %{"open" => true})
before = ground.("receive", %{})

{:ok, draft} =
  TenthMaterial.command_seventeenth(
    owner,
    :ft,
    %{
      "action" => "prepare",
      "expected" => rest["revision"],
      "material" => %{
        "field" => "seat",
        "name" => "Particular authored extent",
        "where" => "HERE-HERE FROM HERE",
        "region" => "center",
        "wedging" => "above",
        "words" => "UP OVER"
      }
    },
    pose,
    before["revision"]
  )

{:ok, ^draft} = TenthMaterial.read(owner)
{:ok, ^before} = Grounding.read(owner)
{:ok, prospective} = Passage.back_plane(draft["draft"])

furnish =
  draft["draft"]
  |> Map.take(~w(term material))
  |> Map.merge(%{"action" => "furnish", "expected" => draft["revision"]})

{:error, :unauthorized} =
  TenthMaterial.command_seventeenth(owner, :tf, furnish, pose, before["revision"])

{:ok, ^draft} = TenthMaterial.read(owner)
{:ok, ^before} = Grounding.read(owner)

{:ok, after_step} =
  TenthMaterial.command_seventeenth(owner, :ft, furnish, pose, before["revision"])

{:ok, ^after_step} = TenthMaterial.read(owner)
{:ok, after_ground} = Grounding.read(owner)
qualified = after_step["standing"]
^prospective = qualified["passage"]["backPlane"]
nil = qualified["receipt"]
nil = qualified["passage"]["occupiedReceipt"]
0 = qualified["actualAcquisitionDelta"]

project = fn state ->
  Map.take(state, ~w(phase revision)) |> Map.put("hasQualifiedB", state["standing"] != nil)
end

lockings = fn state -> Map.take(state["lockings"], ~w(incoming outgoing)) end
particular = reference["particularReference"]

witness = %{
  "sourceCheckpoint" => "e8d121315138be09cc35c2a4fa30f787cc5b95fc",
  "origin" => Map.take(origin["pittoning"], ~w(id file bearing point anchor sacral)),
  "folder" => Map.take(before["folder"], ~w(id label)),
  "pocketing" => Map.take(particular, ~w(id address anchor segmentation sourceRevision)),
  "material" => Map.take(qualified, ~w(text term turn material source revision room pocket)),
  "placement" => Map.take(qualified["placement"], ~w(head tail path projected developed)),
  "atRest" => Map.put(project.(rest), "groundingRevision", reference["revision"]),
  "fashioning" => project.(draft),
  "beforeStep" =>
    Map.merge(project.(draft), %{
      "groundingRevision" => before["revision"],
      "hold" => draft["seventeenthHolding"]["state"],
      "lockings" => lockings.(before),
      "pin" => draft["seventeenthHolding"]["pin"],
      "prospective" => prospective["origin"]
    }),
  "afterStep" =>
    Map.merge(project.(after_step), %{
      "groundingRevision" => after_ground["revision"],
      "consequence" => qualified["seventeenth"]["consequent"],
      "lockings" => lockings.(after_ground),
      "placement" => qualified["passage"]["backPlane"]["origin"],
      "rezippered" => qualified["rezippered"],
      "receipt" => qualified["receipt"],
      "actualAcquisitionDelta" => qualified["actualAcquisitionDelta"],
      "physicalPassage" => qualified["physicalPassage"]
    })
}

artifact = "docs/architecture/inspectioning/one-working-machine/seventeenth-d-authority.json"

case System.argv() do
  ["--write"] ->
    File.write!(artifact, Jason.encode!(witness, pretty: true) <> "\n")

  [] ->
    ^witness = artifact |> File.read!() |> Jason.decode!()
end

IO.puts("Frozen TURN authority reproduced from disposable FT operation and shared readback.")
