defmodule PublicSituationMachineTurnZero.Architecture.AtRestFramingRead do
  @moduledoc "Read-only NINTH framing and ordered FOLD comparison in the current authenticated Holding."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    CardRelationings,
    Computatorium,
    FurnishingSurface,
    HeadTailRegistration,
    OperativeStringing,
    OrdinaryFraming,
    ProjectioningManifold,
    AtRestFoldSupport,
    SameMaterialSource,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, unit: 1]

  @story "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @story_path Path.expand("../../../" <> @story, __DIR__)
  @external_resource @story_path
  @story_bytes File.read!(@story_path)
  @assembly Jason.decode!(@story_bytes)["assembly"]
  @story_revision :sha256 |> :crypto.hash(@story_bytes) |> Base.encode16(case: :lower)
  @fold_source "CR-248 · 8c9c2424f6d15fd2cb3510d092ee0bba399c1866"

  def read(cards, holding, restep, b68) do
    turn = TheatreStanding.current_turn(cards)
    index = (turn && turn["index"]) || 0
    current = current(cards, turn, holding, restep)
    approaching = approaching(index, restep)
    medium = TraversalingPurchase.medium()
    registration = Computatorium.registration()
    optics = registration.optics
    continuity = continuity_reference(registration.inscriptions)
    [story_from, story_to | _] = @assembly["frames"]
    [transition | _] = @assembly["transitions"]

    %{
      turn: index,
      current: current,
      approaching: approaching,
      cells:
        Enum.map(cells(cards, holding, current, approaching), fn cell ->
          if cell.turn > 0 and cell.frame, do: Map.put(cell, :continuity, continuity), else: cell
        end),
      scope: "This owner's current Holding · one COB · read-only",
      next_rule: "Only the authorized same-occurrence successor receipt can change TURN.",
      story: %{
        source: @story,
        revision: @story_revision,
        from: frame(story_from, story_from["origin"], story_from["face"]),
        toward: frame(story_to, story_to["origin"], story_to["face"]),
        transition:
          Map.take(transition, ~w(id predecessor successor angle axis displacement inverse)),
        charts:
          Map.new(~w(A B), fn chart ->
            {chart,
             %{
               axis: direction(transition["axis"], chart),
               displacement: direction(transition["displacement"], chart)
             }}
          end)
      },
      datums:
        Map.new(~w(A B), fn chart ->
          {chart,
           %{
             here: point(medium["here"]["center"], chart),
             groundward: point(medium["groundward"], chart),
             seat: point(medium["seat"], chart),
             eye: point(medium["eye"], chart),
             structural: point(optics.structural_table, chart),
             finished: point(optics.finished_table, chart),
             sample: point(b68, chart),
             sample_offset: direction(sub(b68, optics.structural_table), chart),
             finished_offset:
               direction(sub(optics.finished_table, optics.structural_table), chart),
             inverse: norm(sub(b68, CardRelationings.native_point(point(b68, chart), chart)))
           }}
        end),
      fold: %{
        source: @fold_source,
        phase: "Appointed order · native attachment held",
        legs: [
          %{
            office: "OUT through the particular FIVE point",
            extent: 0.10,
            from: nil,
            toward: nil,
            direction: nil
          },
          %{
            office: "UP by Projectioning FROM HERE",
            extent: 0.10,
            from: nil,
            toward: nil,
            direction: nil
          }
        ],
        developed: 0.20,
        chord: nil,
        comparison_chords: %{
          perpendicular: conditional_chord(0),
          same_way: conditional_chord(1),
          opposed: conditional_chord(-1)
        },
        reverse_extent: 0.20,
        support_handover: AtRestFoldSupport.read(),
        refusal:
          "First missing operand · the same-occurrence particular FIVE point and mounted OUT basis. UP registration and occupied sweep follow.",
        pinching:
          "PINCHING · FOR Human Discussioning. Actual mechanism, contact and force remain unqualified."
      }
    }
  end

  defp cells(cards, holding, current, approaching) do
    turns =
      case TraversalingPurchase.course(cards) do
        %{"ship" => ^holding, "turns" => turns} -> turns
        _ -> []
      end

    origin = current(nil, nil, nil, nil)
    phase = if current.turn == 0, do: origin.phase, else: "originating reference"

    [Map.take(%{origin | phase: phase}, [:turn, :phase, :source, :frame])] ++
      Enum.map(1..2, fn index ->
        filed = Enum.find(turns, &(&1["index"] == index))

        cond do
          index == current.turn and current.phase == "acquired" ->
            registration(cards, holding, filed, "acquired · current")

          index != current.turn and not is_nil(filed) ->
            registration(cards, holding, filed, "retained historical")

          index == current.turn + 1 and approaching.frame ->
            approaching
            |> Map.take([
              :phase,
              :source,
              :term,
              :frame,
              :road,
              :budget,
              :pocket,
              :address,
              :file,
              :folder
            ])
            |> Map.put(:turn, index)

          true ->
            missing_cell(index)
        end
      end)
  end

  defp registration(
         cards,
         holding,
         %{
           "ship" => holding,
           "index" => index,
           "plane" => plane,
           "reciprocalSuccession" => %{"tailLink" => %{} = link} = receipt
         } = turn,
         phase
       ) do
    with true <- AcquiredTail.filed?(cards, turn),
         %{} = native <- frame(plane, plane["center"], plane["corners"]),
         %{} = section <- HeadTailRegistration.acquired(turn, "A"),
         %{"registration" => road_id, "path" => path} = road <-
           FurnishingSurface.acquired_road(turn),
         %{
           "authoredOrigin" => %{"holding" => ^holding, "descriptor" => file} = origin,
           "headTail" => %{"predecessor" => predecessor} = head_tail
         } <- receipt do
      saved = receipt["savedRooming"] || %{}
      pin = receipt["pinning"]
      tail = get_in(head_tail, ~w(tail point))
      prior = Enum.find(cards["traversaling_purchase"]["turns"], &(&1["index"] == index - 1))
      prior_receipt = prior && prior["reciprocalSuccession"]

      joined =
        prior_receipt && AcquiredTail.filed?(cards, prior) &&
          predecessor == Map.take(prior_receipt, ~w(turn material revision)) &&
          pin == get_in(receipt, ~w(predecessor tail)) &&
          pin == get_in(prior_receipt, ~w(headTail tail point))

      %{
        turn: index,
        phase: phase,
        source: "Owner-local retained Card TURN and linked ordinary receipt",
        frame: native,
        holding: holding,
        term: receipt["revision"],
        material: receipt["material"],
        file: Map.take(file, ~w(id revision source)),
        folder: origin["folderPath"],
        address: turn["address"],
        pocket: turn["aperture"],
        receipt: link["current"],
        predecessor: predecessor,
        predecessor_link: link["prior"],
        departure_frame: prior_frame(turn["precedingPlane"]),
        successive_pin_tail:
          case {joined, pin, tail} do
            {true, [_, _, _], [_, _, _]} ->
              %{previous_term: prior_receipt["revision"], charts: course([pin, tail])}

            _ ->
              nil
          end,
        event: OrdinaryFraming.restep_event(cards, turn),
        election: Map.take(saved, ~w(frame election pending pin receiver)),
        road: %{registration: road_id, interval: road["interval"], developed: road["developed"]},
        course: course(path),
        marks:
          Enum.map(
            get_in(receipt, ~w(authoredMarks marks)) || [],
            &Map.take(&1, ~w(identity address))
          ),
        geometry:
          Map.new(~w(A B), fn chart ->
            sign = &point(&1, chart)

            {chart,
             %{
               head: signed_point(get_in(head_tail, ~w(head projected toward)), chart),
               tail: signed_point(get_in(head_tail, ~w(tail point)), chart),
               pin: signed_point(pin, chart),
               inherited_from: signed_point(get_in(receipt, ~w(predecessor tail)), chart),
               section: Enum.map(section.native.paths, &Enum.map(&1, sign)),
               seat: signed_point(turn["seat"], chart),
               return: signed_point(turn["return"], chart)
             }}
          end),
        budget: OperativeStringing.budget(receipt["stringingCustody"], road, :filed),
        isolated_budget: Map.take(receipt["isolatedExtent"] || %{}, ~w(issued remaining))
      }
    else
      _ -> missing_cell(index)
    end
  end

  defp registration(_, _, %{"index" => index}, _), do: missing_cell(index)

  defp missing_cell(index) do
    %{
      turn: index,
      phase: "unavailable",
      source:
        "First missing operand · an intact same-Holding ordinary TURN receipt or matching authorized preparation.",
      frame: nil
    }
  end

  defp current(_, nil, _, _) do
    here = ProjectioningManifold.reliable()["here"]

    %{
      phase: "entering",
      turn: 0,
      source: "ProjectioningManifold.reliable/0 · HERE",
      frame: frame(here, here["center"], here["corners"]),
      receipt: nil,
      succession: nil,
      cob: nil
    }
  end

  defp current(cards, turn, holding, %{acquired: %{} = acquired}) do
    with %{binding: b, turn: %{"ship" => ^holding} = source} <- SameMaterialSource.read(cards),
         true <-
           b.turn == acquired.turn && b.material == acquired.material &&
             b.term == acquired.draft_revision &&
             b.address == acquired.address && b.pocket == acquired.pocket,
         true <- acquired.plane == Map.take(source["plane"], ~w(center basis corners)),
         %{} = native <-
           frame(source["plane"], source["plane"]["center"], source["plane"]["corners"]) do
      receipt = Map.take(b, [:term, :material, :file, :folder, :pocket, :address])
      prior = get_in(source, ~w(reciprocalSuccession headTail predecessor))
      custody = acquired.stringing_custody
      road = FurnishingSurface.acquired_road(source)

      %{
        phase: "acquired",
        turn: b.turn,
        source: "SameMaterialSource.read/1 · retained reciprocalSuccession",
        frame: native,
        receipt: receipt,
        succession: %{
          preceding: b.predecessor,
          predecessor: Map.take(prior || %{}, ~w(material revision turn)),
          frame: retained_prior_frame(cards, holding, b.predecessor, prior),
          departure_frame: prior_frame(source["precedingPlane"])
        },
        cob: %{
          traversaling: "Regard the retained source within this discrete TURN",
          furnishing: "Filed source remains in this owner's custody",
          course: course(road["path"]),
          stringing:
            Map.take(
              custody["stringing"] || %{},
              ~w(appointment extent occasion scope physicalIssue physicalGather)
            ),
          chaining:
            Map.take(
              custody["chaining"] || %{},
              ~w(source road terminal disposition physicalSecuring)
            ),
          reservation: b.road
        }
      }
    else
      _ -> unavailable(turn)
    end
  end

  defp current(_, turn, _, _), do: unavailable(turn)

  defp unavailable(turn),
    do: %{
      phase: "unavailable",
      turn: turn["index"],
      source: "Current qualified owner-local receipt unavailable",
      frame: nil,
      receipt: nil,
      succession: nil,
      cob: nil
    }

  defp approaching(index, %{prepared: %{preceding: index, plane: plane} = prep} = restep) do
    if native = frame(plane, plane["center"], plane["corners"]) do
      source = prep.documented_source
      descriptor = if is_map(source), do: source["descriptor"]
      folder = if is_map(source), do: source["path"]

      %{
        phase:
          if(is_binary(restep[:token]),
            do: "elected · material succession held",
            else: "prepared"
          ),
        after_turn: index,
        source: source,
        file: descriptor,
        folder: folder,
        term: prep.draft_revision,
        pocket: prep.pocket,
        address: prep.address,
        frame: native,
        road: prep[:reservation],
        budget: prep[:budget],
        receipt: nil
      }
    else
      missing_next(index)
    end
  end

  defp approaching(index, _), do: missing_next(index)

  defp missing_next(index),
    do: %{
      phase: "unavailable",
      after_turn: index,
      source: "Matching signed successor preparation unavailable",
      frame: nil,
      receipt: nil
    }

  defp retained_prior_frame(cards, holding, index, %{} = binding) when index > 0 do
    with %{"ship" => ^holding, "turns" => turns} <- TraversalingPurchase.course(cards),
         %{"ship" => ^holding, "reciprocalSuccession" => receipt} = prior <-
           Enum.find(turns, &(&1["index"] == index)),
         true <- AcquiredTail.filed?(cards, prior),
         true <-
           Map.take(binding, ~w(turn material revision)) ==
             Map.take(receipt, ~w(turn material revision)) do
      prior_frame(prior["plane"])
    else
      _ -> nil
    end
  end

  defp retained_prior_frame(_, _, _, _), do: nil

  defp continuity_reference(inscriptions) do
    lines =
      inscriptions
      |> Enum.filter(&(&1.id in ~w(half-here half-across)))
      |> Enum.map(fn %{id: id, office: office, source: source, points: native} ->
        charts =
          Map.new(~w(A B), fn chart ->
            [from, toward] = Enum.map(native, &point(&1, chart))
            inverse = Enum.map([from, toward], &CardRelationings.native_point(&1, chart))

            {chart,
             %{
               from: from,
               toward: toward,
               displacement: sub(toward, from),
               inverse_residual: Enum.zip_with(native, inverse, &norm(sub(&1, &2))) |> Enum.max()
             }}
          end)

        %{id: id, office: office, source: source, charts: charts}
      end)

    %{
      phase: "Filed commissioned partition · PRETEND",
      lines: lines,
      acquired: nil,
      first_missing:
        "Owner-local File / TERM / TURN with ordered HALF endpoint addresses tied to this PIN and TAIL."
    }
  end

  defp prior_frame(%{} = plane), do: frame(plane, plane["center"], plane["corners"])
  defp prior_frame(_), do: nil

  defp frame(%{"basis" => [_, _, _] = basis}, [_, _, _] = origin, corners) do
    if ProjectioningManifold.finite_basis(corners) do
      Map.new(~w(A B), fn chart ->
        {chart,
         %{
           origin: point(origin, chart),
           basis: Enum.map(basis, &direction(&1, chart)),
           corners: Enum.map(corners, &point(&1, chart))
         }}
      end)
    end
  end

  defp frame(_, _, _), do: nil

  defp course([first | _] = path) do
    last = List.last(path)
    offset = sub(last, first)
    length = norm(offset)

    Map.new(~w(A B), fn chart ->
      {chart,
       %{
         from: point(first, chart),
         toward: point(last, chart),
         displacement: direction(offset, chart),
         direction: if(length > 1.0e-9, do: direction(unit(offset), chart)),
         chord: length,
         ordered_road: Enum.map(path, &point(&1, chart))
       }}
    end)
  end

  defp course(_), do: nil
  defp conditional_chord(cosine), do: 0.10 * :math.sqrt(2 + 2 * cosine)
  defp signed_point([_, _, _] = value, chart), do: point(value, chart)
  defp signed_point(_, _), do: nil
  defp point(value, chart), do: CardRelationings.point(value, chart)
  defp direction(v, chart), do: sub(point(v, chart), point([0, 0, 0], chart))
end
