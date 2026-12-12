alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestOnOn,
  AtRestScene,
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  HornTunneling,
  NinthPerch,
  OutingProjection,
  ProjectioningManifold,
  RibbonOrientation,
  RibbonSection,
  TheatreMotor,
  TheatreStanding,
  TransverseCircuit,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, SnailBody}

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
sources = Map.new(scene.things, &{&1.id, &1})
inst = AtRestOnOn.instrument(sources)
build = "29bc8b90bd4423037b66eda384acda5275f75f7d"
chart = &CardRelationings.point(&1, "B")
inverse = &CardRelationings.native_point(&1, "B")
delta = &MaterialRibbon.sub/2
norm = &MaterialRibbon.norm/1
near? = fn a, b -> norm.(delta.(a, b)) < 1.0e-12 end
vector_b = &delta.(chart.(&1), chart.([0, 0, 0]))

readback = fn p ->
  q = chart.(p)
  true = near?.(p, inverse.(q))
  %{a: p, b: q}
end

{:ok, ordinary} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

text = "G"
digest = FurnishingSurface.digest(text)
{:ok, drafted} = FurnishingSurface.ordinary_draft(ordinary, %{"text" => text, "turn" => "0"})

command = fn cards, turn, revision ->
  CardMotor.command(cards, :ft, "ordinary_unbutton", %{"turn" => turn, "digest" => revision})
end

{:error, refused} = command.(drafted, "0", digest)

{:ok, pending, _, pending_rule} =
  TheatreMotor.appoint_station(drafted, %{
    "count" => 2,
    "predicate" => "seated",
    "branch" => "through",
    "effect" => "unbutton",
    "revision" => digest
  })

nil = pending_rule["result"]
{:error, _} = command.(pending, "0", digest)

# Exercise the implemented conditional reducer using its earlier synthetic finite encounter fixture.
tail = %{
  "incidence" => %{"forwardInsideSection" => true, "intersection" => [3, 1.63, -2]},
  "neighborDepths" => [-0.35, 0.35],
  "address" => ["synthetic", "tail"]
}

staged =
  Map.put(pending, "seventh_staging", %{"from" => %{"from" => 0}, "horn" => %{"tail" => tail}})

%{"result" => "unbutton"} = eligible = TheatreMotor.stationary_rule(staged)
{:error, stale_turn} = command.(staged, "1", digest)
{:error, stale_digest} = command.(staged, "0", "stale")
{:ok, released} = command.(staged, "0", digest)
nil = released["seventh_staging"]
true = FurnishingSurface.read(released)["text"] == ""
true = FurnishingSurface.read(staged)["text"] == text
true = TheatreStanding.current_turn(staged) == TheatreStanding.current_turn(released)
true = staged["piece"] == released["piece"] and staged["versions"] == released["versions"]

pan = ClaspedSections.valve()
a = ClaspedSections.seat_pan(pan.references["Station 24"], "A")
above = ClaspedSections.seat_pan(pan.references["Valve site"], "A")
nil = pan.installed_actuation
false = a["nativeStation24"]["occupiedPassageAvailable"]

cross = inst.crossing.corners
rays = %{"eye" => inst.eye, "light" => inst.light}

signed_hits =
  for {key, ray} <- rays, into: %{} do
    b =
      ProjectioningManifold.incidence(
        Enum.map(cross, chart),
        chart.(ray.origin),
        vector_b.(ray.direction)
      )

    true = near?.(ray.hit.point, inverse.(b.point))
    true = abs(ray.hit.parameter - b.parameter) < 1.0e-12
    true = ray.hit.inside == b.inside

    hits_after_staging_release = ProjectioningManifold.incidence(cross, ray.origin, ray.direction)
    true = hits_after_staging_release == ray.hit

    {key,
     %{a: ray, b: %{origin: chart.(ray.origin), direction: vector_b.(ray.direction), hit: b}}}
  end

[pocket | _] = CardThreshold.source()["pockets"]
aimed = EmbodiedRegarding.receiving(pocket, [0, 0], 0, "A")
true = aimed["directedReceiving"]
false = aimed["monitorThrough"]

