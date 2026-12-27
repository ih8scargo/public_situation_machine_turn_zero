# Read from the unchanged e24e9e4e executable. Two invented fixture scopes, no accounts.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  EncompassingCards,
  AtRestScene,
  CageCensus,
  HelicalNext,
  AtRestPipeFaces,
  AtRestStationRegistration
}

things = Map.new(AtRestScene.read().things, &{&1.id, &1})

facings =
  for owner <- ~w(first second), chart <- ~w(A B), i <- 0..9 do
    current = %{
      revision: "documentary",
      geometry_revision: 1,
      owner_scope: owner,
      scope: "local",
      turn: 0,
      draft_digest: "fixture",
      receiver_revision: [1, 2],
      draft_order: 1,
      generation: 1
    }

    view = CardMotor.view(Map.put(CardMotor.initial(), "ordinal", i), chart)
    card = CardMotor.face(i, chart)
    true = view.card == card

    req =
      Map.new(current, fn {key, value} -> {to_string(key), value} end)
      |> Map.merge(%{
        "ordinal" => i,
        "source" => card["id"],
        "elected" => true,
        "mode" => "pretending",
        "chart" => chart
      })

    read = fn r -> EncompassingCards.read(r, current, things) end
    {:ok, result} = read.(req)
    true = result.card == card["id"] and result.native_return_to == card["returnTo"]
    true = result.shared_seat.material_delta == 0

    if i == 2 do
      for {k, v, reason} <- [
            {"source", view.counterpart["id"], :wrong_source},
            {"turn", 1, :stale_turn},
            {"revision", "expired", :stale_revision},
            {"draft_order", 3, :stale_receiver},
            {"receiver_revision", [1, 4], :stale_receiver},
            {"owner_scope", "foreign", :foreign_owner},
            {"scope", "foreign", :foreign_receiver},
            {"geometry_revision", 2, :stale_geometry_revision},
            {"generation", 3, :stale_receiver},
            {"draft_digest", "other", :stale_draft},
            {"elected", false, :missing_election}
          ] do
        {:error, ^reason} = read.(Map.put(req, k, v))
      end

      %{
        owner: owner,
        chart: chart,
        previous: view.previous["id"],
        card: Map.take(card, ~w(id title ordinal object returnTo source rail railLine)),
        counterpart: view.counterpart["id"],
        observations: result.observations,
        seat: result.shared_seat
      }
    end
  end

cells = CageCensus.inventory()
all = for cell <- cells, face <- cell["faces"], into: %{}, do: {face["id"], face}

for {id, face} <- all, mate = face["opposite"] do
  other = Map.fetch!(all, mate)
  true = other["opposite"] == id and other["interface"] == face["interface"]
  true = other["origin"] == face["origin"]
  true = other["corners"] == Enum.reverse(face["corners"])
end

%{"addresses" => 512, "localFaces" => 3072, "interiorInterfaces" => 1344, "boundaryFaces" => 384} =
  census = CageCensus.summary(cells)

helix = HelicalNext.reference()

charts =
  for chart <- ~w(A B), into: %{} do
    signed = HelicalNext.regarding(helix, chart)

    {chart,
     %{
       pitch: signed.next_pitch,
       stations:
         Enum.map(signed.stations, &Map.take(&1, [:index, :ordinal, :degrees, :point, :sample])),
       pipe: AtRestStationRegistration.ring(chart).stations
     }}
  end

data = %{
  crossing: things["projectioning-crossing"].registration,
  civic: Enum.map(things["projectioning-cross"].shapes, & &1.points),
  cards: Enum.reject(facings, &is_nil/1),
  faces:
    Map.take(
      all,
      ~w(EIGHT/3/3/3/face/Y/1 EIGHT/3/4/3/face/Y/-1 EIGHT/0/0/0/face/X/-1 EIGHT/3/1/4/face/Y/1 EIGHT/3/2/4/face/Y/-1)
    ),
  pipe: AtRestPipeFaces.census(),
  revision: AtRestPipeFaces.revision(),
  counts: Map.take(census, ~w(addresses localFaces interiorInterfaces boundaryFaces)),
  helix:
    Map.take(helix, [
      :source,
      :radius,
      :next_pitch,
      :station_step,
      :mounted_wheel,
      :gauge_station_binding
    ]),
  charts: charts
}

alias PublicSituationMachineTurnZero.Architecture.{
  InauguralComingAboard,
  AtRestNativeIII,
  AtRestFiveStations,
  AtRestCenterRegarding,
  AtRestReadiness
}

