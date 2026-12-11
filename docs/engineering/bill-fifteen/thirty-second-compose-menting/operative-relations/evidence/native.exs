alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRecursive,
  AtRestScene,
  CardMotor,
  CardRelationings,
  InscriptionResolution,
  ResponsiveApproach,
  RibbonOrientation,
  TransverseRegarding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

check = fn condition, description ->
  unless condition, do: raise(description)
end

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
read = AtRestRecursive.read(CardMotor.initial(), sources, nil)

stations = Enum.map(read.divisions, &{&1.z, &1.offset})

check.(
  stations == [{-6.5, -4.5}, {-4.5, -2.5}, {-2.5, -0.5}, {-0.5, 1.5}, {1.5, 3.5}],
  "Table stations"
)

check.(
  Enum.all?(
    read.divisions,
    &(norm(sub(&1.a, CardRelationings.native_point(&1.b, "B"))) < 1.0e-10)
  ),
  "Table inverse"
)

check.(read.table.finished_table == [6, 3.02, -2], "actual recursive Table datum")
mid = Enum.at(read.divisions, 2)
check.(norm(sub(mid.a, [6, 3.02, -2.5])) < 1.0e-10, "Table HALF source endpoint")
check.(norm(sub(mid.b, [9, 2.52, -2.62])) < 1.0e-10, "Table HALF returned endpoint")
IO.inspect(stations, label: "World A Table Z and signed offset")

footings = read.coiling
check.(length(footings.native) == 145, "native analytic samples")

check.(
  Enum.map(footings.footings, &{&1.station, &1.lanterns, &1.awake, &1.acquired}) ==
    [{12, 2, false, false}, {24, 2, false, false}],
  "prepared Lanterning and state"
)

[first, second] = footings.footings

check.(
  norm(sub(first.trial.entrance, second.trial.entrance)) < 1.0e-10,
  "wanted actual common trial aperture"
)

check.(footings.interference.reason == :occupied_common_aperture_contact, "occupied conflict")
IO.inspect(footings.interference, label: "finite trial contrary")
check.(first.aperture != second.aperture, "separate finite sections at the common center")
IO.inspect([first.aperture, second.aperture], label: "two ordered trial sections")

IO.inspect(Enum.map(footings.appointments, fn {key, value} -> {key, value} end),
  label: "Lanterning source"
)

IO.inspect(read.successor.ceiling, label: "Ceiling and native initial refusal")
IO.inspect(read.successor.opening, label: "distinct successor opening")
check.(read.successor.ceiling.a == read.successor.opening.a, "same boundary")

check.(
  read.successor.ceiling.normal == Enum.map(read.successor.opening.normal, &(-&1)),
  "opposite directed offices"
)

check.(
  !read.successor.acquired && is_nil(read.successor.opening.mounted_entry),
  "prepared successor only"
)

seams = read.material.seams
check.(seams["distinctContacts"] == 1, "single distinct source contact")

check.(
  abs(seams["closestSubsequentQuarterSegment"].residual - 0.0879427313805128) < 1.0e-12,
  "measured subsequent miss"
)

IO.inspect(seams, label: "native seam witnesses", limit: 32)

initial = ResponsiveApproach.initial()
command = &ResponsiveApproach.command/3
limit = TransverseRegarding.limit()

check.(
  command.(initial, "bar-regarding", %{"station" => to_string(-limit)}).bar_scan == -limit,
  "legal bar station"
)

check.(
  command.(initial, "bar-regarding", %{"station" => to_string(limit + 1)}) == initial,
  "bar out of range"
)

check.(command.(initial, "draw", %{"delta" => 1}).distance == 1.8, "bounded draw")
check.(command.(initial, "draw", %{"delta" => 1.001}) == initial, "invalid draw")
check.(command.(initial, "tip-table", %{"delta" => 90}).table_tilt == 90, "bounded tip")
check.(command.(initial, "tip-table", %{"delta" => 91}) == initial, "invalid tip")
check.(command.(initial, "return", %{}) == initial, "initial exact return")
IO.inspect(limit, label: "bar scan signed limit")

cage = Enum.at(InscriptionResolution.curved_cages(), 17)
clasp = RibbonOrientation.read(cage, "A", nil)["clasping"]
check.(is_nil(clasp["installedAxialTurn"]), "reader must not invent installed turn")

IO.inspect(clasp["transportedSectionAngle"],
  label: "cage sample transported degrees, installed turn absent"
)

history = RibbonOrientation.directed_history("B")
plain = history["reference"]
positive = history["positive"]
negative = history["negative"]
last = &List.last(&1["sections"])
end_plain = last.(plain)
end_positive = last.(positive)
end_negative = last.(negative)

check.(
  plain["endToes"] == positive["endToes"] && positive["endToes"] == negative["endToes"],
  "original ordered Toes"
)

check.(end_positive["tangent"] == end_plain["tangent"], "tangent stays directed")
check.(abs(dot(end_positive["across"], end_plain["across"]) + 1) < 1.0e-8, "half-turn transverse")

check.(
  norm(sub(end_positive["across"], end_negative["across"])) < 1.0e-8,
  "opposite signed terminal equivalence"
)

check.(
  positive["marker"] != negative["marker"],
  "signed finite paths distinguish asymmetric marker"
)

check.(
  Enum.zip(positive["marker"], positive["inverseMarker"])
  |> Enum.all?(fn {a, b} -> norm(sub(a, b)) < 1.0e-10 end),
  "ordered marker inverse"
)

IO.inspect([end_positive["rollDegrees"], end_negative["rollDegrees"]],
  label: "directed archived axial alternatives"
)
