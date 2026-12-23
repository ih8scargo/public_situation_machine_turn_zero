defmodule PublicSituationMachineTurnZero.Architecture.ProjectioningLawU13 do
  @moduledoc "The appointed U13 offices, in their retained source frames."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    ClaspedSections,
    InscriptionResolution,
    ProjectioningManifold,
    ProjectioningLawU13Mount
  }

  alias PublicSituationMachineTurnZero.Workshop
  alias Workshop.{Calibration, Inspection, JanusiteInheritance, MaterialRibbon, RoomToyBox}

  import MaterialRibbon, only: [cross: 2, norm: 1, sub: 2, unit: 1]

  @appointment "2e5b56aa67143f9d87478053747b5038d5642751 · CR-149 ONE through FIVE"
  @u "inscription-letter-13"
  @purchase 12.5
  @epsilon 1.0e-9
  @room_ids ~w(room:outer-u room:inner-u room:within-u)
  @workshop Workshop.new()
  @calibration Calibration.registry(Calibration.new(), @workshop)
  @room_stock RoomToyBox.model(RoomToyBox.new()).pieces
              |> Enum.filter(&(&1.id in @room_ids))
              |> Enum.map(&Map.take(&1, [:id, :lines, :source_identity, :yellow]))
  @steeling @workshop["steeling"]
  @stitching JanusiteInheritance.model(JanusiteInheritance.new())

  def read(%{letters: letters}, native) do
    letter = Enum.find(letters, &(&1.id == @u))
    cage_center = cage_center(native, @u)
    cage_geometry = cage_geometry(native)
    bearing = item("u-bearing")
    entry = item("human-entry")
    [center, axial_tip] = bearing["points"]
    [here, entry_center, beyond] = entry["points"]
    [a, b, c, d] = item("u-aperture")["points"]
    [n, u] = Enum.map([18, 13], &Inspection.station(@workshop, &1)["point"])

    reading = %{
      authority: @appointment,
      office: "CENTER · ZEROETH Bearing FOR Regarding",
      id: letter.id,
      ordinal: letter.index,
      normalized_center: @purchase / length(letters),
      cage_center: cage_center,
      cage_geometry: cage_geometry,
      civic_cage: civic_cage(),
      contrary: %{
        id: "inscription-letter-5",
        cage_center: cage_center(native, "inscription-letter-5")
      },
      center: center,
      zeroeth: %{
        source: bearing["id"],
        direction: unit(sub(axial_tip, center)),
        line: [center, axial_tip]
      },
      tines: [
        %{office: "left UPSTANDING", endpoints: [a, d]},
        %{office: "right UPSTANDING", endpoints: [b, c]}
      ],
      enclosure: item("bobbining-enclosure")["points"],
      historical_return: %{
        source: entry["id"],
        line: [entry_center, here],
        reverse: [here, entry_center],
        forward_cut: ProjectioningManifold.incidence([a, b, c, d], here, sub(beyond, here)),
        reverse_cut: ProjectioningManifold.incidence([a, b, c, d], beyond, sub(here, beyond))
      },
      workshop_highest: historical_highest(),
      maximum_projectioning_height: nil,
      native_stock: @room_stock,
      native_tines: native_tines(),
      nesting_mount: nil,
      locking: %{
        angle: 135,
        half_turn: 180,
        remainder: 180 - 135,
        direction: sub(u, n),
        incidence: MaterialRibbon.crossing().aperture_incidence,
        operative: nil
      },
      historical_froms: Inspection.stands(),
      opening: @steeling["the_public"]["samples"],
      situation: @steeling["situation"]["points"],
      machine: @steeling["machine"]["points"],
      slices: slices(),
      stitching: stitching(),
      actual_return: %{from: @u, toward: "seated HERE", finite_line: nil}
    }

    case registered?(reading) do
      true ->
        Map.put(reading, :charts, Map.new(~w(A B), &{&1, signed(reading, &1)}))

      false ->
        %{
          refusal:
            "The appointed U13 CENTER and its fixed source Bearing, two tines and Return must agree with registration."
        }
    end
  end

  def read(%{refusal: refusal}, _), do: %{refusal: refusal}

  def project_workshop(reading, chart) when chart in ["A", "B"] do
    project = &CardRelationings.point(&1, chart)
    aperture = item("u-aperture")["points"] |> Enum.map(project)
    [here, center, beyond] = item("human-entry")["points"] |> Enum.map(project)
    direction = sub(beyond, here)

    with %{inside: true, parameter: forward_t} = forward <-
           ProjectioningManifold.incidence(aperture, here, direction),
         %{inside: true, parameter: reverse_t} = reverse <-
           ProjectioningManifold.incidence(aperture, beyond, sub(here, beyond)),
         true <- forward_t > 0 and forward_t < 1 and reverse_t > 0 and reverse_t < 1,
         true <- near?(forward.point, reverse.point) and near?(center, forward.point),
         true <- abs(forward_t + reverse_t - 1) < 1.0e-9 and forward.signed * reverse.signed < 0 do
      {:ok,
       %{
         scope: "U13 Workshop computational Projectioning",
         id: reading.id,
         chart: chart,
         source: %{aperture: item("u-aperture")["id"], entry: item("human-entry")["id"]},
         aperture: aperture,
         approach: [here, beyond],
         forward: forward,
         reverse: reverse,
         return_toward_here: [forward.point, here],
         center: center
       }}
    else
      _ ->
        {:error,
         ["The signed U13 Workshop segment must meet the same finite CENTER in both directions."]}
    end
  end

  def project_workshop(_, _),
    do: {:error, ["Use the registered A or B chart for U13 Workshop Projectioning."]}

  @doc "Validate the bounded registered offices independently of integrated mounting."
  def registered?(%{
        id: @u,
        ordinal: 13,
        normalized_center: 0.5,
        cage_center: [_ | _] = cage,
        cage_geometry: %{} = cage_geometry,
        civic_cage: civic_cage,
        center: center,
        zeroeth: %{line: [center, tip], direction: direction},
        tines: [
          %{office: "left UPSTANDING", endpoints: [a, d]},
          %{office: "right UPSTANDING", endpoints: [b, c]}
        ],
        historical_return: %{line: [center, here], reverse: [here, center]},
        actual_return: %{from: @u, toward: "seated HERE", finite_line: nil},
        maximum_projectioning_height: nil,
        native_stock: native_stock,
        native_tines: native_tines,
        enclosure: enclosure
      }) do
    filed = InscriptionResolution.letters()
    expected_center = cage_center(filed, @u)
    u = @calibration["u_frame"]["origin"]
    [_, e] = item("u-bearing")["points"]
    [entry | _] = item("human-entry")["points"]
    [p, q, r, s] = item("u-aperture")["points"]

    tines_match = Enum.zip_with([a, b, c, d], [p, q, r, s], &near?/2) |> Enum.all?()

    cage_geometry == cage_geometry(filed) && civic_cage == civic_cage() &&
      near?(cage, expected_center) && near?(center, u) &&
      near?(tip, e) &&
      near?(direction, unit(sub(e, u))) &&
      tines_match && near?(here, entry) &&
      native_stock == @room_stock && native_tines == native_tines() &&
      enclosure == item("bobbining-enclosure")["points"]
  end

  def registered?(_), do: false

  defp native_tines do
    outer = Enum.find(@room_stock, &(&1.id == "room:outer-u"))
    [[a, b, c, d]] = outer.lines
    [[b, a], [c, d]]
  end

  defp item(id), do: Enum.find(@calibration["items"], &(&1["id"] == id))

  defp civic_cage do
    cage = InscriptionResolution.curved_cage(@u)

    %{
      source: cage["source"],
      allocation: cage["allocation"],
      interval: cage["interval"],
      glyph: cage["native"]["glyph"],
      leading_toe: cage["native"]["leadingToe"],
      trailing_toe: cage["native"]["trailingToe"],
      material_receipt: nil
    }
  end

  defp cage_geometry(native) do
    with %{"samples" => samples} = letter when is_list(samples) <-
           Enum.find(native, &(&1["id"] == @u)) do
      Map.take(letter, ~w(id index letter word relations samples))
    end
  end

  defp cage_center(native, id) do
    with %{"samples" => samples, "index" => index} <- Enum.find(native, &(&1["id"] == id)),
         [%{"point" => [x, y, z]}] <- Enum.filter(samples, &(&1["purchase"] == index - 0.5)),
         true <- Enum.all?([x, y, z], &is_number/1) do
      [x, y, z]
    else
      _ -> nil
    end
  end

  defp near?([a, b, c], [x, y, z]) when is_number(a) and is_number(b) and is_number(c),
    do: norm(sub([a, b, c], [x, y, z])) < @epsilon

  defp near?(_, _), do: false

  defp historical_highest do
    @steeling["stations"]
    |> Enum.max_by(&Enum.at(&1["point"], 1))
    |> Map.take(~w(id index point))
  end

  defp stitching do
    %{
      source: @stitching.source_line.id,
      cob: @stitching.cob_course.points,
      letters:
        Enum.map(@stitching.letters, fn letter ->
          %{
            id: letter.id,
            glyph: letter.letter,
            toes: Enum.map(letter.toes, &Map.take(&1, [:id, :point, :address]))
          }
        end),
      role: @stitching.crossing.id,
      performed: nil,
      airplane_receiver: nil
    }
  end

  defp slices do
    stations = @steeling["stations"]

    Enum.map(stations, fn %{"id" => id, "index" => index, "point" => point, "letter" => glyph} ->
      previous = Enum.at(stations, max(0, index - 2))["point"]
      following = Enum.at(stations, min(length(stations) - 1, index))["point"]
      tangent = unit(sub(following, previous))
      across = unit(cross([0, 0, 1], tangent))

      %{
        id: id,
        index: index,
        glyph: glyph,
        point: point,
        bracket: [previous, following],
        basis: [across, [0, 0, 1], tangent]
      }
    end)
  end

  defp signed(reading, chart) do
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    path = &Enum.map(&1, point)
    center = point.(reading.center)

    %{
      center: center,
      mounting: ProjectioningLawU13Mount.read(reading, chart),
      world_zeroeth: Bearingings.zeroeth(chart),
      zeroeth: %{line: path.(reading.zeroeth.line), direction: vector.(reading.zeroeth.direction)},
      tines: Enum.map(reading.tines, &%{&1 | endpoints: path.(&1.endpoints)}),
      enclosure: path.(reading.enclosure),
      historical_return: path.(reading.historical_return.line),
      historical_inverse: path.(reading.historical_return.reverse),
      native_stock: Enum.map(reading.native_stock, &%{&1 | lines: Enum.map(&1.lines, path)}),
      native_tines: Enum.map(reading.native_tines, path),
      locking: vector.(reading.locking.direction),
      opening: path.(reading.opening),
      situation: path.(reading.situation),
      machine: path.(reading.machine),
      stitching: %{
        reading.stitching
        | cob: path.(reading.stitching.cob),
          letters:
            Enum.map(reading.stitching.letters, fn letter ->
              %{letter | toes: Enum.map(letter.toes, &%{&1 | point: point.(&1.point)})}
            end)
      },
      slices:
        Enum.map(
          reading.slices,
          &%{
            &1
            | point: point.(&1.point),
              bracket: path.(&1.bracket),
              basis: Enum.map(&1.basis, vector)
          }
        ),
      inverse_residual: norm(sub(CardRelationings.native_point(center, chart), reading.center))
    }
  end
end
