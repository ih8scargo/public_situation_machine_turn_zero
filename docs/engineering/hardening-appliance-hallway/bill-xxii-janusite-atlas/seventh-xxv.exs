# Run with compiled test dependencies on a4e3de49. Reuse the two published fixtures in memory.
for {file, module} <- [{"engage", "EngageXXV"}, {"wall", "WallXXV"}] do
  source = File.read!(Path.join(__DIR__, file <> "-xxv.exs"))
  # Capture the result in memory instead of writing the predecessor's JSON.
  body =
    if file == "engage",
      do: hd(String.split(source, "    File.write!(")) <> "    result\n  end\nend",
      else: String.replace_suffix(String.trim(source), module <> ".run()", "")

  Code.compile_string(body)
end

defmodule SevenXXV do
  alias PublicSituationMachineTurnZero.Architecture.{
    ProjectioningManifold,
    AtRestSeatBack,
    CollarRegistration,
    AtRestFurnishing,
    AtRestStringing,
    AtRestFitment,
    OrdinaryFraming,
    Computatorium,
    AtRestConjoint,
    FurnishingSurface
  }

  alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, StringRibbonGeometry}

  alias PublicSituationMachineTurnZero.Architecture.{
    SeventhReference,
    TheatreStanding,
    AtRestOnOn,
    AtRestScene,
    ResoundingReceiver,
    ResoundingReadiness,
    TerminalBearinging
  }

  import EngageXXV

  def run do
    first = ready("alpha") |> open()

    pending =
      first
      |> cmd("appoint_needle_from", %{"preceding" => 1})
      |> draft("alpha", "Later File · retained opening", 1)

    held = open(pending)
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    for {owner, key} <- [
          {"personal", "foreign"},
          {"foreign", TheatreStanding.current_turn(held)["aperture"]}
        ] do
      {:error, _} = AtRestSeatBack.elect(held, sources, owner, key)
    end

    for pocket <- AtRestSeatBack.read(held, sources).receivers do
      result = AtRestSeatBack.elect(held, sources, "personal", pocket.key)
      true = match?({:ok, _}, result) == pocket.directed
    end

    {:ok, state} = AtRestOnOn.begin(pending, sources, "personal", 7)
    [left, right] = state.instrument.bar.endpoints

    guarded =
      for side <- ~w(A B) do
        data = %{
          "token" => state.token,
          "side" => side,
          "source" => state.instrument.bar.source,
          "contacts" => [
            %{"id" => 11, "point" => left, "delta" => 1},
            %{"id" => 22, "point" => right, "delta" => -1}
          ]
        }

        call = fn s -> AtRestOnOn.preview_pair(s, 7, pending, "personal", data) end
        {:error, _} = call.(Map.delete(state, :prepared_seam))
        {:ok, ^state, %{pair: pair}} = call.(state)
        {:ok, renewed} = AtRestOnOn.begin(pending, sources, "personal", 7)

        {:ok, ^renewed, %{pair: ^pair}} =
          AtRestOnOn.preview_pair(
            renewed,
            7,
            pending,
            "personal",
            Map.put(data, "token", renewed.token)
          )

        %{side: side, corners: pair.corners}
      end

    zero = SeventhReference.registered_zero(pending)

    for side <- ~w(A B) do
      z = zero[side]
      true = z.zero.qualified

      false =
        SeventhReference.ordered_zero(0, Enum.reverse(z.bar.inverse), z.bar.inverse).qualified

      false = SeventhReference.ordered_zero(1, z.bar.inverse, z.bar.inverse).qualified
    end

    turns =
      for c <- [first, held] do
        turn = TheatreStanding.current_turn(c)
        r = ResoundingReadiness.read(c)
        eye = turn["reciprocalSuccession"]["priorEyeToTail"]
        transfer = TerminalBearinging.read(c)
        nil = ResoundingReceiver.read(transfer, Map.put(turn, "address", [1, 0]), eye).gauge
        nil = ResoundingReceiver.read(transfer, turn, nil).gauge

        if turn["index"] == 2 do
          true = is_map(r.centered_receiver.gauge)

          nil =
            ResoundingReceiver.read(
              transfer,
              update_in(turn, ["plane", "corners"], &Enum.reverse/1),
              eye
            ).gauge

          nil =
            ResoundingReceiver.read(
              transfer,
              turn,
              update_in(eye, ["A", "direction"], fn d -> Enum.map(d, &(-&1)) end)
            ).gauge

          nil = ResoundingReceiver.read(transfer, Map.put(turn, "aperture", "foreign"), eye).gauge
        else
          nil = r.centered_receiver.gauge
        end

        %{
          origin:
            Map.new(~w(A B), fn side ->
              {side, OrdinaryFraming.receiving_origin(c, turn, side)}
            end),
          road: FurnishingSurface.acquired_road(turn)["path"],
          corners:
            Map.new(~w(A B), fn side ->
              {side,
               ProjectioningManifold.corner_regard(
                 %{
                   origin: turn["plane"]["center"],
                   source: "filed FOUR",
                   registration: turn["plane"]
                 },
                 "upper-right",
                 side
               )}
            end),
          tip: get_in(turn, ~w(reciprocalSuccession needles toward)),
          toes: get_in(turn, ~w(reciprocalSuccession headTail carrier nativeToes)),
          election: AtRestStringing.wall_election(c, "personal"),
          back: AtRestSeatBack.read(c, sources),
          collar:
            Map.new(~w(A B), fn side ->
              {side,
               Map.take(
                 CollarRegistration.acquired(c["traversaling_purchase"]["turns"], turn, side),
                 ~w(xtToXt xtTowardYt ytTowardYt ytToXt)
               )}
            end),
          turn: Map.take(turn, ~w(index groundwardZero seat sacral aperture address plane)),
          receiver: r.centered_receiver,
          cloth: r.cloth,
          bar: r.bar,
          section: turn["reciprocalSuccession"]["ribbonSection"],
          eye: eye,
          wall: Map.new(~w(A B), fn side -> {side, WallXXV.motor(c, side).rows} end)
        }
      end

    prior = Jason.decode!(File.read!(Path.join(__DIR__, "engage-xxv.json")))
    ^prior = EngageXXV.run() |> Jason.encode!() |> Jason.decode!()

    result = %{
      axes: Map.take(Computatorium.axes(), [:up, :out, :across]),
      reliable: ProjectioningManifold.reliable(),
      join: GeometryExploration.current_turn_measure().prospective_join,
      passage: Map.new(~w(A B), fn side -> {side, AtRestConjoint.roundabout_passage(side)} end),
      folds: for(f <- [0, 0.5, 1], do: Enum.map(StringRibbonGeometry.triangles(f), & &1.points)),
      cob: AtRestFurnishing.read(sources, held).cob,
      reservations: AtRestFitment.reservations(),
      turns: turns,
      zero: zero,
      guarded: guarded,
      seam: state.prepared_seam,
      edges: WallXXV.edges(pending, sources) |> Enum.map(&Map.delete(&1, :reductions)),
      frame:
        PublicSituationMachineTurnZero.Workshop.GeometryExploration.references()
        |> Enum.filter(&(&1.id in ~w(diagonal-A diagonal-B HERE seat)))
    }

    File.write!(
      Path.rootname(__ENV__.file) <> ".json",
      Jason.encode!(result, pretty: true) <> "\n"
    )
  end
end

SevenXXV.run()