halted = HornTunneling.release(staged)
{:error, _} = halted
{:ok, return_election, _, _} = HornTunneling.release(released)
true = TheatreStanding.current_turn(return_election) == TheatreStanding.current_turn(drafted)

horn_check = %{
  "file" => %{
    "reference" => "synthetic-G",
    "holding" => "from",
    "turn" => 1,
    "material" => "G",
    "head" => "G"
  },
  "receipt" => %{"turn" => 1, "material" => "G", "road" => %{}, "revision" => digest},
  "grant" => %{
    "audience" => "receiving",
    "reference" => "synthetic-G",
    "origin" => "from",
    "revision" => digest
  }
}

{:error, unscoped} =
  OutingProjection.read(horn_check["file"], horn_check["receipt"], nil, "receiving", "B", 0)

{:error, no_receiver_frame} =
  OutingProjection.read(
    horn_check["file"],
    horn_check["receipt"],
    horn_check["grant"],
    "receiving",
    "B",
    0
  )

road =
  FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(CardMotor.initial()))

section = RibbonSection.section(road)["native"]
[x, y, z] = chart.(section["from"]["origin"])

receiver_frame = %{
  "source" => "synthetic/common/chart/1",
  "eye" => [x, y + 2, z],
  "basis" => [[-1, 0, 0], [0, 0, -1], [0, -1, 0]],
  "occluders" => []
}

receiver_grant = Map.put(horn_check["grant"], "comparison", receiver_frame)
receiver_receipt = Map.put(horn_check["receipt"], "road", road)

receiver_read =
  &OutingProjection.read(horn_check["file"], receiver_receipt, &1, "receiving", "A", &2)

{:ok, first_read} = receiver_read.(receiver_grant, 0)
{:ok, turned_read} = receiver_read.(receiver_grant, 24)
true = first_read["file"] == turned_read["file"]
nil = first_read["receipt"]

true =
  Enum.map(first_read["points"], & &1["origin"]) ==
    Enum.map(turned_read["points"], & &1["origin"])

true =
  Enum.map(first_read["points"], & &1["local"]) != Enum.map(turned_read["points"], & &1["local"])

max_residual =
  Enum.max(Enum.map(first_read["points"] ++ turned_read["points"], & &1["inverseResidual"]))

true = max_residual < 1.0e-9

pane = [
  [x - 10, y + 1, z - 10],
  [x + 10, y + 1, z - 10],
  [x + 10, y + 1, z + 10],
  [x - 10, y + 1, z + 10]
]

{:ok, occluded} = receiver_read.(put_in(receiver_grant, ["comparison", "occluders"], [pane]), 0)
true = Enum.any?(occluded["points"], & &1["occluded"])
false = Enum.any?(occluded["points"], & &1["visible"])

historic_a = RibbonOrientation.directed_history("A")
historic_b = RibbonOrientation.directed_history("B")
pos = List.last(historic_b["positive"]["sections"])["rollDegrees"]
neg = List.last(historic_b["negative"]["sections"])["rollDegrees"]
true = abs(pos - 180) < 1.0e-9 and abs(neg + 180) < 1.0e-9
true = historic_b["positive"]["marker"] != historic_b["negative"]["marker"]

roll =
  for key <- ~w(reference positive negative), into: %{} do
    a = historic_a[key]
    b = historic_b[key]
    true = Enum.zip_with(a["marker"], b["inverseMarker"], near?) |> Enum.all?()

    {key,
     %{final: List.last(b["sections"]), marker_a: a["marker"], viewed_b: b["regardedMarker"]}}
  end

cells =
  for id <-
        ~w(seated-human regarding-eye projectioning-cross projectioning-crossing waistband pointingable),
      into: %{} do
    thing = sources[id]
    xyz = thing.origin

    containing =
      CageCensus.inventory()
      |> Enum.filter(fn cell ->
        Enum.zip_with(cell["center"], xyz, &(abs(&1 - &2) <= 0.5 + 1.0e-12)) |> Enum.all?()
      end)
      |> Enum.map(& &1["id"])

    {id, %{origin: readback.(xyz), source: thing.source, descriptive_cells: containing}}
  end

