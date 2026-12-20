# MIX_ENV=test mix run --no-start --no-compile /absolute/lock-xxvi.exs /tmp/lock-xxvi-sources.json
# In-memory synthetic fixture from wall-xxv.exs. No socket, storage or user operation.
defmodule LockXXVI do
  alias PublicSituationMachineTurnZero.Architecture.UpstandingRegarding, as: U

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    CardMotor,
    CardRelationings,
    Computatorium,
    TransverseRegarding,
    ResponsiveApproach,
    InauguralComingAboard,
    FurnishingSurface,
    TheatreStanding
  }

  def cmd(c, op, args \\ %{}) do
    {:ok, next} = CardMotor.command(c, :ft, op, Map.put(args, "holding", "personal"))
    next
  end

  def draft(c, name, text, i) do
    file = %{"path" => ["garden"], "descriptor" => %{"id" => name, "revision" => name <> "-rev"}}

    c
    |> cmd("ordinary_text", %{"draft_source" => file, "text" => text, "turn" => to_string(i)})
    |> cmd("ordinary_square", %{"index" => 3})
  end

  def point(c, along, pivot) do
    cmd(c, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(c),
      "action" => "point",
      "along" => along,
      "pivot" => pivot
    })
  end

  def ready(name) do
    d = InauguralComingAboard.prepared()
    [p | _] = InauguralComingAboard.pockets(d)

    {:ok, lock} =
      InauguralComingAboard.prospect(d, p["key"], [0, 0], ResponsiveApproach.initial())

    CardMotor.initial()
    |> cmd("inaugural_seat")
    |> cmd("inaugural_within", %{"direction" => 1})
    |> cmd("inaugural_rooming", %{"door" => d})
    |> cmd("inaugural_confirm", %{"lock" => lock})
    |> cmd("ordinary_aboard")
    |> draft(name, name <> " synthetic lesson", 0)
    |> choose(name)
    |> draft(name, name <> " selected lesson", 0)
  end

  def choose(c, "alpha"), do: point(c, 1, 0)

  def choose(c, "beta") do
    binding = InauguralComingAboard.successor_candidate(c)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        c,
        Map.merge(binding, %{"placement" => "from-within", "address" => [0, 0]})
      )

    cmd(c, "inaugural_successor", %{
      "face" => "A",
      "lock" => lock,
      "expected_sequence" => c["sequence"]
    })
    |> point(0, 0)
  end

  def open(c) do
    p = FurnishingSurface.ordinary_proposal(c)
    cmd(c, "surface_open", %{"token" => FurnishingSurface.token(c, p)})
  end

  def run(name, sources) do
    first = ready(name) |> open()

    pending =
      first
      |> cmd("appoint_needle_from", %{"preceding" => 1})
      |> draft(name, "Later File · retained opening", 1)

    {:ok, state} = AtRestOnOn.begin(pending, sources, "personal", 7)
    [left, right] = state.instrument.bar.endpoints
    ref = Computatorium.reference()
    proposal = FurnishingSurface.ordinary_proposal(pending)
    limit = state.instrument.limit
    0 = state.approach.bar_scan

    pairs =
      for side <- ~w(A B), l <- -limit..limit, r <- -limit..limit do
        contacts = [
          %{"id" => 11, "point" => left, "delta" => l},
          %{"id" => 22, "point" => right, "delta" => r}
        ]

        args = %{
          "token" => state.token,
          "side" => side,
          "source" => state.instrument.bar.source,
          "contacts" => contacts
        }

        call = fn rev, h, a -> AtRestOnOn.preview_pair(state, rev, pending, h, a) end
        {:ok, ^state, %{pair: pair}} = call.(7, "personal", args)

        if l == 0 and r == 0 do
          {:error, _} = call.(8, "personal", args)
          {:error, _} = call.(7, "foreign", args)
          {:error, _} = call.(7, "personal", %{args | "token" => "stale"})
          {:error, _} = call.(7, "personal", %{args | "contacts" => Enum.reverse(contacts)})

          {:error, _} =
            call.(
              7,
              "personal",
              Map.put(args, "contacts", [
                Map.put(hd(contacts), "delta", limit + 1),
                List.last(contacts)
              ])
            )
        end

        true = pair.common - pair.differential == l and pair.common + pair.differential == r

        %{
          side: side,
          l: l,
          r: r,
          corners: Enum.map(pair.corners, &CardRelationings.point(&1, side))
        }
      end

    curves =
      for side <- ~w(A B), lock <- ~w(from toward), i <- -limit..limit do
        approach = %{state.approach | bar_scan: i, curvature_lock: lock}
        c = TransverseRegarding.locked_curve(ref, approach, proposal, side)
        true = c.returning == Enum.reverse(c.approaching)

        %{
          side: side,
          lock: lock,
          i: i,
          held: c.held,
          points: c.approaching,
          issued: c.road.unscrolled
        }
      end

    road = FurnishingSurface.acquired_road(TheatreStanding.current_turn(first))
    src = U.source(first, state.approach)
    true = src["road"]["registration"] == road["registration"]
    take = U.apply(src, U.initial(), "grip", %{"token" => src["token"]})
    nil = take.refusal
    refused = U.apply(src, take, "gauge", %{"extent" => "0"})
    true = is_binary(refused.refusal)
    elected = U.apply(src, take, "elect", %{"wedging" => "SEVEN"})
    range = road["developed"] - road["chord"]

    gaugeCases =
      for face <- ~w(A B), j <- 0..limit do
        pose = U.apply(src, elected, "face", %{"face" => face})
        q = range * (j / limit)
        test = U.apply(src, pose, "gauge", %{"extent" => Float.to_string(q)})
        nil = test.refusal
        read = hd(test.events)["result"]
        true = read["source"] == road["registration"]

        true =
          U.apply(src, test, "return", %{}) |> Map.drop([:events]) ==
            Map.drop(U.initial(), [:events])

        %{
          face: face,
          index: j,
          q: q,
          axis: read["axis"],
          tip: List.last(read["cobPath"]),
          signed_tip: List.last(read["enVizionizing"]),
          residual: read["particular"]["reciprocalResidual"]
        }
      end

    for q <- [-0.000001, range + 0.000001] do
      true = is_binary(U.apply(src, elected, "gauge", %{"extent" => Float.to_string(q)}).refusal)
    end

    walls =
      for j <- -1..1 do
        {:error, refusal} =
          CardMotor.command(pending, :ft, "surface_pivot", %{
            "holding" => "personal",
            "index" => j
          })

        "Return to the signed developed Holding FOR Furnishing." = refusal
        f = FurnishingSurface.geometry(j)
        %{pivotRefusal: refusal, index: j, lower: f.pivot_lower, upper: f.pivot_upper}
      end

    toy =
      PublicSituationMachineTurnZero.Architecture.AtRestTableGauge.toy_read(
        proposal,
        state.instrument,
        pending
      )

    true = is_nil(toy.mounted_gauge)
    pin = toy.table_regarding.tail

    nearControls =
      for q <- [range - 0.000001, (0.285 - 1.5 * (0.5 - :math.sqrt(2) / 4)) * :math.sqrt(2)] do
        req = U.apply(src, elected, "gauge", %{"extent" => Float.to_string(q)})
        nil = req.refusal
        read = hd(req.events)["result"]
        %{q: q, tip: List.last(read["cobPath"])}
      end

    nil = toy.receipt
    nil = toy.table_regarding.tail.qualified_same_occasion_meeting
    nil = state.instrument.piton.mount
    nil = state.instrument.bar.what_for.mounting

    held =
      PublicSituationMachineTurnZero.Architecture.AtRestTableGauge.treadmill_course(
        first,
        "personal",
        "forward"
      )

    nil = held.seat_back_comparison.station_binding

    %{
      nearControls: nearControls,
      walls: walls,
      pin:
        Map.take(pin, [
          :point_of_purchasing,
          :acquired_pinning,
          :qualified_same_occasion_meeting,
          :signed_purchase
        ]),
      identity: src["identity"],
      toyRoad: toy.road,
      gaugeCases: gaugeCases,
      pairs: pairs,
      curves: curves,
      seam: ref.seam,
      bar: ref.bar,
      eye: state.instrument.eye,
      light: state.instrument.light,
      tail: state.subject.tail["point"],
      crossing: state.instrument.crossing.corners,
      file: state.subject.file,
      receiver: state.subject.receiver["corners"],
      section: state.subject.section,
      subject: Map.take(state.subject, [:revision, :pocket, :address, :turn]),
      road: Map.take(road, ~w(path registration developed chord)),
      course: state.subject.course,
      mounting: state.instrument.bar.what_for.mounting,
      piton: state.instrument.piton.mount
    }
  end
end

alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, AtRestTableGauge, ClaspedSections}
{rev, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"6ab8454d87e24908e6cf30dc1e35dfe83d16f112" = String.trim(rev)
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

result = %{
  native: String.trim(rev),
  gauge: AtRestTableGauge.gauge().section,
  flap: ClaspedSections.valve().flap,
  alpha: LockXXVI.run("alpha", sources),
  beta: LockXXVI.run("beta", sources)
}

File.write!(hd(System.argv()), Jason.encode!(result))
