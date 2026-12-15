# Run with MIX_ENV=test mix run --no-compile --no-start in either exact executable checkout.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  ConjointZero,
  EmbodiedRegarding,
  SeatEqualization,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

read_json = fn path -> path |> File.read!() |> Jason.decode!() end
{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
commit = String.trim(commit)

true =
  commit in ~w(cd260779fb16940173cfbdb7a62874ecf84a407d 3480968a63073c5edb5446de094645f8283b2868)

zero = [0, 0, 0]
add = &Enum.zip_with(&1, &2, fn a, b -> a + b end)
scale = fn vector, factor -> Enum.map(vector, &(&1 * factor)) end

direction = fn value, face ->
  sub(CardRelationings.point(value, face), CardRelationings.point(zero, face))
end

error = fn actual, expected -> norm(sub(actual, expected)) end

world_path = "docs/architecture/inspectioning/machine-atlas/source-world.json"
rail_path = "docs/architecture/inspectioning/machine-atlas/third/rail-source.json"
[lo, hi] = read_json.(world_path)["eight"]
[x, y, z] = lo
edge = [List.first(hi), y, z]
samples = Enum.slice(read_json.(rail_path)["samples"], 40..168)
[lead | _] = samples
tail = List.last(samples)
rail = [lead["point"], tail["point"]]
delta = sub(tail["point"], lead["point"])
[dx, _, dz] = delta
floor_projection = norm([dx, 0, dz])
spatial = norm(delta)
sampled = samples |> Enum.map(& &1["point"]) |> Enum.chunk_every(2, 1, :discard)
sampled = Enum.sum(Enum.map(sampled, fn [a, b] -> error.(a, b) end))
t = (hd(hi) - hd(lead["point"])) / dx
face_crossing = add.(lead["point"], scale.(delta, t))
true = x < hd(lead["point"]) and t > 0 and t < 1 and hd(tail["point"]) > hd(hi)

true =
  Enum.zip([lo, face_crossing, hi])
  |> Enum.all?(fn {a, b, c} -> a - 1.0e-10 <= b and b <= c + 1.0e-10 end)

true = abs(sampled - (tail["distance"] - lead["distance"])) < 1.0e-10

medium = TraversalingPurchase.medium()
air = SeatEqualization.read(CardMotor.initial())
cushion = ConjointZero.cushion_probe(air["airCourse"], medium)
angle = 15

states =
  for face <- ["A", "B"], into: %{} do
    read = fn degrees -> EmbodiedRegarding.read(degrees, "monitorPlane", nil, face) end
    [opening, swing, opposite, restored] = Enum.map([0, angle, -angle, 0], read)
    true = opening == restored
    origin = opening["sacral"]

    inverse_error = fn point, expected ->
      native = sub(point, origin)
      back = RoomRibbon.rotate(native, opening["axis"], -angle * :math.pi() / 180)
      error.(add.(origin, back), expected)
    end

    hip_inverse =
      Map.new(swing["hips"], fn {side, point} ->
        {side, inverse_error.(point, opening["hips"][side])}
      end)

    eye_inverse = inverse_error.(swing["eye"]["origin"], opening["eye"]["origin"])

    direction_inverse =
      error.(
        RoomRibbon.rotate(swing["eye"]["direction"], opening["axis"], -angle * :math.pi() / 180),
        opening["eye"]["direction"]
      )

    true = Enum.max([eye_inverse, direction_inverse | Map.values(hip_inverse)]) < 1.0e-10

    true =
      Enum.all?(
        [swing, opposite],
        &(&1["light"] == opening["light"] and &1["seat"] == opening["seat"] and
            &1["sacral"] == origin)
      )

    fields =
      ~w(degrees axis seat sacral hips hipSections hipRegistration eye sacralRay light rayParameters residual cross)

    {face,
     %{
       opening: Map.take(opening, fields),
       positive: Map.take(swing, fields),
       adverse: Map.take(opposite, fields),
       exact_zero_return: true,
       inverse_residual: %{hips: hip_inverse, eye: eye_inverse, eye_direction: direction_inverse},
       groundward: CardRelationings.point(medium["groundward"], face),
       footings:
         Map.new(medium["footing"], fn
           {office, %{"contact" => contact, "platform" => platform} = footing} ->
             {office,
              %{
                footing
                | "contact" => CardRelationings.point(contact, face),
                  "platform" => Enum.map(platform, &CardRelationings.point(&1, face))
              }}

           {office, points} when is_list(points) ->
             {office, Enum.map(points, &CardRelationings.point(&1, face))}

           field ->
             field
         end),
       cushion_intersection: CardRelationings.point(cushion.point, face),
       seat_pan: ConjointZero.seat_pan(face)
     }}
  end

charts =
  for face <- ["A", "B"], into: %{} do
    chart = &CardRelationings.point(&1, face)

    witnesses =
      rail ++ [lo, hi, edge, face_crossing, cushion.point, medium["sacral"], medium["seat"]]

    residual =
      Enum.max(
        Enum.map(witnesses, fn point ->
          error.(CardRelationings.native_point(chart.(point), face), point)
        end)
      )

    true = residual < 1.0e-10

    {face,
     %{
       eight_opposite_corners: Enum.map([lo, hi], chart),
       eight_x_edge: Enum.map([lo, edge], chart),
       eight_edge_direction: direction.(sub(edge, lo), face),
       rail_endpoints: Enum.map(rail, chart),
       rail_delta: direction.(delta, face),
       rail_offset_from_edge_start: direction.(sub(lead["point"], lo), face),
       rail_offset_from_edge_end: direction.(sub(tail["point"], edge), face),
       rail_positive_x_face_crossing: chart.(face_crossing),
       inverse_residual: residual
     }}
  end

reciprocal_residuals =
  for name <- [:opening, :positive, :adverse] do
    a = states["A"][name]
    b = states["B"][name]
    points = for field <- ["seat", "sacral"], do: {a[field], b[field]}
    hips = for field <- ["left", "right"], do: {a["hips"][field], b["hips"][field]}

    origins =
      for field <- ["eye", "sacralRay", "light"], do: {a[field]["origin"], b[field]["origin"]}

    vectors = [
      {a["axis"], b["axis"]}
      | for(
          field <- ["eye", "sacralRay", "light"],
          do: {a[field]["direction"], b[field]["direction"]}
        )
    ]

    point_errors =
      Enum.map(points ++ hips ++ origins, fn {left, right} ->
        error.(CardRelationings.point(left, "B"), right)
      end)

    vector_errors =
      Enum.map(vectors, fn {left, right} -> error.(direction.(left, "B"), right) end)

    Enum.max(point_errors ++ vector_errors)
  end

true = Enum.max(reciprocal_residuals) < 1.0e-10

companion = Path.expand("../bill-nineteenth-cr017/tenth-witness.json", __DIR__)
paths = read_json.(companion)["pathsA"]
[wheel, horn] = paths["historical_wheel_cap"]
[bar_start, bar_end] = paths["transverse_bar"]
[x_wheel, y_wheel, z_horn] = horn
[x_start, y_bar, z_bar] = bar_start
[x_end, ^y_bar, ^z_bar] = bar_end
true = x_start < x_wheel and x_wheel < x_end and List.last(wheel) < z_horn and z_horn < z_bar
bar_nearest = [x_wheel, y_bar, z_bar]

steering =
  for face <- ["A", "B"], into: %{} do
    chart = &CardRelationings.point(&1, face)
    point_pairs = [horn, bar_nearest]
    signed = sub(chart.(bar_nearest), chart.(horn))

    {face,
     %{
       wheel_cap: Enum.map([wheel, horn], chart),
       transverse_bar: Enum.map([bar_start, bar_end], chart),
       working_seam: Enum.map(paths["working_seam"], chart),
       table_to_cob: Enum.map(paths["table_to_cob"], chart),
       nearest_finite_pair: Enum.map(point_pairs, chart),
       finite_gap_vector: signed,
       finite_gap: norm(signed),
       extended_axis_gap: abs(y_bar - y_wheel)
     }}
  end

IO.puts(
  Jason.encode!(%{
    executable: commit,
    native_sources: %{
      eight: world_path <> "#/eight",
      rail: rail_path <> "#/samples/40 and #/samples/168",
      body: "TraversalingPurchase.medium/0 and EmbodiedRegarding.read/4",
      cushion: "ConjointZero.cushion_probe/2 and SeatEqualization.read/1",
      pan: "ConjointZero.seat_pan/1"
    },
    charts: charts,
    body: states,
    steering: steering,
    maximum_body_reciprocal_residual: Enum.max(reciprocal_residuals),
    cushion: cushion,
    seat_air: air,
    rail: %{
      start_id: lead["id"],
      end_id: tail["id"],
      sample_count: length(samples),
      spatial_chord: spatial,
      xz_chord: floor_projection,
      developed: sampled,
      scalar_difference: 8 - spatial,
      eight_xz_diagonal: norm([8, 0, 8]),
      developed_difference: sampled - norm([8, 0, 8]),
      x_overrun: hd(tail["point"]) - hd(hi),
      finite_chord_exit_parameter: t
    }
  })
)