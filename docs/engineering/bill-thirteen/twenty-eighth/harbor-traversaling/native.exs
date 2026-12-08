# Run from ffc7b8de with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  ConjointDiorama,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  HarborGauge,
  HarborMouthing,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding,
  TraversalingPurchase,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{Lanterning, SnailBody}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

eps = 1.0e-9
near = fn a, b -> assert norm(sub(a, b)) < eps end
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")

signed = fn p ->
  near.(a.(b.(p)), p)
  %{a: p, b: b.(p)}
end

command = fn cards, op, data ->
  CardMotor.command(cards, :ft, op, Map.put(data, "holding", "harbor-course-synthetic"))
end

{:ok, ready} = command.(CardMotor.initial(), "ordinary_aboard", %{})

acquire = fn cards, words, prior ->
  {:ok, text} = command.(cards, "ordinary_text", %{"text" => words, "turn" => to_string(prior)})
  {:ok, staged} = command.(text, "ordinary_square", %{"index" => 3})
  token = FurnishingSurface.token(staged, FurnishingSurface.ordinary_proposal(staged))
  {:ok, next} = command.(staged, "surface_open", %{"token" => token})
  assert {:error, _} = command.(next, "surface_open", %{"token" => token})
  next
end

first = acquire.(ready, "G", 0)
second = acquire.(first, "GO", 1)
turns = TraversalingPurchase.course(second)["turns"]
assert Enum.map(turns, & &1["index"]) == [1, 2]
assert hd(turns) == TheatreStanding.current_turn(first)

developed = fn path ->
  path |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)
end

# Keep actual TURN/road identities and the first developed eighth of the source trace.
course =
  for turn <- turns do
    road = FurnishingSurface.acquired_road(turn)
    path = road["path"]
    terminal = ConstitutionalAlignment.terminal(turn)
    measure = road["developed"] / 8
    prefix = SnailBody.prefix(path, measure)
    assert_in_delta developed.(prefix), measure, eps
    near.(List.last(path), terminal)
    [first_segment, next_segment | _] = path
    assert measure < norm(sub(next_segment, first_segment))

    gauge =
      HarborGauge.read(second, %{
        "turn" => turn["index"],
        "courseAddress" => turn["anchored"]["index"]
      })

    read = gauge["A"]
    assert is_nil(read["operativeCoupling"])
    assert read["chartResidual"] < eps && read["developedResidual"] < eps
    assert get_in(gauge, ["B", "horn", "developed"]) == read["horn"]["developed"]

    assert is_nil(
             HarborGauge.read(second, %{"turn" => turn["index"], "courseAddress" => ["wrong"]})
           )

    %{
      turn: turn["index"],
      material: turn["reciprocalSuccession"]["material"],
      revision: turn["reciprocalSuccession"]["revision"],
      address: turn["anchored"]["index"],
      road_registration: road["registration"],
      addresses: road["addresses"],
      pathA: path,
      pathB: Enum.map(path, b),
      terminal: signed.(terminal),
      developed: road["developed"],
      chord: road["chord"],
      first_eighth: measure,
      first_eighth_endpoint: signed.(List.last(prefix)),
      local_first_segment_fraction: measure / norm(sub(next_segment, first_segment)),
      angular_eighth_degrees_unsigned: 45,
      gauge: %{
        mouth: read["mouth"],
        horn_chord: read["horn"]["chord"],
        horn_developed: read["horn"]["developed"],
        tongue_chord: read["tongueStations"]["chord"],
        ratio: read["chordRatio"],
        carried_developed: read["tongueStations"]["developed"],
        carried_remainder: read["segmentation"]["available"],
        station_residual: read["stationResidual"],
        operative_coupling: read["operativeCoupling"]
      }
    }
  end

aperture = fn w, h, path ->
  Enum.map(path, fn [x, y, z] -> [w * (x + 0.35 * z), h * (y - 0.31 * z)] end)
end

first_path = hd(course).pathA
assert aperture.(1, 1, first_path) != aperture.(4, 1, first_path)
# Rendering the same source into different aspect ratios leaves the registration untouched.
assert hd(course).terminal.a == List.last(first_path)

proposal = FurnishingSurface.ordinary_proposal(ready)
ref = Computatorium.reference()
rest = ResponsiveApproach.initial()
[pocket | _] = CardThreshold.source()["pockets"]
optical = EmbodiedRegarding.receiving(pocket, [0, 0], 25, "A")
assert optical["directedReceiving"]

face_read = fn [p, q, _, s] = face ->
  normal = unit(cross(sub(q, p), sub(s, p)))

  %{
    corners: face,
    origin: p,
    normal: normal,
    incidence:
      Map.new(~w(eye projection), fn name ->
        ray = optical[name]
        hit = ProjectioningManifold.incidence(face, ray["origin"], ray["direction"])
        {name, hit}
      end)
  }
end

folds =
  for i <- [-TransverseRegarding.limit(), 0, TransverseRegarding.limit()] do
    folded = TransverseRegarding.waistband(ref, %{rest | bar_scan: i}, proposal)
    assert folded.reference["draftDigest"] == nil
    parts = Enum.map(folded.squares, face_read)

    %{
      station: i,
      grip: signed.(folded.grip),
      fold: folded.fold,
      held: folded.held,
      target: signed.(folded.target),
      approaching: folded.available,
      developed: folded.developed,
      planes: parts
    }
  end

