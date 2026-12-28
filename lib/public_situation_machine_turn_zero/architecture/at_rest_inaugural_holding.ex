defmodule PublicSituationMachineTurnZero.Architecture.AtRestInauguralHolding do
  @moduledoc "Same-occurrence inaugural registration and session-local COB Regarding."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStagePlate,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    InauguralComingAboard,
    SeatEqualization,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, scale: 2, sub: 2]

  @screen_depth 0.009

  def registrations(touch, seated) do
    holding = touch["holding"]
    occasion = touch["occasion"]
    seat = seated["seat"]
    sacral = seated["sacral"]
    [left, right] = working = Computatorium.reference().bar
    native = TheatreStanding.bar_reference()
    cross = TheatreStanding.referent("projectioning-cross")
    authored = nil
    presentation = touch["presentation"]
    finite = presentation["finitePoint"]

    %{
      "holding" => holding,
      "occasion" => occasion,
      "pair" => [
        %{
          "office" => "Seated Standing TO the Seat",
          "status" => "registered",
          "source" => "SeatEqualization.read/1",
          "seat" => signed(seat),
          "sacral" => signed(sacral),
          "physicalTransmission" => nil
        },
        %{
          "office" => "Regarding Bar at the appointed I locality at TWO",
          "status" => "prepared-reference",
          "source" => "Computatorium.reference/0 · TheatreStanding.bar_reference/0 · CR-185",
          "nativeBar" => Enum.map(native, &signed/1),
          "workingBar" => Enum.map(working, &signed/1),
          "axis" => directions(sub(right, left)),
          "two" => signed(cross),
          "letter" => "I",
          "authoredOccurrence" => authored,
          "fittedContact" => nil
        }
      ],
      "screen" => %{
        "mode" => touch["mode"],
        "viewport" => presentation["viewport"],
        "screenLocal" => presentation["local"],
        "presentedPoint" => finite,
        "eyeTowardPresentedPoint" => finite && directions(sub(finite["A"], touch["bodilyEye"])),
        "eyeTowardMonitorCenter" => directions(touch["bodilyEyeTowardMonitor"]),
        "physicalFinger" => nil
      },
      "materialEffect" => "none"
    }
  end

  def read(cards, local, owner, first, successor) do
    touch = touch(cards)
    binding = binding(cards, owner)
    hand = if binding && local[:inaugural_hold][:binding] == binding, do: local.inaugural_hold
    phase = InauguralComingAboard.phase(cards)
    turn = SeatEqualization.read(cards)["turn"]
    pockets = InauguralComingAboard.pockets(InauguralComingAboard.prepared())
    pose = AtRestStagePlate.standing_cob(cards, "A")

    %{
      phase: phase,
      turn: turn,
      registration: touch["inauguralRegistrations"],
      occasion: touch["occasion"],
      continuing: not is_nil(binding),
      hand: if(hand, do: Map.take(hand, [:phase, :choice]), else: %{phase: :idle, choice: nil}),
      mark: if(hand, do: hand.mark, else: pose),
      actual_mark: if(pose.pointer_elected, do: pose.tip),
      installed_purchase: nil,
      authored_issuing: nil,
      receipt_one: first && Map.take(first, [:pocket, :address]),
      receipt_two: successor && Map.take(successor, ~w(source address)),
      prospective_pockets: Enum.map(pockets, &Map.take(&1, ~w(key ordinal center))),
      apparatus: apparatus()
    }
  end

  def operate(cards, local, owner, holding, %{"operation" => operation, "occasion" => occasion})
      when is_binary(holding) do
    with {^owner, ^holding, ^occasion} = binding <- binding(cards, owner),
         current <- local[:inaugural_hold],
         hand <- if(current && current.binding == binding, do: current),
         {:ok, next} <- transition(hand, operation, binding, cards) do
      {:ok, Map.put(local, :inaugural_hold, next)}
    else
      {:error, _} = refusal -> refusal
      _ -> {:error, "Recover your current, unrelinquished FIRST TOUCH and the same Holding."}
    end
  end

  def operate(_, _, _, _, _),
    do: {:error, "Recover a signed inaugural Holding before taking hold."}

  defp transition(hand, "hold", binding, cards)
       when is_nil(hand) or hand.phase in [:released, :withheld] do
    {:ok,
     %{
       binding: binding,
       phase: :held,
       choice: nil,
       mark: AtRestStagePlate.standing_cob(cards, "A")
     }}
  end

  defp transition(%{phase: :held} = hand, "purchase", _, _),
    do: {:ok, %{hand | phase: :purchase}}

  defp transition(%{phase: phase} = hand, "squeeze-" <> choice, _, _)
       when phase in [:held, :purchase] and choice in ~w(here across),
       do: {:ok, %{hand | choice: choice}}

  defp transition(%{phase: phase} = hand, "release", _, _) when phase in [:held, :purchase],
    do: {:ok, %{hand | phase: :released, choice: nil}}

  defp transition(%{} = hand, "withhold", _, _),
    do: {:ok, %{hand | phase: :withheld, choice: nil}}

  defp transition(_, _, _, _),
    do:
      {:error,
       "Take hold, then elect the separate PRETEND Purchase or SQUEEZE. No furnishing issued."}

  defp touch(cards), do: get_in(cards, ~w(inaugural_coming_aboard firstTouch))

  defp binding(cards, owner) when is_binary(owner) do
    retired = get_in(cards, ~w(inaugural_coming_aboard firstTouchRelease))

    with nil <- retired,
         %{"holding" => holding, "occasion" => occasion} <- touch(cards),
         true <- is_binary(holding) and is_integer(occasion) do
      {owner, holding, occasion}
    else
      _ -> nil
    end
  end

  defp binding(_, _), do: nil

  defp apparatus do
    native = Computatorium.native_world()["stock"]
    [[_, _, near], [_, _, rear]] = native["cb:glass"]["bounds"]
    [[_, _, m_near], [_, _, m_rear]] = native["cb:monitor"]["bounds"]
    screen = AtRestStagePlate.first_touch_monitor().faces["A"]
    [_, _, normal] = screen.basis
    candidate = add(screen.origin, scale(normal, @screen_depth))
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    compact = 1.10 * (1 - 1 / :math.sqrt(2))

    %{
      triangle: [
        signed(body["hips"]["left"]),
        signed(body["sacral"]),
        signed(body["hips"]["right"])
      ],
      eye: signed(body["eyeBar"]["origin"]),
      eye_bar: [signed(body["eyeBar"]["origin"]), signed(body["eyeBar"]["tip"])],
      seat_back: native["cb:seat-back"]["bounds"],
      seat_back_appointed_offset: 0.75,
      pane_depths: [near, rear],
      stock: rear - near,
      origin_appointment: @screen_depth,
      screen_trial: signed(candidate),
      monitor_bounds: [m_near, m_rear],
      in_monitor: Enum.at(candidate, 2) >= m_near and Enum.at(candidate, 2) <= m_rear,
      appointed_origin: nil,
      pixel_addresses: ["1.23", "1.32"],
      native_pixel_correspondence: nil,
      one_up_over: 1,
      deterministic_one: compact,
      complementary_one: 1.10 / :math.sqrt(2)
    }
  end

  defp signed(point), do: %{"A" => point, "B" => CardRelationings.point(point, "B")}
  defp directions(vector), do: %{"A" => vector, "B" => ClaspedSections.vector(vector, "B")}
end
