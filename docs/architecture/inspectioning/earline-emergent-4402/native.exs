alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestNativeIII,
  AtRestSuccessor,
  CardMotor,
  CardRelationings,
  EmbodiedRegarding,
  FurnishingSurface,
  InauguralComingAboard,
  InscriptionResolution,
  OperativeAtRest,
  ProjectioningManifold,
  ReciprocalRegistration,
  ResponsiveApproach,
  TheatreStanding,
  TwoZeroLocalities
}

alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailBody, ThreeFourStudy}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, dot: 2, norm: 1]

build = "4d1c591cc39bedbd4766af5552883ed8771bec23"
tolerance = 1.0e-10
near = fn a, b -> norm(sub(a, b)) < tolerance end
to_b = &CardRelationings.point(&1, "B")
from_b = &CardRelationings.native_point(&1, "B")
stock = OperativeAtRest.prepare(build)
"b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741" = stock.scene.geometry_revision
true = Map.keys(stock) |> Enum.sort() == [:build, :json, :scene, :sources]
assembled = OperativeAtRest.shell(stock)
shell = OperativeAtRest.shell(stock)
true = assembled == shell
true = :erts_debug.same(shell, OperativeAtRest.shell(stock))
true = :erts_debug.same(shell, OperativeAtRest.shell(stock))
key = {OperativeAtRest, :appliance_shell, build, stock.scene.geometry_revision}
true = :erts_debug.same(shell, :persistent_term.get(key))
absent_key = {OperativeAtRest, :appliance_shell, "contrary-build", stock.scene.geometry_revision}
:absent = :persistent_term.get(absent_key, :absent)

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = body["eye"]["origin"]
seat = stock.sources["seat"].origin
light = body["light"]["origin"]
true = eye != light

ground = Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))
reliable = ProjectioningManifold.reliable()
monitor = reliable["monitor"]
up = ground["normal"]
true = dot(up, List.last(monitor["basis"])) == 0
[seam_from, seam_toward] = reliable["seam"]
edge = Enum.take(ground["boundary"], 2)
offset = sub(seam_from, hd(edge))
true = near.(add(List.last(edge), offset), seam_toward)

historical =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
  )

axle = historical["datum"]["axleFoot"]
placement = historical["assembly"]["coil"]
arc = SnailBody.reference_arc()
%{point: [native_radius | _]} = hd(arc.samples)
radius_ratio = (hd(hd(placement)) - hd(axle)) / native_radius
vertical_translation = Enum.at(hd(placement), 1) - Enum.at(hd(arc.samples).point, 1)

placed = fn [x, y, z] ->
  [hd(axle) + radius_ratio * x, y + vertical_translation, List.last(axle) + radius_ratio * z]
end

fit =
  Enum.zip_with(arc.samples, placement, fn sample, point ->
    norm(sub(placed.(sample.point), point))
  end)

true = Enum.max(fit) < tolerance
world = for n <- 96..0//-12, do: Enum.at(placement, n)
from = hd(world)
toward = List.last(world)
pitch = scale(sub(toward, from), 1 / (length(world) - 1))
angle = 2 * :math.pi() / (length(world) - 1)
step = fn point, a, p -> add(add(axle, RoomRibbon.rotate(sub(point, axle), up, a)), p) end

step_tests =
  Enum.zip_with(Enum.drop(world, -1), tl(world), fn a, b ->
    %{
      forward: norm(sub(step.(a, angle, pitch), b)),
      inverse: norm(sub(step.(b, -angle, scale(pitch, -1)), a)),
      chart: norm(sub(b, from_b.(to_b.(b))))
    }
  end)

true = Enum.all?(step_tests, fn t -> Enum.all?(Map.values(t), &(&1 < tolerance)) end)
false = near.(eye, add(eye, sub(toward, from)))
true = near.(seat, from_b.(to_b.(seat)))
origin = TwoZeroLocalities.read("origins", "B", CardMotor.initial())
nil = origin.human.issue_point
nil = origin.machine.pupil

