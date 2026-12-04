defmodule PublicSituationMachineTurnZero.Architecture.CardMotor do
  @moduledoc "Signed inherited Card faces and the non-consequential personal Theatre register."

  @path Path.expand("../../../priv/grounding/twentieth/card-sources.json", __DIR__)
  @filing_path Path.expand("../../../priv/grounding/eighteenth/configurationings.json", __DIR__)
  @external_resource @path
  @external_resource @filing_path
  @source @path |> File.read!() |> Jason.decode!()
  @filing @filing_path |> File.read!() |> Jason.decode!()
  @cards Map.new(@filing["configuration"], &{{&1["ordinal"], &1["course"]}, &1})
  @rest %{
    "waist" => 0,
    "cross" => 0,
    "eye" => "seated",
    "distance" => 1.0,
    "held" => nil,
    "history" => nil
  }

  def source, do: @source

  def initial do
    %{
      "ordinal" => 0,
      "engaged" => false,
      "apron" => false,
      "volume" => false,
      "reservation" => %{"head" => nil, "terminal" => "YT far Wall", "terminalPin" => nil},
      "piece" => nil,
      "filing" => nil,
      "versions" => [],
      "tunnel" => false,
      "slice" => nil,
      "threshold" => "open for Regarding",
      "native" => %{},
      "sequence" => 0,
      "events" => [],
      "views" => %{"A" => @rest, "B" => @rest}
    }
  end

  def side(:tf), do: "B"
  def side(_), do: "A"
  def face(n, "A"), do: Map.fetch!(@cards, {n, "here"})
  def face(n, "B"), do: Map.fetch!(@cards, {n, "across"})

  def view(state, side) do
    optics = state["views"][side]
    earlier = Enum.find(state["events"], &(&1["occasion"] == optics["history"]))

    effective =
      if earlier do
        Map.merge(state, earlier["toward"])
      else
        state
      end

    card = face(effective["ordinal"], side)
    previous = if card["ordinal"] > 0, do: face(card["ordinal"] - 1, side)
    path = hd(card["paths"])
    origin = hd(path)
    target = List.last(path)
    bearing_target = Enum.find(path, &(&1 != origin))
    cob = if bearing_target, do: half_extent(origin, bearing_target)
    subject = @filing["things"][card["object"]]
    cross = @filing["things"]["cross"]
    handle = cross["paths"] |> List.last() |> hd()
    eye = if optics["eye"] == "carried", do: cross["point"], else: @source["pairedEyes"][side]

    %{
      card: card,
      previous: previous,
      counterpart: face(card["ordinal"], other(side)),
      from: %{
        seat: @source["pairedSeats"][side],
        eye: @source["pairedEyes"][side],
        purchase: @filing["things"]["sacral"]["point"]
      },
      toward: target,
      cob: %{upon: origin, toward: cob},
      history: earlier,
      optics: optics,
      state: effective,
      subject: subject,
      floor: @filing["things"]["gallery-floor"],
      handle: handle,
      eye: eye,
      steady: card["ordinal"] == 0,
      authority: "HELD"
    }
  end

  def command(state, role, operation, data) do
    side = side(role)
    before = snapshot(state)

    case change(state, role, side, operation, data) do
      {:ok, next, thing, reading} ->
        occasion = state["sequence"] + 1
        elected = face(next["ordinal"], side)

        event = %{
          "occasion" => occasion,
          "side" => side,
          "operation" => operation,
          "thing" => thing,
          "reference" => elected["id"],
          "source" => elected["source"],
          "rest" => face(0, side)["id"],
          "from" => before,
          "toward" => snapshot(next),
          "reading" => reading,
          "consequential" => false
        }

        {:ok, %{next | "sequence" => occasion, "events" => [event | state["events"]]}}

      error ->
        error
    end
  end

  defp snapshot(state),
    do:
      Map.take(
        state,
        ~w(ordinal engaged apron volume reservation piece filing tunnel slice threshold views)
      )

  defp changed(state, thing, reading \\ %{}), do: {:ok, state, thing, reading}

  defp change(state, _, _, "card", %{"ordinal" => n}) when n in 0..9,
    do:
      changed(
        %{state | "ordinal" => n, "engaged" => true, "slice" => nil, "tunnel" => false},
        "Card"
      )

  defp change(state, _, _, "chamber", _),
    do: changed(%{state | "engaged" => false}, "ROUNDABOUT Gallery")

  defp change(state, _, side, axis, %{"delta" => delta})
       when axis in ["waist", "cross"] and delta in [-90, -45, 45, 90] do
    if (axis == "waist" and abs(delta) == 90) or (axis == "cross" and abs(delta) == 45) do
      held = if axis == "waist", do: "cross", else: "waist"

      turned =
        update_in(state, ["views", side, axis], &(Integer.mod(&1 + delta + 180, 360) - 180))

      changed(turned, axis, %{
        "signedQuarterDegrees" => delta,
        "held" => held,
        "heldValue" => state["views"][side][held]
      })
    else
      {:error, "The appointed Bearing holds the other purchasing reference."}
    end
  end

  defp change(state, role, side, "distance", %{"delta" => "-0.25"}),
    do: change(state, role, side, "distance", %{"delta" => -0.25})

  defp change(state, role, side, "distance", %{"delta" => "0.25"}),
    do: change(state, role, side, "distance", %{"delta" => 0.25})

  defp change(state, _, side, "distance", %{"delta" => delta}) when delta in [-0.25, 0.25] do
    next = update_in(state, ["views", side, "distance"], &max(0.5, min(2.0, &1 + delta)))

    changed(next, "Pointing-able Thing", %{
      "magnification" => "geometrical comparison",
      "reach" => 0.5
    })
  end

  defp change(state, _, side, "eye", _) do
    elected = if state["views"][side]["eye"] == "seated", do: "carried", else: "seated"

    changed(put_in(state, ["views", side, "eye"], elected), "Circular Camera Eye", %{
      "held" => "FOUR"
    })
  end

  defp change(state, _, side, "hold", _) do
    optics = state["views"][side]

    held =
      if optics["held"],
        do: nil,
        else: %{
          "face" => face(state["ordinal"], side)["id"],
          "four" => @filing["things"]["here-square"]["point"],
          "waist" => optics["waist"]
        }

    changed(put_in(state, ["views", side, "held"], held), "FOUR reference", %{"held" => held})
  end

  defp change(state, _, _, "volume", _),
    do:
      changed(Map.put(state, "volume", !state["volume"]), "THE COMPUTATORIUM", %{
        "source" => "Native World EIGHT",
        "authority" => "Regarding"
      })

  defp change(state, _, _, "apron", _),
    do: changed(%{state | "apron" => !state["apron"]}, "Stage Apron")

  defp change(state, _, _, "slice", %{"index" => index}) when index in 0..3,
    do: changed(%{state | "slice" => index}, "Bellows Camera section", %{"index" => index})

  defp change(state, _, side, "tunnel", _) do
    read = view(state, side)

    changed(%{state | "engaged" => true, "tunnel" => true}, "Curving Bar", %{
      "upon" => read.cob.upon,
      "toward" => read.cob.toward,
      "reach" => 0.5,
      "passage" => "PRETEND · finite mounting YELLOW"
    })
  end

  defp change(state, :ft, "A", "file", %{"id" => id}) do
    case Enum.find(@filing["materials"], &(&1["id"] == id)) do
      nil ->
        {:error, "That File File has no inherited Aperture reference."}

      file ->
        changed(
          %{state | "filing" => Map.take(file, ~w(id title term turn source plane))},
          "File File · inherited Aperture"
        )
    end
  end

  defp change(state, :ft, "A", "fashion", %{"text" => text})
       when is_binary(text) and byte_size(text) in 1..4096 do
    if String.trim(text) == "" do
      {:error, "The Nozzle retains its interim Head until you furnish a semantical String."}
    else
      head = String.first(text)
      ordinal = state["sequence"] + 1

      piece = %{
        "text" => text,
        "head" => head,
        "occasion" => ordinal,
        "id" => "card-pretend/" <> Integer.to_string(ordinal),
        "source" => face(state["ordinal"], "A")["id"],
        "staging" => "STAGING FOR STANDING FROM DOWN UNDER"
      }

      next = %{
        state
        | "piece" => piece,
          "versions" => [piece | state["versions"]],
          "threshold" => "PRETEND"
      }

      changed(put_in(next, ["reservation", "head"], head), "Nozzle", %{
        "characters" => String.length(text)
      })
    end
  end

  defp change(%{"piece" => piece} = state, :ft, "A", "select", _) when is_map(piece),
    do:
      changed(
        %{state | "threshold" => "Selected TOWARD · consequential RE-STEP HELD"},
        "Tongue at the Threshold"
      )

  defp change(state, _, side, "history", %{"index" => index}) when is_integer(index) do
    if Enum.any?(state["events"], &(&1["occasion"] == index)) do
      changed(put_in(state, ["views", side, "history"], index), "Recorded occasion", %{
        "historicalOccasion" => index
      })
    else
      {:error, "That occasion has no registered Standing."}
    end
  end

  defp change(state, _, side, "return", _),
    do:
      changed(put_in(state, ["views", side], @rest), "AT REST Regarding", %{
        "held" => "Material and originating HERE"
      })

  defp change(state, _, side, "observe", %{
         "thing" => "Responsive Gallery · " <> _ = thing,
         "reading" => %{"toward" => next} = reading
       })
       when is_map(next) do
    native = Map.put(state["native"] || %{}, side, next)
    changed(Map.put(state, "native", native), thing, reading)
  end

  defp change(state, _, _, "observe", %{"thing" => thing, "reading" => reading})
       when is_binary(thing) and is_map(reading),
       do: changed(state, thing, reading)

  defp change(_, _, _, _, _),
    do:
      {:error,
       "This Affordmenting has no appointed consequential operation. RE-STEP and receipt are HELD."}

  def geometry(read) do
    state = read.state

    paths = [
      {"card", read.card["paths"]},
      {"cubical", @source["volume"]["paths"]},
      {"four", @filing["things"]["here-square"]["paths"]},
      {"cross", @filing["things"]["cross"]["paths"]}
    ]

    paths =
      case state["ordinal"] do
        0 ->
          paths ++
            [
              {"origin", @filing["things"]["sacral"]["paths"]},
              {"zeroeth", @filing["things"]["zero"]["paths"]}
            ]

        2 ->
          paths ++ [{"bar", @filing["things"]["bar"]["paths"]}]

        3 ->
          paths ++ [{"seam", @filing["things"]["seam"]["paths"]}]

        5 ->
          paths ++ [{"through", @filing["things"]["bridge"]["paths"]}]

        6 ->
          paths ++ [{"bow", [@source["bow"]["points"]]}, {"wall", [@source["wall"]["path"]]}]

        7 ->
          paths ++ [{"bow", [@source["bow"]["points"]]}]

        8 ->
          paths ++
            [{"bow", [@source["bow"]["points"]]}, {"glass", @filing["things"]["glass"]["paths"]}]

        9 ->
          paths ++
            [{"apron", [apron(state)]}, {"understage", @filing["things"]["understage"]["paths"]}]

        _ ->
          paths
      end

    paths =
      if state["tunnel"] && read.cob.toward,
        do:
          paths ++
            [
              {"pointing", [[read.cob.upon, read.cob.toward]]},
              {"bar", @filing["things"]["bar"]["paths"]}
            ],
        else: paths

    paths =
      if state["volume"],
        do: [{"computatorium", @source["computatorium"]["paths"]} | paths],
        else: paths

    case state["slice"] do
      nil -> paths
      index -> paths ++ [{"bellows", [Enum.at(@source["slice"], index)["section"]]}]
    end
  end

  def project(path, side, read, geometry) do
    [a, b, c] = @filing["things"]["here-square"]["point"]
    [p, _q, r] = @filing["things"]["cross"]["point"]
    yaw = read.optics["waist"] * :math.pi() / 180
    cross = if geometry == "cross", do: read.optics["cross"] * :math.pi() / 180, else: 0
    sign = if side == "A", do: 1, else: -1
    eye = if read.optics["eye"] == "carried", do: 0.50, else: 0.30
    gain = 59 / read.optics["distance"]

    Enum.map(path, fn [x, y, z] ->
      dx = p + (x - p) * :math.cos(cross) - (z - r) * :math.sin(cross) - a
      dz = r + (x - p) * :math.sin(cross) + (z - r) * :math.cos(cross) - c
      horizontal = dx * :math.cos(yaw) - dz * :math.sin(yaw)
      depth = dx * :math.sin(yaw) + dz * :math.cos(yaw)
      [300 + sign * gain * (horizontal + 0.20 * depth), 320 - gain * (y - b + sign * eye * depth)]
    end)
  end

  def cob_paths(read) do
    cob = @filing["things"]["cob"]
    displacement = Enum.zip_with(read.cob.upon, cob["point"], &Kernel.-/2)

    Enum.map(cob["paths"], fn path ->
      Enum.map(path, &Enum.zip_with(&1, displacement, fn a, b -> a + b end))
    end)
  end

  defp apron(%{"apron" => true}), do: @filing["folding"]["down"]
  defp apron(_), do: @filing["folding"]["folded"]

  defp other("A"), do: "B"
  defp other("B"), do: "A"

  defp half_extent(from, toward) do
    delta = Enum.zip_with(toward, from, &Kernel.-/2)
    length = :math.sqrt(Enum.sum(Enum.map(delta, &(&1 * &1))))
    if length > 0, do: Enum.zip_with(from, delta, &(&1 + 0.5 * &2 / length)), else: nil
  end
end
