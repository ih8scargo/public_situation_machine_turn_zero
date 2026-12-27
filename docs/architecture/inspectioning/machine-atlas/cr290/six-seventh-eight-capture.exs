# From the exact ordinary worktree: MIX_ENV=test mix run --no-start this_file output.json
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestPipeFaces,
  AtRestStationRegistration,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  ProjectioningManifold
}

alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, CoBuildingGeometry, MaterialRibbon}

[output] = System.argv()
model = CoBuilding.model(CoBuilding.new())
part = &CoBuilding.selected(model, &1)
pipe = part.("cb:yt-pipe")
arc = part.("cb:tail-return")
mesh = pipe.source_geometry
rings = Map.new(~w(A B), &{&1, AtRestStationRegistration.ring(&1)})
[hinge | _] = Enum.slice(pipe.points, 24..28)
pockets = CardThreshold.gallery_rotation("ROOMING/01").pockets
world = Computatorium.native_world()
civic = CivicInstrument.source()["registration"]
[opening] = CardThreshold.source()["paths"]["c-cage"]

piece = fn first, count ->
  cells = Enum.slice(mesh.cells, first * 8, count * 8)
  %{cells: cells, vertices: Enum.flat_map(cells, & &1.vertices), faces: []}
end

moving = piece.(24, 4)
six = piece.(20, 4)
eight = piece.(28, 4)
nearby = for id <- ~w(cb:seat cb:seat-back cb:square-axle cb:monitor cb:glass cb:table cb:xt-pipe),
             stock = part.(id),
             not is_nil(stock),
             do: {id, stock.source_geometry}

rotate = fn [x, y, z], degrees ->
  [hx, hy, hz] = hinge
  [c, s] =
    case degrees do
      0 -> [1, 0]
      90 -> [0, 1]
      _ ->
        radians = degrees * :math.pi() / 180
        [:math.cos(radians), :math.sin(radians)]
    end

  [hx + (x - hx), hy + c * (y - hy) + s * (z - hz), hz - s * (y - hy) + c * (z - hz)]
end

contacts =
  for degrees <- 0..90 do
    pose = CoBuildingGeometry.transform(moving, &rotate.(&1, degrees))

    %{
      degrees: degrees,
      six: CoBuildingGeometry.collision?(pose, six),
      eight: CoBuildingGeometry.collision?(pose, eight),
      other: for({id, stock} <- nearby, CoBuildingGeometry.collision?(pose, stock), do: id)
    }
  end

motor = Jason.decode!(File.read!("docs/architecture/inspectioning/one-working-machine/motor-witness.json"))
course = get_in(motor, ["composition", "tube", "course"])
motor_rows = for row <- Enum.slice(course, 9..12), do: Map.take(row, ~w(id point axis normal width up vertices))

result = %{
  executable: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  rings: Map.new(rings, fn {id, ring} ->
    {id, Map.take(ring, [:namespace, :revision, :interval_degrees, :regions, :stations, :physical_join])}
  end),
  drafted_faces: for(station <- [24, 28], sector <- 0..7, do:
    Map.take(AtRestPipeFaces.occurrence("cb:yt-pipe/cell/#{station}/#{sector}/face/0"),
             [:id, :corners, :boundary])),
  pipe: %{
    outerRadius: pipe.outer_radius,
    innerRadius: pipe.inner_radius,
    sections: Enum.slice(mesh.sections, 20..32),
    contacts: contacts,
    checkedStock: Enum.map(nearby, &elem(&1, 0))
  },
  fixed: %{
    sixPost: world["fixed"]["post"],
    returnArc: %{id: arc.course_id, points: arc.points, historical: arc.historical_v7_points},
    seat: civic["seat"],
    eye: civic["eye"],
    here: ProjectioningManifold.reliable()["here"]["center"],
    tableCamera: hd(pockets).table_camera["A"].aimed.render.origin
  },
  motor: motor_rows,
  opening: Enum.take(opening, 4),
  nativeHead: Enum.take(opening, 4) |> Enum.reduce([0, 0, 0], &MaterialRibbon.add/2) |> MaterialRibbon.scale(0.25),
  chart: CardRelationings.source()["chart"],
  stockEyeBar: %{
    eye: civic["eye"],
    monitor: civic["monitor"],
    width: hd(civic["monitor"]["stock"])
  }
}

File.write!(output, Jason.encode!(result))
