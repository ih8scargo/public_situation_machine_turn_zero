defmodule PublicSituationMachineTurnZero.Architecture.HornTunneling do
  @moduledoc "Source-bound Horn sections, reciprocal transport and the signed ordinary Tail succession."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    ConstitutionalAlignment,
    EmbodiedRegarding,
    FurnishingSurface,
    SeatEqualization,
    SeamContacts,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  @tolerance 1.0e-9

  def elect(cards, %{"holding" => holding, "horn" => %{"toward" => holding} = source}) do
    if FurnishingSurface.ordinary?(cards) && SeatEqualization.read(cards)["taken"] &&
         is_nil(cards["seventh_staging"]) &&
         FurnishingSurface.read(cards)["text"] == "" do
      {:ok, Map.put(cards, "horn_source", source), "Regard the elected incoming Horn",
       Map.take(source, ~w(file course toward filing))}
    else
      {:error, "Elect the incoming Horn from the occupied Seat at rest before drawing the Bar."}
    end
  end

  def elect(_, _), do: {:error, "Elect the exact consented incoming Horn file."}

  def release(%{"seventh_staging" => nil} = cards),
    do: release(Map.delete(cards, "seventh_staging"))

  def release(cards) when not is_map_key(cards, "seventh_staging") do
    {:ok, Map.delete(cards, "horn_source"), "Relinquish the incoming Horn election", %{}}
  end

  def release(_),
    do: {:error, "Relinquish the held Bar STAGING before setting down this Horn election."}

  def qualify(cards, stage, responsive) do
    case {cards["horn_source"], stage && stage["horn"]} do
      {nil, nil} ->
        :ok

      {%{}, %{"eye" => eye, "aperture" => plane}} when is_map(responsive) ->
        if eye_in(plane, responsive) == eye,
          do: :ok,
          else:
            {:error,
             "Recover the elected Eye ray through the staged Horn aperture before RE-STEP."}

      _ ->
        {:error, "Draw the Bar to stage the elected Horn before this qualified RE-STEP."}
    end
  end

  def acquired(turn, nil), do: turn

  def acquired(turn, shaped),
    do: Map.put(turn, "hornTunneling", Map.put(shaped, "turn", turn["index"]))

  def read(cards, face) do
    %{
      "source" =>
        cards["horn_source"] && Map.take(cards["horn_source"], ~w(file filing course toward)),
      "staged" => present(get_in(cards, ["seventh_staging", "horn"]), face),
      "acquired" => Enum.map(history(cards), &present(&1, face))
    }
  end

  def history(cards) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []
    for %{"hornTunneling" => record} <- turns, do: record
  end

  def prospect(cards, proposal, responsive) do
    case cards["horn_source"] do
      nil -> {:ok, nil}
      source -> prospect(cards, proposal, responsive, source)
    end
  end

  defp prospect(cards, proposal, responsive, source) do
    course = TraversalingPurchase.course(cards)
    prior = TraversalingPurchase.current(course)
    plane = proposal["plane"]
    station = abs(responsive.bar_scan)
    trace = source["trace"]

    with "new" <- proposal["apertureOffice"],
         true <- station > 0 && station < length(trace) - 1,
         %{"charts" => %{"A" => purchase}} <- ConstitutionalAlignment.purchase(prior, plane),
         true <- abs(purchase["signedDegrees"]) > @tolerance,
         %{"forwardInsideSection" => true} = eye <- eye_in(plane, responsive),
         {:ok, shaped} <- shape(source, plane, station, eye) do
      before = CollarRegistration.acquired(course["turns"], prior, "A")

      after_collar =
        CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "A"), "A")

      fold = collar_transport(before["cupToCollar"], after_collar["cupToCollar"], purchase)
      prior_tail = preceding_tail(prior, before)

      {:ok,
       Map.merge(shaped, %{
         "source" => Map.take(source, ~w(file course toward filing)),
         "receiver" => %{
           "holding" => prior["ship"],
           "pocket" => proposal["pocket"],
           "station" => station
         },
         "predecessor" => prior_tail,
         "tail" =>
           Map.put(shaped["tail"], "address", [
             prior["ship"],
             prior["index"] + 1,
             proposal["pocket"],
             station
           ]),
         "collar" => fold,
         "purchase" => purchase,
         "valveCollar" =>
           ordered_passage(shaped["path"], after_collar["cupToCollar"]["transported"])
       })}
    else
      {:error, _} = refusal ->
        refusal

      %{"forwardInsideSection" => false} ->
        {:error,
         "Align the independent Eye ray through the finite receiving aperture before drawing the Bar."}

      _ ->
        {:error,
         "Horn TUNNELING requires a changed Bearing and a through station between the two ends."}
    end
  end

  defp eye_in(plane, responsive) do
    eye = EmbodiedRegarding.read(responsive.human_pivot, responsive.seated_plane, nil, "A")["eye"]
    ClaspedSections.incidence(plane["corners"], eye["origin"], eye["direction"], "A")
  end

  defp shape(source, plane, station, eye) do
    anchor = Enum.at(source["trace"], station)
    center = plane["center"]
    [_, _, normal] = plane["basis"]
    chart = &CardThreshold.chart(&1, anchor, source["basis"])
    carry = &CardThreshold.resolve(chart.(&1), center, plane["basis"])

    inverse =
      &CardThreshold.resolve(
        CardThreshold.chart(&1, center, plane["basis"]),
        anchor,
        source["basis"]
      )

    path = Enum.map(source["trace"], carry)
    before = Enum.at(path, station - 1)
    after_point = Enum.at(path, station + 1)
    depths = Enum.map([before, after_point], &dot(sub(&1, center), normal))
    incoming = sub(center, before)
    departing = sub(after_point, center)
    tail = ClaspedSections.incidence(plane["corners"], before, unit(incoming), "A")
    leave = ClaspedSections.incidence(plane["corners"], center, unit(departing), "A")

    if hd(depths) < -@tolerance && List.last(depths) > @tolerance && tail["forwardInsideSection"] &&
         abs(tail["parameter"] - norm(incoming)) < @tolerance && is_number(leave["parameter"]) &&
         abs(leave["parameter"]) < @tolerance do
      sections = Enum.map(source["sections"], fn section -> Enum.map(section, carry) end)
      back = Enum.map(path, inverse)
      [sender_from | _] = source["senderTail"]
      residual = Enum.zip_with(back, source["trace"], &norm(sub(&1, &2))) |> Enum.max()

      {:ok,
       %{
         "path" => path,
         "sections" => sections,
         "aperture" => Map.take(plane, ~w(center basis corners extent)),
         "tail" => %{
           "pin" => center,
           "along" => path,
           "incidence" => tail,
           "departure" =>
             Map.merge(leave, %{
               "parameterResidual" => leave["parameter"],
               "parameter" => 0.0,
               "intersection" => center,
               "forwardInsideSection" => true
             }),
           "neighborDepths" => depths
         },
         "eye" => eye,
         "seam" => SeamContacts.finite_course(FurnishingSurface.geometry(0).seam, path, "A"),
         "senderRegarding" => %{
           "ytTowardYt" => source["senderTail"],
           "cobPath" => back,
           "eyeCrossing" => inverse.(eye["intersection"]),
           "tailPin" => inverse.(center),
           "alongYt" => Enum.map(back, &CardThreshold.chart(&1, sender_from, source["basis"])),
           "roundTripResidual" => residual
         }
       }}
    else
      {:error,
       "The ordered Horn stations do not cross the finite receiving aperture in the appointed direction."}
    end
  end

  defp present(nil, _face), do: nil

  defp present(record, face) do
    point = &CardRelationings.point(&1, face)
    vector = &sub(point.(&1), point.([0, 0, 0]))
    line = &Enum.map(&1, point)

    incidence = fn ray ->
      ray
      |> Map.update!("origin", point)
      |> Map.update!("direction", vector)
      |> Map.update!("intersection", point)
    end

    tail = fn reading ->
      reading = reading |> Map.update!("pin", point) |> Map.update!("along", line)

      case reading do
        %{"incidence" => _, "departure" => _} ->
          reading |> Map.update!("incidence", incidence) |> Map.update!("departure", incidence)

        _ ->
          reading
      end
    end

    record
    |> Map.update!("path", line)
    |> Map.update!("sections", &Enum.map(&1, line))
    |> Map.update!("aperture", fn plane ->
      plane
      |> Map.update!("center", point)
      |> Map.update!("corners", line)
      |> Map.update!("basis", &Enum.map(&1, vector))
    end)
    |> Map.update!("predecessor", tail)
    |> Map.update!("tail", tail)
    |> Map.update!("eye", incidence)
    |> Map.update!("collar", fn collar ->
      collar
      |> Map.update!("axis", vector)
      |> Map.update!("preceding", line)
      |> Map.update!("prospective", line)
      |> Map.update!("recovered", line)
    end)
    |> Map.update!("purchase", fn purchase ->
      purchase
      |> Map.update!("from", point)
      |> Map.update!("axis", vector)
      |> Map.update!("inherited", vector)
      |> Map.update!("toward", vector)
    end)
    |> Map.put(
      "seam",
      SeamContacts.finite_course(FurnishingSurface.geometry(0).seam, record["path"], face)
    )
    |> Map.update!("valveCollar", fn fittings ->
      fittings
      |> Map.update!("valveEntries", &Enum.map(&1, incidence))
      |> Map.update!("collarEntries", &Enum.map(&1, incidence))
    end)
    |> Map.put("face", face)
  end

  defp preceding_tail(%{"hornTunneling" => %{"tail" => tail}}, _collar), do: tail

  defp preceding_tail(prior, collar) do
    %{
      "address" => [prior["ship"], prior["index"], prior["aperture"]],
      "pin" => ConstitutionalAlignment.terminal(prior),
      "along" => collar["ytTowardYt"],
      "office" => "inherited YT TOWARD YT FROM THERE"
    }
  end

  defp collar_transport(before, received, purchase) do
    origin = before["collar"]
    axis = purchase["axis"]
    degrees = purchase["signedDegrees"]
    radians = degrees * :math.pi() / 180

    moved =
      Enum.map(
        before["transported"],
        &add(origin, RoomRibbon.rotate(sub(&1, origin), axis, radians))
      )

    back = Enum.map(moved, &add(origin, RoomRibbon.rotate(sub(&1, origin), axis, -radians)))

    %{
      "source" => before["sailclothSource"],
      "axis" => axis,
      "signedDegrees" => degrees,
      "preceding" => before["transported"],
      "prospective" => moved,
      "recovered" => back,
      "inverseResidual" => residual(back, before["transported"]),
      "receivingResidual" => residual(moved, received["transported"])
    }
  end

  defp residual(a, b), do: Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()

  defp ordered_passage(path, collar) do
    valve = ClaspedSections.valve().flap.outline
    valve_hits = finite_hits(path, valve)
    collar_hits = finite_hits(path, collar)

    %{
      "valveSource" => "/route/ribbon/16/vertices",
      "collarSource" => "/piece/fittings/sail/0/0–3",
      "valveEntries" => valve_hits,
      "collarEntries" => collar_hits,
      "ordered" =>
        Enum.any?(valve_hits, fn from ->
          Enum.any?(collar_hits, &(from["along"] < &1["along"]))
        end)
    }
  end

  defp finite_hits(path, section) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map_reduce(0.0, fn [from, toward], distance ->
      delta = sub(toward, from)
      length = norm(delta)
      entry = ClaspedSections.incidence(section, from, unit(delta), "A")

      hit =
        if entry["forwardInsideSection"] && entry["parameter"] <= length + @tolerance,
          do: Map.put(entry, "along", distance + entry["parameter"])

      {hit, distance + length}
    end)
    |> elem(0)
    |> Enum.reject(&is_nil/1)
  end
end
