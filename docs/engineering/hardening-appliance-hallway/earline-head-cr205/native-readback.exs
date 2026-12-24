# Reuse Gobbs's ordinary fixture to re-anchor the exact signed acquired course.
# Load the existing TURN ZERO actor instead of exercising the fixture writer.
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"7909b9a5871bb8f10312d5006303f47d8e384923" = String.trim(revision)
source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr201/native.exs"
{original, 0} = System.cmd("git", ["show", "8d7a335f239b787f78d07df0df466329d9e96e7f:" <> source])
scratch = System.fetch_env!("GOBBS_CONJOINT_SCRATCH")
File.cp!(System.fetch_env!("EARLINE_PREPARED_ELECTOR_FILE"), Path.join(scratch, "election-fixture.json"))
original = String.replace(original, ~s|Code.require_file("test/browser/gobbs_cr173_pedal_fixture.exs")|, "")

extension = ~S'''
alias PublicSituationMachineTurnZero.Architecture.ContinuityProduction
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
read_lines =
  for side <- ~w(a b), into: %{} do
    owner = login.(entering[side])
    other = login.(entering[if(side == "a", do: "b", else: "a")])
    saved = row.(owner)
    {:ok, signed} = Grounding.read(owner.token)
    own_cards = cards.(owner)
    key = [signed["scope"], signed["revision"], signed["cardMotor"]["sequence"]]
    lines = for chart <- ~w(A B), into: %{} do
      line = ContinuityProduction.source_line(own_cards, holding, chart, owner.token, key)
      nil = ContinuityProduction.source_line(own_cards, holding, chart, other.token, key)
      nil = line.regarding.e14.binding
      nil = line.regarding.e14.segment_addresses
      nil = line.surfacing.e14_geometry
      nil = line.e_appointment.ordered_lines
      true = line.turn == 1
      corners = PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.crossing_regard(sources["projectioning-crossing"],chart)
      nil = corners.common_square_binding
      {chart, %{turn: line.turn, term: line.authored_revision, file: line.file, registration: line.registration,
        held_lexical_e: line.regarding.e14, e_native_geometry: line.surfacing.e14_geometry,
        e_lines: line.e_appointment.ordered_lines, head_tail: line.interim, prior_pin: line.succession.preceding_terminal,
        prefix: line.course.interval, course_inverse: line.inverse_residual,
        corner_candidates: Enum.flat_map(corners.native_squares, fn square ->
          square.corners |> Enum.with_index(1) |> Enum.map(fn {p,i} -> %{square: square.id, slot: i, point: p, mounted: nil} end)
        end)}}
    end
    true = lines["A"].registration == lines["B"].registration
    16 = length(lines["A"].corner_candidates)
    ^saved = row.(owner)
    {side, %{lines: lines, wrong_owner_refused: true, row_exact: true}}
  end
write.("head-a-lines.json", read_lines)
'''
marker = "elector_result ="
[before, after_marker] = String.split(original, marker)
Code.eval_string(before <> extension <> "\n" <> marker <> after_marker, [], file: source)
