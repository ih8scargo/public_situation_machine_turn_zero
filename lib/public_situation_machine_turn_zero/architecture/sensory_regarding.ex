defmodule PublicSituationMachineTurnZero.Architecture.SensoryRegarding do
  @moduledoc "Source-bound Readings for Sounding, the Table plane and the Traversaling Jacket."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardThreshold,
    FurnishingSurface,
    SeatEqualization,
    TheatreMotor,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @source "d50257d28c64c6788a04fe15677938e3df592fda"
  @appointment "twenty-sixth-sounding-alongside.md"
  @tolerance 1.0e-9
  @span 4

  def initial, do: %{profile: nil, sound: nil, vector: nil, last: nil, still: false, browser: nil}

  def read(cards, reference, upstanding, census, cell, state) do
    table = table(reference)
    acquired = reference["acquired"]
    prospect = reference["prospect"]
    context = Map.take(prospect, ~w(from draftDigest pocket address bearing))
    stitches = stitches(cards)
    pending = proposal(prospect, List.last(stitches))

    token =
      digest(
        {context, acquired && acquired["revision"], table["id"], reference["sourceRevision"]}
      )

    bar = reference["bar"]
    mappings = %{"bar" => bar_comparison(bar), "gauge" => gauge_comparison(upstanding, acquired)}
    armed = state.sound && state.sound["token"] == token && state.sound["source"]
    vector = state.vector && state.vector["token"] == token && state.vector
    active = armed && get_in(mappings, [armed, "eligible"]) == true
    profile = state.profile || cards["sounding_profile"]
    stable = acquired && Map.take(acquired, ~w(bearing road))

    %{
      "sourceRevision" => @source,
      "referenceRevision" => reference["sourceRevision"],
      "appointment" => @appointment,
      "token" => token,
      "context" => context,
      "profile" => profile,
      "sounding" => %{
        "acquired" =>
          acquired && Map.take(acquired, ~w(turn material revision bearing road predecessor)),
        "preceding" =>
          reference["preceding"] &&
            Map.take(reference["preceding"], ~w(turn material revision bearing road)),
        "held" => %{
          "geometry" => stable || Map.take(context, ~w(bearing pocket address)),
          "signature" => digest(stable || Map.take(context, ~w(bearing pocket address)))
        },
        "mappings" => mappings,
        "election" => if(active, do: armed),
        "eligible" => SeatEqualization.read(cards)["taken"] && cards["ordinary_aboard"] == true,
        "available" => profile != nil
      },
      "table" => table,
      "vector" => vector,
      "shimmer" => shimmer(census, cell, reference, state.still),
      "jacket" => %{"acquired" => stitches, "prospect" => pending},
      "lanterning" => %{
        "office" => TheatreMotor.stationary_rule(cards),
        "attention" => get_in(cards, ["theatre_standing", "sensory_attention"])
      },
      "browserObserved" => state.browser,
      "last" => state.last
    }
  end

  @doc "Dimensionless inverse-length comparison within the exact applicable SEVEN extent."
  def ratio(chord, developed, q)
      when is_number(chord) and is_number(developed) and is_number(q) and chord > 0 do
    available = developed - chord

    if available >= -@tolerance and q >= 0 and q <= max(0, available) + @tolerance do
      q = min(q, max(0, available))

      %{
        "chord" => chord,
        "developed" => developed,
        "available" => max(0, available),
        "entered" => q,
        "ratio" => chord / (chord + q),
        "eligible" => q > @tolerance
      }
    end
  end

  def ratio(_, _, _), do: nil

  def elect(state, _read, "release", _),
    do: %{state | sound: nil, last: status("Sounding", "released")}

  def elect(state, _read, "cancel-vector", _),
    do: %{state | vector: nil, last: status("Table proposal", "canceled")}

  def elect(state, _read, "still", _),
    do: %{state | still: !state.still}

  def elect(state, %{"token" => token} = read, action, %{"token" => token} = data),
    do: current(state, read, action, data)

  def elect(state, _read, _action, _),
    do: %{
      state
      | last:
          status(
            "Native source",
            "refused",
            "Recover the exact current source revision and TURN."
          )
    }

  # Tone is an existing Human preference. Its use here also needs a current
  # authored draft and TURN. A second tab must re-read a changed profile.
  def tone_reference(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    profile = cards["sounding_profile"]

    %{
      guard:
        digest(
          {Map.take(proposal, ~w(from draftDigest pocket address)),
           FurnishingSurface.read(cards)["draftSource"], profile}
        ),
      hz: if(profile, do: profile["hz"], else: 440),
      level: if(profile, do: profile["level"], else: 0.10)
    }
  end

  def comparison(%{"ratio" => ratio, "eligible" => true} = measured, %{hz: hz, level: level})
      when is_number(ratio) and ratio > 0 and ratio < 1 and is_number(hz) and hz >= 80 and
             hz <= 880 and
             is_number(level) and level >= 0 and level <= 0.10 and hz * ratio >= 80 do
    {:ok,
     Map.merge(measured, %{
       "hz" => hz,
       "level" => level,
       "endpoint" => hz * ratio,
       "secure" => nil
     })}
  end

  def comparison(_, _),
    do: {:error, "No comparison within 80–880 Hz at this Tone. Secure purchase pending."}

  def appoint_profile(cards, %{"turn" => turn, "draft" => draft} = data) do
    proposal = FurnishingSurface.ordinary_proposal(cards)

    with true <- cards["ordinary_aboard"] == true,
         true <- turn == proposal["from"] && draft == proposal["draftDigest"],
         true <-
           not Map.has_key?(data, "profile_guard") or
             data["profile_guard"] == tone_reference(cards).guard,
         {:ok, profile} <- tone_profile(data) do
      {:ok, Map.put(cards, "sounding_profile", profile)}
    else
      _ -> {:error, "Recover the current Holding and elect 80–880 Hz with a level from 0 to 10."}
    end
  end

  def attention(cards, %{"target" => id, "revision" => revision}) do
    rule = TheatreMotor.stationary_rule(cards)
    current = FurnishingSurface.ordinary_proposal(cards)
    acquired = stitches(cards)

    pending =
      proposal(
        %{"from" => current["from"], "draftDigest" => current["draftDigest"]},
        List.last(acquired)
      )

    selected = Enum.find(acquired ++ List.wrap(pending), &(&1["id"] == id))

    if rule && selected && current["draftDigest"] == revision &&
         rule["revision"] == revision && rule["antecedent"] == current["from"] do
      attention = %{
        "bug" => [rule["station"], rule["count"], 1],
        "appointment" =>
          Map.take(rule, ~w(station source count if branch then status revision antecedent)),
        "target" => Map.take(selected, ~w(id turn material revision predecessor disposition)),
        "office" => "Attentioning"
      }

      previous = get_in(cards, ["theatre_standing", "sensory_attention", "targets"]) || %{}
      registration = %{"selected" => attention, "targets" => Map.put(previous, id, attention)}
      {:ok, put_in(cards, ["theatre_standing", "sensory_attention"], registration)}
    else
      {:error,
       "Appoint the current Lanterning office and elect an exact acquired or prospective Jacket stitch."}
    end
  end

  def attention(_, _), do: {:error, "Elect an exact Lanterning target."}

  def stitches(cards) do
    turns = TraversalingPurchase.course(cards)["turns"] || []

    {stitches, _} =
      Enum.map_reduce(turns, nil, fn turn, prior ->
        case turn["reciprocalSuccession"] do
          %{"turn" => index, "material" => material, "revision" => revision, "needles" => needles} =
              receipt ->
            id = "jacket/" <> digest({index, material, revision, receipt["road"]["registration"]})

            predecessor =
              if prior && prior["turn"] == receipt["predecessor"]["turn"], do: prior["id"]

            stitch = %{
              "id" => id,
              "turn" => index,
              "material" => material,
              "revision" => revision,
              "predecessor" => predecessor,
              "source" => "CardMotor · reciprocalSuccession/needles",
              "receipt" => digest(receipt),
              "section" => receipt["ribbonSection"],
              "fromFrame" => needles["from"],
              "towardFrame" => needles["toward"],
              "path" => [needles["from"]["point"], needles["toward"]["point"]],
              "disposition" => "signed computational stitch",
              "mountedCageStitch" => nil
            }

            {stitch, stitch}

          _ ->
            {nil, prior}
        end
      end)

    Enum.reject(stitches, &is_nil/1)
  end

  defp current(state, _read, "browser", %{"available" => available}) when is_boolean(available) do
    %{state | browser: available, sound: nil}
  end

  defp current(state, _read, "profile", data) do
    case tone_profile(data) do
      {:ok, profile} ->
        %{state | profile: profile, sound: nil, last: status("Sounding profile", "appointed")}

      :error ->
        %{
          state
          | last:
              status("Sounding profile", "refused", "Elect 80–880 Hz and a level from 0 to 10.")
        }
    end
  end

  defp current(state, read, "sound", %{"source" => source}) do
    if read["profile"] && state.browser == true && read["sounding"]["eligible"] &&
         get_in(read, ["sounding", "mappings", source, "eligible"]) do
      %{
        state
        | sound: %{"token" => read["token"], "source" => source},
          last: status("Native Deformationing FOR Sounding", "elected")
      }
    else
      %{
        state
        | sound: nil,
          last:
            status(
              "Native Deformationing FOR Sounding",
              "refused",
              "Appoint a tone and a seated, nonzero native SEVEN reading."
            )
      }
    end
  end

  defp current(state, read, "vector", data) do
    table = read["table"]

    with {index, ""} <- point_index(data["point"]),
         true <- index >= 0 and index < length(table["points"]),
         {:ok, x} <- number(data["x"]),
         {:ok, y} <- number(data["y"]),
         {:ok, depth} <- number(data["depth"]),
         true <- abs(depth) <= @tolerance and abs(x) <= @span and abs(y) <= @span do
      original = Enum.at(table["points"], index)
      local = [x, y, 0.0]

      vector = %{
        "token" => read["token"],
        "table" => table["id"],
        "locality" => table["door"],
        "sourceRevision" => read["referenceRevision"],
        "source" => table["source"],
        "context" => read["context"],
        "point" => index,
        "original" => original,
        "towardLocal" => local,
        "towardNative" => CardThreshold.resolve(local, table["origin"], table["basis"]),
        "frame" => Map.take(table, ~w(origin basis)),
        "status" => "prospective comparison",
        "acquisition" => "refused",
        "refusal" => "The mounted Table Fashioning target remains unregistered."
      }

      %{
        state
        | vector: vector,
          last: status("Table proposal", "prospective comparison", vector["refusal"])
      }
    else
      _ ->
        %{
          state
          | last:
              status(
                "Table proposal",
                "refused",
                "Use the registered point and zero-depth Table chart within four native extents."
              )
        }
    end
  end

  defp current(state, _read, _, _), do: state

  defp bar_comparison(bar) do
    road = bar["road"]
    chord = road["chord"]
    developed = road["developed"]
    station = bar["coordinate"]

    q =
      max(0, developed - chord) * abs(station) /
        PublicSituationMachineTurnZero.Architecture.TransverseRegarding.limit()

    if measure = ratio(chord, developed, q) do
      Map.merge(measure, %{
        "source" => bar["source"],
        "station" => station,
        "degrees" => bar["degrees"],
        "lock" => bar["lock"],
        "road" => if(road["barAndRoadShareOrderedSource"], do: road["prospectiveRoad"]),
        "prospectiveRoadComparison" => road["prospectiveRoad"],
        "barPathDigest" => digest(bar["approaching"]),
        "roadMatchesBar" => road["barAndRoadShareOrderedSource"],
        "law" => "inverse native length"
      })
    end
  end

  defp gauge_comparison(%{"gauge" => %{"source" => source, "entered" => entered} = gauge}, %{
         "road" => source
       })
       when is_number(entered) do
    # The exact Gauge result carries the length records of its own acquired Road.
    base = get_in(gauge, ["particular", "three", "reliable"])
    developed = get_in(gauge, ["particular", "four", "developed"])

    if measure = ratio(base, developed, entered),
      do:
        Map.merge(measure, %{
          "source" => "UpstandingRegarding · acquired COB Gauge",
          "road" => source,
          "law" => "inverse native length"
        })
  end

  defp gauge_comparison(_, _), do: nil

  defp table(reference) do
    table = reference["table"]
    panel = table["panelComparison"]
    points = Enum.map(Enum.take(panel["local"], 4), &canonical_coordinates/1)
    [low_u, high_u] = points |> Enum.map(&hd/1) |> Enum.min_max() |> Tuple.to_list()
    {low_v, high_v} = points |> Enum.map(&Enum.at(&1, 1)) |> Enum.min_max()
    middle_v = (low_v + high_v) / 2
    middle = [[low_u, middle_v, 0], [(low_u + high_u) / 2, middle_v, 0], [high_u, middle_v, 0]]

    length =
      (points ++ [hd(points)])
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.reduce(0.0, fn [a, b], length -> length + norm(sub(a, b)) end)

    basis = Enum.map(panel["tableBasis"], &canonical_coordinates/1)
    origin = canonical_coordinates(table["table"])

    %{
      "id" => "table/" <> digest({table["door"], origin, basis, panel["panelIndex"], points}),
      "source" => table["tableSource"],
      "origin" => origin,
      "basis" => basis,
      "door" => table["door"],
      "points" => points,
      "panel" => panel["panelIndex"],
      "inverseResidual" => panel["maximumInverseResidual"],
      "middleTrace" => middle,
      "contourLength" => length,
      "depthRequiredForInverse" => true,
      "mountedTarget" => panel["appointedMaterialPlacement"],
      "extent" => @span
    }
  end

  # JSON readers can distinguish negative zero even though it denotes the same local point.
  defp canonical_coordinates(values), do: Enum.map(values, &if(&1 == 0, do: 0, else: &1))

  defp proposal(%{"draftDigest" => revision, "from" => turn}, prior) when is_binary(revision) do
    %{
      "id" => "jacket/prospect/" <> digest({turn, revision}),
      "turn" => turn + 1,
      "revision" => revision,
      "predecessor" => prior && prior["id"],
      "disposition" => "prospective"
    }
  end

  defp proposal(_, _), do: nil

  defp shimmer(census, cell, reference, still) do
    seed = digest({census["sourceDigest"], get_in(reference, ["acquired", "road"])})

    faces =
      Enum.map(cell["faces"], fn face ->
        <<sample::unsigned-integer-size(16), _::binary>> =
          :crypto.hash(:sha256, seed <> face["interface"])

        %{
          "id" => face["id"],
          "interface" => face["interface"],
          "neighbor" => face["neighbor"],
          "phase" => sample / 65_536
        }
      end)

    %{
      "seed" => seed,
      "cage" => cell["id"],
      "faces" => faces,
      "still" => still,
      "law" => "0.45 + 0.30 * cos(2π * (sample phase + shared-face phase))",
      "periodMs" => 2400,
      "precedent" => "round-eleven-stage.md · deterministic PIVOTING comparison"
    }
  end

  defp status(office, disposition, refusal \\ nil),
    do: %{"office" => office, "status" => disposition, "refusal" => refusal}

  defp tone_profile(data) do
    with {:ok, hz} <- number(data["hz"]),
         true <- hz >= 80 and hz <= 880,
         {:ok, level} <- number(data["level"]),
         true <- level >= 0 and level <= 10 do
      {:ok,
       %{"hz" => hz, "level" => level / 100, "source" => "explicit Human tone and output level"}}
    else
      _ -> :error
    end
  end

  defp point_index(value) when is_binary(value) and byte_size(value) <= 2,
    do: Integer.parse(value)

  defp point_index(_), do: :error

  defp number(value) when is_binary(value) and byte_size(value) <= 24 do
    case Float.parse(value) do
      {number, ""} -> {:ok, number}
      _ -> :error
    end
  end

  defp number(value) when is_number(value), do: {:ok, value}
  defp number(_), do: :error

  defp digest(term),
    do: term |> :erlang.term_to_binary([:deterministic]) |> FurnishingSurface.digest()
end
