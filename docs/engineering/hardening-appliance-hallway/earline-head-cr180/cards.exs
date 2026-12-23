alias PublicSituationMachineTurnZero.Architecture.{CardMotor, RailContinuity, ProjectioningLaw}

path =
  "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr177/crosswalk.json"

%{"cards" => catalogue} = path |> File.read!() |> Jason.decode!()
cards = CardMotor.initial()
by_id = Map.new(catalogue, &{&1["id"], &1})

rows =
  for chart <- ~w(A B), face <- RailContinuity.read(cards, chart).cards do
    id = face["id"]
    other = if chart == "A", do: "B", else: "A"
    reverse = CardMotor.face(face["ordinal"], other)["id"]
    true = CardMotor.face(face["ordinal"], chart)["id"] == id
    true = face["returnTo"] == reverse
    entry = Map.fetch!(by_id, id)
    true = entry["reciprocalReturn"] == reverse

    %{
      face: id,
      reciprocal: reverse,
      ordinal: face["ordinal"],
      chart: chart,
      local_law: entry["law"]["localBinding"],
      finite_receiver: entry["consumers"]["finiteReceiver"]
    }
  end

20 = length(rows)
0 = Enum.count(rows, & &1.local_law)
0 = Enum.count(rows, & &1.finite_receiver)
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
{:error, unresolved} = ProjectioningLaw.require_integrated(law)

workshop =
  for chart <- ~w(A B), into: %{} do
    {:ok, projection} = ProjectioningLaw.workshop_projection(law, chart)
    {chart, Map.take(projection, [:id, :center, :forward, :reverse, :return_toward_here])}
  end

File.write!(
  System.fetch_env!("PSM_CR180_CARDS"),
  Jason.encode!(
    %{
      exact_catalogue: path,
      signed_face_readbacks: rows,
      local_law_count: 0,
      bound_receiver_count: 0,
      open_law_operands: unresolved,
      u13_workshop: workshop
    },
    pretty: true
  ) <> "\n"
)
