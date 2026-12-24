# Reuse Gobbs's ordinary fixture to re-anchor the exact signed acquired course.
# Load the existing TURN ZERO actor instead of exercising the fixture writer.
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"53aab6d4c81319f8a71832d7160f92e9923c928f" = String.trim(revision)
source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr201/native.exs"
{original, 0} = System.cmd("git", ["show", "5f6cde029ebf696fbafdcacb5bc49f8f101255ed:" <> source])
scratch = System.fetch_env!("GOBBS_CONJOINT_SCRATCH")

File.cp!(
  System.fetch_env!("EARLINE_PREPARED_ELECTOR_FILE"),
  Path.join(scratch, "election-fixture.json")
)

original =
  String.replace(
    original,
    ~s|Code.require_file("test/browser/gobbs_cr173_pedal_fixture.exs")|,
    ""
  )

original = String.replace(original, "1..420", "1..900")

extension = ~S'''
alias PublicSituationMachineTurnZero.Architecture.{AuthoredMarkAddresses, ContinuityProduction, FurnishingSurface, SameMaterialSource, TheatreStanding}
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
read_lines =
  for side <- ~w(a b), into: %{} do
    owner = login.(entering[side])
    other = login.(entering[if(side == "a", do: "b", else: "a")])
    saved = row.(owner)
    {:ok, signed} = Grounding.read(owner.token)
    own_cards = cards.(owner)
    key = [signed["scope"], signed["revision"], signed["cardMotor"]["sequence"]]
    turn = TheatreStanding.current_turn(own_cards)
    closure = turn["reciprocalSuccession"]
    %{binding: binding, turn: ^turn} = SameMaterialSource.read(own_cards)
    authored_scope = Map.take(binding, [:turn, :term, :material, :pocket, :address, :folder])

    alias PublicSituationMachineTurnZero.Architecture.{BowStringRegard, TransverseCircuit}
    owner_bow = Map.new(~w(A B), fn chart ->
      wall = TransverseCircuit.longhouse_wall()
      bow = BowStringRegard.read(wall, chart)
      recorded = BowStringRegard.with_recorded(bow, turn, chart)
      true = recorded.own_screen.turn == 1
      true = recorded.own_screen.center_residual < 1.0e-9
      nil = recorded.own_screen.mounted
      {chart, recorded}
    end)
    alias PublicSituationMachineTurnZero.Architecture.{AcquiredTail, AtRestRestep, AtRestStorybooking}
    custody = closure["stringingCustody"]
    alias PublicSituationMachineTurnZero.Architecture.{HeadTailRegistration, ProjectioningLaw}
    authored_ends = Map.new(~w(A B), &{&1, HeadTailRegistration.acquired(turn, &1)})
    {:error, law_gates} = ProjectioningLaw.require_integrated(ProjectioningLaw.read(%{opened_yt_toward_yt: nil}))

    interpolated = closure["interpolation"]
    native_restep = AtRestRestep.read(own_cards, holding, nil)
    carried = case AtRestStorybooking.replay(turn) do
      {:ok, replayed} -> Map.take(replayed, ~w(source inverse fraction))
      other -> other
    end
    phase = %{
      retained_fraction: get_in(turn, ["regarding", "interpolation"]),
      receipt_interpolation: if(is_map(interpolated), do: Map.take(interpolated, ~w(fraction source)), else: interpolated),
      recorded_seventh_replay: carried,
      stringing: Map.take(custody, ~w(term stringing sourceLetter)),
      prepared: if(native_restep[:prepared], do: Map.take(native_restep.prepared, [:preceding, :pocket, :address, :draft_revision])),
      acquired: if(native_restep[:acquired], do: Map.take(native_restep.acquired, [:turn, :pocket, :address, :revision])),
      tail_course: Map.new(~w(A B), fn chart ->
        tail = AcquiredTail.course(own_cards, turn, chart)
        {chart, if(tail, do: %{prior: tail.previous, current: Map.take(tail.current, [:phase, :turn, :pin, :tail]),
          pin: tail.pin, return: tail.roundabout && Map.take(tail.roundabout, [:tail_closure, :supported_return])})}
      end),
      unindexed_read: case AtRestRestep.interpolation_read(own_cards, holding, nil) do
        {:ok, trial} -> Map.take(trial, [:turn, :term, :pocket, :road, :resolutioning, :reservation_fraction, :standing, :refusal])
        {:error, reason} -> %{refusal: reason}
      end,
      prepared_probe: case AtRestRestep.interpolation_read(own_cards, holding, 0) do
        {:ok, trial} -> Map.take(trial, [:turn, :term, :pocket, :road, :resolutioning, :reservation_fraction])
        {:error, reason} when is_binary(reason) -> %{refusal: reason}
        _ -> %{refusal: "current signed prepared interpolation unavailable"}
      end
    }
    ledger = closure["authoredMarks"]
    road = closure["road"]
    %{extent: count} = reservation = SameMaterialSource.reserve(ledger)
    raw = Enum.map_join(ledger["marks"], & &1["mark"])
    same = AuthoredMarkAddresses.revise(raw, ledger, ledger["region"], ledger["source"])
    true = same["marks"] == ledger["marks"]
    new = AuthoredMarkAddresses.revise(raw <> "Q", ledger, ledger["region"], ledger["source"])
    true = Enum.take(new["marks"], count) == ledger["marks"]
    %{extent: new_count} = SameMaterialSource.reserve(new)
    true = new_count == count + 1
    bound = AuthoredMarkAddresses.bind(new, road, ledger["priorMaterial"])
    1 = bound["extentPerMark"]
    nil = SameMaterialSource.reserve(Map.put(new, "revision", ledger["revision"]))
    duplicate = Map.update!(new, "marks", fn [first, second | remaining] ->
      [first, Map.put(second, "identity", first["identity"]) | remaining]
    end)
    nil = SameMaterialSource.reserve(duplicate)
    equal = AuthoredMarkAddresses.revise("Z" <> String.slice(raw,1..-1//1), ledger, ledger["region"], ledger["source"])
    true = equal["count"] == count
    true = equal["revision"] != ledger["revision"]
    %{digest: changed_seal} = SameMaterialSource.reserve(equal)
    true = changed_seal != reservation.digest
    true = FurnishingSurface.digest(raw) == ledger["revision"]
    marks = %{old_count: count, one_candidate: List.last(new["marks"])["address"], current_term: ledger["revision"],
      prior_mark_identities_exact: true, retry_equal: true, stale_refused: true, duplicate_refused: true,
      equal_count_changed_term: true, extent_per_mark: 1, geometric_mark: nil,
      road_registration: road["registration"], retained_interval: road["interval"], full_developed: road["developed"]}
    lines = for chart <- ~w(A B), into: %{} do
      line = ContinuityProduction.source_line(own_cards, holding, chart, owner.token, key)
      nil = ContinuityProduction.source_line(own_cards, holding, chart, other.token, key)
      nil = ContinuityProduction.source_line(own_cards, "unsupported-holding", chart, owner.token, key)
      nil = SameMaterialSource.read(put_in(own_cards, ["piece", "id"], "changed-occurrence"))
      true = line.authored_revision == binding.term
      true = line.material == binding.material
      nil = line.regarding.e14.binding
      nil = line.regarding.e14.segment_addresses
      nil = line.surfacing.e14_geometry
      nil = line.e_appointment.ordered_lines
      true = line.turn == 1
      corners = PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.crossing_regard(sources["projectioning-crossing"],chart)
      nil = corners.common_square_binding
      {chart, %{turn: line.turn, term: line.authored_revision, file: line.file, registration: line.registration,
        held_lexical_e: line.regarding.e14, other_u: line.regarding.additional_u, e_native_geometry: line.surfacing.e14_geometry,
        e_lines: line.e_appointment.ordered_lines, head_tail: line.interim, prior_pin: line.succession.preceding_terminal,
        prefix: line.course.interval, course_inverse: line.inverse_residual,
        native_path: line.native, pocket: line.pocket, address: line.address,
        mark_airplane: Map.drop(line.mark_reservation, [:last]),
        corner_candidates: Enum.flat_map(corners.native_squares, fn square ->
          square.corners |> Enum.with_index(1) |> Enum.map(fn {p,i} -> %{square: square.id, slot: i, point: p, mounted: nil} end)
        end)}}
    end
    true = lines["A"].registration == lines["B"].registration
    16 = length(lines["A"].corner_candidates)
    ^saved = row.(owner)
    {side, %{lines: lines, marks: marks, accepted_line: Map.take(closure, ~w(turn material revision pinning)), owner_bow: owner_bow, phase: phase, authored_scope: authored_scope, authored_ends: authored_ends, law_gates: law_gates, wrong_owner_refused: true, row_exact: true}}
  end
write.("head-a-lines.json", read_lines)
'''

if System.get_env("HEAD_A_NATIVE_ONLY") == "1" do
  [setup, _later] = String.split(original, ~s|a = profiles["a"]|, parts: 2)

  output = ~S"""
  write = fn name, payload ->
    file = Path.join(scratch, name)
    File.write!(file, Jason.encode!(payload, pretty: true))
    File.chmod!(file, 0o600)
  end
  """

  Code.eval_string(setup <> output <> "\n" <> extension, [], file: source)
else
  marker = "elector_result ="
  [before, after_marker] = String.split(original, marker)
  Code.eval_string(before <> extension <> "\n" <> marker <> after_marker, [], file: source)
end
