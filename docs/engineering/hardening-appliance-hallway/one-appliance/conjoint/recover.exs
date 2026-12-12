alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  ProjectioningManifold
}

alias PublicSituationMachineTurnZero.Workshop.{HereWedging, LayeringZero, SnailBody}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

quad =
  System.argv()
  |> hd()
  |> File.read!()
  |> Jason.decode!()
  |> Map.fetch!("things")
  |> Enum.find(&(&1["id"] == "quadrangling"))

bounds = fn points ->
  ranges = Enum.zip_with(points, &Enum.min_max/1)
  [Enum.map(ranges, &elem(&1, 0)), Enum.map(ranges, &elem(&1, 1))]
end

inside? = fn p, [low, high] ->
  Enum.zip_with([p, low, high], fn [x, a, b] -> x >= a and x <= b end) |> Enum.all?()
end

world = Computatorium.native_world()
quad_bounds = bounds.(Enum.concat(quad["faces"]))
axis = fn values, index -> Enum.map(values, &Enum.at(&1, index)) end
top = 6
[2, 6] = axis.(quad_bounds, 1)

cells = CageCensus.inventory()
four = Enum.filter(cells, &inside?.(&1["center"], quad_bounds))
64 = length(four)

face_ids = Map.new(Enum.flat_map(cells, & &1["faces"]), &{&1["id"], &1})

top_interfaces =
  for cell <- four,
      f <- cell["faces"],
      f["basis"] |> List.last() == [0, 1, 0],
      Enum.at(f["origin"], 1) == top do
    back = Map.fetch!(face_ids, f["opposite"])
    true = back["opposite"] == f["id"] and back["interface"] == f["interface"]
    true = Enum.sort(back["corners"]) == Enum.sort(f["corners"])
    true = List.last(back["basis"]) == [0, -1, 0]
    %{interface: f["interface"], toward: f["id"], from_other_side: back["id"]}
  end

16 = length(top_interfaces)

arc = SnailBody.reference_arc()
145 = length(arc.samples)
tilted = HereWedging.model()
here = tilted.snail
false = here.fits_six_height
nil = tilted.seam.occupied_join
layer = LayeringZero.model()
coil = Enum.find(layer.pieces, &(&1.id == "snail:coil")) |> Map.fetch!(:paths) |> hd()
145 = length(coil)

measure = fn points ->
  %{
    bounds_A: bounds.(points),
    sequential_sample_segments: length(points) - 1,
    count_in_exact_SIX: Enum.count(points, &inside?.(&1, world["six"])),
    count_in_exact_EIGHT: Enum.count(points, &inside?.(&1, world["eight"])),
    max_A_B_A_residual:
      points
      |> Enum.map(fn p ->
        b = CardRelationings.point(p, "B")
        V.norm(V.sub(CardRelationings.native_point(b, "B"), p))
      end)
      |> Enum.max()
  }
end

quarter =
  CardThreshold.source()["paths"]["c-seam-quarter"] |> hd() |> Enum.take(2) |> Enum.reverse()

[origin, endpoint] = quarter
[opening | _] = CivicInstrument.source()["cross"]["paths"]
[cage_opening | _] = CardThreshold.source()["paths"]["c-cage"]
d = V.sub(endpoint, origin)
cross = ProjectioningManifold.incidence(Enum.take(opening, 4), origin, d)
cage = ProjectioningManifold.incidence(Enum.take(cage_opening, 4), origin, d)
true = cross.inside and cross.parameter == 1
true = not cage.inside and cage.parameter < 0

arc_local_frames =
  for t <- [0, 2 / 3, 5 / 6, 1] do
    f = SnailBody.arc_frame(t)
    true = abs(V.dot(f.tangent, f.binormal)) < 1.0e-12
    %{t: t, native: f}
  end

result = %{
  world: Map.take(world, ~w(six eight)),
  quadrangling: %{
    canonical_id: quad["id"],
    basis_A: quad["frame"],
    bounds_A: quad_bounds,
    high_face_signed_pairings: top_interfaces,
    native_cells: length(four)
  },
  local_arc: %{
    length: arc.length,
    source: arc.version,
    frames: arc_local_frames,
    reference_sample_count: length(arc.samples),
    six_purchase_addresses: Enum.map(arc.purchases, & &1.address)
  },
  historical_layering_zero:
    Map.merge(measure.(coil), %{
      sample96: Enum.at(coil, 96),
      from: hd(coil),
      toward: List.last(coil)
    }),
  here_wedging_comparison:
    Map.merge(measure.(here.points), %{
      sixth_purchase: here.sixth_purchase,
      scale: here.scale,
      section_count: 25,
      sampled_carrier_bounds_A: bounds.(Enum.concat(here.faces)),
      sampled_quad_faces_including_repeated_sections: length(here.faces),
      triangle: tilted.wedge.points,
      prior_acquisition: tilted.return_trial.previous_acquisition
    }),
  signed_quarter: %{source_segment_A: quarter, crossing: cross, cage_mouth: cage},
  mounted_join: nil
}

IO.puts(Jason.encode!(result))
