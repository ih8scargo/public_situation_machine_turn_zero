defmodule PublicSituationMachineTurnZero.Architecture.AcquiredTail do
  @moduledoc """
  Link the two acquired records at the existing Card writer. The link is an
  integrity check in local custody, never an invitation or a material copy.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    Bearingings,
    CardRelationings,
    CollarRegistration,
    ConstitutionalAlignment,
    DirectedHarbor,
    OrdinaryFraming,
    ProjectioningManifold,
    SameMaterialSource,
    SeventhStaging,
    TheatreStanding,
    TwoArrows
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  # Only acquisition fields. Subsequent Regarding and the live pose are not
  # part of the recorded occurrence. Normalize native and stored JSON keys.
  defp stamp(turn, receipt) do
    [
      Map.take(turn, ~w(index preceding aperture address ship plane deformation succession)),
      Map.take(
        receipt,
        ~w(turn material revision aperture bearing predecessor pinning
       authoredMarks authoredHead road headTail interpolation stringingCustody groundwardCoursing firstXt needleFrom fifth)
      )
    ]
    |> Jason.encode!()
    |> Jason.decode!()
    |> DirectedHarbor.seal()
  end

  defp stamp(t), do: stamp(t, t["reciprocalSuccession"] || %{})

  defp predecessor(nil), do: nil

  defp predecessor(prior) do
    receipt = prior["reciprocalSuccession"] || %{}

    DirectedHarbor.seal(
      {stamp(prior), Map.take(receipt, ~w(tailLink authoredOrigin savedRooming))}
    )
  end

  def bind(prior, turn, receipt) do
    Map.put(receipt, "tailLink", %{
      "prior" => predecessor(prior),
      "current" => stamp(turn, receipt)
    })
  end

  def intact?(cards) do
    case TheatreStanding.current_turn(cards) do
      %{"reciprocalSuccession" => %{}} = turn -> valid?(cards, turn)
      _ -> true
    end
  end

  # Earlier receipts remain readable in their original scope. Never issue
  # a retrospective stamp or treat a missing historical link as verified.
  def valid?(cards, %{"reciprocalSuccession" => %{"tailLink" => link}} = turn) do
    case Enum.take(cards["traversaling_purchase"]["turns"], -2) do
      [^turn] ->
        turn["index"] == 1 and turn["preceding"] == 0 and
          link == %{"prior" => nil, "current" => stamp(turn)}

      [prior, ^turn] ->
        prior["index"] == turn["preceding"] and prior["index"] + 1 == turn["index"] and
          prior["ship"] == turn["ship"] and
          link == %{"prior" => predecessor(prior), "current" => stamp(turn)} and
          prior_intact?(prior)

      _ ->
        false
    end
  end

  def valid?(cards, %{"reciprocalSuccession" => %{} = receipt}) do
    case Enum.take(cards["traversaling_purchase"]["turns"], -2) do
      [%{"reciprocalSuccession" => %{} = prior}, _] ->
        not Map.has_key?(prior, "tailLink") and
          receipt["headTail"]["predecessor"] == Map.take(prior, ~w(turn material revision))

      _ ->
        true
    end
  end

  def valid?(_, _), do: false

  # The caller must first resolve the exact retained Cabinet entry and event.
  def filed?(cards, turn) do
    case Enum.drop_while(cards["traversaling_purchase"]["turns"], &(&1 != turn)) do
      [^turn, %{"reciprocalSuccession" => %{"tailLink" => link}} | _] ->
        prior_intact?(turn) and link["prior"] == predecessor(turn)

      [^turn | _] ->
        prior_intact?(turn)

      _ ->
        false
    end
  end

  defp prior_intact?(%{"reciprocalSuccession" => %{"tailLink" => link}} = prior),
    do: link["current"] == stamp(prior)

  defp prior_intact?(_), do: true

  def read(cards, chart) when chart in ~w(A B) do
    with %{turn: t} <- SameMaterialSource.read(cards), do: course(cards, t, chart)
  end

  def read(_, _), do: nil

  def course(cards, %{"reciprocalSuccession" => %{"tailLink" => _}} = t, chart)
      when chart in ~w(A B) do
    prior = Enum.at(cards["traversaling_purchase"]["turns"], -2)
    r = t["reciprocalSuccession"]

    with true <- valid?(cards, t),
         %{} = current <- record(cards, t, chart),
         {:ok, predecessor} <- previous(cards, prior, t, chart),
         true <- r["pinning"] == t["succession"]["pin"] do
      relinquish = OrdinaryFraming.restep_event(cards, t)

      %{
        current: current,
        time: %{
          turn: t["index"],
          ordered_revisions: get_in(r, ["authoredMarks", "termOrder", "count"]),
          operator_clock: %{
            occurrence: %{
              turn: current.turn,
              term: r["revision"],
              road: r["road"]["registration"]
            },
            cob: %{turns: 1, office: "RE-ZIPPERING and qualified Return"},
            human: [
              %{office: "PIVOTING FOR Regarding", optional: true},
              %{office: "STAGING FOR STANDING", optional: true}
            ],
            standing: "held",
            pending:
              if(relinquish,
                do: "COB completion with qualified Return",
                else: "Authenticated RE-STEP and COB completion with qualified Return"
              )
          },
          human_aperture: %{take_up: nil, relinquish: relinquish},
          cob: %{
            re_zippering: nil,
            standing: get_in(r, ["twoArrows", "tail", "reZippering", "standing"])
          }
        },
        previous: predecessor,
        pin: CardRelationings.point(r["pinning"], chart),
        roundabout: roundabout(cards, t, prior, current, relinquish, chart),
        purchase_from: if(predecessor, do: predecessor.tail),
        same_path:
          if(prior, do: prior["reciprocalSuccession"]["road"]["path"] == r["road"]["path"]),
        same_registration:
          if(prior,
            do: prior["reciprocalSuccession"]["road"]["registration"] == r["road"]["registration"]
          )
      }
    else
      _ -> nil
    end
  end

  def course(_, _, _), do: nil

  defp roundabout(_cards, _turn, _prior, _current, nil, _chart), do: nil

  defp roundabout(cards, turn, prior, current, occurrence, chart) do
    held = TwoArrows.held(prior)
    closure = TwoArrows.closing_read(%{"plane" => turn["plane"]}, held)
    bar = SeventhStaging.observation(cards, turn["ship"])
    sign = &CardRelationings.point(&1, chart)
    receipt = turn["reciprocalSuccession"]

    %{
      occurrence: occurrence,
      material: Map.take(receipt, ~w(turn revision)),
      here: current.here,
      computational_pin: sign.(receipt["pinning"]),
      filed_return: sign.(turn["return"]),
      return_inverse_residual:
        norm(sub(CardRelationings.native_point(sign.(turn["return"]), chart), turn["return"])),
      roundabout_reference: %{
        source: held["source"],
        from: if(held["origin"], do: sign.(held["origin"])),
        toward: current.here,
        predecessor: prior && prior["index"]
      },
      tail_presentation: %{
        office: "PRETEND YT TOWARD YT Tail OUT OF the Monitor",
        source: %{
          revision: "c771624ef150c2a0fb4b294bb47cfad6bd41ba64",
          path: "docs/architecture/geometry/yt-ground-field-reservation-2026-11-16.md"
        },
        authored_road: receipt["road"]["registration"],
        terminal: current.tail
      },
      tail_closure: %{
        source: get_in(closure, ["line", "source"]),
        endpoints: if(line = closure["line"], do: Enum.map([line["from"], line["toward"]], sign)),
        comparison: get_in(closure, ["comparison", chart]),
        fitted_end: closure["end"],
        refusal: closure["refusal"]
      },
      seventh: current.phase,
      filed_bar: if(bar && bar.filed, do: Map.take(bar.filed, [:occasion, :station, :fraction])),
      sail_cloth_transfer:
        case CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], turn, chart) do
          %{"openedAt" => opened, "cupToCollar" => transfer} ->
            Map.take(
              transfer,
              ~w(sailclothSource purchases transported collarBasis inverseResidual)
            )
            |> Map.put("openedAt", opened)

          _ ->
            nil
        end,
      supported_return: nil
    }
  end

  defp previous(_, nil, %{"index" => 1} = t, _) do
    if t["succession"]["pin"] == ProjectioningManifold.reliable()["here"]["center"],
      do: {:ok, nil}
  end

  defp previous(cards, prior, t, chart) do
    p = prior["reciprocalSuccession"]
    r = t["reciprocalSuccession"]
    pin = r["pinning"]

    with %{} = old <- record(cards, prior, chart),
         true <-
           r["predecessor"] == %{"turn" => p["turn"], "material" => p["material"], "tail" => pin},
         true <- r["stringingCustody"]["preceding"] == Map.take(p, ~w(turn material revision)),
         true <- r["headTail"]["predecessor"] == Map.take(p, ~w(turn material revision)),
         true <-
           pin == p["headTail"]["tail"]["point"] and
             pin == ConstitutionalAlignment.terminal(prior),
         %{"charts" => charts} <- ConstitutionalAlignment.purchase(prior, t["plane"]),
         true <- charts[chart]["from"] == old.tail,
         true <-
           t["succession"]["office"] == "retained-tunnel" or
             t["succession"]["purchase"]["charts"] == charts do
      {:ok, old}
    else
      _ -> nil
    end
  end

  defp record(cards, %{"reciprocalSuccession" => r} = t, chart) when is_map(r) do
    road = r["road"]
    here = ProjectioningManifold.reliable()["here"]

    with %{} = phase <- AtRestStorybooking.phase(t),
         {:ok, _} <- AtRestStorybooking.replay(t),
         %{extent: extent} <- SameMaterialSource.reserve(r["authoredMarks"]),
         true <- t["index"] == r["turn"] and t["aperture"] == r["aperture"],
         true <- r["stringingCustody"]["authoredSource"] == r["authoredMarks"]["source"],
         true <- r["stringingCustody"]["term"] == r["revision"],
         true <- r["authoredMarks"]["priorMaterial"] == r["predecessor"],
         true <-
           r["authoredMarks"]["road"] == Map.take(road, ~w(registration interval developed)),
         true <- r["revision"] == r["authoredMarks"]["revision"],
         true <- r["headTail"]["result"] == Map.take(r, ~w(turn material revision)),
         true <- registered_departure?(cards, t, road["fromFrame"], here),
         [first | _] = path <- road["path"],
         true <- match?([_, _ | _], path) or retained_station?(r, phase),
         true <-
           first == road["fromFrame"]["center"] and
             List.last(path) == r["headTail"]["tail"]["point"],
         measured = Bearingings.arc(path, chart)["developed"],
         true <- abs(measured - road["developed"]) < 1.0e-9 do
      sign = &CardRelationings.point(&1, chart)

      record = %{
        turn: t["index"],
        phase: phase,
        extent: extent,
        length: measured,
        here: sign.(here["center"]),
        tail: sign.(List.last(path))
      }

      if first == here["center"], do: record, else: Map.put(record, :departure, sign.(first))
    else
      _ -> nil
    end
  end

  defp record(_, _, _), do: nil

  defp retained_station?(
         %{"fifth" => %{"phase" => "retained", "tail" => tail, "pinning" => tail}},
         %{office: "retained-tunnel"}
       ),
       do: true

  defp retained_station?(_, _), do: false

  defp registered_departure?(cards, turn, frame, here) do
    if frame == Map.take(here, ~w(center basis)) do
      true
    else
      # Correspondence starts a same-Pocketing Road in the predecessor's
      # opening frame. Resolve that frame by its signed TURN instead of a pose.
      turns = cards["traversaling_purchase"]["turns"]

      with %{} = prior <- Enum.find(turns, &(&1["index"] == turn["preceding"])),
           %{} = source <- departure_turn(turns, prior, turn["aperture"]),
           true <- filed?(cards, source) do
        frame == Map.take(ProjectioningManifold.inherited_plane(source), ~w(center basis))
      else
        _ -> false
      end
    end
  end

  defp departure_turn(turns, %{"aperture" => pocket} = prior, pocket) do
    opening = get_in(prior, ~w(succession tunnel openedAt))

    with %{"preceding" => preceding} <- Enum.find(turns, &(&1["index"] == opening)),
         do: Enum.find(turns, &(&1["index"] == preceding))
  end

  defp departure_turn(_, prior, _), do: prior

  def describe(nil), do: "No verified Tail link for this occurrence."

  def describe(%{
        current: current,
        previous: previous,
        time: %{operator_clock: clock, human_aperture: aperture}
      }) do
    prefix =
      if previous do
        "TURN #{previous.turn} Tail = PINNING and purchase FROM [#{point(previous.tail)}]. #{previous.extent} → #{current.extent} CUBICAL."
      else
        "First PINNING at reliable HERE. #{current.extent} CUBICAL."
      end

    departure =
      case current do
        %{departure: frame} -> "the signed opening frame [#{point(frame)}]"
        _ -> "reliable HERE [#{point(current.here)}]"
      end

    transition =
      if event = aperture.relinquish do
        "Needle relinquished through signed RE-STEP · occasion #{event["occasion"]}. "
      else
        ""
      end

    prefix <>
      " Road starts at #{departure} · developed #{decimal(current.length)}. " <>
      transition <>
      "Operator Clock · COB ONE, Human TWO by choice · #{clock.pending} #{clock.standing}."
  end

  defp point(p), do: Enum.map_join(p, ", ", &decimal/1)
  defp decimal(n), do: :erlang.float_to_binary(n * 1.0, decimals: 9)
end