[first, second] = InauguralComingAboard.pockets("ROOMING/01")
[] = InauguralComingAboard.pockets("ROOMING/02")
initial = CardMotor.initial()
{:ok, seated, _, _} = InauguralComingAboard.seat(initial)
{:ok, within, _, _} = InauguralComingAboard.within(seated, 1)
{:ok, roomed, _, _} = InauguralComingAboard.elect_rooming(within, %{"door" => "ROOMING/01"})

local = AtRestNativeIII.initial()

{:ok, ordinary} =
  AtRestNativeIII.operate(
    nil,
    roomed,
    local,
    %{"action" => "pocket", "address" => [0, 0]},
    "ROOMING/01"
  )

true = ordinary.prospect["pocket"] == first["key"]

{:error, next_door} =
  AtRestNativeIII.operate(nil, roomed, local, %{"action" => "door"}, "ROOMING/02")

{:ok, locked} =
  AtRestNativeIII.operate(nil, roomed, ordinary, %{"action" => "lock"}, "ROOMING/01")

{:error, wrong_chart} =
  AtRestNativeIII.operate(
    nil,
    roomed,
    locked,
    %{"action" => "confirm", "face" => "B", "token" => locked.lock.token},
    "ROOMING/01"
  )

{:error, stale_lock} =
  AtRestNativeIII.operate(
    nil,
    Map.update!(roomed, "sequence", &(&1 + 1)),
    locked,
    %{"action" => "confirm", "face" => "A", "token" => locked.lock.token},
    "ROOMING/01"
  )

approach = ResponsiveApproach.initial()

pocket_data =
  for p <- [first, second] do
    {:ok, prospect} = InauguralComingAboard.prospect("ROOMING/01", p["key"], [0, 0], approach)
    positive = ProjectioningManifold.incidence(p["footprint"], eye, p["signedRay"])
    reverse = ProjectioningManifold.incidence(p["footprint"], eye, scale(p["signedRay"], -1))
    true = positive.inside and positive.parameter > 0 and reverse.parameter < 0
    true = near.(positive.point, p["center"])

    %{
      key: p["key"],
      point: positive.point,
      chart_b: to_b.(positive.point),
      t: positive.parameter,
      reverse_t: reverse.parameter,
      prospect: prospect
    }
  end

[one, two] = pocket_data
{:ok, confirmed, _, _} = InauguralComingAboard.confirm(roomed, one.prospect)
{:ok, alternative, _, _} = InauguralComingAboard.confirm(roomed, two.prospect)
{:error, later} = InauguralComingAboard.confirm(confirmed, two.prospect)

{:error, wrong_source} =
  InauguralComingAboard.confirm(roomed, Map.put(two.prospect, "doorSource", "wrong-source"))

{:error, outside} = InauguralComingAboard.prospect("ROOMING/01", second["key"], [8, 8], approach)
nil = TheatreStanding.current_turn(confirmed)
nil = TheatreStanding.current_turn(alternative)
successor = AtRestSuccessor.read(confirmed, "fixture")
false = successor.acquired
nil = successor.opening.mounted_entry

{:ok, aboard} = CardMotor.command(initial, :ft, "ordinary_aboard", %{"holding" => "fixture"})

{:ok, draft} =
  CardMotor.command(aboard, :ft, "ordinary_text", %{
    "holding" => "fixture",
    "text" => "Independent I section",
    "turn" => "0"
  })

nil = TheatreStanding.current_turn(draft)
road = FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(draft))
chart = AnchoredProjectioning.lettering_chart(road["path"], 0)
letters = InscriptionResolution.transport(road["path"], road["developed"], 2, chart)
bar = OperativeAtRest.basis(stock, "transverse-bar", "A")
nil = bar.mounted_junction

projected_letters =
  for {id, interval} <- [
        {"inscription-letter-11", [0.4, 0.44]},
        {"inscription-letter-16", [0.6, 0.64]}
      ] do
    cage = InscriptionResolution.curved_cage(id)
    ^interval = cage["interval"]
    line = Enum.find(letters, &(&1["id"] == id))
    left = hd(line["samples"])["projected"]
    right = List.last(line["samples"])["projected"]
    true = near.(left, from_b.(to_b.(left))) and near.(right, from_b.(to_b.(right)))

    %{
      id: id,
      interval: interval,
      from_a: left,
      toward_a: right,
      extent_a: sub(right, left),
      extent_b: sub(to_b.(right), to_b.(left))
    }
  end