[f_left, f_zero, f_right] = folds
assert f_zero.fold == 0 && f_left.fold == -45 && f_right.fold == 45
assert f_left.held == f_right.held
assert f_left.grip != f_right.grip

tamping =
  for yaw <- [-18, 0, 18] do
    pair = ResponsiveApproach.tamping(ResponsiveApproach.sweep(rest, yaw))
    assert_in_delta norm(pair.reading), 1, eps
    assert_in_delta norm(pair.transverse), 1, eps
    assert_in_delta dot(pair.reading, pair.transverse), 0, eps
    %{yaw: yaw, reading: pair.reading, transverse: pair.transverse}
  end

frame = ConjointDiorama.framing(turns, "A")
assert_in_delta norm(sub(frame.ceiling, frame.floor)), 6, eps

wrong = f_zero.planes |> hd() |> Map.fetch!(:corners) |> Enum.map(&add(&1, [12, 0, 0]))
wrong_hit = face_read.(wrong)
refute Enum.any?(Map.values(wrong_hit.incidence), &(&1 && &1.inside && &1.parameter > 0))

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
moved_body = EmbodiedRegarding.read(25, "monitorPlane", nil, "A")
near.(body["seat"], moved_body["seat"])
near.(body["sacral"], moved_body["sacral"])
assert body["eye"] != moved_body["eye"]

near.(
  a.(EmbodiedRegarding.read(25, "monitorPlane", nil, "B")["eye"]["origin"]),
  moved_body["eye"]["origin"]
)

approach = ResponsiveApproach.restore(get_in(first, ["native", "A"]))
source = UpstandingRegarding.source(first, approach)
initial = UpstandingRegarding.initial()
read = UpstandingRegarding.read(source, initial)
grip = UpstandingRegarding.apply(source, initial, "grip", %{"token" => source["token"]})
selected = UpstandingRegarding.apply(source, grip, "elect", %{"wedging" => "SEVEN"})
preview = UpstandingRegarding.read(source, selected)["gauge"]
assert is_nil(preview["cobPath"])

positive =
  UpstandingRegarding.apply(source, selected, "gauge", %{
    "extent" => Float.to_string(preview["available"] / 2)
  })

result = UpstandingRegarding.read(source, positive)
assert is_list(result["gauge"]["cobPath"])
returned = UpstandingRegarding.apply(source, positive, "return", %{})
assert UpstandingRegarding.read(source, returned)["identity"] == read["identity"]
assert is_nil(UpstandingRegarding.read(source, returned)["gauge"])
assert result["inverseResidual"] < eps
assert is_nil(UpstandingRegarding.read(source, returned)["tail"]["fittedSupport"])

{mouth_source, wheel, inlet} = HarborMouthing.inlet_mark()
direction = HarborMouthing.inlet_direction()
crossing = source["crossing"]["center"]
cage = [4.275128257, 0.495552166, -2.947043475]
diagonal = sub(crossing, cage)
t = dot(sub(inlet, cage), direction) / dot(diagonal, direction)
assert t < 0
whole_chord_normal = unit(sub(inlet, wheel))
whole_chord_t = dot(sub(inlet, cage), whole_chord_normal) / dot(diagonal, whole_chord_normal)
assert whole_chord_t < 0
assert CageCensus.summary()["addresses"] == 512

table = Computatorium.ordinary_road_measures(FurnishingSurface.acquired_road(hd(turns)))

IO.puts(
  Jason.encode!(
    %{
      baseline: "ffc7b8de71f55165f14a887bb7c3415dbc220e52",
      native_turns: course,
      aperture_aspect: %{
        square: aperture.(1, 1, first_path),
        elongated: aperture.(4, 1, first_path)
      },
      transverse: folds,
      tamping: tamping,
      framing: Map.take(frame, [:floor, :ceiling, :footings]),
      cages: CageCensus.summary(),
      wrong_face: wrong_hit.incidence,
      embodiment: %{
        seat: body["seat"],
        sacral: body["sacral"],
        eye: body["eye"],
        pivoted_eye: moved_body["eye"],
        light: body["light"],
        quadrangular: body["quadrangularHeight"]
      },
      harbour: %{
        source: mouth_source,
        wheel: wheel,
        inlet: signed.(inlet),
        normal: direction,
        wheel_chord_normal: whole_chord_normal,
        wheel_chord_plane_parameter: whole_chord_t,
        crossing: signed.(crossing),
        direct_cage_to_crossing_parameter: t,
        station_24: ClaspedSections.seat_pan([3.18, 1.19, -3.02], "A")
      },
      table: Map.take(table, [:re_step, :cob]),
      axes: Computatorium.axes(),
      measures: Computatorium.measures(),
      gauge: %{
        prepared: preview,
        particular: result["gauge"],
        identity: result["identity"],
        signed_residual: result["inverseResidual"]
      },
      shoe: Map.new(1..3, &{&1, Lanterning.appointment(&1)})
    },
    pretty: true
  )
)
