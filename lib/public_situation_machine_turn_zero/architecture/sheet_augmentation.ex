defmodule PublicSituationMachineTurnZero.Architecture.SheetAugmentation do
  @moduledoc "Turn-bound EN-VOLUMING, local exchange evidence, and exact sheet custody."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, norm: 1, scale: 2, unit: 1, cross: 2]

  @operations ~w(sheet_appoint sheet_panel sheet_fashion sheet_return sheet_offer sheet_withdraw)
  @tolerance 0.00001
  @schema "psm/sheet/1"

  def operations, do: @operations
  def profile(cards), do: cards["augmentation"] || %{}
  def appointment(cards), do: profile(cards)["appointed"] == true
  def current(cards), do: get_in(profile(cards), ["drafts", profile(cards)["selected"]])
  def tolerance, do: @tolerance

  def panels(side), do: waistband(side).squares

  def wedges(side), do: Enum.map(waistband(side).wedges, & &1["edges"])

  def waistband(side) do
    sacral = CardRelationings.continuing()["pivot"]["sacral"]
    [first | following] = CardRelationings.source()["squares"]
    offices = ["CLASPING", "UN-CLASPING", "COMMON ONWARD"]
    local = fn square -> Enum.map(square["boundary"], &sub(&1, square["center"])) end
    place = fn path -> Enum.map(path, &CardRelationings.point(add(sacral, &1), side)) end
    first_local = local.(first)

    {transitions, _} =
      Enum.zip(following, offices)
      |> Enum.with_index(1)
      |> Enum.map_reduce({first_local, first_local}, fn {{next, office}, index}, {from, native} ->
        toward = local.(next)
        offsets = Enum.zip_with(toward, native, &sub/2)
        received = Enum.zip_with(from, offsets, &add/2)
        edges = Enum.zip_with(place.(from), place.(received), &[&1, &2])
        wedge = %{"office" => office, "from" => index - 1, "toward" => index, "edges" => edges}
        {{panel(next, place.(received), index, sacral, side, office), wedge}, {received, toward}}
      end)

    {squares, wedges} = Enum.unzip(transitions)

    %{
      squares: [panel(first, place.(first_local), 0, sacral, side, nil) | squares],
      wedges: wedges
    }
  end

  defp panel(square, received, index, sacral, side, wedge) do
    %{
      "index" => index,
      "office" => square["office"],
      "native" => square["boundary"],
      "waistband" => received,
      "center" => CardRelationings.point(sacral, side),
      "fromWedge" => wedge
    }
  end

  def command(
        %{"developed_pretend" => true} = cards,
        "A",
        operation,
        %{"holding" => holding} = data
      )
      when is_binary(holding) do
    case TheatreStanding.current_turn(cards) do
      %{"index" => index, "ship" => ^holding} = turn when index >= 9 ->
        change(cards, profile(cards), turn, operation, data)

      _ ->
        {:error, "Recover the signed developed Holding through TURN NINE."}
    end
  end

  def command(_, _, _, _),
    do: {:error, "The originating signed Face appoints and fashions this Sheet."}

  defp change(cards, profile, _turn, "sheet_appoint", _),
    do: saved(cards, Map.put(profile, "appointed", true), "READY AUGMENTING · Three.js", %{})

  defp change(cards, profile, %{"index" => turn}, "sheet_panel", %{"index" => n})
       when n in 0..3 do
    panel = Enum.at(panels("A"), n)

    cards =
      case get_in(cards, ["theatre_standing", "election"]) do
        %{"from" => from, "waistband" => _} when from == turn ->
          put_in(cards, ["theatre_standing", "election", "waistband"], panel)

        _ ->
          cards
      end

    saved(cards, Map.put(profile, "panel", n), "Waistband Resolutioning FOR UPSTAGING", panel)
  end

  defp change(cards, %{"appointed" => true} = profile, turn, "sheet_fashion", data) do
    with nil <- ClaspedPassage.active(cards),
         true <- data["prior"] == (profile["selected"] || ""),
         {:ok, [width, length, thickness]} <-
           measures(data, ~w(width length thickness), {0.01, 4}),
         {:ok, [out, up, across]} <- measures(data, ~w(out up across), {-4, 4}),
         true <- data["pair"] in ~w(out-up up-across across-out),
         true <- is_binary(data["color"]) && data["color"] =~ ~r/\A#[0-9a-fA-F]{6}\z/ do
      id = "sheet/" <> Integer.to_string(cards["sequence"] + 1)
      origin = TheatreStanding.referent("table")
      panel = Enum.at(panels("A"), profile["panel"] || 0)
      [a, b, _, d | _] = panel["native"]
      xt = unit(sub(b, a))
      yt = unit(sub(d, a))
      normal = unit(cross(xt, yt))
      zero = Bearingings.zeroeth("A")
      direction = CardThreshold.source()["direction"]
      out_vector = scale(direction["out"]["bearing"], out)
      up_vector = scale(direction["up"]["bearing"], up)
      across_vector = scale(zero["axis"], across)

      positions = %{
        "out" => add(origin, out_vector),
        "up" => add(origin, up_vector),
        "across" => add(origin, across_vector)
      }

      [first, second] = String.split(data["pair"], "-")
      location = origin |> add(out_vector) |> add(up_vector) |> add(across_vector)

      points =
        for x <- [0, width], y <- [0, length], z <- [0, thickness] do
          location |> add(scale(xt, x)) |> add(scale(yt, y)) |> add(scale(normal, z))
        end

      projection = TheatreStanding.elected_projection(cards, turn)

      sheet = %{
        "schema" => @schema,
        "id" => id,
        "precedingSheet" => profile["selected"],
        "holding" => data["holding"],
        "turn" => turn["index"],
        "anchor" => turn["anchored"]["index"],
        "aperture" => turn["aperture"],
        "frame" => turn["plane"],
        "surface" => origin,
        "zeroeth" => zero,
        "directionSource" => direction,
        "panel" => panel,
        "upstagingBasis" => [xt, yt, normal],
        "election" => projection && projection.election,
        "particularizations" => %{"out" => out, "up" => up, "across" => across},
        "bar" => %{
          "pair" => [first, second],
          "points" => [positions[first], positions[second]],
          "extent" => norm(sub(positions[first], positions[second]))
        },
        "ordered" => %{
          "out-up" => [
            origin,
            add(origin, out_vector),
            origin |> add(out_vector) |> add(up_vector)
          ],
          "up-out" => [
            origin,
            add(origin, up_vector),
            origin |> add(up_vector) |> add(out_vector)
          ]
        },
        "dimensions" => [width, length, thickness],
        "placement" => location,
        "material" => %{"color" => String.downcase(data["color"])},
        "vertices" => points,
        "exchange" => %{},
        "standing" => "STAGING FOR STANDING",
        "conditional" => %{
          "if" => "local exchange verified and existing Motor qualifies",
          "then" => "offer this exact Sheet"
        }
      }

      next =
        profile
        |> Map.put("selected", id)
        |> Map.update("drafts", %{id => sheet}, &Map.put(&1, id, sheet))

      saved(cards, next, "EN-VOLUMING · prospective Sheet", sheet)
    else
      _ ->
        {:error,
         "Recover the current prospect, finish its CLASPED passage, and use finite sizes, offsets and colour within the registered frame."}
    end
  end

  defp change(cards, profile, turn, "sheet_return", %{"id" => id, "formats" => formats}) do
    with %{"id" => ^id, "turn" => index, "standing" => "STAGING FOR STANDING"} = sheet <-
           current(cards),
         true <- index == turn["index"],
         %{"glb" => glb, "gltf" => gltf} when map_size(formats) == 2 <- formats,
         {:ok, a} <- compare(sheet["vertices"], glb),
         {:ok, b} <- compare(sheet["vertices"], gltf) do
      verified = Map.put(sheet, "exchange", %{"glb" => a, "gltf" => b, "tolerance" => @tolerance})

      saved(
        cards,
        put_in(profile, ["drafts", id], verified),
        "Local geometric return FOR Regarding",
        Map.take(verified, ~w(id exchange))
      )
    else
      _ ->
        {:error,
         "The returned geometry differs from the exact staged Sheet or its originating TURN."}
    end
  end

  defp change(cards, profile, turn, "sheet_offer", %{"id" => id} = data) do
    with %{
           "id" => ^id,
           "turn" => index,
           "exchange" => %{"glb" => _, "gltf" => _},
           "standing" => "STAGING FOR STANDING"
         } = sheet <- current(cards),
         true <- index == turn["index"],
         %{} = appointed <- get_in(profile_election(cards, turn), [:election]),
         true <- sheet["election"] == appointed,
         nil <- Enum.find(cards["versions"], &(&1["id"] == id)) do
      piece = %{
        "id" => id,
        "text" => "Sheet " <> id,
        "head" => "Sheet",
        "occasion" => cards["sequence"] + 1,
        "source" => @schema,
        "rooming" => cards["rooming"],
        "sheet" => sheet,
        "furnishing" => TraversalingPurchase.material_course(cards)
      }

      candidate = cards |> Map.put("piece", piece) |> Map.update!("versions", &[piece | &1])

      with {:ok, staged, record} <- ClaspedPassage.stage(candidate, data) do
        next = put_in(profile, ["drafts", id, "standing"], "OFFERED TO THE MOTOR")
        saved(staged, next, "Offer the exact Sheet to the CLASPED Motor", record)
      end
    else
      _ ->
        {:error,
         "Recover the exact exchanged Sheet and its recorded Wall election before offering it."}
    end
  end

  defp change(cards, profile, _, "sheet_withdraw", %{"id" => id}) do
    case current(cards) do
      %{"id" => ^id, "standing" => "STAGING FOR STANDING"} ->
        next =
          profile
          |> put_in(["drafts", id, "standing"], "RELINQUISHED PROSPECT")
          |> Map.delete("selected")

        saved(cards, next, "Relinquish prospective Sheet", %{"id" => id})

      _ ->
        {:error, "Only a prospective Sheet can be relinquished here."}
    end
  end

  defp change(_, _, _, _, _),
    do: {:error, "Appoint the affordmenting and recover the exact prospective Sheet."}

  defp profile_election(cards, turn), do: TheatreStanding.elected_projection(cards, turn)

  defp saved(cards, profile, thing, reading),
    do: {:ok, Map.put(cards, "augmentation", profile), thing, reading}

  def advance(cards, %{"material" => id, "standing" => standing}) do
    if get_in(cards, ["augmentation", "drafts", id]) do
      put_in(cards, ["augmentation", "drafts", id, "standing"], standing)
    else
      cards
    end
  end

  def advance(cards, _), do: cards

  def compare(expected, returned) when is_list(returned) and length(returned) == 8 do
    if Enum.all?(returned, fn
         [x, y, z] -> Enum.all?([x, y, z], &(is_number(&1) and abs(&1) <= 1000))
         _ -> false
       end) do
      max_distance =
        [
          for(p <- expected, do: nearest(p, returned)),
          for(p <- returned, do: nearest(p, expected))
        ]
        |> List.flatten()
        |> Enum.max()

      if max_distance <= @tolerance, do: {:ok, max_distance}, else: {:error, :geometry_changed}
    else
      {:error, :vertices}
    end
  end

  def compare(_, _), do: {:error, :vertices}

  defp nearest(point, all), do: Enum.min_by(all, &norm(sub(point, &1))) |> sub(point) |> norm()

  defp measures(data, keys, {min, max}) do
    Enum.reduce_while(keys, {:ok, []}, fn key, {:ok, values} ->
      case data[key] do
        value when is_binary(value) ->
          case Float.parse(value) do
            {number, ""} when number >= min and number <= max ->
              {:cont, {:ok, values ++ [number]}}

            _ ->
              {:halt, :error}
          end

        _ ->
          {:halt, :error}
      end
    end)
  end
end