study = ThreeFourStudy.model(0, false, true, 360)

IO.puts(
  Jason.encode!(%{
    profile: "Exact compiled native producers; detached numerical and Card Motor checks",
    build: build,
    geometry: stock.scene.geometry_revision,
    cache: %{
      identity_reused: true,
      key: [build, stock.scene.geometry_revision],
      contrary_key_absent: true,
      stock_keys: Map.keys(stock)
    },
    squares: %{
      ground: ground["center"],
      monitor: monitor["center"],
      common_edge: edge,
      raised_seam_offset: offset,
      normals_perpendicular: true
    },
    succession: %{
      axle: axle,
      seat: seat,
      eye: eye,
      independent_light: light,
      stations_a: world,
      stations_b: Enum.map(world, to_b),
      pitch_a: pitch,
      pitch_b: sub(to_b.(pitch), to_b.([0, 0, 0])),
      angle_radians: angle,
      same_ordinal_a: sub(toward, from),
      source_fit_max: Enum.max(fit),
      tests: step_tests,
      no_material_turn: true,
      historic_raised_eye_control: add(eye, sub(toward, from)),
      datum_human_issue_unmounted: true,
      datum_nozzle_pupil_unmounted: true
    },
    pocketing: %{
      positive: pocket_data,
      next_door: next_door,
      wrong_chart: wrong_chart,
      stale_lock: stale_lock,
      occupied_inaugural_reuse: later,
      wrong_source: wrong_source,
      exterior: outside,
      alternate_inaugural: true,
      installed_successor: nil
    },
    letters: projected_letters,
    authored_coupling_to_bar: nil,
    three_four: study |> Map.keys() |> Enum.map(&to_string/1)
  })
)

# Optional native ON-ON verification after the published custody fixture writes
# an authorized draft. The optional branch is confined to that disposable database.
if System.get_env("PSM_EARLINE_ON_ON_FIXTURE") == "1" do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.AtRestOnOn

  "psm_helical_4402_restart" = Repo.config()[:database]
  owner = System.fetch_env!("PSM_HELICAL_FIXTURE_OWNER")
  System.put_env("PSM_COMPOSITION_FIXTURE_DB", "psm_helical_4402_restart")
  {:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)

  cards = fn -> Grounding.diorama_standing(owner).cards end
  {:ok, %{"folder" => %{"id" => holding}}} = Grounding.read(owner)
  current = cards.()
  revision = ["fixture", 1, current["sequence"], "transverse-bar"]
  {:error, unconfirmed} = AtRestOnOn.begin(CardMotor.initial(), stock.sources, holding, revision)
  {:error, foreign} = AtRestOnOn.begin(current, stock.sources, "other-holding", revision)
  {:ok, election} = AtRestOnOn.begin(current, stock.sources, holding, revision)
  instrument = election.instrument

  move = %{
    "token" => election.token,
    "operation" => "move",
    "station" => 1,
    "source" => instrument.bar.source,
    "point" => instrument.bar.center,
    "side" => "A"
  }

  {:error, stale} = AtRestOnOn.operate(election, ["stale"], move)
  {:error, exterior} = AtRestOnOn.operate(election, revision, %{move | "point" => [99, 99, 99]})
  {:ok, advanced, movement} = AtRestOnOn.operate(election, revision, move)

  {:ok, _, %{scan: %{receipt: nil, refusal: light}}} =
    AtRestOnOn.scan(advanced, revision, %{"token" => advanced.token})

  {:ok, returned, %{returned: true}} =
    AtRestOnOn.operate(advanced, revision, %{"token" => advanced.token, "operation" => "return"})

  true = returned.approach == election.approach
  true = current == cards.()
  nil = TheatreStanding.current_turn(current)

  IO.puts(
    Jason.encode!(%{
      on_on: %{
        signed_station: advanced.approach.bar_scan,
        selection: movement.selectioning.kind,
        exact_return: true,
        authored_receipt_held: true,
        no_material_turn: true,
        unconfirmed: unconfirmed,
        foreign_holding: foreign,
        stale: stale,
        exterior: exterior,
        light: light
      }
    })
  )
end
