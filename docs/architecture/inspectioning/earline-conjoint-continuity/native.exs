# Run from the exact executable or the read-only Return worktree. Uses synthetic inputs and no Repo.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestScene,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  InscriptionResolution,
  ProjectioningLaw,
  ResponsiveApproach,
  SituatedCamera,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Architecture.CardMotor, as: Motor
alias PublicSituationMachineTurnZero.Floatationing.{Commissioning90544, Diorama, Storybooking}

[expected, output] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])

{delta, 0} =
  System.cmd("git", [
    "diff",
    "--name-only",
    expected,
    String.trim(head),
    "--",
    "lib",
    "priv",
    "config",
    "assets",
    "mix.lock"
  ])

true = String.trim(delta) == ""

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
holding = "EARLINE disposable synthetic Holding"
input = %{"holding" => holding}

for n <- [0, 1, 3, 6] do
  {:ok, elected} = Motor.command(Motor.initial(), :ft, "card", %{"ordinal" => n})
  a = Motor.view(elected, "A")
  b = Motor.view(elected, "B")
  true = a.card["returnTo"] == b.card["id"]
  true = b.card["returnTo"] == a.card["id"]
  nil = elected["piece"]
  nil = TheatreStanding.current_turn(elected)
  false = List.last(elected["events"])["consequential"]
end

reg = Storybooking.registration(Diorama.build(), Commissioning90544.witness())
fresh = Storybooking.new(reg, %{"revision" => 0})
r = reg.standing.revision
near = {:near, reg.near["id"], reg.near["origin"], r}
cross = {:crossing, reg.crossing["id"], reg.crossing["origin"], r}
{:error, _} = Storybooking.operate(fresh, 0, cross)
{:error, _} = Storybooking.operate(fresh, 0, put_elem(near, 3, "foreign"))
{:ok, first} = Storybooking.operate(fresh, 0, near)
{:error, _} = Storybooking.operate(first, 0, cross)
{:ok, second} = Storybooking.operate(first, 1, cross)
{:error, _} = Storybooking.operate(second, 2, cross)
{:error, _} = Storybooking.operate(second, 2, :re_step)
{:ok, clear} = Storybooking.operate(second, 2, :cancel)
nil = clear.purchase
true = clear.sealed == fresh.sealed

{:ok, held_slate} =
  Storybooking.operate(clear, 3, {:hold_slate, reg.slate.id, reg.slate.revision})

workshop_text = " É α "
save = fn 0, %{"text" => ^workshop_text, "receipt" => nil} -> :ok end
{:ok, sealed} = Storybooking.operate(held_slate, 4, {:seal, workshop_text, save})
true = Enum.map(sealed.sealed["letters"], & &1["grapheme"]) == String.graphemes(workshop_text)

{:ok, loser} =
  Storybooking.operate(held_slate, 4, {:seal, "other", fn 0, _ -> {:stale, sealed.sealed} end})

true = loser.sealed == sealed.sealed

initial = Motor.initial()
entrance = ResponsiveApproach.initial()
table = FurnishingSurface.ordinary_table()
arrived = ResponsiveApproach.command(entrance, "arrive", %{"id" => table["door"]})

{:ok, approached} =
  Motor.command(initial, :ft, "observe", %{
    "thing" => "Responsive Gallery · arrive",
    "reading" => %{"toward" => arrived}
  })

text = " First α "
{:ok, draft} = Motor.command(approached, :ft, "ordinary_text", %{"text" => text, "turn" => "0"})
nil = draft["piece"]
{:error, _} = Motor.command(draft, :tf, "ordinary_text", %{"text" => "Wrong Face", "turn" => "0"})
{:error, _} = Motor.command(draft, :ft, "ordinary_text", %{"text" => "Old TURN", "turn" => "2"})
{:ok, seated} = Motor.command(draft, :ft, "take_seat", input)
{:ok, equalized} = Motor.command(seated, :ft, "puff_seat", input)
{:ok, prepared} = Motor.command(equalized, :ft, "ordinary_square", %{"index" => 3})
prop = FurnishingSurface.ordinary_proposal(prepared)
step = Map.put(input, "token", FurnishingSurface.token(prepared, prop))
{:error, _} = Motor.command(prepared, :ft, "surface_open", Map.put(step, "token", "older"))

{:ok, outside} =
  Motor.command(prepared, :ft, "observe", %{
    "thing" => "Responsive Gallery · return",
    "reading" => %{"toward" => entrance}
  })

{:error, _} = Motor.command(outside, :ft, "surface_open", step)
{:ok, committed} = Motor.command(prepared, :ft, "surface_open", step)
{:error, _} = Motor.command(committed, :ft, "surface_open", step)
%{"text" => ^text, "id" => piece} = committed["piece"]
turn = TheatreStanding.current_turn(committed)
true = turn["index"] == 1
track = Motor.groundward_track(committed, %{"id" => "synthetic-folder"})
true = track.toward == piece and track.occasion == committed["piece"]["occasion"]

replacement = " Second β "

{:ok, pending} =
  Motor.command(committed, :ft, "ordinary_text", %{"text" => replacement, "turn" => "1"})