slate = NinthPerch.read()
[fa, fb, fc, fd] = slate.readable.corners
width = norm.(delta.(fb, fa))
height = norm.(delta.(fc, fb))
true = near?.(delta.(fc, fd), delta.(fb, fa))
e = Enum.find(shell.line.rail, &(&1.index == 2))
true = e.point == inst.eye.origin

seat = shell.things["seat"]

seat_payload = %{
  "office" => "seat",
  "id" => "seat",
  "source" => seat.source,
  "chart" => "A",
  "revision" => build,
  "geometry_revision" => scene.geometry_revision
}

{:ok, seat_read} = TransverseCircuit.read(seat_payload, %{build: build, shell: shell})
true = seat_read.re_sounding.degrees == 180

snail = SnailBody.reference_arc()
true = length(snail.samples) == 145
true = length(snail.purchases) == 6

snail_stations =
  for index <- [0, 24, 96, 120, 144] do
    station = Enum.at(snail.samples, index)
    %{index: index, local: station, signed_comparison: readback.(station.point)}
  end

ring = VolumetricStanding.registration()["landinging"]

result = %{
  build: build,
  geometry: scene.geometry_revision,
  phase: %{
    closed: a,
    above_closure: above,
    installed_actuation: pan.installed_actuation,
    refused: refused,
    pending: Map.take(pending_rule, ~w(throughby result ground)),
    explicit_release: %{
      scope: "synthetic staging release",
      clears_prospective_text: true,
      unchanged_turn_and_piece: true,
      evaluated: Map.take(eligible, ~w(throughby result materialCourse)),
      wrong_turn: stale_turn,
      wrong_digest: stale_digest
    },
    opened: %{
      actual_opened_aperture: nil,
      same_registered_ray_after_staging_release: true,
      signed_fixed_rays: signed_hits,
      separate_aimed_reference:
        Map.take(aimed, ~w(target source eye projection directedReceiving monitorThrough))
    },
    re_sounding: %{
      declared_source: seat_read.re_sounding,
      historical_asymmetric_G: roll,
      current_seat_read_only: true,
      horn_outing_no_grant: unscoped,
      horn_outing_missing_frame: no_receiver_frame,
      released_election_retains_turn: true,
      synthetic_receiver: %{
        source: receiver_frame["source"],
        file: first_read["file"],
        readings: [0, 24],
        fixed_points: length(first_read["points"]),
        max_inverse_residual: max_residual,
        new_receipt: first_read["receipt"],
        occluded_visible_points: Enum.count(occluded["points"], & &1["visible"])
      }
    }
  },
  workshop: %{
    snail: %{
      version: snail.version,
      sample_count: length(snail.samples),
      purchase_count: length(snail.purchases),
      length: snail.length,
      stations: snail_stations
    },
    native_six_ring:
      Map.take(
        ring,
        ~w(source base top axisA axisB diameter height inverseResidual mountedGroundwardBinding)
      )
  },
  locality: %{
    native_things: cells,
    eye_rail: e,
    ninth_flat: %{
      id: slate.readable.id,
      source: slate.source,
      origin: readback.(slate.origin),
      corners: Enum.map(slate.readable.corners, readback),
      normal_a: slate.readable.normal,
      normal_b: vector_b.(slate.readable.normal),
      dimension: [width, height],
      thickness: slate.readable.thickness
    },
    seating:
      Map.take(
        EmbodiedRegarding.read(0, "monitorPlane", nil, "A"),
        ~w(seat sacral cross eye camera)
      ),
    fixed_table_camera: Computatorium.registration().optics,
    working_bar: inst.bar,
    needle: Map.take(shell.wedging_needle.needle, [:root, :seat, :addresses, :route])
  }
}

IO.puts(Jason.encode!(result))
