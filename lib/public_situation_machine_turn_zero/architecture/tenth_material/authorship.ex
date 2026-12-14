defmodule PublicSituationMachineTurnZero.Architecture.TenthMaterial.Authorship do
  @moduledoc """
  Projects ordinary Fieldside authorship onto its registered ROOMING and compares
  the same material on the indexed Diagonal B Road, within the private PRETEND.
  """

  alias PublicSituationMachineTurnZero.Architecture.{Composition, NinthConjoint}
  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference

  @docs Path.expand("../../../../docs/architecture", __DIR__)
  @origin_path Path.join(@docs, "constitutional-invariants/expectations.json")
  @atlas_path Path.join(@docs, "inspectioning/machine-atlas/third/measurements.json")
  @joints_path Path.join(@docs, "inspectioning/machine-atlas/third/joints-witness.json")
  @motor_path Path.join(@docs, "inspectioning/one-working-machine/motor-witness.json")
  @operating_path Path.join(@docs, "inspectioning/one-working-machine/operating-witness.json")
  @external_resource @origin_path
  @external_resource @atlas_path
  @external_resource @joints_path
  @external_resource @motor_path
  @external_resource @operating_path

  @origin File.read!(@origin_path) |> Jason.decode!()
  @atlas File.read!(@atlas_path) |> Jason.decode!()
  @joints File.read!(@joints_path) |> Jason.decode!()
  @motor File.read!(@motor_path) |> Jason.decode!()
  @operating File.read!(@operating_path) |> Jason.decode!()
  @source_room hd(@atlas["reinspection"]["roomings"])
  @profile [
    @operating["route"]["profile"]["width"] / 2,
    @operating["route"]["profile"]["thickness"] / 2
  ]
  @native_refusal Enum.at(@operating["nativePoses"], 24)["refusal"]
  @seam @joints["seam"]
  @chart_z Enum.at(@motor["composition"]["monitor"]["origin"], 2)
  @literal_marking @motor["composition"]["tube"]["marking"]
  @room "rooming:pretend/01"
  @pocket @room <> "/pocketing/01"
  @turn @room <> "/TURN/pocket/2"
  @field_source "composition.json#/things/id=chair"
  @seat_source "composition.json#/things/id=seat"
  @world_basis [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
  @cob "THIS ONE NEVER-ENDING BOBBINING STRINGING THING"
  @law "CI-139 · directed quarter-circle/1"
  @wedging_registration "twelfth-signed-wedging/1"
  @quarter :math.pi() / 4
  @regions %{
    "center" => {"Center", [0, 0]},
    "above" => {"Above · +HALF", [0, 0.5]},
    "below" => {"Below · −HALF", [0, -0.5]},
    "toward" => {"Toward · +HALF", [0.5, 0]},
    "from" => {"From · −HALF", [-0.5, 0]}
  }

  def regions do
    Enum.map(~w(center above below toward from), fn id ->
      {name, _} = Map.fetch!(@regions, id)
      {name, id}
    end)
  end

  def field_source, do: @field_source
  def inkwell, do: @joints["needle"]["inkwell"]

  def build(input, number, earlier, revision \\ 1)

  def build(
        %{"name" => name, "where" => where, "words" => words, "region" => region} = fields,
        number,
        earlier,
        revision
      )
      when is_integer(revision) and revision > 0 do
    with :ok <- validate(name, where, words),
         {:ok, field, source_path} <- field_address(fields["field"]),
         {:ok, {region_name, selection}} <- Map.fetch(@regions, region),
         {:ok, snapshot} <- Composition.fetch(),
         %{"road" => reference, "measures" => %{"cross" => cross, "crossing" => crossing}} <-
           NinthConjoint.geometry(),
         {:ok, wedging} <- wedging(fields, cross, crossing, reference),
         %{"paths" => paths, "anchor" => anchor} = registered <-
           Enum.find(snapshot["things"], &(&1["id"] == field)) do
      term = @pocket <> "/term/" <> Integer.to_string(number)
      source = term <> "/authored-string"
      material = "room-string/" <> Integer.to_string(number)
      predecessor = previous(List.last(earlier))
      marks = String.graphemes(words)
      placement = projection(length(marks))
      road = road(reference, predecessor)
      start = prior_extent(earlier)
      final = start + placement["developed"]

      cond do
        placement["projected"] + 1.5 > @source_room["limit"] - 0.10 ->
          {:error, :pocket_limit}

        final > road["length"] ->
          {:error, :road_limit}

        true ->
          deposit = reservations(term, road, placement, marks, start)

          prospect = %{
            "office" => "TWO · prospective Chaining FOR Standing",
            "ordinal" => number,
            "term" => term,
            "material" => material,
            "source" => source,
            "text" => words,
            "revision" => revision,
            "room" => @room,
            "pocket" => @pocket,
            "turn" => @turn,
            "frame" => "restep-frame/1",
            "road" => road,
            "placement" => Map.drop(placement, ["chart"]),
            "sixth" => sixth(),
            "seventh" => %{
              "source" => source,
              "revision" => revision,
              "material" => material,
              "chart" => placement["chart"],
              "profile" => @profile,
              "signed" => Map.take(placement["chart"], ["axis", "across", "binormal"]),
              "reservationMeasure" => placement["developed"]
            },
            "fieldside" => %{
              "observation" => field,
              "source" => source_path,
              "sourceRevision" => snapshot["revision"],
              "sourcePaths" => paths,
              "sourceOrientation" => @world_basis,
              "location" => anchor,
              "region" =>
                region_id(
                  field,
                  source_path,
                  region_name,
                  selection,
                  paths,
                  cross,
                  snapshot["revision"]
                ),
              "inputRegion" => region,
              "name" => name,
              "hereHere" => where,
              "words" => words,
              "predecessor" => predecessor,
              "room" => @room,
              "pocket" => @pocket
            },
            "pointer" => %{
              "aperture" => cross["id"],
              "extent" => placement["projected"],
              "head" => placement["head"],
              "tail" => placement["tail"],
              "interval" => [1.5, 1.5 + placement["projected"]],
              "availableRoad" => road["length"]
            },
            "zeroeth" => zeroeth(term, material, words, revision),
            "accounts" => accounts(road, placement, source, words, deposit, final, revision),
            "earlier" => Enum.map(earlier, &previous/1),
            "receipt" => nil,
            "actualAcquisitionDelta" => 0
          }

          {:ok, prospect |> Map.merge(wedging) |> placementing(registered, snapshot["revision"])}
      end
    else
      :error -> {:error, :region}
      {:error, :fields} -> {:error, :fields}
      {:error, :wedging} -> {:error, :wedging}
      {:error, :field_source} -> {:error, :field_source}
      _ -> {:error, :source}
    end
  end

  def build(_, _, _, _), do: {:error, :fields}

  def rehearse(draft, changes, earlier) do
    previous_inputs = inputs(draft)

    with {:ok, changes} <- rehearsal_changes(previous_inputs, changes),
         {:ok, ^draft} <- build(previous_inputs, draft["ordinal"], earlier, draft["revision"]) do
      next_inputs = Map.merge(previous_inputs, changes)
      revision = draft["revision"] + if(next_inputs == previous_inputs, do: 0, else: 1)
      build(next_inputs, draft["ordinal"], earlier, revision)
    else
      {:error, :reference_changed} = error -> error
      _ -> {:error, :source}
    end
  end

  defp rehearsal_changes(%{registered_purchase: _}, %{"wedging" => choice})
       when choice != "particular",
       do: {:error, :reference_changed}

  defp rehearsal_changes(_inputs, changes), do: {:ok, Map.take(changes, ~w(words wedging))}

  def qualify(draft, earlier) do
    case build(inputs(draft), draft["ordinal"], earlier, draft["revision"]) do
      {:ok, exact} when exact == draft ->
        qualified =
          draft
          |> put_in(
            ["accounts", "chaining", "disposition"],
            "resolved for the same qualified TERM"
          )
          |> put_in(["accounts", "road", "disposition"], "qualified developed Road comparison")
          |> Map.merge(%{
            "office" => "FIVE · qualified computational PRETEND Standing",
            "disposition" => "qualified computational PRETEND",
            "cob" => "AI:cob",
            "rezippered" => true,
            "physicalPassage" => %{
              "station" => 24,
              "margin" => Float.round(@native_refusal["margin"], 2),
              "sourceMargin" => @native_refusal["margin"],
              "obstacle" => @native_refusal["solid"]
            }
          })

        {:ok, qualified}

      {:error, reason} ->
        {:error, reason}

      _ ->
        {:error, :source}
    end
  end

  defp inputs(draft) do
    %{
      "name" => draft["fieldside"]["name"],
      "where" => draft["fieldside"]["hereHere"],
      "words" => draft["text"],
      "region" => draft["fieldside"]["inputRegion"]
    }
    |> restore_wedging(draft)
    |> restore_field(draft)
  end

  defp restore_field(inputs, %{"fieldside" => %{"observation" => "seat"}}),
    do: Map.put(inputs, "field", "seat")

  defp restore_field(inputs, _), do: inputs

  defp field_address(nil), do: {:ok, "chair", @field_source}
  defp field_address("chair"), do: {:ok, "chair", @field_source}
  defp field_address("seat"), do: {:ok, "seat", @seat_source}
  defp field_address(_), do: {:error, :field_source}

  defp placementing(prospect, %{"id" => "seat"} = seat, revision) do
    placement = %{
      "thing" => seat["id"],
      "source" => @seat_source,
      "sourceRevision" => revision,
      "nativeOrigin" => get_in(seat, ["frame", "origin"]),
      "surface" => seat["paths"],
      "office" => "The originating Human furnishes the exact Traversaling Seat OVER ACROSS",
      "seam" => %{"between" => [2, 3], "reference" => "constitutional:seam"},
      "footingOpportunity" => %{
        "extent" => 0.5,
        "station" => 12,
        "source" => "operating-witness.json#/assembly/footings/0",
        "qualification" => "prospective-only"
      }
    }

    Map.put(prospect, "placementing", placement)
  end

  defp placementing(prospect, _registered, _revision), do: prospect

  defp wedging(%{registered_purchase: reference}, cross, crossing, road) do
    case reference do
      %{"id" => id, "address" => [u, v] = address, "hereHere" => here_here}
      when is_binary(id) and is_number(u) and is_number(v) ->
        if cross["id"] == here_here && SeventeenthReference.bounded_address?(address) do
          witness =
            wedging_witness("particular", "Appointed HERE-HERE", address, cross, crossing, road)

          {:ok, put_in(witness, ["wedging", "purchase"], reference)}
        else
          {:error, :wedging}
        end

      _ ->
        {:error, :wedging}
    end
  end

  defp wedging(%{"wedging" => choice}, cross, crossing, road) do
    case Map.fetch(@regions, choice) do
      {:ok, {label, address}} ->
        {:ok, wedging_witness(choice, label, address, cross, crossing, road)}

      :error ->
        {:error, :wedging}
    end
  end

  defp wedging(_historical_fields, _cross, _crossing, _road), do: {:ok, %{}}

  defp wedging_witness(choice, label, address, cross, crossing, road) do
    %{
      "registration" => @wedging_registration,
      "wedging" => %{
        "choice" => choice,
        "label" => label,
        "address" => address,
        "anchor" => signed_anchor(cross, address),
        "bearing" => "XT TOWARD YT FROM HERE OVER ACROSS",
        "cross" => wedging_chart(cross, address),
        "crossing" => wedging_chart(crossing, address),
        "road" =>
          Map.take(
            road,
            ~w(id source revision frame bearing origin from toward axis length unit index interval)
          ),
        "disposition" => "Bounded signed PRETEND · installed chart join YELLOW"
      }
    }
  end

  defp wedging_chart(chart, address) do
    chart
    |> Map.take(~w(id source revision center width basis corners))
    |> Map.put("anchor", signed_anchor(chart, address))
  end

  defp signed_anchor(%{"center" => center, "basis" => [u_axis, v_axis | _]}, [u, v]) do
    add(center, add(scale(u_axis, u), scale(v_axis, v)))
  end

  defp restore_wedging(inputs, %{"wedging" => %{"choice" => "particular", "purchase" => purchase}}),
       do: Map.merge(inputs, %{"wedging" => "particular", registered_purchase: purchase})

  defp restore_wedging(inputs, %{"wedging" => %{"choice" => choice}}),
    do: Map.put(inputs, "wedging", choice)

  defp restore_wedging(inputs, _legacy), do: inputs

  defp validate(name, where, words) do
    if field?(name, 40, 320) and field?(where, 80, 640) and field?(words, 64, 512),
      do: :ok,
      else: {:error, :fields}
  end

  defp field?(value, length, limit) do
    is_binary(value) and byte_size(value) <= limit and String.valid?(value) and
      String.trim(value) != "" and String.length(value) <= length
  end

  @doc "The inherited /01 TERM 1 Pointer chart, with existing Toes bound to accepted occurrence addresses."
  def pointer_reading(marks) when is_list(marks) and marks != [] do
    placement = projection(length(marks))

    if placement["projected"] + 1.5 > @source_room["limit"] - 0.10 do
      {:error, "The accepted marks exceed the registered Pointer span."}
    else
      count = length(marks)
      head = placement["head"]
      tail = placement["tail"]

      positions =
        Enum.with_index(marks, fn mark, index ->
          leading = index / count
          trailing = (index + 1) / count

          %{
            "identity" => mark["identity"],
            "address" => mark["address"],
            "fraction" => [leading, trailing],
            "leadingToe" => curve_at(placement["chart"], leading),
            "trailingToe" => curve_at(placement["chart"], trailing),
            "physicalStitching" => nil
          }
        end)

      {:ok,
       %{
         "source" => "TenthMaterial.Authorship.projection/1 · " <> @pocket <> "/term/1",
         "term" => @pocket <> "/term/1",
         "chart" => placement["chart"],
         "head" => head,
         "interimTail" => tail,
         "pointerInterval" => [1.5, 1.5 + placement["projected"]],
         "preparedSeventh" => %{
           "developed" => placement["developed"],
           "profile" => @profile,
           "path" => placement["path"]
         },
         "cage" => positions
       }}
    end
  end

  defp projection(mark_count) do
    head = @source_room["first"]
    axis = @source_room["u"]
    across = [0, 1, 0]
    [axis_x, _, axis_z] = axis
    length = :math.sqrt(:math.pow(0.045 * mark_count, 2) + :math.pow(0.14, 2))
    radius = length / :math.sqrt(2)
    sweep = 2 * @quarter
    tail = add(head, scale(axis, length))
    halfway = add(head, scale(axis, length / 2))

    chart = %{
      "law" => @law,
      "head" => head,
      "tail" => tail,
      "axis" => axis,
      "across" => across,
      "binormal" => [-axis_z, 0, axis_x],
      "center" => add(halfway, [0, -length / 2, 0]),
      "halfway" => halfway,
      "length" => length,
      "radius" => radius,
      "sweep" => sweep,
      "developed" => radius * sweep,
      "deviation" => length / 2 * :math.tan(:math.pi() / 8),
      "sign" => 1
    }

    %{
      "head" => head,
      "tail" => tail,
      "projected" => length,
      "chord" => length,
      "developed" => chart["developed"],
      "map" => @law,
      "chart" => chart,
      "path" => Enum.map(0..8, &curve_at(chart, &1 / 8))
    }
  end

  defp curve_at(%{"head" => head}, address) when address == 0, do: head
  defp curve_at(%{"tail" => tail}, address) when address == 1, do: tail

  defp curve_at(chart, address) do
    beta = @quarter * (1 - 2 * address)
    along = chart["radius"] * (:math.sin(@quarter) - :math.sin(beta))
    rise = chart["radius"] * (:math.cos(beta) - :math.cos(@quarter))
    add(chart["head"], add(scale(chart["axis"], along), scale(chart["across"], rise)))
  end

  defp region_id(field, source, name, [u, v] = selected, paths, cross, revision) do
    extents =
      paths
      |> Enum.concat()
      |> Enum.zip()
      |> Enum.map(&(&1 |> Tuple.to_list() |> Enum.min_max()))

    [{low_x, high_x}, {low_y, high_y}, {low_z, high_z}] = extents
    [cross_u, cross_v | _] = cross["basis"]

    %{
      "id" => field <> "/selection",
      "label" => name,
      "address" => selected,
      "source" => source,
      "revision" => revision,
      "cross" => add(cross["center"], add(scale(cross_u, u), scale(cross_v, v))),
      "world" => [
        (low_x + high_x + u * (high_x - low_x)) / 2,
        (low_y + high_y + v * (high_y - low_y)) / 2,
        (low_z + high_z) / 2
      ]
    }
  end

  defp road(reference, predecessor) do
    Map.merge(reference, %{
      "id" => @turn <> "/diagonal-B",
      "geometry" => reference["id"],
      "bearing" => "XT TOWARD YT FROM HERE",
      "turn" => @turn,
      "predecessor" => predecessor,
      "measure" => "developed arclength of the bounded straight Road B comparison",
      "installedDeveloped" => nil,
      "footing" => %{
        "id" => "restep-frame/1/footing-reference/12",
        "station" => 12,
        "section" => "snail:coil/12",
        "local" => @operating["appointments"]["footingTurn"],
        "disposition" => "inherited signed Footing availability"
      }
    })
  end

  defp sixth do
    circle = @origin["circle"]

    %{
      "id" => circle["id"],
      "center" => circle["groundwardComparison"],
      "basis" => circle["basis"],
      "revision" => @origin["revision"]
    }
  end

  defp zeroeth(term, material, text, revision) do
    square = @origin["squares"]

    %{
      "id" => square["zeroeth"],
      "from" => square["comparisonHere"],
      "toward" => square["comparisonNext"],
      "direction" => scale([0, 1, 1], 1 / :math.sqrt(2)),
      "term" => term,
      "turn" => @turn,
      "cob" => @cob,
      "currentLocalMoment" => "FROM WITHIN THIS OUR CURRENT LOCAL MOMENT",
      "provenance" => [
        %{
          "revision" => revision,
          "source" => term <> "/authored-string",
          "material" => material,
          "text" => text
        }
      ],
      "regardingRequiresOriginalOccasion" => false
    }
  end

  defp prior_extent([]), do: 0

  defp prior_extent(earlier) do
    get_in(List.last(earlier), ["accounts", "road", "occupied"])
  end

  defp previous(nil), do: nil
  defp previous(entry), do: Map.take(entry, ["term", "revision", "material", "turn"])

  defp reservations(term, road, placement, marks, start) do
    count = length(marks)

    Enum.with_index(marks, fn mark, i ->
      char_id = term <> "/character/" <> Integer.to_string(i + 1)
      first = i / count
      last = (i + 1) / count
      low = start + placement["developed"] * first
      high = start + placement["developed"] * last

      %{
        "id" => term <> "/space/" <> Integer.to_string(i + 1),
        "mark" => char_id,
        "character" => mark,
        "ordinal" => i,
        "allocation" => "ONE-CUBICAL source address",
        "addresses" => [first, last],
        "roadId" => road["id"],
        "unit" => road["unit"],
        "interval" => [low, high],
        "leadingToe" => toe(char_id <> "/leading-toe", first, low, placement, road),
        "trailingToe" => toe(char_id <> "/trailing-toe", last, high, placement, road),
        "physicalStitching" => nil
      }
    end)
  end

  defp toe(id, address, distance, placement, road) do
    %{
      "id" => id,
      "source" => curve_at(placement["chart"], address),
      "road" => between(road["from"], road["toward"], distance / road["length"])
    }
  end

  defp accounts(road, placement, source, words, deposit, occupied, revision) do
    %{
      "road" => %{
        "chart" => road["id"],
        "unit" => road["unit"],
        "occupied" => occupied,
        "union" => [[0, occupied]],
        "residual" => road["length"] - occupied,
        "disposition" => "available and prospective Road comparison",
        "carriage" => %{
          "source" => @literal_marking["sourceID"],
          "upperLoop" => @literal_marking["upperLoop"]
        }
      },
      "stringing" => %{
        "office" => @cob <> " IS THE COB",
        "cob" => @cob,
        "appointedComparison" => "ONE-AND-A-HALF",
        "originatingLine" => source,
        "course" => line_course(),
        "head" => placement["head"],
        "terminalTail" => placement["tail"],
        "initialStock" => nil,
        "issued" => nil,
        "outstanding" => nil,
        "supported" => nil,
        "retained" => nil,
        "gathered" => nil
      },
      "authored" => %{
        "office" => "Human IN-Stringing-Mentings",
        "source" => source,
        "text" => words,
        "revision" => revision,
        "projected" => placement["projected"],
        "developed" => placement["developed"],
        "head" => placement["head"],
        "interimTail" => placement["tail"]
      },
      "chaining" => %{
        "office" => "Globular reservations FOR Projectioning",
        "reservations" => deposit,
        "disposition" => "prospective",
        "acquisition" => false
      },
      "navigation" => %{
        "office" => "NAV-STEPPING · Regarding on the furnished geometry",
        "bearing" => "ALONG THROUGH",
        "materialCharge" => nil
      }
    }
  end

  defp line_course do
    line = @seam["string"]
    chart_z = @chart_z
    segments = Enum.chunk_every(line, 2, 1, :discard)

    [from, toward] =
      Enum.find(segments, fn [[_, _, a], [_, _, b]] -> (a - chart_z) * (b - chart_z) < 0 end)

    [_, _, from_z] = from
    [_, _, toward_z] = toward

    %{
      "source" => "joints-witness.json#/seam/string",
      "points" => line,
      "seamPoint" => between(from, toward, (chart_z - from_z) / (toward_z - from_z)),
      "developedComparison" =>
        Enum.reduce(segments, 0, fn [a, b], sum ->
          sum + :math.sqrt(Enum.sum(Enum.zip_with(a, b, fn x, y -> :math.pow(x - y, 2) end)))
        end)
    }
  end

  defp between(from, toward, fraction),
    do: add(from, scale(Enum.zip_with(toward, from, &Kernel.-/2), fraction))

  defp add(first, second), do: Enum.zip_with(first, second, &Kernel.+/2)
  defp scale(vector, coefficient), do: Enum.map(vector, &(&1 * coefficient))
end
