alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  ClosingFraming,
  ConjointDiorama,
  FurnishingSurface,
  ProjectioningManifold,
  TheatreStanding,
  TraversalingPurchase,
  InscriptionResolution,
  TraversalCourse
}

alias PublicSituationMachineTurnZero.Workshop.SnailBody
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

build = "ab0888fa756bf6980055af78964d3b9283e9502a"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(head)
chart = &CardRelationings.point(&1, "B")
inverse = &CardRelationings.native_point(&1, "B")
to_world = fn [x, y, z] -> [3 + (z - 2.6), y + 1.31, -2.62 - x] end
signed = fn p -> %{a: p, b: chart.(p), residual: norm(sub(inverse.(chart.(p)), p))} end

source_file =
  Path.join(
    hd(System.argv()),
    "docs/architecture/inspectioning/machine-atlas/third/rail-source.json"
  )

atlas = source_file |> File.read!() |> Jason.decode!()
[head | _] = atlas["samples"]

pose = %{
  standing: %{
    "opening_geometry" => %{
      "stick" => %{"cob_center" => head["source"], "direction" => [0, 0, 1]}
    }
  }
}

computed = TraversalCourse.initial(pose)
native = computed["samples"]
true = length(native) == length(atlas["samples"]) and length(native) == 169

station_pairs =
  Enum.zip_with(native, atlas["samples"], fn source, registered ->
    p = to_world.(source["point"])
    true = norm(sub(p, registered["point"])) < 1.0e-10
    true = abs(source["distance"] - registered["distance"]) < 1.0e-10
    {registered, signed.(p)}
  end)

length = List.last(atlas["samples"])["distance"]

stations =
  for {{registered, position}, index} <- Enum.with_index(station_pairs) do
    %{
      id: registered["id"],
      station: index,
      position: position,
      tangent_a: registered["tangent"],
      tangent_b_return: (fn [x, y, z] -> [-x, -z, y] end).(registered["tangent"]),
      native_distance: registered["distance"],
      return_distance: length - registered["distance"]
    }
  end

arc = SnailBody.reference_arc()
true = length(arc.samples) == 145 and length(arc.purchases) == 6

letters =
  for letter <- InscriptionResolution.letters() do
    letter["id"] |> InscriptionResolution.curved_cage() |> Map.take(~w(id letter interval source))
  end

true = length(letters) == 25

card_pairs =
  for ordinal <- 0..9 do
    a = CardMotor.face(ordinal, "A")
    b = CardMotor.face(ordinal, "B")
    true = a["returnTo"] == b["id"] and b["returnTo"] == a["id"]
    %{a: a["id"], b: b["id"], ordinal: ordinal, object: a["object"]}
  end

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
alongside = BoundedStageOne.registration(build, ApplianceShell.read(scene), sources).alongside

%{"floor" => floor, "acquiredCeiling" => ceiling, "residual" => +0.0} =
  entrance = ClosingFraming.read("A")

[x, fy, z] = floor
rise = Enum.at(ceiling, 1) - fy
true = rise == 6
level = fn i -> [x, fy + rise * i, z] end

register = fn i, standing, offset ->
  [cx, cy, cz] = level.(i)

  %{
    "index" => i,
    "wholeFraming" => %{
      "standing" => standing,
      "floor" => level.(i - 1),
      "ceiling" => [cx, cy + offset, cz]
    }
  }
end

records = for i <- 1..1024, do: register.(i, "acquired", 0)
a = ConjointDiorama.framing(records, "A")
b = ConjointDiorama.framing(records, "B")
true = length(a.completed) == 1024 and a.floor == level.(1024) and a.ceiling == level.(1025)
true = a.zero == floor

true =
  b.floor == chart.(a.floor) and b.ceiling == chart.(a.ceiling) and inverse.(b.floor) == a.floor

opposed =
  for {label, standing, offset} <- [
        {"prepared, coincident", "prepared", 0},
        {"acquired label, displaced", "acquired", 0.01},
        {"acquired label, small displaced", "acquired", 1.0e-9}
      ] do
    record = register.(1025, standing, offset)
    failed = ConjointDiorama.framing(records ++ [record, register.(1026, "acquired", 0)], "A")
    true = failed.floor == a.floor and length(failed.completed) == 1024
    recovered = ConjointDiorama.framing(records ++ [record, register.(1025, "acquired", 0)], "A")
    true = recovered.floor == a.ceiling and length(recovered.completed) == 1025

    %{
      control: label,
      aperture_remains: failed.floor,
      recovered_floor: recovered.floor,
      offered_offset: offset
    }
  end

medium = TraversalingPurchase.medium()
sail = hd(medium["machinePiece"]["fittings"]["sail"])
collar = hd(medium["machinePiece"]["fittings"]["collar"])
native_fifth = TheatreStanding.five_reference()
four = ProjectioningManifold.reliable()["here"]
surfacing = FurnishingSurface.register(%{"arrow" => [0, 1, 0]}, four)

true =
  abs(
    norm(sub(surfacing["five"], surfacing["four"])) -
      norm(sub(hd(native_fifth), List.last(native_fifth)))
  ) < 1.0e-10

IO.puts(
  Jason.encode!(%{
    build: build,
    geometry: scene.geometry_revision,
    fittings: %{
      sail: Enum.map(sail, signed),
      collar: Enum.map(collar, signed),
      cup: signed.(medium["soundCup"]),
      collar_length: norm(sub(List.last(collar), hd(collar)))
    },
    prepared_fifth: %{
      native_reference: Enum.map(native_fifth, signed),
      election: surfacing,
      reciprocal: signed.(surfacing["five"])
    },
    rail: %{
      revision: atlas["revision"],
      count: length(stations),
      length: length,
      chord: norm(sub(List.last(stations).position.a, hd(stations).position.a)),
      max_inverse_residual: Enum.max(Enum.map(stations, & &1.position.residual)),
      first: hd(stations),
      last: List.last(stations),
      return_bounds: [List.last(stations).return_distance, hd(stations).return_distance],
      stations: stations
    },
    snail: %{
      version: arc.version,
      length: arc.length,
      count: length(arc.samples),
      samples:
        Enum.with_index(arc.samples, fn frame, index ->
          %{index: index, section: frame, position: signed.(frame.point)}
        end),
      purchases: arc.purchases
    },
    letter_rail: letters,
    card_pairs: card_pairs,
    alongside: alongside,
    closure: %{
      entrance: Map.drop(entrance, ["source"]),
      witness_count: 1024,
      floor: signed.(a.floor),
      next_ceiling: signed.(a.ceiling),
      first_completed: hd(a.completed),
      last_completed: List.last(a.completed),
      fixed_origin: a.zero,
      fixed_camera: a.camera,
      opposing_controls: opposed
    }
  })
)
