alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  CageCensus,
  CardMotor,
  FurnishingSurface,
  InscriptionResolution,
  PrimitiveRegistration,
  ProjectioningManifold,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

build = "e3d22bf97811f74f8a0b211cb84d28022f126050"
scene = AtRestScene.read()
cards = CardMotor.initial()
shell = ApplianceShell.read(scene)

context = %{
  build: build,
  geometry_revision: scene.geometry_revision,
  shell: shell,
  things: Map.new(scene.things, &{&1.id, &1}),
  standing: %{holding: false, sequence: 0, turn: 0, elected_locality: nil},
  cards: cards
}

read = fn id ->
  {:ok, row} =
    PrimitiveRegistration.read(%{"id" => id, "chart" => "A", "revision" => build}, context)

  row.geometry
end

box = fn points ->
  points |> Enum.zip_with(fn axis -> Enum.min_max(axis) end) |> Enum.map(&Tuple.to_list/1)
end

intersect = fn products ->
  Enum.zip_with(products, fn ranges ->
    [ranges |> Enum.map(&hd/1) |> Enum.max(), ranges |> Enum.map(&List.last/1) |> Enum.min()]
  end)
end

inside? = fn point, ranges ->
  point |> Enum.zip(ranges) |> Enum.all?(fn {value, [lo, hi]} -> value >= lo and value <= hi end)
end

project = fn [x, y, z], [ex, ey, ez], surface ->
  ratio = (surface - ez) / (z - ez)
  [ex + (x - ex) * ratio, ey + (y - ey) * ratio]
end

[low, high] = shell.census["bounds"]
world_ranges = Enum.zip_with(low, high, fn lo, hi -> [lo, hi] end)
local = InscriptionResolution.curved_cages()
local_samples = Enum.flat_map(local, & &1["native"]["centerline"])
225 = length(local_samples)
62 = Enum.count(local_samples, &inside?.(&1, world_ranges))

nil = FurnishingSurface.acquired_road(TheatreStanding.current_turn(cards))
road = cards |> FurnishingSurface.ordinary_proposal() |> FurnishingSurface.road_registration()

transport =
  InscriptionResolution.transport(road["path"], road["developed"], 8, road["projection"])

cages = InscriptionResolution.cages(transport, road["fromFrame"]["basis"])
ids = Enum.map(local, & &1["id"])
^ids = road["addresses"]
^ids = Enum.map(cages, & &1["id"])

# Intersect the prepared Road centerline with World grid planes. Interior
# midpoints resolve a unique comparison cell without assigning a mounting.
grid_spans =
  road["path"]
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.map_reduce(0.0, fn [from, toward], travelled ->
    delta = Vector.sub(toward, from)
    length = Vector.norm(delta)

    crossings =
      for {[coord, step, origin], axis} <-
            [from, delta, low] |> Enum.zip_with(& &1) |> Enum.with_index(),
          abs(step) > 1.0e-12,
          ordinal <- 1..7,
          parameter = (origin + ordinal - coord) / step,
          parameter > 0 and parameter < 1,
          do: %{parameter: parameter, axis: axis, plane: origin + ordinal}

    parameters = [0.0 | Enum.sort(Enum.map(crossings, & &1.parameter))] ++ [1.0]

    spans =
      for [a, b] <- Enum.chunk_every(parameters, 2, 1, :discard), b - a > 1.0e-12 do
        middle = Vector.add(from, Vector.scale(delta, (a + b) / 2))
        indices = Enum.zip_with(middle, low, fn coord, origin -> floor(coord - origin) end)
        %{"id" => id} = CageCensus.resolve(indices)

        %{
          cell: id,
          road_interval: Enum.map([a, b], &((travelled + length * &1) / road["developed"]))
        }
      end

    {%{from: from, toward: toward, spans: spans, crossings: crossings}, travelled + length}
  end)
  |> elem(0)

road_start = hd(road["path"])

[rail_interval] =
  for %{points: [%{a: [x1, y1, z1]}, %{a: [x2, y2, z2]}]} = interval <-
        read.("G06").native_intervals,
      [x, y, z] = road_start,
      x == x1 and x == x2 and z == z1 and z == z2 and y >= y1 and y <= y2,
      do: Map.put(interval, :normalized_contact_parameter, (y - y1) / (y2 - y1))

