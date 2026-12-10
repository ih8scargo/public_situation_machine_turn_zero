alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  InauguralComingAboard,
  ProjectioningManifold,
  RailContinuity,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

near = fn a, b -> norm(sub(a, b)) < 1.0e-10 end

[first | _] = CardThreshold.source()["pockets"]

rays =
  for pivot <- [0, 9, 45, 90] do
    a = EmbodiedRegarding.receiving(first, [0, 0], pivot, "A")
    b = EmbodiedRegarding.receiving(first, [0, 0], pivot, "B")
    true = a["directedReceiving"]
    false = a["monitorThrough"]
    true = a["eye"]["origin"] != a["projection"]["origin"]
    true = near.(a["target"], CardRelationings.native_point(b["target"], "B"))

    for ray <- [a["eye"], a["projection"]] do
      true = near.(a["target"], ray["receiving"]["point"])
      true = abs(ray["receiving"]["parameter"] - 1) < 1.0e-10
    end

    %{
      a: Map.take(a, ~w(pivot target eye projection monitorObstruction includedAngle)),
      target_b: b["target"]
    }
  end

cells = ["EIGHT/4/2/4", "EIGHT/4/3/4", "EIGHT/4/3/5"]
[origin, middle, far] = Enum.map(cells, &CageCensus.resolve/1)
nil = CageCensus.resolve("EIGHT/8/0/0")

nil =
  Enum.find(CageCensus.resolve("EIGHT/7/3/5")["faces"], &String.ends_with?(&1["id"], "/X/1"))[
    "neighbor"
  ]

course =
  for {a, b} <- [{origin, middle}, {middle, far}, {far, middle}, {middle, origin}] do
    face = Enum.find(a["faces"], &(&1["neighbor"] == b["id"]))
    other = Enum.find(b["faces"], &(&1["id"] == face["opposite"]))
    true = face["interface"] == other["interface"]
    true = other["opposite"] == face["id"]
    nil = face["office"]
    nil = face["seam"]
    nil = face["stitch"]
    direction = sub(b["center"], a["center"])
    hit = ProjectioningManifold.incidence(face["corners"], a["center"], direction)
    true = hit.inside
    true = abs(hit.parameter - 0.5) < 1.0e-10
    true = near.(hit.point, face["origin"])
    true = near.(a["center"], a["inverseToA"])

    %{
      from: a["id"],
      toward: b["id"],
      center: a["center"],
      center_b: a["frameB"],
      face: face,
      opposite: other["id"],
      hit: hit
    }
  end

native_bellows = CardThreshold.source()["bellows"]
[_, _, _, _] = native_bellows

bellows =
  native_bellows
  |> Enum.map(fn slice ->
    [a, b, c, d | _] = slice["section"]
    points = [a, b, c, d]
    paired = Enum.map(points, &CardRelationings.point(&1, "B"))
    true = near.(a, CardRelationings.native_point(hd(paired), "B"))
    %{source: slice, side: norm(sub(a, b)), reciprocal_corners: paired}
  end)

start = CardMotor.initial()
nil = TraversalingPurchase.current(TraversalingPurchase.course(start))
rail = RailContinuity.read(start, "A")
nil = rail.current
nil = rail.string
true = InauguralComingAboard.phase(start) in ["rest", "available", nil]
sections = TraversalingPurchase.comparison_courses()
true = Enum.all?(sections, fn s -> Enum.all?(s["turns"], &(&1["consequential"] == false)) end)

inscriptions =
  Computatorium.registration().inscriptions
  |> Enum.filter(&(&1.id in ["xt-to-xt", "xt-toward-yt", "yt-toward-yt", "yt-to-xt", "seven"]))

through = Enum.find(inscriptions, &(&1.id == "xt-toward-yt"))
onward = Enum.find(inscriptions, &(&1.id == "yt-toward-yt"))
gap = norm(sub(List.last(through.points), hd(onward.points)))

IO.puts(
  Jason.encode!(
    %{
      candidate: "e384826060146fbc6b1d967ba479c1c58e369a52",
      scope:
        "Native read-only receiving and graph witnesses. No material acquisition or mounted passage.",
      rays: rays,
      course: course,
      bellows: bellows,
      inscriptions: inscriptions,
      prepared_relation_endpoint_gap: gap,
      no_authoritative_turn: rail.current == nil,
      nonconsequential_comparison_turn_counts: Enum.map(sections, &length(&1["turns"]))
    },
    pretty: true
  )
)
