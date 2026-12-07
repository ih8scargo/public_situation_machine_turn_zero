defmodule PublicSituationMachineTurnZero.Architecture.UpstandingRegarding do
  @moduledoc "Reversible reciprocal Regarding at an exact acquired PINNING and addressed WEDGING."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    Bearingings,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    ConstitutionalAlignment,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    RibbonOrientation,
    RibbonSection,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2]

  @tolerance 1.0e-9
  @wedging "SEVEN"

  def source(cards, approach) do
    with %{"index" => index, "bearing" => bearing} = current <-
           TheatreStanding.current_turn(cards),
         %{"ordinaryTable" => table, "id" => material} <- cards["piece"],
         %{
           "revision" => revision,
           "road" => %{} = road,
           "material" => ^material,
           "turn" => ^index
         } <-
           current["reciprocalSuccession"] do
      crossing = CivicInstrument.source()["cross"]
      [surface | _] = crossing["paths"]
      corners = Enum.take(surface, 4)
      terminal = ConstitutionalAlignment.terminal(current)
      pose = Map.take(approach, [:human_pivot, :seated_plane, :table_tilt, :yaw])
      room = ResponsiveApproach.rooming_section(%{approach | locality: table["door"]})
      handle = ResponsiveApproach.table_section(approach, room)

      identity = %{
        "turn" => index,
        "revision" => revision,
        "material" => material,
        "holding" => get_in(cards, ["traversaling_purchase", "ship"]),
        "road" => road["registration"],
        "door" => table["door"],
        "pocket" => current["aperture"],
        "address" => current["address"]
      }

      %{
        "identity" => identity,
        "token" =>
          identity |> Enum.sort() |> :erlang.term_to_binary() |> FurnishingSurface.digest(),
        "crossing" => %{
          "center" => crossing["point"],
          "corners" => corners,
          "source" => crossing["filing"],
          "wallSeam" => Computatorium.reference().seam,
          "reliableSeam" => ProjectioningManifold.reliable()["seam"]
        },
        "pin" => %{
          "point" => terminal,
          "address" => [index, current["aperture"], current["address"]],
          "reference" => get_in(current, ["reciprocalSuccession", "needles", "toward"]),
          "source" => "ConstitutionalAlignment.terminal/1 · current signed material TURN"
        },
        "tail" => %{
          "origin" => get_in(current, ["reciprocalSuccession", "predecessor", "tail"]),
          "terminal" => terminal,
          "direction" => sub(terminal, hd(road["path"])),
          "incidence" => finite_hit(corners, hd(road["path"]), terminal)
        },
        "table" => %{
          "path" => table["tablePath"],
          "pivot" => table["table"],
          "structural" => Computatorium.registration().optics.structural_table,
          "finished" => Computatorium.registration().optics.finished_table,
          "handlePath" => handle.path,
          "handleDegrees" => approach.table_tilt,
          "registeredDegrees" => 45,
          "extents" => [1.5, 1.5],
          "source" => table["tableSource"]
        },
        "body" => pose,
        "bearing" => bearing,
        "road" => road,
        "clasp" => current["reciprocalSuccession"]["regardingClasp"],
        "ninth" => Computatorium.ninth_join()
      }
    else
      _ -> nil
    end
  end

  def initial, do: %{active: nil, face: "A", elected: false, value: nil, refusal: nil, events: []}

  def apply(source, state, "grip", %{"token" => token}) do
    case source do
      %{"token" => ^token} ->
        restore = Map.put(initial(), :events, state.events)

        transition(restore, "reciprocal taking-hold", %{
          active: token,
          face: "B",
          refusal: nil
        })

      _ ->
        refuse(state, "The PINNING no longer belongs to this exact material TURN.")
    end
  end

  def apply(%{"token" => token}, %{active: token} = state, "return", _) do
    transition(state, "exact Return", %{
      active: nil,
      face: "A",
      elected: false,
      value: nil,
      refusal: nil
    })
  end

  def apply(%{"token" => token}, %{active: token} = state, "face", %{"face" => face})
      when face in ["A", "B"],
      do: transition(state, "reciprocal Regarding", %{face: face, refusal: nil})

  def apply(%{"token" => token}, %{active: token} = state, "elect", %{"wedging" => @wedging}),
    do: transition(state, "elect WEDGING", %{elected: true, value: nil, refusal: nil})

  def apply(%{"token" => token} = source, %{active: token, elected: true} = state, "gauge", %{
        "extent" => extent
      })
      when is_binary(extent) and byte_size(extent) <= 32 do
    range = variance(source)

    with {requested, ""} <- Float.parse(String.trim(extent)),
         true <- requested >= 0 && requested <= range do
      transition(state, "OUT BY THIS MUCH", %{value: requested, refusal: nil})
    else
      _ -> refuse(state, "Enter an extent within the signed SEVEN WEDGING bounds.")
    end
  end

  def apply(_, state, _, _),
    do: refuse(state, "Take hold of the exact current PINNING and elect its WEDGING.")

  def read(nil, _), do: nil

  def read(source, state) do
    active = state.active == source["token"]
    face = if(active, do: state.face, else: "A")
    sign = &CardRelationings.point(&1, face)
    inverse = &CardRelationings.native_point(&1, face)
    point = source["crossing"]["center"]
    corners = source["crossing"]["corners"]

    [%{"basis" => native}, %{"basis" => receiving}] =
      [source["road"]["fromFrame"], source["road"]["receivingFrame"]]

    body = source["body"]

    pocket =
      Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == source["identity"]["pocket"]))

    native_optics =
      EmbodiedRegarding.receiving(
        pocket,
        source["identity"]["address"],
        body.human_pivot,
        "A",
        body.seated_plane
      )

    optics =
      EmbodiedRegarding.receiving(
        pocket,
        source["identity"]["address"],
        body.human_pivot,
        face,
        body.seated_plane
      )

    section = RibbonSection.section(source["road"])
    cage = section["native"]
    through = material_contact(cage["centerline"], corners)

    table = source["table"]

    exact_points =
      table["path"] ++
        corners ++ [source["pin"]["point"], cage["leadingToe"], cage["trailingToe"]]

    max_inverse = exact_points |> Enum.map(&norm(sub(inverse.(sign.(&1)), &1))) |> Enum.max()

    %{
      "identity" => source["identity"],
      "token" => source["token"],
      "active" => active,
      "face" => face,
      "orientation" =>
        if(active,
          do: "UPSTANDING · PRETEND PRETEND TERRESTRIAL COMPUTER",
          else: "Registered material Standing"
        ),
      "bearing" => if(face == "A", do: source["bearing"], else: -source["bearing"]),
      "pin" => Map.put(source["pin"], "presented", sign.(source["pin"]["point"])),
      "table" => Map.put(table, "presented", Enum.map(table["path"], sign)),
      "tail" => source["tail"],
      "crossing" =>
        source["crossing"]
        |> Map.put("presented", Enum.map(corners, sign))
        |> Map.put("materialHits", through)
        |> Map.put("eye", ray_read(native_optics["eye"], point, corners))
        |> Map.put("projection", ray_read(native_optics["projection"], point, corners))
        |> Map.put("pinResidual", norm(sub(point, source["pin"]["point"])))
        |> Map.put("qualification", qualification(through)),
      "ninth" =>
        Map.put(source["ninth"], :crossingRay, %{
          "origin" => source["ninth"].perch,
          "direction" => source["ninth"].signed_direction,
          "incidence" =>
            ProjectioningManifold.incidence(
              corners,
              source["ninth"].perch,
              source["ninth"].signed_direction
            )
        }),
      "optics" => optics,
      "frames" => %{
        "native" => native,
        "receiver" => receiving,
        "chart" => CardRelationings.source()["chart"]
      },
      "material" => Map.take(cage, ~w(from toward leadingToe trailingToe glyph faces)),
      "ribbonOrientation" =>
        if(active, do: RibbonOrientation.read(section, face, source["clasp"])),
      "inverseResidual" => max_inverse,
      "gauge" => if(active && state.elected, do: gauge(source, state.value, face)),
      "refusal" => state.refusal,
      "events" => state.events
    }
  end

  def prepared do
    reliable = ProjectioningManifold.reliable()
    guide = reliable["guide"]["origin"]
    ninth = Computatorium.ninth_join()
    pocket = hd(CardThreshold.source()["pockets"])

    square =
      ProjectioningManifold.square(
        pocket["center"],
        pocket["basis"],
        Computatorium.measures().contiguous_square
      )

    stage = reliable["staging"]
    normal = List.last(stage["basis"])
    depths = Enum.map(square["corners"], &dot(sub(&1, stage["center"]), normal))

    %{
      "source" =>
        "FurnishingSurface.geometry/1 · prepared Stage · CardThreshold source Pocketing ONE",
      "stage" => stage,
      "stageSignedDepths" => depths,
      "galleryFloor" => ResponsiveApproach.rooming("ROOMING/01")["floor"],
      "guide" => guide,
      "preparedThere" => square,
      "ninth" => ninth,
      "qualification" =>
        "prepared signed THERE Square · shared Stage mounting requires qualification"
    }
  end

  defp transition(state, event, values) do
    next = Map.merge(state, values)

    item = %{
      "office" => event,
      "face" => next.face,
      "value" => next.value,
      "refusal" => next.refusal
    }

    %{next | events: Enum.take([item | state.events], 15)}
  end

  defp refuse(state, reason), do: transition(state, "refused", %{refusal: reason})

  defp variance(source) do
    arc = Bearingings.arc(source["road"]["path"], "A")
    max(0, arc["developed"] - arc["chord"])
  end

  defp gauge(source, extent, face) do
    arc = Bearingings.arc(source["road"]["path"], "A")
    available = max(0, arc["developed"] - arc["chord"])

    fraction =
      if(is_number(extent), do: if(available > @tolerance, do: extent / available, else: 0))

    prospective = %{"developed" => arc["developed"], "six" => arc["chord"]}
    result = AnchoredProjectioning.gauge(nil, nil, prospective, fraction)
    cob_path = if(is_number(extent), do: SnailBody.prefix(arc["path"], arc["chord"] + extent))

    %{
      "wedging" => @wedging,
      "source" => source["road"]["registration"],
      "units" => "native extent",
      "axis" => Computatorium.axes().out,
      "available" => available,
      "entered" => extent,
      "particular" => result["particular"],
      "cobPath" => cob_path,
      "enVizionizing" => cob_path && Enum.map(cob_path, &CardRelationings.point(&1, face)),
      "standing" =>
        if(is_number(extent), do: "reversible computational Traversaling", else: "prospective")
    }
  end

  defp ray_read(%{"origin" => origin, "direction" => direction}, center, corners) do
    displacement = sub(center, origin)
    hit = ProjectioningManifold.incidence(corners, origin, direction)

    %{
      "origin" => origin,
      "direction" => direction,
      "forward" => dot(displacement, direction),
      "centerResidual" => norm(cross(displacement, direction)),
      "finite" => hit
    }
  end

  defp material_contact(trace, corners) do
    trace
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.flat_map(fn [a, b] ->
      case finite_hit(corners, a, b) do
        %{inside: true, parameter: parameter} = hit when parameter >= 0 and parameter <= 1 ->
          [hit]

        _ ->
          []
      end
    end)
  end

  defp finite_hit(corners, a, b), do: ProjectioningManifold.incidence(corners, a, sub(b, a))

  defp qualification([]), do: "No directed material incidence in the finite central Crossing."

  defp qualification(_),
    do: "Measured material centerline incidence · finite support remains open."
end
