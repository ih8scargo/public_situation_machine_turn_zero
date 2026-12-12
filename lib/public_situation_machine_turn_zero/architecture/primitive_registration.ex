defmodule PublicSituationMachineTurnZero.Architecture.PrimitiveRegistration do
  @moduledoc """
  Addressed native readback for the JANUSITE Ribbonating substrationing infrastructioning.

  The public source catalogue supplies provenance and retained limits. Executable geometry
  comes from the native producers and the existing AT REST packet.
  """

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    CageCensus,
    CardRelationings,
    InscriptionResolution,
    PrimitiveGeometry,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon

  @catalogue Path.expand("../../../priv/grounding/one-appliance/primitive-sources.json", __DIR__)
  @external_resource @catalogue
  @source File.read!(@catalogue) |> Jason.decode!()
  @families @source["families"]
  @ids Enum.sort(Map.keys(@families))
  @axes [[1, 0, 0], [0, 1, 0], [0, 0, 1]]

  @succession_localities %{
    "here" => {"G04", "Reliable HERE, Monitor and STAGING"},
    "six" => {"G16", "SIX Landinging and SEVENTH ZERO"},
    "ninth-perch" => {"G17", "Mounted NINTH"},
    "groundward-cylinder" => {"G18", "Groundward Cylinder and Floor"},
    "gallery-floor" => {"G18", "Groundward Cylinder and Floor"},
    "seat-back" => {"G19", "Seat-back and WAISTBAND"},
    "waistband" => {"G19", "Seat-back and WAISTBAND"},
    "gauge" => {"G20", "Gauge, Table and SIX rings"}
  }

  def succession_localities, do: @succession_localities

  def optical_courses(build, shell) do
    %{
      revision: build,
      geometry_revision: shell.revision,
      corners:
        PrimitiveGeometry.family("G23", %{
          shell: shell,
          corner_samples: @source["corner_samples"]["entries"]
        }),
      table_center: AtRestTableGauge.table().finished_table
    }
  end

  def index(build, geometry_revision) do
    %{
      revision: build,
      geometry_revision: geometry_revision,
      stage: "ZERO",
      next_stage: "held",
      addresses: @ids,
      charts: ["A", "B"],
      zeroeth: PrimitiveGeometry.zeroeth(),
      audit_rows: @source["audit_rows"],
      audit_crosswalk: @source["audit_crosswalk"],
      closures: @source["closures"],
      lineage: @source["lineage"],
      source_inventory: @source["source_inventory"],
      workshop_inventory: @source["workshop_inventory"],
      authority: @source["charge"]
    }
  end

  def read(%{"revision" => revision}, %{build: build}) when revision != build,
    do: {:error, :stale_revision}

  def read(
        %{"revision" => revision, "geometry_revision" => supplied},
        %{build: revision, geometry_revision: geometry}
      )
      when supplied != geometry,
      do: {:error, :stale_geometry_revision}

  def read(%{"revision" => revision, "chart" => chart}, %{build: revision})
      when chart not in ["A", "B"],
      do: {:error, :unregistered_chart}

  def read(%{"revision" => revision, "chart" => chart, "id" => ids}, %{build: revision})
      when chart in ["A", "B"] and is_list(ids),
      do: {:error, :ambiguous_identity}

  def read(
        %{"revision" => revision, "chart" => chart, "id" => id} = query,
        %{build: revision} = c
      )
      when chart in ["A", "B"] and is_binary(id) do
    c =
      Map.merge(c, %{
        corner_samples: @source["corner_samples"]["entries"],
        card_sources: @source["ten_cards"]
      })

    with {:ok, family, datum, frame} <- resolve(id, query["within"], c) do
      office = Map.fetch!(@families, family)
      scoped = scoped_frame(frame, chart)

      {:ok,
       %{
         id: id,
         family: family,
         revision: revision,
         geometry_revision: c.geometry_revision,
         chart: chart,
         source: office["authority"],
         native_producer: office["native_producer"],
         producer_sources: office["producer_sources"],
         purpose: office["purpose"],
         unit_address: id,
         frame: scoped,
         zeroeth: PrimitiveGeometry.zeroeth(),
         held_here: c.standing,
         geometry: datum,
         digest: digest(datum),
         scene: %{source_geometry: c.geometry_revision, admitted_for: "addressed source read"},
         presentation: %{
           qualified: "registration readback",
           inherited_consumer: office["consumer"]
         },
         consequential: %{approved_by_this_read: false, boundary: office["qualification_limit"]},
         positive: %{
           evidence: office["evidence"],
           operands: office["native_witness"],
           primitive_ledger: @source["primitive_ledger"],
           line: office["ledger_line"]
         },
         contrary: %{
           retained_boundary: office["qualification_limit"],
           policy: "no consequential act"
         }
       }}
    end
  end

  def read(_, _), do: {:error, :missing_address_or_revision}

  defp resolve(id, nil, c) when id in @ids do
    datum = PrimitiveGeometry.family(id, c)
    {:ok, id, datum, family_frame(id, datum, c)}
  end

  defp resolve("EIGHT/" <> _ = address, within, _c) when within in [nil, "EIGHT", "SIX"] do
    [id | face] = String.split(address, "/face/", parts: 2)

    with %{} = cell <- CageCensus.resolve(id),
         true <- within != "SIX" || PrimitiveGeometry.within_six?(cell["center"]),
         {:ok, datum, frame} <- cell_read(cell, address, face) do
      {:ok, if(within == "SIX", do: "G03", else: "G02"), datum, frame}
    else
      false -> {:error, :outside_named_region}
      _ -> {:error, :unregistered_cell_or_face}
    end
  end

  defp resolve("inscription-letter-" <> _ = id, nil, _c) do
    case InscriptionResolution.curved_cage(id) do
      nil ->
        {:error, :unregistered_letter}

      cage ->
        {:ok, "G07", cage, local_frame(cage["native"]["from"], "native letter source chart")}
    end
  end

  defp resolve("vertical-rail-" <> _ = id, nil, c) do
    case Enum.find(c.shell.line.rail, &(&1.id == id)) do
      nil -> {:error, :unregistered_station}
      station -> {:ok, "G06", station, world(station.point)}
    end
  end

  defp resolve("theatre-station/" <> id, nil, c) do
    case Enum.find(c.shell.line.stations, &(&1["id"] == id)) do
      nil -> {:error, :unregistered_station}
      station -> {:ok, "G06", station, world(station["point"])}
    end
  end

  defp resolve("bar/" <> ordinal = id, nil, _c) do
    limit = TransverseRegarding.limit()

    case Integer.parse(ordinal) do
      {index, ""} when index >= -limit and index <= limit ->
        station = PrimitiveGeometry.bar_station(index)

        if station.id == id,
          do: {:ok, "G11", station, world(station.grip.a)},
          else: {:error, :unregistered_station}

      _ ->
        {:error, :unregistered_station}
    end
  end

  defp resolve("ROOMING/" <> _ = id, nil, c) do
    case Map.fetch(c.things, id) do
      {:ok, room} -> {:ok, "G22", room, world(room.origin)}
      :error -> {:error, :unregistered_rooming}
    end
  end

  defp resolve(_, nil, _), do: {:error, :unregistered_identity}
  defp resolve(_, _, _), do: {:error, :unregistered_region}

  defp cell_read(cell, _address, []), do: {:ok, cell, world(cell["center"])}

  defp cell_read(cell, address, [_]) do
    case Enum.find(cell["faces"], &(&1["id"] == address)) do
      nil -> {:error, :unregistered_face}
      face -> {:ok, face, world(face["origin"], face["basis"])}
    end
  end

  defp family_frame("G01", datum, _) do
    [origin, toward | _] = datum.points
    tangent = MaterialRibbon.unit(MaterialRibbon.sub(toward, origin))
    world(origin, [tangent, MaterialRibbon.cross(datum.normal, tangent), datum.normal])
  end

  defp family_frame("G02", datum, _), do: world(hd(datum.census["bounds"]))
  defp family_frame("G03", datum, _), do: world(hd(datum.bounds))

  defp family_frame("G04", datum, _),
    do: world(datum.faces["here"].native["center"], datum.faces["here"].native["basis"])

  defp family_frame("G07", _, _),
    do: %{
      scope: "native letter source chart",
      va_vb: nil,
      detail: "elect a Letter Cage for its native plane"
    }

  defp family_frame("G08", _, _),
    do: %{
      scope: "native R specimen and Opening Slice charts",
      va_vb: nil,
      detail: "specimen retains its own signed Door and source"
    }

  defp family_frame("G09", _, c), do: world(c.things["projectioning-cross"].origin)
  defp family_frame("G10", datum, _), do: world(datum.table.finished_table)
  defp family_frame("G11", datum, _), do: world(datum.instrument.bar.center)
  defp family_frame("G12", datum, _), do: world(hd(datum.needle.shaft))
  defp family_frame("G13", _, c), do: world(c.shell.line.original)

  defp family_frame("G14", datum, _),
    do: world(datum.upstanding["stage"]["center"], datum.upstanding["stage"]["basis"])

  defp family_frame("G15", _, c), do: world(c.things["seat"].origin)
  defp family_frame("G16", _, c), do: world(c.things["six"].origin)
  defp family_frame("G17", _, c), do: world(c.shell.perch.origin, c.shell.perch.readable.basis)
  defp family_frame("G18", _, c), do: world(c.things["groundward-cylinder"].origin)
  defp family_frame("G19", _, c), do: world(c.things["waistband"].origin)
  defp family_frame("G20", datum, _), do: world(datum.table.finished_table)
  defp family_frame("G21", _, c), do: world(c.things["bodily-cob"].origin)

  defp family_frame("G22", datum, _) do
    pocket = hd(datum.pockets)
    world(pocket["center"], pocket["basis"])
  end

  defp family_frame("G23", _, c), do: world(c.shell.perch.origin, c.shell.perch.readable.basis)
  defp family_frame("G24", _, c), do: world(c.things["un-vanishing"].origin)
  defp family_frame("G26", _, c), do: world(c.things["mixing-down-under"].origin)
  defp family_frame("G28", datum, _), do: world(datum.locality)

  defp family_frame(id, _, _) when id in ["G25", "G27", "G29"],
    do: %{
      scope: "separate native source localities",
      va_vb: nil,
      held: "A single plane requires its own source election and qualification"
    }

  defp family_frame("G05", datum, _), do: world(datum.zeroeth.a["from"])
  defp family_frame("G06", datum, _), do: world(hd(datum.rail).point)

  defp world(origin, basis \\ @axes), do: %{scope: "native World", origin: origin, basis: basis}

  defp local_frame(from, scope),
    do: %{
      scope: scope,
      origin: from["origin"],
      basis: from["basis"],
      va_vb: nil,
      held: "World cell, face and carrier join unassigned"
    }

  defp scoped_frame(%{scope: "native World", origin: origin, basis: basis} = frame, chart) do
    transform = PrimitiveGeometry.signed_point(origin)
    vectors = Enum.map(basis, &PrimitiveGeometry.signed_vector(origin, &1))
    axis = if chart == "A", do: :a, else: :b

    inverse_basis =
      for v <- vectors do
        endpoint = Enum.zip_with(transform.b, v.b, &Kernel.+/2)

        Enum.zip_with(
          CardRelationings.native_point(endpoint, "B"),
          transform.inverse,
          &Kernel.-/2
        )
      end

    Map.merge(frame, %{
      selected: %{
        origin: Map.fetch!(transform, axis),
        basis: Enum.map(vectors, &Map.fetch!(&1, axis))
      },
      va_vb: %{origin: transform, axes: vectors, inverse_axes_to_a: inverse_basis}
    })
  end

  defp scoped_frame(frame, _), do: frame

  defp digest(datum) do
    :sha256
    |> :crypto.hash(:erlang.term_to_binary(datum, [:deterministic]))
    |> Base.encode16(case: :lower)
  end
end
