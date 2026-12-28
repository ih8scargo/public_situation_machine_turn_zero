defmodule PublicSituationMachineTurnZero.Architecture.AtRestNativeIII do
  @moduledoc "Ordinary inaugural Holding, directed ROOMING and signed Confirmationing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCobRecognition,
    AtRestGoldRing,
    AtRestInauguralHolding,
    CardRelationings,
    Computatorium,
    DirectedHarbor,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Grounding
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def initial, do: %{prospect: nil, lock: nil}

  def read(cards, local, owner \\ nil, selected \\ nil) do
    sequence = cards["sequence"]
    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    holding = touch["holding"]
    occasion = touch["occasion"]
    phase = InauguralComingAboard.phase(cards)
    room = InauguralComingAboard.elected_rooming(cards)
    approach = InauguralComingAboard.approach(cards)

    successor = InauguralComingAboard.successor_candidate(cards)
    successor = if successor, do: Map.delete(successor, "ownerScope")
    receipts = locative_receipts(cards)
    bar = AtRestCobRecognition.bar(cards, owner, selected, local[:bar])
    cross = bar_cross(local, cards, owner, bar)
    successor_pending = match?(%{"predecessor" => _}, local.prospect)

    %{
      phase: if(phase == "within" && room, do: "rooming", else: phase),
      first_touch: touch,
      inaugural_holding:
        AtRestInauguralHolding.read(cards, local, owner, receipts.first, receipts.successor),
      holding_release: get_in(cards, ~w(inaugural_coming_aboard firstTouchRelease)),
      holding_release_challenge: holding_release_challenge(cards, owner),
      opening_pocketing:
        PublicSituationMachineTurnZero.Architecture.AtRestRoomingSurvey.opening(selected),
      bar_available: AtRestCobRecognition.available?(cards, owner, selected),
      bar: bar,
      bar_cross: cross,
      cross_released:
        match?(
          %{owner: ^owner, sequence: ^sequence, holding: ^holding, occasion: ^occasion},
          local[:released_cross]
        ),
      preparation: preparation(phase),
      approach: approach,
      independent_pointer: %{
        source: "HeldPurchase.pointer/2 · ResponsiveApproach.source/0",
        reference_extent: ResponsiveApproach.source()["pointer"]["extent"],
        first_touch_binding: nil
      },
      gallery: if(phase in ["seated", "within"], do: gallery(selected)),
      door: room && Map.take(room, ~w(id floorSource thresholdSource tableSource)),
      prospect:
        cond do
          successor_pending ->
            Map.take(local.prospect, ~w(door source address through))

          room && local.prospect && room["id"] == local.prospect["door"] ->
            Map.take(local.prospect, ~w(door pocket address))

          true ->
            nil
        end,
      token: lock_token(local.lock, cards["sequence"], cross),
      table:
        if(room || phase == "confirmed",
          do: Map.take(FurnishingSurface.ordinary_table(cards), ~w(table tablePath tableSource))
        ),
      receipt: receipts.first,
      successor: successor,
      successor_pending: successor_pending,
      successor_receipt: receipts.successor,
      successor_boundary: receipts.successor && InauguralComingAboard.successor_boundary(cards)
    }
  end

  defp bar_cross(
         %{lock: %{sequence: sequence, bar_appointment: %{owner: owner} = appointment}},
         %{"sequence" => sequence} = cards,
         owner,
         bar
       )
       when is_binary(owner) do
    if AtRestCobRecognition.available?(cards, owner, appointment.door) do
      chart = if bar, do: bar.chart, else: appointment.chart
      point = CardRelationings.point(appointment.native_point, chart)
      center = CardRelationings.point(appointment.native_center, chart)
      offset = sub(point, center)

      appointment
      |> Map.drop([:owner, :native_center, :native_four, :native_line])
      |> Map.merge(%{
        held: Map.take(appointment, [:chart, :point]),
        chart: chart,
        point: point,
        center: center,
        offset: offset,
        extent: norm(offset),
        locality: AtRestGoldRing.locality(appointment, chart, bar)
      })
    end
  end

  defp bar_cross(_, _, _, _), do: nil

  defp lock_token(%{sequence: sequence, bar_appointment: _}, sequence, nil), do: nil
  defp lock_token(%{sequence: sequence, token: token}, sequence, _), do: token
  defp lock_token(_, _, _), do: nil

  defp gallery(selected) do
    id = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(id)

    prepared =
      unless is_binary(selected) && String.starts_with?(selected, "ROOMING/") && selected != id do
        %{
          door: id,
          pocket: pocket["key"],
          center: pocket["center"],
          footprint: pocket["footprint"]
        }
      end

    %{doors: length(ResponsiveApproach.source()["doors"]), prepared: prepared}
  end

  defp preparation("seated") do
    halves =
      Computatorium.registration().inscriptions
      |> Enum.filter(&(&1.id in ["half-here", "half-across"]))
      |> Enum.map(&Map.take(&1, [:office, :source, :points]))

    %{
      machine_piece: "seated-human",
      cob: "bodily-cob",
      needle: TraversalingPurchase.medium()["needle"],
      half_offices: halves,
      opening_slice: %{rooming: 1, pocketing: 1, phase: "prepared"}
    }
  end

  defp preparation(_), do: nil

  defp holding_release_challenge(cards, owner) when is_binary(owner) do
    with %{"holding" => holding, "occasion" => occasion} when is_binary(holding) <-
           get_in(cards, ~w(inaugural_coming_aboard firstTouch)),
         nil <- get_in(cards, ~w(inaugural_coming_aboard firstTouchRelease)) do
      DirectedHarbor.seal({:first_touch_relinquish, owner, holding, occasion, cards["sequence"]})
    else
      _ -> nil
    end
  end

  defp holding_release_challenge(_, _), do: nil

  def operate(owner, cards, _local, %{"action" => "touch"} = params, _selected) do
    with "rest" <- InauguralComingAboard.phase(cards),
         {:ok, %{"id" => holding}} <- Grounding.open_personal(owner, :ft),
         {:ok, _} <-
           command(owner, cards, holding, "inaugural_seat", Map.take(params, ["firstTouchInput"])) do
      {:ok, initial()}
    else
      {:error, reason} when is_binary(reason) -> {:error, reason}
      _ -> {:error, "TOUCH requires AT REST and an available signed introductory Holding."}
    end
  end

  def operate(
        owner,
        cards,
        local,
        %{
          "action" => "relinquish-holding",
          "challenge" => challenge,
          "intent" => "relinquish-first-touch"
        } = params,
        _
      )
      when is_binary(challenge) do
    with ^challenge <- holding_release_challenge(cards, owner),
         %{"holding" => holding, "occasion" => occasion} <-
           get_in(cards, ~w(inaugural_coming_aboard firstTouch)),
         data = %{"first_touch_occasion" => occasion, "intent" => params["intent"]},
         {:ok, _} <- command(owner, cards, holding, "inaugural_relinquish_holding", data) do
      {:ok, local}
    else
      _ -> {:error, "Recover and confirm your current FIRST TOUCH purchase."}
    end
  end

  def operate(owner, cards, _local, %{"action" => "swirl", "samples" => samples}, _selected) do
    advance(owner, cards, "inaugural_within", %{"samples" => samples})
  end

  def operate(
        owner,
        _cards,
        %{lock: %{bar_appointment: %{owner: elected}}},
        %{"action" => action},
        _
      )
      when owner != elected and action in ~w(lock unlock confirm) do
    {:error, "Return as the owner of this Cross LOCK."}
  end

  def operate(owner, cards, local, %{"action" => "bar-cross", "ticket" => ticket}, selected) do
    with nil <- local.lock,
         %{phase: :locked, ticket: ^ticket} = bar <-
           AtRestCobRecognition.bar(cards, owner, selected, local[:bar]) do
      reference =
        bar
        |> Map.take([:door, :pocket, :address, :chart, :point, :occasion])
        |> Map.merge(%{
          owner: owner,
          datum: bar.datum.reference,
          native_point: bar.native_point,
          native_ordinates: bar.datum.ordinates,
          native_center: bar.native_return,
          native_four: Enum.map(bar.datum.four, &CardRelationings.native_point(&1, bar.chart)),
          native_line: Enum.map(bar.datum.line, &CardRelationings.native_point(&1, bar.chart)),
          native_basis: local.bar.prospect["reference"]["pocketBasis"]
        })

      lock = %{
        token: Ecto.UUID.generate(),
        sequence: cards["sequence"],
        bar_appointment: reference,
        regarding_only: InauguralComingAboard.phase(cards) == "confirmed"
      }

      {:ok, Map.delete(%{local | lock: lock, prospect: local.bar.prospect}, :released_cross)}
    else
      {:error, reason} -> {:error, reason}
      _ -> {:error, "Recover the exact own Bar LOCK and a free native Projectioning Cross."}
    end
  end

  def operate(owner, cards, local, %{"action" => action, "ticket" => token}, selected)
      when action in ~w(bar-find-cross bar-reclasp) do
    with %{token: ^token} <- local.lock,
         %{door: ^selected} <- bar_cross(local, cards, owner, nil) do
      {:ok, local}
    else
      _ -> {:error, "Recover the current own Cross LOCK before finding its point."}
    end
  end

  def operate(
        owner,
        cards,
        local,
        %{"action" => "bar-preview", "cross_token" => token, "chart" => chart},
        selected
      ) do
    with %{token: ^token} <- local.lock,
         %{door: ^selected, address: address} <- bar_cross(local, cards, owner, nil) do
      operate(
        owner,
        cards,
        local,
        %{"action" => "bar-preview", "door" => selected, "address" => address, "chart" => chart},
        selected
      )
    else
      _ -> {:error, "Recover the current own Cross LOCK before regarding its point."}
    end
  end

  def operate(owner, cards, local, %{"action" => "unlock", "cross_token" => token}, selected) do
    with %{token: ^token} <- local.lock,
         %{door: ^selected, occasion: occasion} <- bar_cross(local, cards, owner, nil),
         %{"holding" => holding} <- get_in(cards, ~w(inaugural_coming_aboard firstTouch)),
         {:ok, released} <- operate(owner, cards, local, %{"action" => "unlock"}, selected) do
      %{"sequence" => sequence} = cards
      reference = %{owner: owner, sequence: sequence, holding: holding, occasion: occasion}
      {:ok, Map.put(released, :released_cross, reference)}
    else
      _ -> {:error, "Recover the current own Cross LOCK before release."}
    end
  end

  def operate(owner, cards, local, %{"action" => action} = params, selected)
      when action in ~w(bar-preview bar-lock bar-return bar-regard bar-chart bar-fold) do
    with {:ok, bar} <- AtRestCobRecognition.operate(cards, owner, selected, local[:bar], params) do
      {:ok, Map.put(local, :bar, bar)}
    end
  end

  def operate(owner, cards, local, %{"action" => "door-sweep"} = params, selected) do
    with [receiver | _] <- InauguralComingAboard.pockets(selected),
         true <- params["door"] == selected && params["receiver"] == receiver["key"],
         true <- InauguralComingAboard.upward?(params["from"], params["toward"]),
         door when is_map(door) <-
           Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == selected)),
         true <- on_door?(params["contact"], door["points"]) do
      operate(owner, cards, local, %{"action" => "door"}, selected)
    else
      _ ->
        {:error,
         "Begin the upward approach within the elected finite Door and its signed receiver."}
    end
  end

  def operate(
        owner,
        cards,
        %{lock: %{}, prospect: %{"door" => door, "pocket" => _}} = local,
        %{"action" => "door"},
        selected
      ) do
    if selected == door do
      operate(owner, cards, local, %{"action" => "lock"}, selected)
    else
      {:error, "Unlock the current signed Cross before electing a different Door."}
    end
  end

  def operate(owner, cards, _local, %{"action" => "door"}, selected) do
    with {id, [_ | _]} <- {selected, InauguralComingAboard.pockets(selected)},
         %{"floorSource" => _, "thresholdSource" => _} <- ResponsiveApproach.rooming(id),
         {:ok, next} <- advance(owner, cards, "inaugural_rooming", %{"door" => id}) do
      {:ok, next}
    else
      {:error, _} = error -> error
      _ -> {:error, "This surveyed Door has no directed receiver for ordinary inaugural ROOMING."}
    end
  end

  def operate(owner, cards, _local, %{"action" => "close"}, _selected),
    do: advance(owner, cards, "inaugural_rooming_close", %{})

  def operate(owner, cards, local, %{"action" => "poof-opening"} = params, selected) do
    with %{door: ^selected, receiver: receiver} <-
           PublicSituationMachineTurnZero.Architecture.AtRestRoomingSurvey.opening(selected),
         %{"door" => ^selected, "receiver" => ^receiver, "address" => address} <- params do
      operate(owner, cards, local, %{"action" => "pocket", "address" => address}, selected)
    else
      _ ->
        {:error, "POOFING requires the elected Door's own registered opening Pocketing."}
    end
  end

  def operate(_owner, _cards, %{lock: %{}}, %{"action" => "pocket"}, _selected),
    do:
      {:error, "Unlock the current signed Cross before selecting a different Pocketing address."}

  def operate(_owner, cards, local, %{"action" => "pocket", "address" => address}, selected) do
    with "within" <- InauguralComingAboard.phase(cards),
         %{"id" => ^selected} <- InauguralComingAboard.elected_rooming(cards),
         [pocket | _] <- InauguralComingAboard.pockets(selected),
         {:ok, prospect} <-
           InauguralComingAboard.prospect(
             selected,
             pocket["key"],
             address,
             ResponsiveApproach.initial()
           ) do
      {:ok, %{local | prospect: prospect, lock: nil}}
    else
      {:error, _} = error -> error
      _ -> {:error, "Prepare a point in the directed first Pocketing from the elected ROOMING."}
    end
  end

  def operate(
        owner,
        cards,
        local,
        %{
          "action" => "successor",
          "door" => door,
          "source" => source,
          "placement" => placement,
          "address" => address
        },
        selected
      )
      when selected in ["ROOMING/01", "ninth-perch"] do
    with {:ok, scope} <- Grounding.locative_owner_scope(owner),
         {:ok, prospect} <-
           InauguralComingAboard.successor_prospect(
             cards,
             %{
               "door" => door,
               "source" => source,
               "placement" => placement,
               "address" => address
             },
             scope
           ) do
      {:ok, %{local | prospect: prospect, lock: nil}}
    end
  end

  def operate(
        _owner,
        _cards,
        %{prospect: %{"predecessor" => _}},
        %{"action" => "cancel-successor"},
        _selected
      ),
      do: {:ok, initial()}

  def operate(
        owner,
        cards,
        %{prospect: %{"predecessor" => _} = prospect} = local,
        %{"action" => "lock"},
        selected
      )
      when selected in ["ROOMING/01", "ninth-perch"] do
    with {:ok, scope} <- Grounding.locative_owner_scope(owner),
         {:ok, ^prospect} <- InauguralComingAboard.successor_prospect(cards, prospect, scope) do
      {:ok, %{local | lock: %{token: Ecto.UUID.generate(), sequence: cards["sequence"]}}}
    else
      _ ->
        {:error, "Recover the same first Pocketing and succeeding receiver before LOCK."}
    end
  end

  def operate(
        owner,
        cards,
        %{lock: %{token: token, sequence: sequence}, prospect: %{"predecessor" => _} = prospect},
        %{"action" => "confirm", "token" => token, "face" => "A"},
        selected
      )
      when selected in ["ROOMING/01", "ninth-perch"] do
    if cards["sequence"] == sequence do
      advance(owner, cards, "inaugural_successor", %{"lock" => prospect, "face" => "A"})
    else
      {:error, "The succeeding LOCK belongs to an earlier native Standing."}
    end
  end

  def operate(owner, cards, %{lock: nil} = local, %{"action" => "default-lock"}, selected) do
    with %{"id" => ^selected} <- InauguralComingAboard.elected_rooming(cards),
         {:ok, prepared} <-
           operate(owner, cards, local, %{"action" => "pocket", "address" => [0, 0]}, selected) do
      operate(owner, cards, prepared, %{"action" => "lock"}, selected)
    else
      _ -> {:error, "Touch the HERE Square of the current signed ROOMING."}
    end
  end

  def operate(
        owner,
        cards,
        %{lock: %{}, prospect: %{"door" => door, "pocket" => _}} = local,
        %{"action" => "default-lock"},
        door
      ),
      do: operate(owner, cards, local, %{"action" => "lock"}, door)

  def operate(
        _owner,
        %{"sequence" => sequence} = cards,
        %{prospect: %{"door" => door, "pocket" => pocket, "address" => address} = prospect} =
          local,
        %{"action" => "lock"},
        _selected
      ) do
    with %{"id" => ^door} <- InauguralComingAboard.elected_rooming(cards),
         {:ok, ^prospect} <-
           InauguralComingAboard.prospect(door, pocket, address, ResponsiveApproach.initial()) do
      case local.lock do
        nil -> {:ok, %{local | lock: %{token: Ecto.UUID.generate(), sequence: sequence}}}
        %{sequence: ^sequence} -> {:ok, local}
        _ -> {:error, "The signed LOCK belongs to an earlier native Standing."}
      end
    else
      _ -> {:error, "The prospective Cross must address the current signed ROOMING."}
    end
  end

  def operate(_owner, _cards, local, %{"action" => "unlock"}, _selected),
    do: {:ok, %{local | lock: nil}}

  def operate(
        _owner,
        _cards,
        %{lock: %{regarding_only: true}},
        %{"action" => "confirm"},
        _selected
      ),
      do: {:error, "This confirmed Seat's local Cross is for Regarding."}

  def operate(
        owner,
        cards,
        %{lock: %{token: token, sequence: sequence}, prospect: prospect},
        %{"action" => "confirm", "token" => token, "face" => "A"},
        _selected
      ) do
    if cards["sequence"] == sequence do
      advance(owner, cards, "inaugural_confirm", %{"lock" => prospect})
    else
      {:error, "The signed LOCK belongs to an earlier native Standing."}
    end
  end

  def operate(_owner, _cards, _local, %{"action" => "confirm"}, _selected),
    do: {:error, "Confirmationing needs the current unused LOCK on the originating Face."}

  def operate(_, _, _, _, _), do: {:error, "This occasion has no appointed native III operation."}

  defp on_door?([x, y, z] = point, [a, b, _, d])
       when is_number(x) and is_number(y) and is_number(z) do
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Geometry
    u = Geometry.sub(b, a)
    v = Geometry.sub(d, a)
    delta = Geometry.sub(point, a)
    shares = Enum.map([u, v], &(Geometry.dot(delta, &1) / Geometry.dot(&1, &1)))
    [across, up] = shares
    reconstructed = Geometry.add(Geometry.scale(u, across), Geometry.scale(v, up))

    Enum.all?(shares, &(&1 >= -1.0e-7 and &1 <= 1.0000001)) &&
      Geometry.norm(Geometry.sub(reconstructed, delta)) < 1.0e-6
  end

  defp on_door?(_, _), do: false

  defp advance(owner, cards, operation, data) do
    with {:ok, %{"folder" => %{"id" => holding}}} <- Grounding.read(owner),
         {:ok, _} <- command(owner, cards, holding, operation, data) do
      {:ok, initial()}
    else
      {:error, reason} when is_binary(reason) -> {:error, reason}
      _ -> {:error, "Recover the current signed Groundward Holding first."}
    end
  end

  defp command(owner, cards, holding, operation, data) do
    data =
      Map.merge(data, %{"expected_holding" => holding, "expected_sequence" => cards["sequence"]})

    Grounding.card_event(owner, :ft, operation, data, cards)
  end

  def locative_receipts(cards) do
    %{
      first: receipt(cards),
      successor: successor_receipt(cards, get_in(cards, ~w(inaugural_coming_aboard successor)))
    }
  end

  defp successor_receipt(_cards, nil), do: nil

  defp successor_receipt(cards, registered) do
    event =
      Enum.find(cards["events"], fn event ->
        event["operation"] == "inaugural_successor" && event["reading"] == registered
      end)

    if event do
      registered
      |> Map.take(
        ~w(holding door source predecessor address placement through qualification materialReceipt)
      )
      |> Map.put("occasion", event["occasion"])
    end
  end

  defp receipt(%{"inaugural_coming_aboard" => %{"phase" => "confirmed"} = standing} = cards) do
    appointment = standing["evidence"]
    event = Enum.find(cards["events"], &(&1["operation"] == "inaugural_confirm"))

    %{
      holding: standing["holding"],
      sequence: event && event["occasion"],
      source: event && event["reference"],
      door: appointment["door"],
      pocket: appointment["pocket"],
      address: appointment["address"]
    }
  end

  defp receipt(_), do: nil
end
