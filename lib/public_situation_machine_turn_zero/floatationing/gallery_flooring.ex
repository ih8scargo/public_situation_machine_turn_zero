defmodule PublicSituationMachineTurnZero.Floatationing.GalleryFlooring do
  @moduledoc "Signed Gallery Regard and reversible owner-local Line Placementing."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ContinuityProduction,
    DirectedHarbor,
    ResponsiveApproach,
    RoomingFashion
  }

  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Workshop.{
    ComingAboardAppliance,
    GroceryFurnishing,
    Surfacing
  }

  @flooring_source "Follow the Material · steering/registration.mjs · reserved flooring:0"

  def read(reference) do
    survey = ResponsiveApproach.source()

    rooms =
      Enum.map(survey["doors"], fn door ->
        room = ResponsiveApproach.rooming(door["id"])

        %{
          id: room["id"],
          threshold: room["threshold"],
          threshold_source: room["thresholdSource"],
          jamb: room["jamb"],
          outline: room["points"],
          floor: room["floor"],
          floor_source: room["floorSource"],
          charts:
            Map.new(["A", "B"], fn chart ->
              {chart,
               %{
                 threshold: signed(room["threshold"], chart),
                 floor: signed_points(room["floor"], chart),
                 jamb: signed_points(room["jamb"], chart)
               }}
            end)
        }
      end)

    %{
      floor: survey["floor"],
      rooms: rooms,
      seat: reference.seat,
      origin: survey["origin"],
      source: reference.source,
      flooring_source: @flooring_source,
      levels:
        for level <- 0..2 do
          %{
            id: "flooring:#{level}",
            level: level,
            status:
              if(level == 0, do: "Reserved issuing reference", else: "PRETEND helical Regard"),
            world_transform: nil,
            addresses:
              for {room, ordinal} <- Enum.with_index(rooms) do
                station = Enum.at(reference.stations, level * 8 + ordinal)

                %{
                  room: room.id,
                  station: station && station.index,
                  charts: station && Map.new(["A", "B"], &{&1, signed(station.point, &1)})
                }
              end
          }
        end,
      pitch:
        Map.new(["A", "B"], fn chart ->
          {chart,
           Enum.zip_with(
             signed(reference.next_pitch, chart),
             signed([0, 0, 0], chart),
             &Kernel.-/2
           )}
        end),
      fixed:
        Map.new(
          ["A", "B"],
          &{&1, %{seat: signed(reference.seat, &1), origin: signed(survey["origin"], &1)}}
        )
    }
  end

  def own(params, %{owner: owner, holding: holding, cards: cards, context: context}) do
    with chart when chart in ["A", "B"] <- params["chart"],
         0 <- params["level"],
         %{owner_scope: scope, occurrence: occurrence, turn: turn, term: term} <-
           Grounding.groundward_registration(
             owner,
             holding,
             Enum.take(context.receiver_revision, 3)
           ),
         {:ok, %{"identity" => frame_id, "anchor" => %{"door" => door, "pocket" => pocket}}} <-
           RoomingFashion.frame(cards, holding, scope),
         ^door <- params["room"] do
      target =
        case params["kind"] do
          "door" ->
            room = ResponsiveApproach.rooming(door)

            %{
              source: room["source"],
              reference: door <> "/surveyed-jamb",
              points: room["jamb"],
              revision: context.geometry_revision,
              office: "Filed survey Door jamb"
            }

          "road" ->
            case ContinuityProduction.source_line(
                   cards,
                   %{owner: owner, holding: holding, context: context},
                   chart
                 ) do
              %{
                native: [first, toward | _],
                registration: registration,
                file: file,
                pocket: ^pocket
              }
              when first != toward ->
                %{
                  source: file.source,
                  reference: registration,
                  points: [first, toward],
                  revision: file.revision,
                  office: "Own acquired Road · first directed segment"
                }

              _ ->
                nil
            end

          _ ->
            nil
        end

      if target do
        binding =
          DirectedHarbor.seal(
            {scope, holding, occurrence, frame_id, target, context.receiver_revision}
          )

        %{
          status: :ok,
          door: door,
          pocket: pocket,
          turn: turn,
          term: term,
          binding: binding,
          line:
            target |> Map.delete(:points) |> Map.put(:signed, signed_points(target.points, chart)),
          visibility: "Own HERE only"
        }
      else
        %{status: :line_held}
      end
    else
      _ -> %{status: :source_held}
    end
  end

  def operate(%{status: :ok, binding: binding} = read, current, params) do
    state = if current && current.binding == binding, do: current.surfacing, else: Surfacing.new()

    revision = state["revision"]

    case params["election"] do
      "read" ->
        {present(read, state), current}

      "grocery-regard" ->
        if params["binding"] == binding do
          grocery = GroceryFurnishing.preview(read, params["grocery_configuration"])
          {Map.put(present(read, state), :grocery, grocery), current}
        else
          {%{status: :source_held}, current}
        end

      "inquire" ->
        with ^binding <- params["binding"],
             ^revision <- params["placement_revision"],
             %{"text" => text} <- List.last(state["records"]) do
          reply =
            ComingAboardAppliance.operate(
              %{line_open?: true, inquiry: nil, outreading: nil},
              "inquire",
              %{"inquiry" => %{"text" => text}}
            )

          {Map.put(present(read, state), :question, reply.outreading), current}
        else
          _ -> {Map.put(read, :status, :placement_held), current}
        end

      "place" ->
        with ^binding <- params["binding"],
             ^revision <- params["placement_revision"],
             text when is_binary(text) and byte_size(text) <= 240 <- params["text"],
             true <- String.valid?(text) and String.trim(text) != "",
             {:ok, drafted} <- Surfacing.operate(state, revision, {:quill, text}),
             {:ok, next} <- Surfacing.operate(drafted, drafted["revision"], {:route, "inquiry"}) do
          {present(read, next), %{binding: binding, surfacing: next}}
        else
          _ -> {Map.put(read, :status, :placement_held), current}
        end

      _ ->
        {%{status: :source_held}, current}
    end
  end

  def operate(read, current, _), do: {read, current}

  defp present(read, state) do
    placement = state["records"] |> List.last()

    Map.merge(read, %{
      placement_revision: state["revision"],
      placement: if(placement, do: Map.take(placement, ~w(id revision text))),
      conditioning:
        if(placement,
          do: "Ready for your next deliberate inquiry",
          else: "Quiet · awaiting election"
        )
    })
  end

  defp signed(point, chart), do: CardRelationings.point(point, chart)
  defp signed_points(points, chart), do: Enum.map(points, &signed(&1, chart))
end
