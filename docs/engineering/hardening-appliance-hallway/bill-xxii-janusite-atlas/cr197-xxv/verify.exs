alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  EnFurnishing,
  FurnishingSurface,
  HeldPurchase,
  RetainedFifth,
  TerminalBearinging,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_" <> _ = database
true = Mix.env() == :dev
fixture_path = System.fetch_env!("XXV_CR197_FIXTURE")
output = System.fetch_env!("XXV_CR197_EVIDENCE")
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"3b53c8db0ce529e773fc1ed65c15c46167eae20b" = build = String.trim(sha)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(fixture_path, "cabinet"))
browser_port = System.get_env("XXV_CR197_BROWSER_PORT")

if browser_port do
  alias PublicSituationMachineTurnZero.Architecture.OperativeAtRest
  alias PublicSituationMachineTurnZeroWeb.Endpoint
  app = :public_situation_machine_turn_zero
  port = String.to_integer(browser_port)

  Application.put_env(app, :private_machine,
    database: database,
    port: port,
    build: build,
    presentation: "thirtieth-at-rest",
    constitutional_shell: true,
    constitutional_succession: true,
    two_zero_localities: true,
    encompassing_cards: true,
    synthetic_restep: true,
    fixture_extents: 2,
    operative_stock: OperativeAtRest.prepare(build)
  )

  Application.put_env(
    app,
    Endpoint,
    Keyword.merge(Application.get_env(app, Endpoint),
      server: true,
      watchers: [],
      code_reloader: false,
      http: [ip: {127, 0, 0, 1}, port: port],
      url: [host: "127.0.0.1", port: port],
      check_origin: ["http://127.0.0.1:#{port}"]
    )
  )
end

{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)
^database = Repo.config()[:database]

fixture = fixture_path |> Path.join("entering-fixture.json") |> File.read!() |> Jason.decode!()

users =
  for side <- ~w(b a) do
    {:ok, token} = CoStewardingProfile.authenticate(fixture[side], "synthetic-private-passphrase")
    {side, token, CoStewardingProfile.active(token).owner_id}
  end

rows = fn ->
  for {side, _, owner} <- users, into: %{} do
    {side, Repo.get!(Standing, owner, log: false)}
  end
end

before = rows.()
close = fn a, b -> norm(sub(a, b)) < 1.0e-10 end
source = FurnishingSurface.fifth_projection()
folder = EnFurnishing.reference()
[old_from, old_toward] = TheatreStanding.five_reference()
extent = norm(sub(old_toward, old_from))
out = RoomRibbon.rotate(unit(sub(source.table.center, source.zero)), source.axis, source.angle)
true = close.(add(source.table.center, scale(out, extent)), source.point)

charts =
  for chart <- ~w(B A), into: %{} do
    native = FurnishingSurface.fifth_projection(chart)
    vector = ClaspedSections.vector(out, chart)
    true = close.(unit(native.offset), vector)
    # This posits the structural endpoint and rotated Guide bearing as a test
    # pair. The native reader does not appoint this as the .01 occurrence.
    difference = scale(vector, 0.01)
    endpoint = add(native.point, difference)
    inverse = sub(endpoint, difference)
    true = abs(norm(sub(endpoint, native.point)) - 0.01) < 1.0e-12

    {chart,
     %{
       native: native,
       conditional: %{
         from: native.point,
         direction: vector,
         delta: difference,
         toward: endpoint,
         inverse_residual: norm(sub(inverse, native.point))
       }
     }}
  end

true =
  close.(
    CardRelationings.native_point(charts["B"].conditional.toward, "B"),
    charts["A"].conditional.toward
  )

true = close.(CardRelationings.native_point(charts["B"].conditional.from, "B"), source.point)

owners =
  for {side, token, _} <- users, into: %{} do
    cards = Grounding.diorama_standing(token).cards
    reading = AtRestRestep.read(cards, "personal", nil)
    turn = TheatreStanding.current_turn(cards)
    1 = turn["index"]
    nil = TerminalBearinging.read(cards)
    {:error, _} = AtRestRestep.sweep(token, cards, "personal", nil, %{})

    retained =
      for chart <- ~w(B A), into: %{} do
        current = RetainedFifth.read(cards, turn, chart)
        nil = current.purchase["fifthPoint"]
        held = HeldPurchase.current(cards, chart, reading)
        "acquired" = held.state

        {chart,
         %{
           phase: current.phase,
           fifth_point: nil,
           pointer_origin: current.purchase["pointingable"]["origin"],
           purchase_state: held.state
         }}
      end

    {side,
     %{
       turn: turn["index"],
       preceding: turn["preceding"],
       preparation: not is_nil(reading.prepared),
       acquired: reading.acquired.turn,
       no_lock_refused: true,
       next_saved_pair: false,
       retained: retained
     }}
  end

^before = rows.()

shell =
  for row <- Computatorium.joining_lines() do
    points = row.points
    reciprocal = Enum.map(points, &CardRelationings.point(&1, "B"))
    inverse = Enum.map(reciprocal, &CardRelationings.native_point(&1, "B"))
    true = Enum.zip(points, inverse) |> Enum.all?(fn {a, b} -> close.(a, b) end)

    Map.merge(row, %{
      reciprocal: reciprocal,
      developed:
        Enum.chunk_every(points, 2, 1, :discard) |> Enum.sum_by(fn [a, b] -> norm(sub(a, b)) end)
    })
  end

medium = TraversalingPurchase.medium()

evidence = %{
  build: build,
  owners: owners,
  saved_rows_equal: true,
  structural_extent: extent,
  charts: charts,
  native_resolution_binding: nil,
  folder: Map.take(folder, [:authority, :locality, :groundward, :terrestrial_computer, :guide]),
  shell: shell,
  medium_relations: Enum.sort(Map.keys(medium)),
  medium_frames: Map.take(medium, ~w(zero groundward seat sacral soundCup footing))
}

File.write!(output, Jason.encode!(evidence, pretty: true) <> "\n")

if browser_port do
  marker = output <> ".browser-done"

  wait = fn wait, retries ->
    cond do
      File.exists?(marker) ->
        :ok

      retries == 0 ->
        raise "Ordinary witness did not finish."

      true ->
        Process.sleep(500)
        wait.(wait, retries - 1)
    end
  end

  wait.(wait, 260)
  ^before = rows.()

  File.write!(
    output,
    Jason.encode!(Map.put(evidence, :post_browser_rows_equal, true), pretty: true) <> "\n"
  )
end
