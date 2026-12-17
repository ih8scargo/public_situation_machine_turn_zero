# Run with MIX_ENV=test mix run --no-start witness.exs MATRIX.json.
alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  NinthPerch,
  ProjectioningManifold,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[path] = System.argv()
matrix = path |> File.read!() |> Jason.decode!()
[turn5, turn6] = Enum.take(matrix["rows"], -2)
[opening, retained] = matrix["fifth_receipts"] |> Enum.take(-2) |> Enum.map(& &1["binding"])
purchase = opening["purchase"]
true = purchase == retained["purchase"]
true = opening["phase"] == "confirmed" and retained["phase"] == "retained"
true = opening["fromHead"] == Map.put(Enum.at(matrix["rows"], 3)["authored"], "turn", 4)
true = retained["fromHead"] == Map.put(turn5["authored"], "turn", 5)
true = turn5["tail"] == turn6["tail"]
true = turn6["pin"] == turn6["tail"]["point"]
true = matrix["onward_road_terminal"]["point"] == turn6["pin"]
true = matrix["onward_road_terminal"]["direction"] != turn6["tail"]["direction"]
nil = purchase["fifthPoint"]
true = Enum.all?(matrix["refused"], fn {_control, refused} -> refused end)
true = Enum.all?(matrix["oag"], &(&1["readOnly"] and is_nil(&1["materialDebit"])))
true = Enum.all?(matrix["re_references"], &(&1["fifth"]["opening"] == 1))
true = matrix["prospect"]["withdrawn"]

["confirmed", "retained", "retained", "retained", "confirmed", "retained"] =
  Enum.map(matrix["fifth_receipts"], &get_in(&1, ~w(binding phase)))

[nil, nil, 11, nil, nil, nil] =
  Enum.map(matrix["fifth_receipts"], &get_in(&1, ~w(binding stitching needleFrom)))

table = ClaspedSections.table("A")
zero = TraversalingPurchase.medium()["zero"]
guide = ProjectioningManifold.reliable()["guide"]["axis"]
[from, toward] = TheatreStanding.five_reference()
extent = norm(sub(toward, from))
angle = :math.pi() / 4
geometry = FurnishingSurface.geometry(0)
elected_geometry = FurnishingSurface.geometry(1)
true = geometry.fifth == elected_geometry.fifth and geometry.camera == elected_geometry.camera
true = geometry.pivot_upper != elected_geometry.pivot_upper
true = geometry.camera == matrix["camera"]
true = geometry.aperture == table.center
true = geometry.fifth == turn6["fifth"]["a"]

near = fn actual, expected -> norm(sub(actual, expected)) < 1.0e-9 end
perch = NinthPerch.read()
[pocket_key, address] = purchase["receiver"]
pocket = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == pocket_key))
elected = matrix["prospect"]["optical"]["pivot"]
plane = matrix["prospect"]["plane"]
native_pocket = CardThreshold.pocket_reference(pocket, address, "A")
true = native_pocket == plane["pocket"]
true = near.(native_pocket["point"], native_pocket["recoveredPoint"])

from_here =
  CardThreshold.resolve(
    native_pocket["inHereBasis"],
    native_pocket["hereToPocketOrigin"],
    native_pocket["hereToPocketAxes"]
  )

true = near.(from_here, native_pocket["nativeOrdinates"])
[prior_a, prior_b, _, prior_d] = Enum.at(matrix["rows"], 3)["ordered_receiver"]["a"]
prior_xt = unit(sub(prior_b, prior_a))
prior_yt = unit(sub(prior_d, prior_a))
prior_basis = [prior_xt, prior_yt, cross(prior_xt, prior_yt)]

for {local, native} <- Enum.zip(plane["basisFromPreceding"], plane["basis"]) do
  true = near.(CardThreshold.resolve(local, [0, 0, 0], prior_basis), native)
end

