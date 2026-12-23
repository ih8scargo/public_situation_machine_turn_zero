import Ecto.Query

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, dot: 2, norm: 1, unit: 1]

alias PublicSituationMachineTurnZero.Repo
alias PublicSituationMachineTurnZero.Grounding.Standing

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  ProjectioningManifold,
  SameMaterialSource,
  SeamContacts,
  TheatreStanding
}

Logger.configure(level: :warning)

database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr178_road" = database
^database = Repo.config()[:database]
{:ok, _} = Application.ensure_all_started(:ecto_sql)
{:ok, _} = Application.ensure_all_started(:postgrex)
{:ok, _} = Repo.start_link()

prior_path = Path.join(__DIR__, "../cr178-road-gauge/evidence.json")
prior = prior_path |> File.read!() |> Jason.decode!()
registration = prior["road"]["registration"]
needle = "%" <> registration <> "%"
holding = prior["holding"]
served = prior["gauge"]["tick"]
tolerance = 1.0e-12
near? = fn a, b -> norm(sub(a, b)) < tolerance end

read_row = fn ->
  Repo.transaction(fn ->
    Repo.query!("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ, READ ONLY")
    %{rows: [["on"]]} = Repo.query!("SHOW transaction_read_only")

    [row] =
      Repo.all(from row in Standing, where: fragment("?::text LIKE ?", row.standing, ^needle))

    row
  end)
end

{:ok, before} = read_row.()
lane = before.standing["lanes"][before.standing["scope"]]
%{"sequence" => 9} = cards = lane["cardMotor"]
%{"index" => 1, "ship" => ^holding} = turn = TheatreStanding.current_turn(cards)
road = FurnishingSurface.acquired_road(turn)
^registration = road["registration"]
path = road["path"]
true = path == prior["road"]["path"]
receipt = turn["reciprocalSuccession"]

true =
  Map.take(receipt, ~w(turn revision isolatedExtent)) == prior["orderedAcquisition"]["receipt"]

true = receipt["savedRooming"] == prior["orderedAcquisition"]["savedRooming"]
%{"issued" => 1, "remaining" => 1} = lane["isolatedExtent"]
%{binding: %{road: %{"registration" => ^registration}}} = SameMaterialSource.read(cards)

gauge = AtRestTableGauge.gauge()

%{
  "id" => stock_id,
  "revision" => stock_revision,
  "bounds" => [[left, low, back], [right, high, front]]
} = gauge.stock

faces = [
  %{
    side: "FROM THERE first",
    z: back,
    outward: [0, 0, -1],
    corners: [[right, low, back], [left, low, back], [left, high, back], [right, high, back]]
  },
  %{
    side: "FROM TWO first",
    z: front,
    outward: [0, 0, 1],
    corners: [[left, low, front], [right, low, front], [right, high, front], [left, high, front]]
  }
]

test = fn [from, toward], face, chart ->
  project = &CardRelationings.point(&1, chart)
  origin = project.(from)
  destination = project.(toward)
  direction = sub(destination, origin)
  hit = ProjectioningManifold.incidence(Enum.map(face.corners, project), origin, direction)

  case hit do
    %{inside: inside, parameter: t} ->
      restored = CardRelationings.native_point(hit.point, chart)
      Map.merge(hit, %{finite: inside and t >= 0 and t <= 1, restored_a: restored})

    nil ->
      %{finite: false, reason: "parallel"}
  end
end

controls =
  for chart <- ["A", "B"], into: %{} do
    forward = Enum.map(faces, &test.(gauge.section, &1, chart))
    reverse = Enum.map(Enum.reverse(faces), &test.(Enum.reverse(gauge.section), &1, chart))
    raised = Enum.map(gauge.section, &add(&1, [0, 0.1, 0]))
    shifted = Enum.map(faces, &test.(raised, &1, chart))

    true = Enum.all?(forward ++ reverse, & &1.finite)
    true = Enum.all?(shifted, &(not &1.finite and Enum.at(&1.uv, 1) > 1))

    for {a, b} <- Enum.zip(forward, Enum.reverse(reverse)) do
      true = near?.(a.restored_a, b.restored_a)
      true = abs(a.parameter + b.parameter - 1) < tolerance
      true = abs(a.signed + b.signed) < tolerance
    end

    true = hd(forward).parameter < List.last(forward).parameter
    true = hd(reverse).parameter < List.last(reverse).parameter
    true = hd(forward).signed < 0 and hd(reverse).signed < 0
    project = &CardRelationings.point(&1, chart)
    line = Enum.map(gauge.section, project)
    [there, two] = line

    {chart,
     %{
       bearing: unit(sub(two, there)),
       reciprocal: unit(sub(there, two)),
       line: line,
       forward: forward,
       reverse: reverse,
       raised_control: shifted
     }}
  end

