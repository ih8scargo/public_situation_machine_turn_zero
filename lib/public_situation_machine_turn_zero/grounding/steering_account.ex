defmodule PublicSituationMachineTurnZero.Grounding.SteeringAccount do
  @moduledoc "Bounded canonical Groundward account of the exact Steering resource and ordinary Standing."

  alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface
  alias PublicSituationMachineTurnZero.Grounding.Resources

  @source "921496425d6c570571f5559290456a8c2b869aec"
  @inventory Path.expand("../../../priv/grounding/twenty-sixth/steering-resources.csv", __DIR__)
  @external_resource @inventory
  @resources @inventory
             |> File.read!()
             |> String.split(~r/\r?\n/, trim: true)
             |> tl()
             |> Enum.map(&String.split(&1, ",", parts: 4))
  @sensory_inventory Path.expand(
                       "../../../priv/grounding/twenty-sixth/sounding-resources.csv",
                       __DIR__
                     )
  @external_resource @sensory_inventory
  @sensory_files @sensory_inventory
                 |> File.read!()
                 |> String.split(~r/\r?\n/, trim: true)
                 |> tl()
                 |> Enum.map(&String.split(&1, ",", parts: 3))
  @re_standing_inventory Path.expand(
                           "../../../priv/grounding/twenty-seventh/sounding-resources.csv",
                           __DIR__
                         )
  @external_resource @re_standing_inventory
  @re_standing_files @re_standing_inventory
                     |> File.read!()
                     |> String.split(~r/\r?\n/, trim: true)
                     |> tl()
                     |> Enum.map(&String.split(&1, ",", parts: 3))
  @re_standing_consumers "b0506d092e62b946159d22449be087922e24e9ec"
  @schema "groundward-steering/1"
  @current_schema "groundward-steering/2"
  @registries %{
    @schema => %{
      resources: "furnishments",
      relations: "relationings",
      standing: "standing"
    },
    @current_schema => %{
      resources: "EN-Furnishingmentings",
      relations: "RE-Relationings",
      standing: "RE-Standings"
    }
  }
  @salt "ordinary groundward steering account"
  @limit 360_000
  @furnishments ~w(schema bundle_id resource_id kind constitutional_locality source_ref source_revision sha256 requires_id availability verification_ref)
  @relationings ~w(schema bundle_id relation_id operation_id from_id toward_id office appointment_ref frame_from frame_toward forward_ref inverse_ref view source_revision disposition)
  @standing ~w(schema bundle_id operation_id predecessor_id occasion_kind appointment_ref requirements_ref material_ref turn revision receipt_ref result_ref disposition refusal_ref return_ref)

  def registries, do: @registries
  def contemporary_schema, do: @current_schema

  def snapshot(context, identity, reading, location, schema \\ @schema) do
    with {:ok, registry} <- registry(schema),
         :ok <- resources_available(location) do
      bundle = Ecto.UUID.generate()
      closure = closure_account(get_in(reading, ["closure"]))
      seventh = get_in(reading, ["seventh"])
      appointed = seventh_resources(bundle, identity, seventh)
      signed_relations = seventh_relations(bundle, seventh)
      sensory = get_in(reading, ["sensory"])
      ordinary = get_in(reading, ["ordinaryContext"])
      arrows = get_in(reading, ["twoArrows"])
      originating = if schema == @current_schema, do: get_in(reading, ["originatingStanding"])
      ordinary_ledger = (ordinary || []) ++ arrow_rows(arrows) ++ originating_rows(originating)
      sensory_files = sensory && sensory_availability(location, @re_standing_files)
      afforded = sensory_resources(bundle, identity, sensory, sensory_files)
      stations = get_in(closure, ["rows"]) || []
      resource_rows = Enum.map(@resources, &resource_row(bundle, identity, &1))
      station_resources = Enum.map(stations, &station_resource(bundle, identity, &1))

      runtime = [
        @schema,
        bundle,
        "steering-runtime",
        "runtime",
        identity["door"],
        "Python 3 standard library; loopback; source serve.py",
        @source,
        nil,
        nil,
        "registered requirement",
        "steering/serve.py"
      ]

      entrance = [
        @schema,
        bundle,
        "steering-entrance",
        "entrance",
        identity["door"],
        "steering/index.html?at-rest",
        @source,
        nil,
        "steering-runtime",
        "regardable source",
        "loopback runtime independent"
      ]

      resources =
        csv(
          @furnishments,
          [runtime, entrance | resource_rows] ++
            station_resources ++
            appointed ++
            afforded ++
            ordinary_resources(bundle, ordinary_ledger),
          schema
        )

      relations =
        csv(
          @relationings,
          Enum.map(["A", "B"], fn face ->
            [
              @schema,
              bundle,
              "regarding/" <> face,
              "standing",
              identity["door"],
              identity["pocket"],
              "FROM HERE · YT TOWARD YT FROM THERE",
              "Steering AT REST",
              "native",
              face,
              reference(Map.take(reading || %{}, ~w(pin crossing gauge frames))),
              reference(Map.take(reading || %{}, ~w(inverseResidual frames))),
              face,
              @source,
              "read-only"
            ]
          end) ++
            Enum.flat_map(stations, &station_relations(bundle, &1)) ++
            signed_relations ++
            sensory_relations(bundle, sensory) ++ ordinary_relations(bundle, ordinary_ledger),
          schema
        )

      operation = Map.take(reading || %{}, ~w(face active table pin tail gauge events refusal))
      operation = if closure, do: Map.put(operation, "closure", closure), else: operation

      operation =
        if seventh, do: Map.put(operation, "seventh", seventh_account(seventh)), else: operation

      operation =
        if sensory do
          operation
          |> Map.put("sensory", sensory)
          |> Map.put("sensoryConsumers", @re_standing_consumers)
        else
          operation
        end

      operation =
        if ordinary do
          operation
          |> Map.put("ordinaryContext", ordinary)
          |> Map.put("headTail", reading["headTail"])
          |> Map.put("twoArrows", reading["twoArrows"])
        else
          operation
        end

      operation =
        if is_map(originating),
          do: Map.put(operation, "originatingStanding", originating),
          else: operation

      state = %{
        "bundle" => bundle,
        "identity" => identity,
        "operation" => operation,
        "resources" => FurnishingSurface.digest(resources),
        "relations" => FurnishingSurface.digest(relations)
      }

      state = if schema == @schema, do: state, else: Map.put(state, "schema", schema)
      anchor = Phoenix.Token.sign(context, @salt, state)
      standing = standing_csv(state, anchor, schema, registry)

      {:ok,
       %{
         registry.resources => resources,
         registry.relations => relations,
         registry.standing => standing
       }}
    end
  end

  def restore(context, identity, documents, location) do
    with {:ok, schema, registry} <- filing_registry(documents),
         standing <- documents[registry.standing],
         {:ok, anchor} <- anchor(standing),
         {:ok, %{"identity" => ^identity} = state} <-
           Phoenix.Token.verify(context, @salt, anchor, max_age: :infinity),
         :ok <- signed_schema(state, schema),
         :ok <-
           exact(documents[registry.resources], state["resources"], registry.resources <> ".csv"),
         :ok <-
           exact(documents[registry.relations], state["relations"], registry.relations <> ".csv"),
         true <- standing == standing_csv(state, anchor, schema, registry),
         :ok <- resources_available(location),
         :ok <- ordinary_sources_available(state),
         {:ok, files} <- sensory_files_for(state["operation"]["sensoryConsumers"]) do
      returned = Map.take(state, ~w(bundle identity operation schema))

      if get_in(state, ["operation", "sensory"]) do
        unavailable =
          sensory_availability(location, files)
          |> Enum.reject(fn {_, _, _, available} -> available end)

        {:ok,
         Map.put(returned, "unavailableSensoryResources", Enum.map(unavailable, &elem(&1, 0)))}
      else
        {:ok, returned}
      end
    else
      {:error, :invalid} -> {:error, "The Groundward Standing signature did not verify."}
      {:error, _} = error -> error
      false -> {:error, "The Standing CSV has an incompatible schema, result or reference."}
      _ -> {:error, "The signed Standing is stale or belongs to another Holding or audience."}
    end
  end

  defp registry(schema) do
    case Map.fetch(@registries, schema) do
      {:ok, registry} -> {:ok, registry}
      :error -> {:error, "Unknown Groundward filing schema."}
    end
  end

  defp filing_registry(documents) do
    case Enum.filter(@registries, fn {_, registry} ->
           Map.has_key?(documents, registry.standing)
         end) do
      [{schema, registry}] -> {:ok, schema, registry}
      _ -> {:error, "Furnish one Groundward filing with its registered office names."}
    end
  end

  defp signed_schema(state, schema) do
    if Map.get(state, "schema", @schema) == schema,
      do: :ok,
      else: {:error, "The signed schema does not belong to these Groundward offices."}
  end

  defp ordinary_sources_available(state) do
    rows = get_in(state, ["operation", "ordinaryContext"]) || []
    tunnel = Enum.find(rows, &(&1["id"] == "tunnel"))

    sources =
      Enum.uniq([
        get_in(tunnel, ["forward", "resource"]),
        get_in(tunnel, ["forward", "filedResource"])
      ])

    Enum.reduce_while(Enum.reject(sources, &is_nil/1), :ok, fn source, :ok ->
      descriptor = Map.delete(source, "folder")

      with {:ok, ^descriptor} <-
             Resources.select(source["scope"], source["folder"], source["id"]),
           {:ok, _} <- Resources.read(descriptor, get_in(state, ["identity", "turn"])) do
        {:cont, :ok}
      else
        _ ->
          {:halt,
           {:error,
            "The signed ordinary resource revision is unavailable in its originating scope."}}
      end
    end)
  end

  def resources_available(location) do
    root = resource_root(location)

    if is_binary(root) && Path.type(root) == :absolute do
      Enum.reduce_while(@resources, :ok, fn [relative, digest, _, _], :ok ->
        result =
          with {:ok, path} <- Path.safe_relative_to(relative, root),
               {:ok, content} <- File.read(Path.join(root, path)) do
            exact(content, digest, relative, :resource)
          else
            _ -> {:error, "The registered Steering resource is unavailable · #{relative}."}
          end

        case result do
          :ok -> {:cont, :ok}
          error -> {:halt, error}
        end
      end)
    else
      {:error, "The selected resource locality has no appointed repository root."}
    end
  end

  defp resource_root("primary"), do: System.get_env("PSM_STEERING_RESOURCE_ROOT", File.cwd!())
  defp resource_root("alternate"), do: System.get_env("PSM_STEERING_ALTERNATE_ROOT")
  defp resource_root(_), do: nil

  defp sensory_files_for(nil), do: {:ok, @sensory_files}
  defp sensory_files_for(@re_standing_consumers), do: {:ok, @re_standing_files}

  defp sensory_files_for(_),
    do: {:error, "The signed Sounding consumer inventory is unavailable."}

  defp sensory_availability(location, files) do
    root = resource_root(location)

    Enum.map(files, fn [relative, checksum, kind] ->
      available =
        with true <- is_binary(root),
             {:ok, path} <- Path.safe_relative_to(relative, root),
             {:ok, content} <- File.read(Path.join(root, path)) do
          FurnishingSurface.digest(content) == checksum
        else
          _ -> false
        end

      {relative, checksum, kind, available}
    end)
  end

  @doc "Read present resource correspondence for the historical Sounding consumer."
  def sounding_resource_disposition do
    {:ok, files} = sensory_files_for(@re_standing_consumers)
    resources = sensory_availability("primary", files)
    missing = Enum.count(resources, fn {_, _, _, available} -> not available end)

    entry_available =
      Enum.any?(resources, fn
        {"assets/js/app.js", _, _, true} -> true
        _ -> false
      end)

    %{
      status: if(missing == 0, do: :corresponding, else: :unavailable),
      corresponding: length(resources) - missing,
      total: length(resources),
      browser_entry: if(entry_available, do: :corresponding, else: :unavailable)
    }
  end

  defp sensory_resources(_, _, nil, _), do: []

  defp sensory_resources(bundle, identity, sensory, files) do
    Enum.map(files, fn {path, checksum, kind, available} ->
      [
        @schema,
        bundle,
        "sounding/" <> FurnishingSurface.digest(path),
        kind,
        identity["door"],
        path,
        @re_standing_consumers,
        checksum,
        "seventh/reference",
        if(available, do: "exact optional resource", else: "optional resource unavailable"),
        sensory["appointment"]
      ]
    end)
  end

  defp sensory_relations(_, nil), do: []

  defp sensory_relations(bundle, sensory) do
    records =
      [
        {"sounding/SEVEN", "seventh/Bar", "sounding/profile",
         "native length to dimensionless ratio", "native signed SEVEN", "tonal comparison",
         sensory["sounding"]["mappings"], nil},
        {"sounding/Table", "seventh/working-Table", sensory["table"]["id"],
         "registered planar chart", sensory["table"]["origin"], sensory["table"]["basis"],
         sensory["table"],
         Map.take(
           sensory["table"],
           ~w(origin basis points depthRequiredForInverse inverseResidual)
         )},
        {"sounding/EIGHT", "seventh/EIGHT", sensory["shimmer"]["cage"], "shared interface phase",
         "native cage", "renderer sample", sensory["shimmer"], nil}
      ] ++
        Enum.map(sensory["jacket"]["acquired"], fn stitch ->
          {stitch["id"], stitch["predecessor"] || "seventh/reference", stitch["id"],
           "signed section and Needle stitch", stitch["fromFrame"], stitch["towardFrame"],
           stitch["path"], nil}
        end)

    Enum.map(records, fn {id, from, toward, office, a, b, forward, inverse} ->
      [
        @schema,
        bundle,
        id <> "/reading",
        id,
        from,
        toward,
        office,
        sensory["appointment"],
        Jason.encode!(a),
        Jason.encode!(b),
        reference(forward),
        if(inverse, do: reference(inverse)),
        "A",
        sensory["referenceRevision"],
        "bounded comparison"
      ]
    end)
  end

  defp sensory_standing(_state, nil), do: []

  defp sensory_standing(state, sensory) do
    identity = state["identity"]

    records =
      [
        {"sounding/SEVEN", "seventh/reference", "Sounding",
         Map.take(sensory, ~w(sounding profile browserObserved last)), "sensory reading", nil},
        {"sounding/Table", "seventh/working-Table", "Table plane", sensory["vector"],
         "comparison", get_in(sensory, ["vector", "refusal"])},
        {"sounding/Lanterning", "ordinary-station-projectioning-cross", "Lanterning",
         sensory["lanterning"], "read-only attention", nil},
        {"sounding/EIGHT", "seventh/EIGHT", "Undulationing", sensory["shimmer"],
         "display comparison", nil}
      ] ++
        Enum.map(
          sensory["jacket"]["acquired"] ++ List.wrap(sensory["jacket"]["prospect"]),
          fn stitch ->
            {stitch["id"], stitch["predecessor"], "Jacket", stitch, stitch["disposition"], nil}
          end
        )

    Enum.map(records, fn {id, predecessor, office, result, status, refusal} ->
      own = if office == "Jacket", do: result, else: identity

      [
        @schema,
        state["bundle"],
        id,
        predecessor,
        office,
        sensory["appointment"],
        "seventh/reference",
        own["material"],
        own["turn"],
        own["revision"],
        own["receipt"],
        reference(result),
        status,
        refusal,
        nil
      ]
    end)
  end

  defp resource_row(bundle, identity, [path, digest, office, _]) do
    [
      @schema,
      bundle,
      "file/" <> FurnishingSurface.digest(path),
      office,
      identity["door"],
      path,
      @source,
      digest,
      "steering-runtime",
      "exact bytes",
      "sha256"
    ]
  end

  defp closure_account(nil), do: nil

  defp closure_account(closure) do
    rows =
      Enum.map(closure["rows"], fn station ->
        station
        |> Map.drop(["measurements"])
        |> Map.put("measurementRef", reference(station["measurements"]))
      end)

    closure
    |> Map.take(~w(sourceRevision identity standing firstUnclosed closed token))
    |> Map.put("rows", rows)
  end

  defp station_resource(bundle, identity, station) do
    [
      @schema,
      bundle,
      station_id(station["id"]),
      "registered finite office",
      identity["door"],
      station["source"],
      station["sourceRevision"],
      nil,
      station_id(station["predecessor"]),
      station["disposition"],
      station["measurementRef"]
    ]
  end

  defp station_relations(bundle, station) do
    from = station_id(station["id"])

    Enum.map(station["successors"], fn successor ->
      toward = station_id(successor)

      [
        @schema,
        bundle,
        from <> "/" <> successor,
        from,
        from,
        toward,
        station["office"],
        station["source"],
        "native A",
        nil,
        station["measurementRef"],
        nil,
        nil,
        station["sourceRevision"],
        station["disposition"]
      ]
    end)
  end

  defp station_id(nil), do: nil
  defp station_id(id), do: "closure/" <> id

  defp seventh_account(%{"reference" => appointed, "cages" => cages}) do
    %{
      "cages" => cages,
      "reference" =>
        Map.take(
          appointed,
          ~w(appointment sourceRevision inherited three four seams prospect preceding acquired bearingDelta cageOccupancy inscriptions)
        ),
      "bar" => Map.take(appointed["bar"], ~w(coordinate lock degrees signedNormal order road)),
      "frameRelation" => appointed["bar"]["seatedToFold"],
      "table" => appointed["table"]
    }
  end

  defp seventh_resources(_bundle, _identity, nil), do: []

  defp seventh_resources(bundle, identity, %{"reference" => appointed, "cages" => cages}) do
    [
      [
        @schema,
        bundle,
        "seventh/EIGHT",
        "prepared cage census",
        identity["door"],
        cages["geometrySource"],
        appointed["sourceRevision"],
        cages["sourceDigest"],
        nil,
        "prepared geometric charts",
        Enum.join(cages["missing"], " · ")
      ]
      | Enum.map(seventh_records(appointed), fn {id, _from, _toward, source, _a, _b, forward,
                                                 _inverse, status} ->
          [
            @schema,
            bundle,
            id,
            "constituted relation",
            identity["door"],
            source,
            appointed["sourceRevision"],
            reference(forward),
            nil,
            status,
            appointed["appointment"]
          ]
        end)
    ]
  end

  defp seventh_relations(_bundle, nil), do: []

  defp seventh_relations(bundle, %{"reference" => appointed}) do
    Enum.map(seventh_records(appointed), fn {id, from, toward, source, a, b, forward, inverse,
                                             status} ->
      [
        @schema,
        bundle,
        id <> "/relation",
        "seventh/reference",
        from,
        toward,
        id,
        source,
        Jason.encode!(a),
        Jason.encode!(b),
        reference(forward),
        if(inverse, do: reference(inverse)),
        "A",
        appointed["sourceRevision"],
        status
      ]
    end)
  end

  defp seventh_records(appointed) do
    seated = appointed["bar"]["seatedToFold"]
    three = appointed["three"]
    four = appointed["four"]
    seams = appointed["seams"]
    table = appointed["table"]["panelComparison"]

    [
      {"seventh/seated-fold", "seventh/seated", "seventh/Bar",
       "TransverseRegarding · seated fold", seated["origin"], seated["toward"], seated["forward"],
       seated["inverse"], "signed comparison"},
      {"seventh/three-four", "seventh/THREE", "seventh/FOUR",
       three["source"] <> " · " <> four["source"], three["plane"]["basis"],
       four["plane"]["basis"], [three["carrier"], four["carrier"]], nil, "prepared comparison"},
      {"seventh/cage-seam", "seventh/reliable-SEAM", "seventh/Cage",
       "twentieth-c-relationings.json#/paths/c-cage/0", seams["nativeQuarterStart"],
       seams["cageChart"], seams["cageMouth"], nil, "mounted triangle open"},
      {"seventh/working-Table", "seventh/FOUR", "seventh/Table",
       Jason.encode!(appointed["table"]["tableSource"]), table["panelBasis"], table["tableBasis"],
       table["forward"], table["inverse"], "ordinary Waistband-to-Table comparison"}
    ]
  end

  defp arrow_rows(%{"prospective" => %{} = prepared, "acquired" => acquired}) do
    head = prepared["head"]
    tail = prepared["tail"]
    secured = get_in(acquired, ["tail", "reZippering"])

    [
      {"head-regarding", head["office"], "EmbodiedRegarding.receiving/5", head,
       head["prospectivePinning"]["standing"], head["prospectivePinning"]["refusal"]},
      {"held-tail", tail["office"], tail["held"]["source"], tail, "held",
       tail["closure"]["refusal"]},
      {"rezippering", "RE-ZIPPERING OVER the S-E-A-M", "TwoArrows.receipt/4", secured, "held",
       get_in(secured, ["refusal"])}
    ]
    |> Enum.map(fn {id, office, source, forward, disposition, refusal} ->
      %{
        "id" => id,
        "office" => office,
        "source" => source,
        "sourceRevision" => prepared["authority"],
        "authority" => prepared["authority"],
        "for" => office,
        "toward" => "Landing DOWN",
        "fromFrame" => "native A",
        "towardFrame" => "A/B",
        "forward" => forward,
        "inverse" => nil,
        "disposition" => disposition,
        "refusal" => refusal
      }
    end)
  end

  defp arrow_rows(_), do: []

  defp originating_rows(%{"frames" => frames, "table" => table} = originating) do
    rows =
      [
        {"originating-human", "Originating Human", "OriginatingStanding.read/0", frames["human"],
         frames["charts"]["B"]["inverseResidual"], frames["human"]["remaining"]},
        {"originating-squares", "HERE · folded THERE · Stage S-E-A-M",
         "OriginatingStanding.read/0", frames["charts"], frames["squares"]["foldInverseResidual"],
         frames["squares"]["remaining"]},
        {"originating-table", "Table Confirmationing and Pocketing order",
         "OriginatingStanding.table/2", table, nil, table["remaining"]}
      ]
      |> Enum.map(fn {id, office, source, forward, inverse, refusal} ->
        %{
          "id" => id,
          "office" => office,
          "source" => source,
          "sourceRevision" => frames["sourceRevision"],
          "authority" => frames["authority"],
          "for" => office,
          "toward" => "Groundward",
          "fromFrame" => "native A",
          "towardFrame" => "B",
          "forward" => forward,
          "inverse" => inverse,
          "disposition" => "signed comparison",
          "refusal" => refusal
        }
      end)

    rows ++ volumetric_rows(originating["volumes"])
  end

  defp originating_rows(_), do: []

  defp volumetric_rows(%{"authority" => authority, "sourceRevision" => revision} = reading) do
    rows = [
      {"volumetric-landinging", "SIX within SIX", "landinging",
       get_in(reading, ["landinging", "inverseResidual"]), "Groundward mount held"},
      {"volumetric-crossing", "Encompassing Crossing", "crossing", nil,
       "Local-to-encompassing transform and vertical datum held"},
      {"volumetric-seventh", "Reciprocal Bearing", "seventh", nil,
       get_in(reading, ["seventh", "remaining"])},
      {"volumetric-reservationing", "ZERO Reservationing", "reservationing", nil,
       "Operative Tail and same-Chair halfway held"},
      {"volumetric-out-reading", "Axle OUT-Reading", "axial",
       get_in(reading, ["axial", "inverseResidual"]), "Supported transfer held"},
      {"volumetric-netting", "Collar and Observationary Netting", "netting", nil,
       "Fitted section and occupied encounter held"},
      {"volumetric-gauge", "Oscillationing Airiness Gauge", "oag", nil,
       "Geometric extent carries no material debit"},
      {"volumetric-outing", "Directed RE-SOUNDING", "outward", nil,
       "Production phase and independent recipient appointment held"}
    ]

    rows =
      case reading["stringing"] do
        %{"authority" => _} ->
          rows ++
            [
              {"volumetric-stringing", "Never-Ending Stringing Thing and UN-VANISHING",
               "stringing",
               get_in(reading, ["stringing", "axialPresentation", "tableInverseResidual"]),
               "Common mount, embodied-to-axial correspondence and supported material transfer held"}
            ]

        nil ->
          rows
      end

    rows =
      case reading["seatedSection"] do
        %{"refusal" => refusal} = section ->
          rows ++
            [
              {"seated-section", "XT and YT Seat WEDGINGS", "seatedSection",
               get_in(section, ["projection", "inverseResidual"]), refusal}
            ]

        nil ->
          rows
      end

    rows
    |> Enum.map(fn {id, office, key, inverse, refusal} ->
      %{
        "id" => id,
        "office" => office,
        "source" =>
          case key do
            "stringing" -> "StringingStanding.read/3"
            "seatedSection" -> "SeatedSection.read/5"
            _ -> "VolumetricStanding.read/3"
          end,
        "sourceRevision" => reading[key]["sourceRevision"] || revision,
        "authority" => reading[key]["authority"] || authority,
        "for" => office,
        "toward" => "Groundward",
        "fromFrame" => "native A",
        "towardFrame" => "B",
        "forward" => Map.fetch!(reading, key),
        "inverse" => inverse,
        "disposition" => "signed comparison",
        "refusal" => refusal
      }
    end)
  end

  defp volumetric_rows(_), do: []

  defp ordinary_resources(bundle, ordinary) do
    Enum.map(ordinary || [], fn row ->
      [
        @schema,
        bundle,
        "ordinary/" <> row["id"],
        "ordinary surfacing",
        row["office"],
        row["source"],
        row["sourceRevision"],
        reference(row["forward"]),
        nil,
        row["disposition"],
        row["authority"]
      ]
    end) ++
      case get_in(Enum.find(ordinary || [], &(&1["id"] == "situation")), ["forward", "resource"]) do
        nil ->
          []

        resource ->
          [
            [
              @schema,
              bundle,
              resource["id"],
              resource["kind"],
              resource["folder"],
              resource["source"],
              resource["revision"],
              resource["revision"],
              resource["folder"],
              "originating scope · read-only",
              resource["authority"]
            ]
          ]
      end
  end

  defp ordinary_relations(bundle, ordinary) do
    Enum.map(ordinary_edges(ordinary), fn {from, row} ->
      [
        @schema,
        bundle,
        "ordinary/" <> row["id"],
        "ordinary/" <> row["id"],
        from,
        row["toward"],
        row["for"],
        row["authority"],
        row["fromFrame"],
        row["towardFrame"],
        reference(row["forward"]),
        if(row["inverse"], do: reference(row["inverse"])),
        row["towardFrame"],
        row["sourceRevision"],
        row["disposition"]
      ]
    end)
  end

  defp ordinary_standing(state, ordinary) do
    identity = state["identity"]

    Enum.map(ordinary_edges(ordinary), fn {from, row} ->
      [
        @schema,
        state["bundle"],
        "ordinary/" <> row["id"],
        from,
        row["office"],
        row["authority"],
        row["source"],
        identity["material"],
        identity["turn"],
        identity["revision"],
        identity["receipt"],
        reference(row["forward"]),
        row["disposition"],
        row["refusal"],
        nil
      ]
    end)
  end

  @ordinary_predecessors %{
    "situation" => "approaching",
    "fresh" => "situation",
    "rr-computer" => "groundward",
    "here-square" => "approaching",
    "ring" => "here-square",
    "tunnel" => "fresh",
    "consoling" => "here-square",
    "gallery" => "consoling",
    "waistband" => "here-square",
    "projectioning-cross" => "waistband",
    "ninth" => "gallery",
    "paper" => "projectioning-cross",
    "stage" => "situation",
    "understage" => "stage",
    "return" => "ninth",
    "head-regarding" => "situation",
    "held-tail" => "situation",
    "rezippering" => "held-tail",
    "originating-human" => "groundward",
    "originating-squares" => "originating-human",
    "originating-table" => "originating-squares",
    "volumetric-landinging" => "originating-squares",
    "volumetric-crossing" => "volumetric-landinging",
    "volumetric-seventh" => "volumetric-crossing",
    "volumetric-reservationing" => "volumetric-seventh",
    "volumetric-out-reading" => "volumetric-crossing",
    "volumetric-netting" => "volumetric-out-reading",
    "volumetric-gauge" => "volumetric-netting",
    "volumetric-outing" => "volumetric-gauge",
    "volumetric-stringing" => "volumetric-out-reading",
    "seated-section" => "volumetric-seventh"
  }

  defp ordinary_edges(ordinary) do
    Enum.map(ordinary || [], fn row ->
      predecessor = @ordinary_predecessors[row["id"]]
      {if(predecessor, do: "ordinary/" <> predecessor), row}
    end)
  end

  defp standing_csv(state, anchor, schema, registry) do
    id = state["identity"]
    operation = state["operation"]

    events =
      Enum.reverse(operation["events"] || []) ++
        [%{"office" => "Standing", "refusal" => operation["refusal"]}]

    rows =
      Enum.with_index(events, fn event, index ->
        [
          @schema,
          state["bundle"],
          "operation/#{index}",
          if(index > 0, do: "operation/#{index - 1}"),
          event["office"],
          id["pocket"],
          registry.resources <> ".csv",
          id["material"],
          id["turn"],
          id["revision"],
          id["receipt"],
          reference(event),
          if(event["refusal"], do: "refused", else: "retained"),
          event["refusal"],
          if(index == length(events) - 1, do: anchor)
        ]
      end)

    station_rows =
      Enum.map(get_in(operation, ["closure", "rows"]) || [], fn station ->
        [
          @schema,
          state["bundle"],
          station_id(station["id"]),
          station_id(station["predecessor"]),
          station["office"],
          station["source"],
          Enum.join(station["required"], " · "),
          id["material"],
          id["turn"],
          id["revision"],
          id["receipt"],
          station["measurementRef"] <> " · " <> Jason.encode!(station["result"]),
          station["disposition"],
          station["refusal"],
          nil
        ]
      end)

    {history, [signed_return]} = Enum.split(rows, -1)

    signed_return =
      if operation["ordinaryContext"],
        do: List.replace_at(signed_return, 3, "ordinary/return"),
        else: signed_return

    csv(
      @standing,
      history ++
        station_rows ++
        seventh_standing(state) ++
        sensory_standing(state, operation["sensory"]) ++
        ordinary_standing(
          state,
          (operation["ordinaryContext"] || []) ++
            arrow_rows(operation["twoArrows"]) ++
            originating_rows(operation["originatingStanding"])
        ) ++ [signed_return],
      schema
    )
  end

  defp seventh_standing(state) do
    case get_in(state, ["operation", "seventh"]) do
      nil ->
        []

      %{"reference" => appointed, "cages" => cages} ->
        identity = state["identity"]
        prospect = appointed["prospect"]

        [
          [
            @schema,
            state["bundle"],
            "seventh/reference",
            get_in(appointed, ["preceding", "turn"]),
            "STEADY PLUS STEADY",
            appointed["appointment"],
            "seventh/EIGHT · seventh/seated-fold · seventh/cage-seam",
            identity["material"],
            identity["turn"],
            identity["revision"],
            identity["receipt"],
            Jason.encode!(%{
              "census" => cages["sourceDigest"],
              "preceding" => appointed["preceding"],
              "acquired" => appointed["acquired"],
              "prospect" => prospect,
              "bearingDelta" => appointed["bearingDelta"]
            }),
            if(appointed["acquired"], do: "signed computational reference", else: "prepared"),
            Enum.join(cages["missing"], " · "),
            nil
          ]
        ]
    end
  end

  defp anchor(csv) when is_binary(csv) and byte_size(csv) <= @limit do
    case Regex.run(~r/,"([A-Za-z0-9_.-]+)"\n\z/, csv) do
      [_, token] -> {:ok, token}
      _ -> {:error, "standing.csv has no exact signed Return reference."}
    end
  end

  defp anchor(_), do: {:error, "Furnish the exact bounded standing.csv."}

  defp exact(value, digest, name, kind \\ :csv) do
    bounded = is_binary(value) && (kind == :resource || byte_size(value) <= @limit)

    if bounded && FurnishingSurface.digest(value) == digest,
      do: :ok,
      else: {:error, "Changed or incompatible bytes · #{name}."}
  end

  defp reference(value),
    do: value |> :erlang.term_to_binary([:deterministic]) |> FurnishingSurface.digest()

  defp csv(header, rows, @schema), do: Enum.map_join([header | rows], "", &row/1)

  defp csv(header, rows, @current_schema) do
    row(header) <>
      Enum.map_join(rows, "", fn [@schema | fields] -> row([@current_schema | fields]) end)
  end

  defp row(fields) do
    Enum.map_join(fields, ",", fn value ->
      escaped = value |> to_string() |> String.replace("\"", "\"\"")
      "\"" <> escaped <> "\""
    end) <> "\n"
  end
end