true = pending["piece"] == committed["piece"]
true = TheatreStanding.current_turn(pending) == turn
{:ok, elected} = Motor.command(pending, :ft, "ordinary_square", %{"index" => 3})
next_prop = FurnishingSurface.ordinary_proposal(elected)
next_step = Map.put(input, "token", FurnishingSurface.token(elected, next_prop))
{:error, _} = Motor.command(elected, :ft, "surface_open", next_step)
{:ok, ready} = Motor.command(elected, :ft, "puff_seat", input)
{:ok, onward} = Motor.command(ready, :ft, "surface_open", next_step)
true = hd(onward["traversaling_purchase"]["turns"]) == turn
true = TheatreStanding.current_turn(onward)["index"] == 2
%{"text" => ^replacement} = onward["piece"]
true = Enum.find(onward["versions"], &(&1["id"] == piece)) == committed["piece"]
original_track = Motor.groundward_track(onward, %{"id" => "synthetic-folder"}, committed["piece"])
true = original_track == track

tamp = SituatedCamera.tamping_reference(initial, sources, holding)
{:ok, "tamp"} = SituatedCamera.tamping_step(tamp, "square", "away")
{:ok, "square"} = SituatedCamera.tamping_step(tamp, "tamp", "toward")
{:error, _} = SituatedCamera.tamping_step(tamp, "square", "toward")
{:error, _} = SituatedCamera.tamping_step(tamp, "tamp", "away")

signed =
  for chart <- ["A", "B"], into: %{} do
    square = SituatedCamera.tamping_comparison(tamp, "square", chart)
    away = SituatedCamera.tamping_comparison(tamp, "tamp", chart)
    true = square.held_here == away.held_here
    true = abs(away.interval.extent - 1) < 1.0e-12 and away.inverse_residual < 1.0e-12
    true = away.center == CardRelationings.point(away.native_center, chart)
    true = away.regarding.crossing.inside
    false = away.projectioning.crossing.inside
    nil = away.joint
    {chart, %{square: square, away: away}}
  end

{:error, _} = AtRestOnOn.begin(initial, sources, holding, "no-material-context")

{:error, no_turn} = HelicalNext.onward(initial)
{:error, no_terminal} = HelicalNext.onward(committed)
true = no_turn =~ "acquired source"
true = no_terminal =~ "terminal bearing"
helical = HelicalNext.reference()
true = length(helical.stations) == 17
a_step = HelicalNext.regarding(helical, "A").station_step
b_step = HelicalNext.regarding(helical, "B").station_step

for {step, expected_up} <- [{a_step, [0, 0.125, 0]}, {b_step, [0, 0, -0.125]}] do
  true = step.degrees == 45
  true = Enum.zip_with(step.up, expected_up, &abs(&1 - &2)) |> Enum.max() < 1.0e-12
end

letters = InscriptionResolution.letters()
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, letters)
[n18, m19] = Enum.slice(law.catalogue.letters, 17, 2)
%{glyph: "N", interval: [0.68, 0.72]} = n18
%{glyph: "M", interval: [0.72, 0.76]} = m19
{:error, unresolved} = ProjectioningLaw.require_integrated(law)
true = length(unresolved) == 4
%{refusal: _} = ProjectioningLaw.catalogue(Enum.reverse(letters))

interior_changed =
  List.update_at(letters, 17, fn letter ->
    update_in(letter, ["samples"], fn samples ->
      true = length(samples) > 2
      List.update_at(samples, 1, &Map.put(&1, "purchase", 1000))
    end)
  end)

true = ProjectioningLaw.catalogue(interior_changed) == law.catalogue

result = %{
  executable: expected,
  synthetic_only: true,
  storybooking: %{
    letters: String.graphemes(workshop_text),
    writes_acquisition: false,
    receipt: nil,
    guards:
      ~w(crossing-first foreign-source stale-revision duplicate-crossing held-re-step loser-readback)
  },
  motor: %{
    elected: [0, 1, 3, 6],
    text: text,
    next_text: replacement,
    turn_indices: [1, 2],
    held_older_during_draft: true,
    original_piece_and_track_exact: true,
    first_head: track.head,
    track_tail_scope: track.tail,
    first_furnished_tail: committed["piece"]["furnishing"]["tail"],
    guards:
      ~w(reciprocal-write stale-turn stale-token wrong-Table duplicate-turn absent-equalization no-material-ON-ON)
  },
  tamping: signed,
  helical: %{
    a_step: a_step,
    b_step: b_step,
    prepared_stations: length(helical.stations),
    no_turn: no_turn,
    no_terminal: no_terminal,
    wheel: helical.mounted_wheel
  },
  projectioning: %{
    catalogue: law.catalogue,
    opening: law.opening,
    half_turn: law.half_turn,
    correspondence: law.extent_correspondence,
    integrated_refusals: unresolved,
    reversed_order_refused: true,
    altered_interior_not_in_catalogue_scope: true
  }
}

File.write!(output, Jason.encode!(result, pretty: true) <> "\n")