charts =
  for chart <- ["A", "B"], into: %{} do
    point = &CardRelationings.point(&1, chart)
    vector = &sub(point.(&1), point.([0, 0, 0]))
    t = point.(table.center)
    z = point.(zero)
    g = vector.(guide)
    # Derive the hand from the filed chart's three axes.
    [x, y, z_axis] = Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], vector)
    hand = dot(cross(x, y), z_axis)
    true = abs(abs(hand) - 1) < 1.0e-9
    outward = unit(sub(t, z))
    projected = RoomRibbon.rotate(outward, g, hand * angle)
    fifth = add(t, scale(projected, extent))
    expected = turn6["fifth"][String.downcase(chart)]
    true = near.(fifth, expected)
    recovered_table = sub(expected, scale(projected, extent))

    recovered_outward =
      RoomRibbon.rotate(scale(sub(expected, t), 1 / extent), g, -hand * angle)

    true = near.(recovered_table, t) and near.(recovered_outward, outward)
    true = near.(CardRelationings.native_point(recovered_table, chart), table.center)
    # Reversing the angle in the forward producer must miss the filed point.
    false = near.(add(t, scale(RoomRibbon.rotate(outward, g, -hand * angle), extent)), fifth)

    [a, b, c, d] = corners = Enum.map(purchase["four"], point)
    center = scale(add(a, c), 0.5)
    gap = norm(sub(fifth, center))
    true = abs(gap - 3.811386822211374) < 1.0e-9
    normal = unit(cross(sub(b, a), sub(d, a)))
    basis = [unit(sub(b, a)), unit(sub(d, a)), normal]
    [u, v, depth] = local_fifth = CardThreshold.chart(fifth, center, basis)
    true = near.(CardThreshold.resolve(local_fifth, center, basis), fifth)
    false = near.(CardThreshold.resolve([u, v, 0], center, basis), fifth)
    eye = point.(perch.groundward.eye)
    ray = sub(center, eye)
    centered = ProjectioningManifold.incidence(corners, eye, ray)
    true = centered.inside
    residual = norm(cross(normal, unit(ray)))
    true = residual > 1.0e-9

    before_pivot = EmbodiedRegarding.receiving(pocket, address, 0, chart)
    after_pivot = EmbodiedRegarding.receiving(pocket, address, elected, chart)
    true = before_pivot["invariantCamera"] == after_pivot["invariantCamera"]
    true = before_pivot["target"] == after_pivot["target"]
    true = before_pivot["eye"]["origin"] != after_pivot["eye"]["origin"]

    [xt, yt] = Enum.map([purchase["xtTowardYt"], purchase["ytTowardYt"]], &Enum.map(&1, point))
    [departure, xt_end] = xt
    [terminal, yt_end] = yt
    true = near.(sub(xt_end, departure), sub(yt_end, terminal))
    false = near.(departure, terminal)

    # Apply only existing incidence readers. These are diagnostic rays on the
    # opening/Perch registers, with no represented SECOND YT mounted boundary.
    segments =
      for {name, origin, direction} <- [
            {:structural, recovered_table, projected},
            {:native_xt, departure, sub(xt_end, departure)},
            {:native_yt, terminal, sub(yt_end, terminal)}
          ],
          into: %{} do
        {name,
         %{
           opening: ProjectioningManifold.incidence(corners, origin, direction),
           ninth_readable:
             ProjectioningManifold.incidence(
               Enum.map(perch.readable.corners, point),
               origin,
               direction
             ),
           ninth_openings:
             Enum.map(perch.aperture, fn boundary ->
               ProjectioningManifold.incidence(Enum.map(boundary, point), origin, direction)
             end)
         }}
      end

    true = segments.structural.opening.inside and segments.structural.opening.parameter < 0
    true = Enum.all?(segments.structural.ninth_openings, &(&1.parameter > 0 and not &1.inside))
    [nil, nil] = segments.native_xt.ninth_openings
    [nil, nil] = segments.native_yt.ninth_openings
    nil = segments.native_xt.opening
    nil = segments.native_yt.opening

    {chart,
     %{
       table: recovered_table,
       table_cob: point.(table.cob),
       zero: z,
       guide: g,
       chart_hand: hand,
       projection: projected,
       outward: recovered_outward,
       fifth: fifth,
       center: center,
       gap: gap,
       fixed_camera: point.(geometry.camera),
       eye: eye,
       mount_origin: point.(perch.origin),
       opening_normal: normal,
       signed_fifth_depth: depth,
       eye_normal_cosine: dot(normal, unit(ray)),
       eye_normal_residual: residual,
       eye_angle: :math.atan2(residual, abs(dot(normal, unit(ray)))) * 180 / :math.pi(),
       centered: centered,
       optical_election:
         Enum.map([before_pivot, after_pivot], fn optical ->
           Map.take(
             optical,
             ~w(pivot invariantCamera target bearing directedReceiving eye projection)
           )
         end),
       collar_lines: [xt, yt],
       two_to_three: Enum.map(purchase["twoTowardThree"], point),
       segments: segments
     }}
  end

true = abs(charts["A"].eye_normal_residual - charts["B"].eye_normal_residual) < 1.0e-9

IO.puts(
  Jason.encode!(%{
    charts: charts,
    extent: extent,
    angle_degrees: 45,
    historical_five_path: [from, toward],
    pocket_signed_ordinates: from_here,
    basis_from_preceding: plane["basisFromPreceding"],
    fixed_zero_one: Computatorium.native_world()["fixed"]["zero_one"],
    table_support:
      Map.take(table, [
        :top,
        :underside,
        :radius,
        :bore,
        :contact,
        :rim_margin,
        :bore_exclusion,
        :cob_up
      ]),
    opening: purchase["opening"],
    opening_occasion: purchase["establishedAt"],
    receiver: purchase["receiver"],
    retained_pinning: retained["pinning"],
    actual_material_fifth: purchase["fifthPoint"],
    ordered_receiver_offsets: Enum.map(purchase["four"], &sub(&1, charts["A"].center))
  })
)
