alias PublicSituationMachineTurnZero.Floatationing.Diorama

[output] = System.argv()
File.mkdir_p!(output)
world = Diorama.build()
File.write!(Path.join(output, "Round ONE World.json"), [Jason.encode_to_iodata!(world), "\n"])

csv = fn rows ->
  Enum.map(rows, fn row -> [Enum.intersperse(row, ","), "\n"] end)
end

rail =
  for sample <- world.rail.samples do
    [
      sample["id"],
      sample["distance"]
      | sample["point"] ++ sample["tangent"] ++ sample["up"]
    ]
    |> Enum.map(&to_string/1)
  end

File.write!(
  Path.join(output, "RAIL LINE station ledger.csv"),
  csv.([~w(address developed_extent X Y Z tangent_X tangent_Y tangent_Z up_X up_Y up_Z) | rail])
)

facets =
  for facet <- world.facets do
    [facet.id | facet.stations ++ facet.sectors ++ facet.frame.origin ++ facet.frame.normal]
    |> Enum.map(&to_string/1)
  end

File.write!(
  Path.join(output, "EIGHTH facet ledger.csv"),
  csv.([
    ~w(address station_first station_last sector_first sector_last X Y Z normal_X normal_Y normal_Z)
    | facets
  ])
)

alias PublicSituationMachineTurnZero.Floatationing.Commissioning90544

comparison = Commissioning90544.witness()
File.write!(Path.join(output, "90544 Engineering comparisons.json"), Commissioning90544.encoded())

cut_rows =
  for {office, cuts} <- [
        {"inherited", comparison["section"]["finite_sections"]},
        {"candidate wall", comparison["outer_stock_section"]}
      ],
      cut <- cuts,
      {point, i} <- Enum.with_index(cut["ordered_section"], 1) do
    [office, cut["face"], i | point] |> Enum.map(&to_string/1)
  end

File.write!(
  Path.join(output, "90544 TD section ledger.csv"),
  csv.([~w(office address ordered_endpoint X Y Z) | cut_rows])
)

tf_rows =
  for beam <- comparison["lighting"]["beams"],
      ray <- beam["rays"],
      [entry, cell, exit, _] <- ray["cells"] do
    [
      beam["id"],
      Enum.join(ray["order"], ":"),
      ray["receives"],
      get_in(ray, ["first_opaque", "id"]),
      get_in(ray, ["Glass", "id"]),
      cell,
      entry,
      exit
    ]
    |> Enum.map(&to_string/1)
  end

File.write!(
  Path.join(output, "90544 TF ordered crossings.csv"),
  csv.([
    ~w(beam ray receives opaque_stop transparent_crossing cell entry_fraction exit_fraction)
    | tf_rows
  ])
)

nav_rows =
  for route <- comparison["NAV"],
      {node, pose} <- Enum.zip(route["nodes"], route["regarding_poses"]) do
    [
      route["id"],
      node["source"],
      node["address"],
      get_in(pose, ["first_opaque", "id"]) || "clear",
      pose["material_pose_digest"]
      | pose["eye"] ++ node["point"]
    ]
    |> Enum.map(&to_string/1)
  end

File.write!(
  Path.join(output, "90544 NAV station ledger.csv"),
  csv.([
    ~w(course source cell first_opaque frozen_pose eye_X eye_Y eye_Z target_X target_Y target_Z)
    | nav_rows
  ])
)