alias PublicSituationMachineTurnZero.Grounding.HarborLesson
door = "ROOMING/01"
{:ok, c, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
{:ok, c, _, _} = InauguralComingAboard.within(c, 1)
{:ok, c, _, _} = InauguralComingAboard.elect_rooming(c, %{"door" => door})

act = fn state, fields ->
  {:ok, next} = AtRestNativeIII.operate("owner", c, state, fields, door)
  next
end

read = &AtRestNativeIII.read(c, &1, "owner", door)

a =
  act.(AtRestNativeIII.initial(), %{
    "action" => "bar-preview",
    "door" => door,
    "chart" => "B",
    "address" => [0.125, -0.10]
  })

t = read.(a).bar.ticket

back =
  Enum.reduce(~w(bar-lock bar-cross bar-return), a, fn action, s ->
    act.(s, %{"action" => action, "ticket" => t})
  end)

b =
  act.(back, %{
    "action" => "bar-preview",
    "door" => door,
    "chart" => "A",
    "address" => [0.25, -0.125]
  })

%{bar: bar, bar_cross: held, token: saved, receipt: nil} = read.(b)

{looks, _} =
  Enum.map_reduce([0, 1, 0, -1, 0], b, fn sense, s ->
    s = act.(s, %{"action" => "bar-fold", "sense" => sense, "ticket" => bar.ticket})
    %{bar: t, bar_cross: g, token: ^saved} = read.(s)
    true = g.held == held.held and g.datum == held.datum and t.datum.four == bar.datum.four

    {%{
       sense: sense,
       angle: t.wobbling.square.angle_degrees,
       gold: g.locality.fold.image,
       blue: t.wobbling.square.particular,
       goldInverse: g.locality.fold.inverse,
       blueInverse: t.wobbling.square.inverse,
       goldLocal: g.locality.fold.local.folded_point,
       blueLocal: t.wobbling.square.local.folded_point
     }, s}
  end)

gauge =
  for chart <- ~w(A B), into: %{} do
    reading =
      AtRestFiveStations.gauge(
        chart,
        AtRestReadiness.framing(chart),
        helix,
        AtRestCenterRegarding.caging_return(helix, chart)
      )

    {chart, Map.take(reading, [:comparisons, :sample_42, :u13, :axis, :first_missing])}
  end

text = "Order C A B. A precedes B; C follows B."

marks =
  String.graphemes(text)
  |> Enum.with_index(1)
  |> Enum.map(fn {glyph, i} ->
    %{"address" => i, "mark" => glyph, "identity" => "fixture-mark-#{i}"}
  end)

source = %{
  kind: "acquired",
  id: "directed-source",
  term: "authored-term",
  index: 1,
  turn: %{
    "reciprocalSuccession" => %{
      "authoredMarks" => %{"revision" => "authored-term", "marks" => marks}
    }
  }
}

meta = %{extent: [1, 39], particular: text, file: %{"revision" => "file"}, bearing: "provision"}
{:error, _} = HarborLesson.offer(source, meta, nil, true)
{:ok, lesson} = HarborLesson.offer(source, meta, %{transformation: "elected"}, true)
first = HarborLesson.initial(lesson, %{"pathway" => "fixture", "sequence" => 9})

paths =
  for {key, seq} <- [
        direct: ~w(start continue),
        enter: ~w(start help enter resume continue),
        decline: ~w(start help decline continue),
        revisit: ~w(start help decline help enter resume continue)
      ],
      into: %{} do
    final =
      Enum.reduce(seq, first, fn event, state ->
        packet = %{
          "revision" => state["revision"],
          "condition" => lesson["revision"],
          "decision" => event
        }

        {:ok, next} = HarborLesson.advance(state, lesson, packet)
        {:error, :stale_lesson_decision} = HarborLesson.advance(next, lesson, packet)
        next
      end)

    {key, Enum.map(final["events"], &Map.drop(&1, ["condition"]))}
  end

data =
  Map.merge(data, %{
    gauge: gauge,
    paths: paths,
    looks: looks,
    five: Map.take(bar.wobbling.five_stations, [:maximum, :rows, :source_revision]),
    gold: held.native_point,
    blue: bar.native_inverse,
    four: bar.datum.four
  })

alias PublicSituationMachineTurnZero.Architecture.ProjectioningLaw
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
{:error, needs} = ProjectioningLaw.require_integrated(law)
paired = act.(b, %{"action" => "bar-chart", "ticket" => bar.ticket, "chart" => "B"})
%{bar: other, bar_cross: cross, token: ^saved} = read.(paired)
true = cross.held == held.held
26 = other.wobbling.five_stations.maximum
true = other.wobbling.five_stations.source_revision == data.revision

data =
  Map.merge(data, %{
    fiveB: Map.take(other.wobbling.five_stations, [:maximum, :rows, :source_revision]),
    law: needs
  })

IO.puts("CARD-TWO " <> Jason.encode!(data))
