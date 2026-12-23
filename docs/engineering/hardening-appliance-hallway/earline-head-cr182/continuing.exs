# Exercise the existing two-TURN synthetic writer, with the private launch set to two.
alias PublicSituationMachineTurnZero.Repo

"psm_thirtieth_restep_gobbs_bars_yt_cr182_" <> _ = Repo.config()[:database]
private = System.fetch_env!("PSM_CR173_RESOUNDING_FIXTURE")
fixture = "test/browser/gobbs_cr174_yt_fixture.exs"
source = File.read!(fixture)
appointment = "    before = row.()"
[_, _] = String.split(source, appointment)

# Observe prepared reception immediately after both authored local drafts save,
# before the fixture attempts HEAD, TAIL or LOCK for the next acquired TURN.
readback = ~S"""
    alias PublicSituationMachineTurnZero.Architecture.{DirectedHarbor, FurnishingSurface, ReceivedHailing}
    draft = saved["record"]["two"]
    frame = saved["frame"]
    current = cards.(profile)
    proposal = FurnishingSurface.ordinary_proposal(current)
    source = DirectedHarbor.source(frame, "saved", draft, nil)
    true = source.index == i - 1 and proposal["from"] == i - 1
    true = source.term == proposal["draftDigest"]
    true = proposal["holdingCourse"] == holding
    control =
      for chart <- ~w(A B), into: %{} do
        receiver = ReceivedHailing.local_receiver(source, frame, current, chart)
        reading = if receiver do
          %{
            turn: receiver.side.turn,
            chart: receiver.side.chart,
            term: receiver.side.term,
            pocket: receiver.side.pocket,
            address: receiver.side.address,
            own_center: receiver.side.plane["center"]
          }
        end
        {chart, reading}
      end
    observed = %{
      current_turn: i - 1, term: source.term, authored_frame_present: is_map(proposal["authoringFrame"]),
      pocket: proposal["pocket"], address: proposal["address"], actual_local_receiver: control
    }
    File.write!(path <> ".prepared", Jason.encode!(observed) <> "\n", [:append])
"""
Code.eval_string(String.replace(source, appointment, readback <> appointment), [], file: fixture)

prepared =
  private <> ".prepared"
  |> File.stream!()
  |> Enum.map(&Jason.decode!/1)

[0, 1, 2] = Enum.map(prepared, & &1["current_turn"])

%{"steps" => [first, second, exhausted], "views" => views} =
  File.read!(private <> ".json") |> Jason.decode!()

[1, 2] = Enum.map([first, second], &get_in(&1, ["receipt", "turn"]))

initial_xt = first["receipt"]["firstXt"]["origin"]["zeroToOne"]
^initial_xt = second["receipt"]["firstXt"]["origin"]["zeroToOne"]
true = first["receipt"]["pinning"] != second["receipt"]["pinning"]
"Insufficient isolated EX-TENT balance." = exhausted["refused"]

turns =
  for entry <- [first, second] do
    receipt = entry["receipt"]
    account = receipt["isolatedExtent"]
    %{
      index: receipt["turn"], predecessor: entry["prior"],
      sequence: [entry["sequenceBefore"], entry["sequenceAfter"]],
      pin: receipt["pinning"], xt_zero_to_one: receipt["firstXt"]["origin"]["zeroToOne"],
      authored_revision: receipt["revision"],
      head_and_immediate_tail_agree:
        receipt["savedRooming"]["head"] == entry["tail"]["headComparison"],
      account: Map.take(account, ~w(opening issued remaining carried physicalPayout))
    }
  end

File.write!(System.fetch_env!("PSM_CR182_CONTINUING"), Jason.encode!(%{
  build: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  turns: turns,
  prepared_reception: prepared,
  exact_retained_read_order: Enum.map(views, & &1["turn"]),
  unsuccessful_third: exhausted["refused"],
  controls: ["early TAIL", "wrong PIN", "wrong originating TURN", "foreign owner",
             "wrong face", "stale LOCK", "transaction rollback", "duplicate sweep"]
}, pretty: true) <> "\n")
