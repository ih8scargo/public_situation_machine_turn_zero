defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeamRegarding do
  @moduledoc "Finite stock and PRETEND Folder comparisons in the existing conjoint Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, CardThreshold}
  alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, MaterialRibbon}

  import MaterialRibbon, only: [add: 2, norm: 1, scale: 2, sub: 2]

  @authority "965ea23c8471204e9d227e8a707cfc08084e40bd"
  @stock (
           model = CoBuilding.model(CoBuilding.new())

           Map.new(~w(monitor glass table), fn id ->
             part = CoBuilding.selected(model, "cb:" <> id)
             axes = Enum.zip_with(part.source_geometry.vertices, &{Enum.min(&1), Enum.max(&1)})
             {id, %{source: part.source_id, bounds: axes}}
           end)
         )
  @ribbon_thickness MaterialRibbon.new().thickness

  def read(%{chart: chart, motor_course: motor, groundward: groundward} = reading) do
    point = &CardRelationings.point(&1, chart)
    [tip, zero, body, transmission, ground, filing, succession] = motor.interfaces
    [ground_face, _, monitor_face, _] = tip.reference.faces
    center = midpoint(@stock["monitor"].bounds)
    folder = folder_square(groundward, ground_face, ground.reference)
    stock = Map.new(@stock, fn {id, part} -> {id, signed_stock(part, point)} end)

    cubes =
      for half <- [0.02, 0.04] do
        cube(center, monitor_face, chart, half)
      end

    upper = Map.take(reading.computing, [:real_pretend, :pretend_pretend])

    ring = %{
      antecedent: "CR-123 Gallery decoder ring, retained separate from the Weddinging Ring",
      separate_table_annulus: stock["table"],
      registered_center: nil,
      opening: nil,
      matched_section: nil,
      clearance: nil
    }

    data = [
      {"Whole Diorama",
       %{
         computers: upper,
         eye: zero.reference.upper,
         monitor: stock["monitor"],
         table: stock["table"],
         folder: folder,
         foot: ground.reference.foot
       }},
      {"Seat TOWARD Groundward",
       %{zero: zero.reference, optics: reading.optical_origins, foot: ground.reference.foot}},
      {"Grounding Folder PRETEND Square",
       %{grounded_here: Map.take(ground_face, [:id, :origin, :basis, :boundary]), square: folder}},
      {"Two Computer Standings",
       %{computers: upper, source_square: ground_face.id, physical_support: nil}},
      {"Monitor frontal",
       %{
         monitor: stock["monitor"],
         glass: stock["glass"],
         projected_here: Map.take(monitor_face, [:id, :origin, :basis, :boundary])
       }},
      {"Finite SEAM edge section",
       %{
         monitor: stock["monitor"],
         glass: stock["glass"],
         table: stock["table"],
         depth_controls: Enum.map(cubes, &Map.take(&1, [:edge, :depth]))
       }},
      {"Cube and sensitivity comparison", %{cubes: cubes, dimensional_election: nil}},
      {"Four lateral faces and two ends",
       %{faces: Enum.map(cubes, &Map.take(&1, [:edge, :faces, :basis])), operative_receiver: nil}},
      {"Weddinging Ring", ring},
      {"Ribbon Passaging Way",
       %{
         source: "MaterialRibbon.new/0 · finite stock reference",
         thickness: @ribbon_thickness,
         depth_controls: Enum.map(cubes, & &1.depth),
         earliest_collision: nil,
         mounted_passage: nil
       }},
      {"Appointed tip and U13", tip.reference},
      {"Reciprocal Return to the source Square",
       %{
         folder: folder,
         source_frame: Map.take(ground_face, [:origin, :basis]),
         reverse_controls: Enum.map(cubes, &Map.take(&1, [:edge, :inverse_residual]))
       }},
      {"Table and lower apparatus",
       %{table: stock["table"], ground: ground.reference, xt: transmission.reference.xt}},
      {"Sacral PITTONING", %{body: body.reference, transmission: transmission.reference}},
      {"Whole Motor ledger",
       %{
         interfaces: Enum.map(motor.interfaces, &Map.drop(&1, [:reference])),
         provenance: filing.reference,
         continuity: succession.reference
       }},
      {"Ordinary Regarding and Return",
       %{
         entering_turn: succession.reference.entering_turn,
         authored_receiver: nil,
         read_only: true
       }}
    ]

    %{
      authority: @authority,
      chart: chart,
      units: "EX-TENT",
      regard_from: zero.reference.upper,
      mounted: nil,
      plates:
        Enum.with_index(data, 1)
        |> Enum.map(fn {{title, evidence}, id} -> %{id: id, title: title, evidence: evidence} end)
    }
  end

  defp folder_square(%{folder: %{"id" => _} = folder} = grounding, face, ground) do
    # Compare the square inscribed in the diameter of the filed 1.5-radius Landinging.
    # The native World ZERO–foot separation furnishes the offset, independently of its scale.
    extent = 2 * 1.5 / :math.sqrt(2)
    half = extent / 2
    offset = sub(ground.world_zero, ground.foot)
    reverse = scale(offset, -1)
    origin = add(face.origin, offset)

    %{
      source: "GroundwardUpstanding.plate/2#/circle · source-world.json#/fixed/zero_one",
      descriptor: Map.take(folder, ~w(id label)),
      authorized_acquired_file: grounding[:acquired_file],
      actual_descriptor_point: nil,
      origin: origin,
      basis: face.basis,
      corners:
        Enum.map(
          [[-half, -half, 0], [half, -half, 0], [half, half, 0], [-half, half, 0]],
          &CardThreshold.resolve(&1, origin, face.basis)
        ),
      edge: extent,
      forward: offset,
      reverse: reverse,
      inverse_residual: norm(sub(add(origin, reverse), face.origin)),
      standing: "PRETEND comparison",
      actual_support: nil
    }
  end

  defp folder_square(_, _, _), do: nil

  defp cube(native_center, monitor, chart, half) do
    local =
      for z <- [-half, half],
          {x, y} <- [{-half, -half}, {half, -half}, {half, half}, {-half, half}],
          do: [x, y, z]

    center = CardRelationings.point(native_center, chart)

    native_basis =
      Enum.map(
        monitor.basis,
        &sub(CardRelationings.native_point(add(center, &1), chart), native_center)
      )

    vertices = Enum.map(local, &CardThreshold.resolve(&1, center, monitor.basis))
    normals = [[0, 0, -1], [0, 0, 1], [0, -1, 0], [1, 0, 0], [0, 1, 0], [-1, 0, 0]]
    indices = [[0, 3, 2, 1], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]

    faces =
      Enum.zip_with(normals, indices, fn normal, order ->
        %{
          normal: CardThreshold.resolve(normal, [0, 0, 0], monitor.basis),
          order: Enum.map(order, &(&1 + 1))
        }
      end)

    edges = indices |> Enum.flat_map(fn order -> Enum.zip(order, tl(order) ++ [hd(order)]) end)

    edge_count =
      edges |> Enum.map(fn {a, b} -> {min(a, b), max(a, b)} end) |> Enum.uniq() |> length()

    residual =
      Enum.zip_with(vertices, local, fn signed, expected ->
        native = CardRelationings.native_point(signed, chart)
        recovered = CardThreshold.chart(native, native_center, native_basis)
        norm(sub(recovered, expected))
      end)
      |> Enum.max()

    %{
      center: center,
      basis: monitor.basis,
      vertices: vertices,
      faces: faces,
      edges: edge_count,
      edge: 2 * half,
      signed_offsets: [-half, half],
      area: 4 * half * half,
      volume: 8 * half * half * half,
      inverse_residual: residual,
      depth: depth_comparison(Enum.at(native_center, 2), half)
    }
  end

  @doc "Read the filed full .04 PRETEND Monitor section against the existing Glass and opaque stock."
  def prepared_monitor_entry do
    center = midpoint(@stock["monitor"].bounds)
    {near, far} = Enum.at(@stock["monitor"].bounds, 2)
    z = Enum.at(center, 2)
    half = 0.02

    z
    |> depth_comparison(half)
    |> Map.merge(%{
      extent: 2 * half,
      monitor: @stock["monitor"].source,
      opaque_overlap: max(0.0, min(far, z + half) - max(near, z - half)),
      fitted_entry: nil
    })
  end

  defp depth_comparison(center_z, half) do
    {glass_low, glass_high} = Enum.at(@stock["glass"].bounds, 2)
    low = center_z - half
    high = center_z + half

    %{
      cube: [-half, half],
      glass: [glass_low - center_z, glass_high - center_z],
      signed_gap: low - glass_high,
      axial_overlap: max(0, min(high, glass_high) - max(low, glass_low)),
      mounted_clearance: nil
    }
  end

  defp signed_stock(%{source: source, bounds: [{x0, x1}, {y0, y1}, {z0, z1}]} = stock, point) do
    %{
      source: source,
      center: point.(midpoint(stock.bounds)),
      dimensions: [x1 - x0, y1 - y0, z1 - z0],
      corners: for(x <- [x0, x1], y <- [y0, y1], z <- [z0, z1], do: point.([x, y, z]))
    }
  end

  defp midpoint(bounds), do: Enum.map(bounds, fn {low, high} -> (low + high) / 2 end)
end
