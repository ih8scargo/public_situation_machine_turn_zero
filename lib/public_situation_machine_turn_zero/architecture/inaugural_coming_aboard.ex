defmodule PublicSituationMachineTurnZero.Architecture.InauguralComingAboard do
  @moduledoc "Inaugural locative occasions in the existing ordinary Holding and Card Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFirstTouch,
    AtRestInauguralHolding,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ClaspedPassage,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    SeatEqualization,
    SeventhStaging,
    StandingLandinging,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, unit: 1]

  @prepared "ROOMING/01"
  @working_room "rooming:pretend/01"
  @footing_extent 2
  @reference_tolerance 1.0e-9
  @missing_successor "Further ordinary Pocketing needs an appointed finite receiver in this ROOMING linked to the confirmed predecessor."

  def prepared, do: @prepared

  def phase(cards) do
    cond do
      cards["inaugural_coming_aboard"] -> cards["inaugural_coming_aboard"]["phase"]
      cards["ordinary_aboard"] || cards["piece"] || cards["rooming"] -> "return"
      true -> "rest"
    end
  end

  def pockets(@prepared),
    do: Enum.filter(CardThreshold.source()["pockets"], &(&1["room"] == @working_room))

  def pockets(_), do: []

  def seat(cards, data \\ %{}) do
    if FurnishingSurface.ordinary?(cards) && phase(cards) == "rest" do
      next =
        cards |> SeatEqualization.command("take_seat") |> SeatEqualization.command("puff_seat")

      with {:ok, touch} <-
             AtRestFirstTouch.capture(
               cards,
               data["firstTouchInput"],
               data["holding"] || data["expected_holding"]
             ),
           {:ok, addressed, office, evidence} <-
             record(
               next,
               "seated",
               "Inaugural PUFFING · Traversaling Seat",
               SeatEqualization.read(next)
             ) do
        touch =
          Map.put(touch, "inauguralRegistrations", AtRestInauguralHolding.registrations(touch, evidence))

        {:ok, put_in(addressed, ["inaugural_coming_aboard", "firstTouch"], touch), office, evidence}
      end
    else
      {:error, "The inaugural Seat has already been addressed in this Holding."}
    end
  end

  def within(cards, direction \\ nil) when direction in [nil, -1, 1] do
    within(cards, direction, nil)
  end

  def relinquish_holding(cards, %{
        "holding" => holding,
        "first_touch_occasion" => occasion,
        "intent" => "relinquish-first-touch"
      })
      when is_binary(holding) and is_integer(occasion) do
    with %{"holding" => ^holding, "occasion" => ^occasion} <-
           get_in(cards, ~w(inaugural_coming_aboard firstTouch)),
         nil <- get_in(cards, ~w(inaugural_coming_aboard firstTouchRelease)) do
      turn = TheatreStanding.current_turn(cards)

      receipt = %{
        "holding" => holding,
        "firstTouchOccasion" => occasion,
        "occasion" => cards["sequence"] + 1,
        "turn" => if(turn, do: turn["index"], else: 0),
        "materialEffect" => "none"
      }

      next = put_in(cards, ~w(inaugural_coming_aboard firstTouchRelease), receipt)
      {:ok, next, "Owner relinquished the continuing FIRST TOUCH purchase", receipt}
    else
      _ -> {:error, "Recover your unrelinquished FIRST TOUCH occasion."}
    end
  end

  def relinquish_holding(_, _), do: {:error, "Confirm the current FIRST TOUCH relinquishing."}

  def within_swirl(cards, samples) do
    origin = StandingLandinging.aperture_origin()
    signed = signed_swirl(samples, origin)

    if abs(signed) == 1 do
      direction = if signed < 0, do: -1, else: 1
      [first | _] = samples
      [x, y] = terminal = List.last(samples)
      [ox, oy] = origin

      trace = %{
        "source" => "StandingLandinging.aperture_origin/0",
        "occasion" => cards["sequence"] + 1,
        "samples" => length(samples),
        "origin" => origin,
        "entry" => first,
        "terminal" => terminal,
        "extent" => distance(first, terminal),
        "outward" => distance(origin, terminal) - distance(origin, first),
        "bearing" => :math.atan2(y - oy, x - ox) * 180 / :math.pi(),
        "swirlDirection" => direction
      }

      within(cards, direction, trace)
    else
      {:error, "The signed SWIRL stopped short of the native locative threshold."}
    end
  end

  defp distance([a, b], [x, y]), do: :math.sqrt((x - a) * (x - a) + (y - b) * (y - b))

  defp within(cards, direction, trace) do
    if phase(cards) == "seated" && SeatEqualization.read(cards)["taken"] do
      evidence = %{
        "seam" => Computatorium.reference().seam,
        "prepared" => @prepared,
        "qualification" => "Inaugural Regarding locality · material TURN unchanged"
      }

      evidence = if direction, do: Map.put(evidence, "swirlDirection", direction), else: evidence
      evidence = if trace, do: Map.put(evidence, "approach", trace), else: evidence

      record(cards, "within", "Inaugural RE-STEP · FROM WITHIN the Theatre", evidence)
    else
      {:error, "Inaugural RE-STEP requires the appointed PUFFING and occupied Seat."}
    end
  end

  def swirl_direction(cards),
    do: get_in(cards, ["inaugural_coming_aboard", "evidence", "swirlDirection"]) || 1

  def elected_rooming(cards), do: get_in(cards, ["inaugural_coming_aboard", "rooming"])

  def approach(cards) do
    standing = cards["inaugural_coming_aboard"]
    room = elected_rooming(cards)
    door = (room && room["id"]) || get_in(standing, ["evidence", "door"])

    with %{} = trace <- get_in(standing, ["approach"]) do
      registered = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == door))

      %{
        terminal: trace,
        door: if(registered, do: Map.take(registered, ~w(id source bearing)))
      }
    end
  end

  def elect_rooming(cards, %{"door" => id}) do
    with "within" <- phase(cards),
         %{} = room <- ResponsiveApproach.rooming(id) do
      next = put_in(cards, ["inaugural_coming_aboard", "rooming"], room)
      {:ok, next, "Inaugural PUFFING · TOWARD particular ROOMING", room}
    else
      _ -> {:error, "A surveyed ROOMING requires Standing FROM WITHIN the Theatre."}
    end
  end

  def elect_rooming(_, _), do: {:error, "Elect a registered Gallery Door."}

  def close_rooming(cards) do
    case elected_rooming(cards) do
      %{"id" => door} ->
        next = update_in(cards["inaugural_coming_aboard"], &Map.delete(&1, "rooming"))
        {:ok, next, "Close ROOMING · Return to the central Cylinder", %{"door" => door}}

      nil ->
        {:error, "There is no elected ROOMING to close."}
    end
  end

  def prospect(door, id, [u, v], approach) when is_number(u) and is_number(v) do
    with %{} = pocket <- Enum.find(pockets(door), &(&1["key"] == id)),
         {:ok, _, _, reference} <-
           CardThreshold.change(%{"pocket" => pocket}, "A", "particularize", %{"u" => u, "v" => v}),
         %{"directedReceiving" => true} = optical <-
           EmbodiedRegarding.receiving(
             pocket,
             reference["sourceAddress"],
             approach.human_pivot,
             "A",
             approach.seated_plane
           ) do
      registration = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == door))

      {:ok,
       %{
         "door" => door,
         "doorSource" => registration["source"],
         "doorBearing" => registration["bearing"],
         "pocket" => id,
         "address" => reference["sourceAddress"],
         "reference" => reference,
         "bearing" => optical["bearing"],
         "pivot" => approach.human_pivot,
         "monitor" => approach.seated_plane,
         "regarding" => approach.yaw,
         "optical" => optical
       }}
    else
      _ ->
        {:error,
         "The inherited signed Pocketing requires a directed receiving inside its finite TWO footprint."}
    end
  end

  def prospect(_, _, _, _), do: {:error, "Recover an address in the elected signed Pocketing."}

  def confirm(cards, %{"door" => door, "pocket" => id, "address" => address} = lock) do
    approach =
      ResponsiveApproach.restore(%{
        yaw: lock["regarding"],
        human_pivot: lock["pivot"],
        seated_plane: lock["monitor"]
      })

    with [%{"key" => ^id, "ordinal" => 1} | _] <- pockets(door),
         true <- phase(cards) == "within" && SeatEqualization.read(cards)["taken"],
         nil <- TheatreStanding.current_turn(cards),
         true <- is_nil(elected_rooming(cards)) || elected_rooming(cards)["id"] == door,
         {:ok, ^lock} <- prospect(door, id, address, approach),
         {:ok, roomed, _, _} <-
           CardThreshold.change(cards, "A", "originate_rooming", %{"name" => door, "door" => door}),
         {:ok, elected, _, _} <- CardThreshold.change(roomed, "A", "elect_pocket", %{"id" => id}),
         [u, v] <- address,
         {:ok, addressed, _, _} <-
           CardThreshold.change(elected, "A", "particularize", %{"u" => u, "v" => v}) do
      native = ResponsiveApproach.command(approach, "arrive", %{"id" => door})
      next = addressed |> put_in(["native", "A"], native) |> Map.put("ordinary_aboard", true)
      record(next, "confirmed", "Confirmed inaugural Pocketing · FOR IN-Stringing-Menting", lock)
    else
      _ ->
        {:error,
         "Confirmationing requires the elected ROOMING’s registered opening ONE and exact current prospective LOCK in this Holding."}
    end
  end

  def confirm(_, _), do: {:error, "No particular Pocketing has been locked FOR Confirmationing."}

  def successor_candidate(cards) do
    with %{"phase" => "confirmed", "holding" => holding, "evidence" => first} = standing <-
           cards["inaugural_coming_aboard"],
         true <- is_binary(holding) && not Map.has_key?(standing, "successor"),
         true <- first["door"] == @prepared,
         [origin, receiver] <- pockets(@prepared),
         true <- first["pocket"] == origin["key"],
         true <- get_in(cards, ["pocket", "key"]) == origin["key"],
         true <- SeatEqualization.read(cards)["taken"],
         nil <- TheatreStanding.current_turn(cards),
         false <- !!ClaspedPassage.active(cards) || !!SeventhStaging.current(cards),
         %{"reading" => ^first, "occasion" => occasion, "reference" => reference} <-
           Enum.find(cards["events"], &(&1["operation"] == "inaugural_confirm")) do
      binding = %{
        "door" => @prepared,
        "holding" => holding,
        "source" => receiver["key"],
        "predecessor" => %{
          "occasion" => occasion,
          "reference" => reference,
          "pocket" => origin["key"],
          "commitment" => commitment(first)
        }
      }

      if is_binary(standing["ownerScope"]) do
        Map.put(binding, "ownerScope", standing["ownerScope"])
      else
        binding
      end
    else
      _ -> nil
    end
  end

  def successor_prospect(cards, params, owner_scope \\ nil)

  def successor_prospect(
        cards,
        %{
          "door" => door,
          "source" => id,
          "address" => address,
          "placement" => "from-within"
        },
        owner_scope
      ) do
    with %{"door" => ^door, "source" => ^id} = binding <- successor_candidate(cards),
         true <-
           is_nil(owner_scope) || is_nil(binding["ownerScope"]) ||
             owner_scope == binding["ownerScope"],
         {:ok, signed} <- prospect(door, id, address, successor_approach(cards)),
         %{"reference" => %{"point" => origin}} <-
           get_in(cards, ["inaugural_coming_aboard", "evidence"]),
         %{"point" => point, "pocketBasis" => axes} <- signed["reference"] do
      delta = Enum.zip_with(point, origin, &Kernel.-/2)
      authored = FurnishingSurface.read(cards)

      binding =
        if is_binary(owner_scope), do: Map.put(binding, "ownerScope", owner_scope), else: binding

      direction_b =
        Enum.zip_with(
          CardRelationings.point(point, "B"),
          CardRelationings.point(origin, "B"),
          &Kernel.-/2
        )

      {:ok,
       Map.merge(binding, %{
         "placement" => "from-within",
         "receiver" => signed,
         "address" => address,
         "sequence" => cards["sequence"],
         "authoredRevision" => commitment(Map.take(authored, ~w(text draftSource draftRegion))),
         "through" => %{
           "from" => origin,
           "toward" => point,
           "fromB" => CardRelationings.point(origin, "B"),
           "towardB" => CardRelationings.point(point, "B"),
           "offsetA" => delta,
           "offsetB" => direction_b,
           "receiverBasisA" => axes
         },
         "qualification" => "directed finite locative confirmation",
         "materialReceipt" => nil
       })}
    else
      _ ->
        case successor_boundary(cards) do
          %{door: ^door, why: why} ->
            {:error, why}

          _ ->
            {:error,
             "Recover the exact first signed Pocketing and its finite FROM WITHIN receiver."}
        end
    end
  end

  def successor_prospect(_, _, _),
    do: {:error, "This placement has no registered ordinary successor."}

  def confirm_successor(cards, %{"holding" => holding, "lock" => lock, "face" => "A"} = data) do
    with true <- data["expected_sequence"] == cards["sequence"],
         %{"holding" => ^holding} <- successor_candidate(cards),
         {:ok, ^lock} <- successor_prospect(cards, lock, data["locative_owner_scope"]),
         {:ok, elected, _, _} <-
           CardThreshold.change(cards, "A", "elect_pocket", %{"id" => lock["source"]}),
         [u, v] <- lock["address"],
         {:ok, addressed, _, _} <-
           CardThreshold.change(elected, "A", "particularize", %{"u" => u, "v" => v}) do
      next = put_in(addressed, ["inaugural_coming_aboard", "successor"], lock)
      {:ok, next, "Confirmed same-ROOMING Pocketing · FROM WITHIN", lock}
    else
      _ ->
        {:error,
         "The succeeding LOCK requires the current Holding, predecessor and authored revision."}
    end
  end

  def confirm_successor(_, _), do: {:error, "No succeeding Pocketing has been locked."}

  @doc "Identify the recorded predecessor at the current limit of ordinary locative succession."
  def successor_boundary(cards) do
    holding = get_in(cards, ["inaugural_coming_aboard", "holding"])

    with {:ok, receipt, occasion} <- registered_successor(cards, holding) do
      %{
        door: receipt["door"],
        source: receipt["source"],
        address: receipt["address"],
        occasion: occasion,
        why: @missing_successor
      }
    else
      _ -> nil
    end
  end

  @doc "Read the recorded FROM WITHIN movement through the elected terminal YT and surveyed ROOMING."
  def terminal_succession(cards, holding, road, line) do
    case registered_successor(cards, holding) do
      {:ok, successor, occasion} ->
        compare_terminal(successor, occasion, road, line)

      :unregistered ->
        %{
          standing: "unregistered",
          why: "An exact same-Holding predecessor and successor locative event are required.",
          material_receipt: nil
        }
    end
  end

  defp registered_successor(cards, holding) do
    with %{
           "phase" => "confirmed",
           "holding" => ^holding,
           "evidence" => first,
           "successor" =>
             %{
               "holding" => ^holding,
               "door" => door,
               "predecessor" => %{
                 "occasion" => before,
                 "reference" => reference,
                 "pocket" => old,
                 "commitment" => authored
               },
               "placement" => "from-within"
             } = successor
         } <- cards["inaugural_coming_aboard"],
         %{"door" => ^door, "pocket" => ^old} <- first,
         true <- commitment(first) == authored,
         %{} <-
           Enum.find(
             cards["events"],
             &match?(
               %{
                 "operation" => "inaugural_confirm",
                 "occasion" => ^before,
                 "reference" => ^reference,
                 "reading" => ^first
               },
               &1
             )
           ),
         %{"occasion" => after_occasion} <-
           Enum.find(
             cards["events"],
             &match?(
               %{"operation" => "inaugural_successor", "reading" => ^successor},
               &1
             )
           ),
         true <- after_occasion > before do
      {:ok, successor, after_occasion}
    else
      _ -> :unregistered
    end
  end

  defp compare_terminal(successor, occasion, road, line) do
    %{"source" => receiver, "address" => address, "through" => through} = successor
    room = ResponsiveApproach.rooming(successor["door"])

    reading = %{
      rooming: Map.take(room, ~w(id source thresholdSource floorSource tableSource)),
      holding: successor["holding"],
      predecessor: successor["predecessor"],
      receiver: receiver,
      address: address,
      occasion: occasion,
      locative_revision: successor["authoredRevision"],
      material_receipt: nil
    }

    with [^receiver, road_address] <- road["receivingAddress"],
         true <- SeventeenthReference.bounded_address?(address),
         true <- SeventeenthReference.bounded_address?(road_address),
         true <- road_address == address,
         [terminal, toward] <- line,
         %{"basis" => terminal_basis} <- road["receivingFrame"],
         %{"threshold" => threshold, "bearing" => bearing} <- room,
         %{"from" => from, "toward" => to, "receiverBasisA" => basis} <- through,
         true <- norm(sub(terminal, to)) < @reference_tolerance do
      direction = unit(sub(toward, terminal))

      charts =
        Map.new(["A", "B"], fn chart ->
          point = &CardRelationings.point(&1, chart)
          vector = &ClaspedSections.vector(&1, chart)
          [a, b] = Enum.map([from, to], point)
          signed_basis = Enum.map(basis, vector)
          signed_terminal = point.(terminal)
          signed_threshold = point.(threshold)
          signed_terminal_basis = Enum.map(terminal_basis, vector)

          threshold_in_terminal =
            CardThreshold.chart(signed_threshold, signed_terminal, signed_terminal_basis)

          local = CardThreshold.chart(b, a, signed_basis)
          recovered = CardThreshold.resolve(local, a, signed_basis)

          recovered_threshold =
            CardThreshold.resolve(threshold_in_terminal, signed_terminal, signed_terminal_basis)

          {chart,
           %{
             from: a,
             toward: b,
             offset: sub(b, a),
             return: [b, a],
             return_offset: sub(a, b),
             receiver_basis: signed_basis,
             terminal_axis: vector.(direction),
             terminal_basis: signed_terminal_basis,
             surveyed_threshold: signed_threshold,
             surveyed_bearing: vector.(bearing),
             threshold_in_terminal: threshold_in_terminal,
             from_in_terminal: CardThreshold.chart(a, signed_terminal, signed_terminal_basis),
             receiver_offset: local,
             inverse_residual:
               max(norm(sub(recovered, b)), norm(sub(recovered_threshold, signed_threshold)))
           }}
        end)

      Map.merge(reading, %{
        standing: "registered locative comparison",
        charts: charts,
        why:
          "The signed receiver is common to the terminal YT and the locative event. A supported attachment and material receipt require separate proof."
      })
    else
      _ ->
        Map.merge(reading, %{
          standing: "receiver mismatch",
          why:
            "The recorded FROM WITHIN event and elected terminal YT must share the exact receiver, address and point."
        })
    end
  end

  defp successor_approach(cards) do
    first = get_in(cards, ["inaugural_coming_aboard", "evidence"])

    ResponsiveApproach.restore(%{
      yaw: first["regarding"],
      human_pivot: first["pivot"],
      seated_plane: first["monitor"]
    })
  end

  defp commitment(record),
    do: FurnishingSurface.digest(:erlang.term_to_binary(record, [:deterministic]))

  defp record(cards, phase, office, evidence) do
    state =
      (cards["inaugural_coming_aboard"] || %{})
      |> Map.take(["approach", "firstTouch", "firstTouchRelease"])
      |> Map.merge(Map.take(evidence, ["approach"]))
      |> Map.merge(%{"phase" => phase, "evidence" => evidence})

    {:ok, Map.put(cards, "inaugural_coming_aboard", state), office, evidence}
  end

  def swirl(samples, origin), do: abs(signed_swirl(samples, origin))

  def signed_swirl(samples, [x, y]) when is_list(samples) and length(samples) in 2..96 do
    if Enum.all?(samples, &sample?/1) do
      vectors = Enum.map(samples, fn [u, v] -> [u - x, v - y] end)

      if Enum.all?(vectors, fn [u, v] -> u * u + v * v >= 24 * 24 end) do
        radians =
          vectors
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.sum_by(fn [[a, b], [c, d]] -> :math.atan2(a * d - b * c, a * c + b * d) end)

        max(-1, min(1, radians / (1.5 * :math.pi())))
      else
        0
      end
    else
      0
    end
  end

  def signed_swirl(_, _), do: 0

  def door_order([first | rest], -1), do: [first | Enum.reverse(rest)]
  def door_order(doors, _), do: doors

  def door_origin?(polygon, from) do
    case ordinate(polygon, from) do
      {:ok, address} -> sample?(from) && Enum.all?(address, &(abs(&1) <= @footing_extent / 2))
      :error -> false
    end
  end

  def upward?(from, toward), do: downward?(toward, from)

  def upper_rooming_origin?([_, y] = from), do: sample?(from) && y <= 108
  def upper_rooming_origin?(_), do: false

  def cross_origin?([x, y] = from, [center_x, center_y]) do
    sample?(from) && :math.sqrt(:math.pow(x - center_x, 2) + :math.pow(y - center_y, 2)) <= 22
  end

  def cross_origin?(_, _), do: false

  def downward?([x, y] = from, [u, v] = toward),
    do: sample?(from) && sample?(toward) && v - y >= 32 && v - y > abs(u - x)

  def downward?(_, _), do: false

  defp sample?([x, y]),
    do: is_number(x) && is_number(y) && x >= 0 && x <= 600 && y >= 0 && y <= 600

  defp sample?(_), do: false

  def ordinate([[x, y], [bx, by], _, [dx, dy]], [px, py] = point) do
    det = (bx - x) * (dy - y) - (by - y) * (dx - x)
    half = CardThreshold.source()["address"]["addressHalf"]

    if sample?(point) && abs(det) > 1.0e-8 do
      u = ((px - x) * (dy - y) - (py - y) * (dx - x)) / det
      v = ((bx - x) * (py - y) - (by - y) * (px - x)) / det
      {:ok, [(2 * u - 1) * half, (2 * v - 1) * half]}
    else
      :error
    end
  end

  def ordinate(_, _), do: :error

  def geometry(course, view) do
    projection = &Enum.map(&1, view)
    phase = course.phase
    surveyed = ResponsiveApproach.source()

    ordered = door_order(surveyed["doors"], course[:door_direction])

    doors =
      for door <- ordered,
          phase in ["within", "rooming"] || door["id"] == course.door do
        %{
          id: door["id"],
          world: door["threshold"],
          bearing: door["bearing"],
          path: projection.(door["points"]),
          at: view.(door["threshold"])
        }
      end

    options =
      for pocket <- pockets(course.door), phase in ["rooming", "locked"] do
        %{id: pocket["key"], ordinal: pocket["ordinal"], at: view.(pocket["center"])}
      end

    candidate = course.prospect

    %{
      doors: doors,
      options: options,
      floor: projection.(surveyed["floor"]),
      room: course[:rooming] && projection.(course.rooming["floor"]),
      cylinder: projection.(surveyed["cylinder"]["points"]),
      ready_fold: projection.(FurnishingSurface.geometry(-course.progress).pivot_upper),
      selection: candidate && selection(candidate, projection, view)
    }
  end

  defp selection(candidate, projection, view) do
    reference = candidate["reference"]
    point = reference["point"]
    basis = reference["pocketBasis"]
    half = @footing_extent / 2
    there = ProjectioningManifold.square(point, basis, Computatorium.measures().contiguous_square)
    footing = ProjectioningManifold.square(point, basis, @footing_extent)

    %{
      there: projection.(there["corners"]),
      footing: projection.(footing["corners"]),
      center: view.(point),
      chart:
        projection.(
          Enum.find(pockets(candidate["door"]), &(&1["key"] == candidate["pocket"]))["footprint"]
        ),
      cross:
        [[[-half, 0, 0], [half, 0, 0]], [[0, -half, 0], [0, half, 0]]]
        |> Enum.map(fn line ->
          Enum.map(line, &view.(CardThreshold.resolve(&1, point, basis)))
        end),
      ray: projection.([get_in(candidate, ["optical", "projection", "origin"]), point]),
      there_extent: there["extent"],
      footing_extent: footing["extent"]
    }
  end
end
