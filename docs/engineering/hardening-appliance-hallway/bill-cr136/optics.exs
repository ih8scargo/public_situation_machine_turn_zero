defmodule Bill136.Atlas do
  @moduledoc "Offline read of pinned public synthetic receipts. No live owner access."
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CommonPittoning,
    ProjectioningManifold,
    DirectedSleeve
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [dot: 2, unit: 1, norm: 1, sub: 2, cross: 2, add: 2, scale: 2]

  @hall "docs/engineering/hardening-appliance-hallway/"
  @stock "defb52e08f89b09440ab66f3abe840dc20a498a8"
  @sources %{
    third: @stock <> ":docs/architecture/inspectioning/machine-atlas/third/measurements.json",
    civic: @stock <> ":priv/grounding/eighteenth/configurationings.json",
    earlier: "1a4acc8e8be57bd144496b8c7ea57f1f43d4ab54:" <> @hall <> "bill-cr128/witness.json",
    received:
      "5b985ce63fd4786dc02e66fdfa9c083ad2497249:" <> @hall <> "gobbs-cr130/verification.json",
    frames: "82de8da29c37a1d898b61544a3b6be85a30e16d7:" <> @hall <> "gobbs-cr135/witness.json"
  }
  def source(k) do
    {data, 0} = System.cmd("git", ["show", Map.fetch!(@sources, k)])
    Jason.decode!(data)
  end

  defp close(a, b), do: norm(sub(a, b)) < 1.0e-9

  def frame([a, b, c, d] = face) do
    x = sub(b, a)
    y = sub(d, a)
    u = unit(x)
    v = unit(y)
    true = abs(dot(u, v)) < 1.0e-9 and close(c, add(b, y))

    %{
      vertices: face,
      origin: a,
      center: scale(add(a, c), 0.5),
      u: u,
      v: v,
      normal: unit(cross(u, v)),
      width: norm(x),
      height: norm(y)
    }
  end

  defp presented(points, chart) do
    for p <- points do
      q = CardRelationings.point(p, chart)
      true = close(p, CardRelationings.native_point(q, chart))
      q
    end
  end

  def bearing(room, hist) do
    id = room["id"]
    ^id = hist["id"]
    [a, b, c, d, a] = room["path"]
    face = frame([a, b, c, d])
    axis = unit(sub(hist["edge"], [3, 1.63, -3]))
    true = close(face.normal, axis) and close(axis, hist["u"])
    vb = frame(presented(face.vertices, "B"))

    %{
      id: id,
      anchor: hist["edge"],
      degrees: hist["angle"],
      va: face,
      vb: vb,
      owner: "civic",
      registration: nil
    }
  end

  def side(owner, s, n) do
    chart = s["chart"]
    true = {chart, s["turn"], s["phase"]} == {n["chart"], n["turn"], n["phase"]}
    screen = s["screen"]
    vii = s["seventh"]

    for {points, k} <- [{screen, "screen"}, {vii, "section"}] do
      true =
        Enum.zip_with(presented(points, chart), s["presented"][k], &close/2) == [
          true,
          true,
          true,
          true
        ]
    end

    f = CommonPittoning.read(screen, vii)
    f_chart = CommonPittoning.read(presented(screen, chart), presented(vii, chart))

    true =
      close(f_chart.normal, n["incidence"]["normal"]) and
        close(f_chart.center, n["incidence"]["center"])

    true = Enum.zip_with(f_chart.ends, n["incidence"]["ends"], &close/2) == [true, true]

    %{
      owner: owner,
      chart: chart,
      turn: s["turn"],
      phase: s["phase"],
      reliable: frame(s["reliable"]),
      screen: frame(screen),
      seventh: frame(vii),
      section: f,
      presented: f_chart,
      here: s["here"],
      mount: nil
    }
  end

  def read do
    old = source(:earlier)["local"]
    g = source(:frames)
    n = source(:received)["native"]
    true = g["a"]["order"] != g["b"]["order"] and g["a"]["term"] != g["b"]["term"]

    bearings =
      Enum.zip_with(
        source(:civic)["theatre"]["rooms"],
        source(:third)["reinspection"]["roomings"],
        &bearing/2
      )

    inputs = [{"A", g["a"], n["issuing"]}, {"B", g["b"], n["receiving"]}]
    [a, b] = sides = for {id, s, row} <- inputs, do: side(id, s, row)
    true = a.reliable == b.reliable and a.screen != b.screen and a.turn == 1 and b.turn == 0
    opening = hd(bearings).va
    true = close(b.screen.normal, opening.normal)
    gap = dot(sub(opening.origin, b.screen.origin), b.screen.normal)

    optics =
      for {s, {id, _, row}} <- Enum.zip(sides, inputs),
          name <- ~w(eye light),
          {target, face} <- [{"screen", s.screen}, {"VII", s.seventh}] do
        ray = row["rays"][name]
        back = &CardRelationings.native_point(&1, s.chart)
        p = back.(ray["origin"])
        d = sub(back.(ray["direction"]), back.([0, 0, 0]))
        hit = ProjectioningManifold.incidence(face.vertices, p, d)
        prior = old[id]["rays"][name]["retained"][target]
        true = abs(hit.parameter - prior["t"]) < 1.0e-9 and not hit.inside

        if target == "screen",
          do: true = abs(hit.parameter - ray["retained"]["parameter"]) < 1.0e-9

        %{
          source: id,
          receiver: id,
          chart: "local VA",
          from_chart: s.chart,
          office: name,
          target: target,
          origin: p,
          direction: d,
          plane: face.origin,
          normal: face.normal,
          hit: hit,
          forward: hit.parameter > 0,
          native:
            if(target == "screen",
              do: "ReceivedHailing.presentation/3",
              else: "review only · ProjectioningManifold.incidence/3"
            ),
          bearing: nil
        }
      end

    generators =
      for {s, {id, _, row}} <- Enum.zip(sides, inputs),
          {tr, i} <- Enum.with_index(row["traces"], 1) do
        [p, q] = Enum.map([tr["from"], tr["toward"]], &CardRelationings.native_point(&1, s.chart))
        trace = DirectedSleeve.trace(p, q, s.seventh.vertices, "A")
        hit = trace.hit

        true =
          abs(hit.parameter - tr["hit"]["parameter"]) < 1.0e-9 and hit.inside and
            trace.position == "beyond"

        %{
          source: "A",
          receiver: id,
          chart: "local VA",
          from_chart: s.chart,
          generator: i,
          near: p,
          far: q,
          hit: hit,
          depth: 2 + 8 * hit.parameter,
          interval: trace.interval,
          native: "ReceivedHailing.traces/3 → DirectedSleeve.trace/4"
        }
      end

    %{
      sources: @sources,
      bearings: bearings,
      sides: sides,
      optics: optics,
      generators: generators,
      opening_minus_screen: gap
    }
  end
end