tested_pairs =
  CageCensus.inventory()
  |> Enum.flat_map(& &1["faces"])
  |> Enum.group_by(& &1["interface"])

1344 = Enum.count(tested_pairs, fn {_, faces} -> length(faces) == 2 end)
384 = Enum.count(tested_pairs, fn {_, faces} -> length(faces) == 1 end)
faces = tested_pairs |> Map.values() |> Enum.concat()
3072 = length(faces)
true = Enum.all?(faces, fn f -> Enum.all?(~w(office seam stitch), &is_nil(f[&1])) end)
four = read.("G04")

directions =
  Enum.map(read.("G23"), fn row ->
    eye = row.lower.origin.a
    endpoint = row.endpoint.a
    surface = List.last(endpoint)
    [front, rear] = shell.perch.aperture

    [front_box, rear_box] =
      Enum.map([front, rear], &box.(Enum.map(&1, fn p -> project.(p, eye, surface) end)))

    pass = intersect.([front_box, rear_box])
    true = Enum.all?(row.lower.finite_incidence, &(&1.inside and &1.parameter > 0))
    true = Enum.all?(row.upper.versus_lower_plane, &(&1.parameter < 0))
    true = Enum.all?(row.literal_vertex.finite_incidence, &(not &1.inside))
    face = box.(Enum.map(row.source_face["corners"], &Enum.take(&1, 2)))
    overlap = intersect.([face, pass])
    true = Enum.any?(overlap, fn [lo, hi] -> lo > hi end)
    false = inside?.(Enum.take(endpoint, 2), face)

    reverse =
      Enum.map([front, rear], fn plane ->
        hit = ProjectioningManifold.incidence(plane, endpoint, Vector.sub(eye, endpoint))
        true = hit.inside and hit.parameter > 0 and hit.parameter < 1
        hit
      end)

    %{
      face: row.id,
      interface: row.source_face["interface"],
      label: row.label,
      eye: eye,
      upper_perch: row.upper.origin.a,
      plane_z: surface,
      face_bounds_xy: face,
      visible_bounds_xy: pass,
      endpoint_A: endpoint,
      endpoint_B: row.endpoint.b,
      lower_delta: row.lower.direction,
      upper_delta: row.upper.direction,
      forward_t: Enum.map(row.lower.finite_incidence, & &1.parameter),
      reverse_t: Enum.map(reverse, & &1.parameter),
      upper_against_lower_depths_t: Enum.map(row.upper.versus_lower_plane, & &1.parameter),
      literal_hits: Enum.map(row.literal_vertex.finite_incidence, & &1.inside),
      actual_face_reachable_from_fixed_lower_eye: false,
      mounted_receiver: row.mounted_receiver
    }
  end)

result = %{
  build: build,
  janusite_source: read.("G01"),
  letter_source: %{
    wrong_chart: %{sample_occurrences: 225, inside_world_eight: 62},
    acquired_road: nil,
    proposed_road:
      Map.take(
        road,
        ~w(identity registration developed chord interval path fromFrame receivingFrame receivingAddress)
      ),
    proposed_letters:
      Enum.map(transport, fn row ->
        samples = row["samples"]

        %{
          id: row["id"],
          interval: row["interval"],
          endpoints:
            Enum.map([hd(samples), List.last(samples)], &Map.take(&1, ~w(point projected)))
        }
      end),
    prepared_centerline_grid_comparison: grid_spans,
    road_start_on_native_rail: rail_interval,
    mounted_join: nil
  },
  interfaces: %{
    faces: length(faces),
    paired: 1344,
    boundary: 384,
    assigned_face_offices: 0,
    assigned_seams: 0,
    assigned_stitches: 0,
    catalogue: shell.census["officeAppointments"]
  },
  four: Map.new(four.faces, fn {id, f} -> {id, Map.take(f, [:shared_area, :overhang_area])} end),
  groundward_and_axle: read.("G18").axle,
  directions: directions
}

IO.puts(Jason.encode!(result))