for {a, b} <- Enum.zip(controls["A"].forward, controls["B"].forward) do
  true = near?.(a.point, b.restored_a)
  true = abs(a.parameter - b.parameter) < tolerance
end

%{"realized" => %{"current" => distance, "velocity" => velocity}} = served
course = AtRestTableGauge.treadmill_course(cards, holding, "forward")
^registration = course.source.road_revision
nil = AtRestTableGauge.treadmill_course(cards, "foreign", "forward")

tick =
  AtRestTableGauge.treadmill_tick(course, %{
    "distance" => distance,
    "velocity" => velocity,
    "reverse" => false
  })

nil = tick.station_arrival

nil =
  AtRestTableGauge.treadmill_tick(course, %{"distance" => 0, "velocity" => 0, "reverse" => false})

# Consume the former issued endpoints only as evidence for a geometric readback.
effective = [tick.road_pose.origin, tick.realized_pose.origin]
true = effective == [served["road_pose"]["origin"], served["realized_pose"]["origin"]]

comparisons =
  for chart <- ["A", "B"], into: %{} do
    both = fn line ->
      for direction <- [line, Enum.reverse(line)], face <- faces do
        read = test.(direction, face, chart)
        true = not read.finite
        Map.put(read, :face_z, face.z)
      end
    end

    segments = Enum.chunk_every(path, 2, 1, :discard)
    reach = Enum.map(segments, both)
    finite_gauge_line = SeamContacts.finite_course(gauge.section, effective, chart)
    true = finite_gauge_line["distinctContacts"] == 0

    true =
      abs(
        finite_gauge_line["nearest"].residual -
          prior["effectiveInterval"]["a"]["nearest"]["residual"]
      ) < tolerance

    {chart,
     %{effective_faces: both.(effective), all_road_faces: reach, gauge_line: finite_gauge_line}}
  end

nearest = comparisons["A"].gauge_line["nearest"]
signed_gap = dot(sub(nearest.point, nearest.closest), tick.gauge_pose.up)
true = abs(signed_gap - List.last(prior["effectiveInterval"]["signedGaugeOffset"])) < tolerance

for {native, read} <-
      Enum.zip(tick.realized_seat_back.hits, Enum.take(comparisons["A"].effective_faces, 2)) do
  true = near?.(native.point, read.point)
  true = abs(native.parameter - read.parameter) < tolerance
end

min_road_z = path |> Enum.map(&Enum.at(&1, 2)) |> Enum.min()
face_gaps = [min_road_z - back, min_road_z - front]
true = Enum.all?(face_gaps, &(&1 > 0))
nil = HelicalNext.reference().gauge_station_binding

{:ok, after_read} = read_row.()
true = before == after_read

result = %{
  prior_served_build: prior["build"],
  road_registration: registration,
  prior_tick_reference: served["tick_id"],
  road_turn: turn["index"],
  sequence: cards["sequence"],
  address: turn["address"],
  holding: holding,
  account: Map.take(lane["isolatedExtent"], ~w(opening issued remaining)),
  stock: %{id: stock_id, revision: stock_revision, bounds: gauge.stock["bounds"]},
  gauge_source: gauge.source,
  faces_a: faces,
  inspection: controls,
  effective_interval: effective,
  comparison: comparisons,
  face_plane_z_separation: face_gaps,
  signed_gauge_up_gap: signed_gap,
  full_standing_equal: true,
  read_only_transactions: true,
  station_arrival: tick.station_arrival
}

IO.puts(Jason.encode!(result, pretty: true))
