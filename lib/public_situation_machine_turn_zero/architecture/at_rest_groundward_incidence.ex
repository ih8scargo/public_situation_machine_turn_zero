defmodule PublicSituationMachineTurnZero.Architecture.AtRestGroundwardIncidence do
  @moduledoc "Read-only Groundward-first corner, surveyed ROOMING and E comparison on an accepted Harbor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestQuadrangling,
    CardRelationings,
    CardThreshold,
    ConjointZero,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(%{chart: chart, grounded: ground, surface: far} = clip, crossing, params) do
    doors = ResponsiveApproach.doors(%{locality: nil})
    rooming = Map.get(params, "rooming", hd(doors)["id"])
    place = Map.get(params, "place", "desk")
    mode = Map.get(params, "e_view", "spatial")

    with index when is_integer(index) and index in 0..15 <- Map.get(params, "corner", 0),
         true <- place in ~w(desk compact) and mode in ~w(spatial face-on),
         %{registration: %{"corners" => near_native}, source: source} <- crossing,
         %{} = room <- ResponsiveApproach.rooming(rooming),
         %{} = manifold <-
           ProjectioningManifold.crossing_regard(crossing, chart) do
      sign = &CardRelationings.point(&1, chart)
      native = &CardRelationings.native_point(&1, chart)
      inverse = fn point -> norm(sub(point, sign.(native.(point)))) end
      near = Enum.map(near_native, sign)
      stock = VolumetricStanding.registration()
      axial = stock["axial"]

      monitor =
        surface(
          "ProjectioningManifold.reliable/0#/monitor",
          Enum.map(ProjectioningManifold.reliable()["monitor"]["corners"], sign),
          inverse
        )

      %{target: ninth, choices: routes} = AtRestQuadrangling.regarding(manifold, ground.center)

      choices =
        Enum.map(routes, fn row ->
          Map.merge(row, %{
            near: incidence(ground.center, row.point, near),
            far: incidence(ground.center, row.point, far.corners)
          })
        end)

      %{
        registration: clip.registration,
        chart: chart,
        near: surface(source, near, inverse),
        far: surface(far.source, far.corners, inverse),
        selected: Enum.at(choices, index),
        choices: choices,
        ninth: ninth,
        quadrangling: AtRestQuadrangling.comparison(chart),
        bendingable_references: AtRestBendingableOne.references(chart),
        diagonals: manifold.diagonals,
        resolution: ConjointZero.signed_resolution(),
        six_base: sign.(stock["landinging"]["base"]),
        monitor: monitor,
        axle: %{
          source: axial["source"],
          stock: Enum.map(axial["stock"], sign),
          ray:
            Enum.map(axial["ray"], fn point ->
              point |> CardRelationings.native_point("B") |> sign.()
            end),
          bore: axial["referenceRayThroughBore"],
          reverse_bore: axial["reverseControl"],
          exterior_bore: axial["exteriorControl"],
          inverse: axial["inverseResidual"],
          mount: axial["commonMount"]
        },
        unit_diagonal: :math.sqrt(2),
        ground_diagonal: norm(sub(Enum.at(ground.corners, 2), hd(ground.corners))),
        sq_binding:
          Map.merge(manifold.common_square_binding, %{
            current_registration: clip.registration,
            finite_near: surface(source, near, inverse),
            finite_far: surface(far.source, far.corners, inverse)
          }),
        place: place,
        physical_place: nil,
        resource: "External editing requires a separately available, authorized source.",
        survey: Enum.map(doors, &Map.take(&1, ~w(id bearing))),
        gallery: gallery(room, sign, inverse),
        e: e_comparison(chart, params["e_source"], mode)
      }
    else
      _ -> nil
    end
  end

  defp surface(source, corners, inverse) do
    [a, b, _, d] = corners
    u = unit(sub(b, a))
    v = unit(sub(d, a))

    %{
      source: source,
      center: scale(Enum.reduce(corners, &add/2), 0.25),
      corners: corners,
      basis: [u, v, unit(cross(u, v))],
      inverse: Enum.max(Enum.map(corners, inverse))
    }
  end

  defp incidence(from, toward, corners) do
    case ProjectioningManifold.incidence(corners, from, sub(toward, from)) do
      nil ->
        %{status: "parallel"}

      %{parameter: t, inside: interior} = cut ->
        status =
          cond do
            t <= 0 -> "behind or at Groundward origin"
            t > 1 + 1.0e-9 -> "beyond selected corner"
            not interior -> "outside finite face or on its boundary"
            true -> "finite prospective cut"
          end

        Map.put(cut, :status, status)
    end
  end

  defp gallery(room, sign, inverse) do
    floor = Enum.map(room["floor"], sign)
    table_path = Enum.map(room["tablePath"], sign)
    table = sign.(room["table"])
    pockets = CardThreshold.gallery_rotation(room["id"]).pockets

    %{
      id: room["id"],
      bearing: sub(sign.(room["bearing"]), sign.([0, 0, 0])),
      threshold: sign.(room["threshold"]),
      threshold_source: room["thresholdSource"],
      floor: floor,
      floor_source: room["floorSource"],
      table: table,
      table_path: table_path,
      table_source: room["tableSource"],
      inverse: Enum.max(Enum.map([table | floor ++ table_path], inverse)),
      pocketing: Enum.map(pockets, &Map.take(&1, [:address, :inside_opening, :inverse_residual])),
      mounted: nil
    }
  end

  @doc "The bounded straight Post and perpendicular Bars used for E comparisons."
  def e_outline(half) do
    span = half * 0.7
    middle = span * 0.65

    [
      [[-span, -span], [-span, span]],
      [[-span, span], [span, span]],
      [[-span, 0], [middle, 0]],
      [[-span, -span], [span, -span]]
    ]
  end

  defp e_comparison(chart, selected, mode) do
    filed = Enum.filter(InscriptionResolution.letters(), &(&1["letter"] == "E"))
    selected = selected || hd(filed)["id"]

    with %{} <- Enum.find(filed, &(&1["id"] == selected)),
         %{"native" => %{"glyph" => glyph}, "allocation" => [[_, half] | _]} = cage <-
           InscriptionResolution.curved_cage(selected) do
      # The appointed shape is compared inside the filed glyph frame. Its display
      # bounds never enter the material cage or its curved carrier.
      local = e_outline(half)

      [up, across | _] = glyph["basis"]
      signed = &CardRelationings.point(&1, chart)

      paths =
        for path <- local do
          Enum.map(path, fn [x, y] ->
            signed.(add(glyph["point"], add(scale(across, x), scale(up, y))))
          end)
        end

      %{
        source: cage["source"],
        id: selected,
        word: cage["word"],
        choices: Enum.map(filed, &Map.take(&1, ~w(id word))),
        frame_origin: signed.(glyph["point"]),
        paths: paths,
        face_on: local,
        mode: mode,
        receipt: nil,
        head_of_string: nil,
        station_binding: nil
      }
    end
  end
end
