defmodule PublicSituationMachineTurnZero.Architecture.ConjointDiorama do
  @moduledoc "One authored String through the signed Diorama, its prospective Needle and retained passage."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ClaspedSections,
    OrdinaryFraming,
    ProjectioningManifold,
    ReciprocalRegistration,
    SeatEqualization,
    SheetAugmentation,
    TenthMaterial.Authorship,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, RoomRibbon}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @witness_turn 11
  @tolerance 1.0e-10

  def available?(%{"developed_pretend" => true} = cards) do
    TraversalingPurchase.index(TraversalingPurchase.course(cards)) >= @witness_turn
  end

  def available?(_), do: false

  def current(cards), do: Enum.find(cards["versions"], &is_map(&1["conjoint"]))

  def valve(cards) do
    get_in(cards, ["seat_equalization", "conjointValve"]) ||
      if(SeatEqualization.read(cards)["taken"], do: "CLOSED", else: "AT REST")
  end

  def prepare_voice(cards, holding) when is_binary(holding) do
    seat = SeatEqualization.read(cards)

    cond do
      !available?(cards) || TraversalingPurchase.course(cards)["ship"] != holding ->
        {:error, "Return through the signed developed Diorama and its preceding TURNs."}

      !seat["equalized"] ->
        {:error, "Take the Seat and furnish PUFFING at this TURN before VOICING BOXING."}

      ClaspedPassage.active(cards) ->
        {:error, "Confirm the particular held String before furnishing a new occasion."}

      pending?(cards) ->
        {:error, "Stage the exact String already furnished through VOICING BOXING."}

      true ->
        case reference(cards) do
          %{} -> :ok
          nil -> {:error, "Recover the preceding Purchase and retained FROM PIN."}
        end
    end
  end

  def prepare_voice(_, _), do: {:error, "The signed Groundward Holding is required."}

  defp pending?(cards) do
    case current(cards) do
      %{"id" => id, "conjoint" => %{"from" => from}} ->
        from == SeatEqualization.read(cards)["turn"] and
          !Enum.any?(ClaspedPassage.records(cards), &(&1["material"] == id))

      nil ->
        false
    end
  end

  def furnish(cards) do
    turn = TraversalingPurchase.current(TraversalingPurchase.course(cards))
    piece = cards["piece"]

    extent = %{
      "from" => turn["index"],
      "anchor" => turn["anchored"]["index"],
      "puff" => SeatEqualization.read(cards)["turn"],
      "digest" => Base.encode16(:crypto.hash(:sha256, piece["text"]), case: :lower)
    }

    piece = Map.put(piece, "conjoint", extent)
    [_ | previous] = cards["versions"]
    {%{cards | "piece" => piece, "versions" => [piece | previous]}, extent}
  end

  def open_valve(cards, holding) do
    seat = SeatEqualization.read(cards)

    if available?(cards) && seat["taken"] &&
         TraversalingPurchase.course(cards)["ship"] == holding do
      next = put_in(cards, ["seat_equalization", "conjointValve"], "OPEN")
      {:ok, next, "Valve explicitly reopened", %{"turn" => seat["turn"], "standing" => "OPEN"}}
    else
      {:error, "Take the Seat in the signed Diorama to elect the Valve opening."}
    end
  end

  def reference(cards) do
    Enum.find_value(ClaspedPassage.records(cards), fn
      %{
        "interimInterimTail" => %{"point" => pin},
        "receivingPurchase" => %{"charts" => %{"A" => %{"signedDegrees" => angle} = purchase}},
        "aperture" => %{"index" => turn},
        "frame" => %{"along" => along},
        "material" => material
      } = record
      when is_list(pin) and is_number(angle) ->
        if record["purchaseTaken"] do
          next = get_in(record, ["confirmation", "nextPin"])
          retained = next || record["interimInterimTail"]
          point = retained["point"]

          %{
            "material" => material,
            "fromTurn" => (next && record["confirmation"]["turn"]) || turn,
            "pin" => point,
            "referenceLine" => retained["referenceLine"] || [pin, add(pin, along)],
            "four" => retained["four"],
            "purchase" => purchase
          }
        end

      _ ->
        nil
    end)
  end

  def held?(cards) do
    with %{"material" => id} <- ClaspedPassage.active(cards) do
      Enum.any?(cards["versions"], &(&1["id"] == id && is_map(&1["conjoint"])))
    else
      _ -> false
    end
  end

  def qualify(cards, id) do
    cond do
      pending?(cards) ->
        {:error, "Stage the exact String furnished through VOICING BOXING before RE-STEP."}

      held?(cards) ->
        turn = SeatEqualization.read(cards)["turn"]

        with %{} <- reference(cards),
             %{"from" => ^turn, "pocket" => ^id} <-
               get_in(cards, ["theatre_standing", "election"]) do
          :ok
        else
          _ -> {:error, "Elect the current Wall relation FROM the retained PIN and Purchase."}
        end

      true ->
        :ok
    end
  end

  def election(cards, elected) do
    if held?(cards) do
      elected
      |> Map.put("conjoint", reference(cards))
      |> Map.put("waistband", get_in(cards, ["theatre_standing", "election", "waistband"]))
      |> Map.put("surfacing", get_in(cards, ["theatre_standing", "election", "surfacing"]))
    else
      elected
    end
  end

  def departure(plane, %{"conjoint" => %{"pin" => pin}}),
    do: ProjectioningManifold.square(pin, plane["basis"], plane["extent"])

  def departure(plane, _), do: plane

  def receiving(pocket, address, elected, prior) do
    bearing = elected["bearing_offset"] || 0
    plane = ProjectioningManifold.receiving(pocket, address, bearing, prior)

    case elected["conjoint"] do
      %{"pin" => pin, "purchase" => purchase} = inherited ->
        axis = purchase["axis"]
        radians = purchase["signedDegrees"] * :math.pi() / 180
        square = elected["waistband"] || hd(SheetAugmentation.panels("A"))
        [_, a, b | _] = square["waistband"]
        [_, first_a, first_b | _] = hd(SheetAugmentation.panels("A"))["waistband"]
        guide = ProjectioningManifold.reliable()["guide"]["axis"]
        baseline = unit(sub(first_b, first_a))
        chosen = unit(sub(b, a))
        inclination = :math.atan2(dot(cross(baseline, chosen), guide), dot(baseline, chosen))

        [across, up, normal] = prior["basis"]

        basis =
          case inherited["four"] do
            %{"bearing" => reciprocal} ->
              transverse = unit(sub(reciprocal, scale(normal, dot(reciprocal, normal))))
              [transverse, cross(normal, transverse), normal]

            _ ->
              [across, up, normal]
          end

        wall_pitch = (get_in(elected, ["surfacing", "wall", "pitch"]) || 0) * :math.pi() / 180

        inherited_basis =
          Enum.map(basis, fn direction ->
            direction
            |> RoomRibbon.rotate(axis, radians + bearing * :math.pi() / 180)
            |> RoomRibbon.rotate(guide, inclination + wall_pitch)
          end)

        along = unit(sub(plane["center"], pin))
        [u, v, _] = inherited_basis
        # Resolve the transported Square's upward bearing into the plane normal to the Needle.
        projected_up = sub(v, scale(along, dot(v, along)))

        [across, up] =
          if norm(projected_up) > @tolerance do
            up = unit(projected_up)
            [cross(up, along), up]
          else
            across = unit(sub(u, scale(along, dot(u, along))))
            [across, cross(along, across)]
          end

        basis = [across, up, along]

        plane
        |> Map.merge(ProjectioningManifold.square(plane["center"], basis, plane["extent"]))
        |> Map.merge(%{
          "from" => pin,
          "basisFromPreceding" =>
            Enum.map(basis, &CardThreshold.chart(&1, [0, 0, 0], prior["basis"])),
          "materialTowardHERE" => [plane["center"], pin],
          "needle" =>
            Map.merge(inherited, %{
              "toward" => plane["center"],
              "axis" => along,
              "square" => square["index"],
              "inclination" => inclination * 180 / :math.pi()
            })
        })

      _ ->
        plane
    end
  end

  def history(cards, piece) do
    id = piece["id"]
    record = Enum.find(ClaspedPassage.records(cards), &(&1["material"] == id))
    course = TraversalingPurchase.course(cards)["turns"]

    turns =
      case record do
        %{} ->
          indices = [
            get_in(record, ["aperture", "index"]),
            get_in(record, ["confirmation", "turn"])
          ]

          Enum.filter(course, &(&1["index"] in indices))

        nil ->
          []
      end

    %{piece: piece, record: record, turns: turns}
  end

  def re_reference(cards, face, id) do
    with %{} = piece <- Enum.find(cards["versions"], &(&1["id"] == id && &1["conjoint"])),
         %{record: %{"confirmation" => %{"point" => point, "turn" => turn}}} <-
           history(cards, piece) do
      standing = cards["theatre_standing"] || %{}
      lock = %{"thing" => id, "point" => point, "turn" => turn}
      next = Map.update(standing, "lock", %{face => lock}, &Map.put(&1, face, lock))
      {:ok, Map.put(cards, "theatre_standing", next), "Understage RE-Referencing", lock}
    else
      _ -> {:error, "Recover a confirmed String before electing its Understage reference."}
    end
  end

  def read(cards, face) do
    seat = SeatEqualization.read(cards)
    piece = current(cards)
    history = if piece, do: history(cards, piece)
    record = if history, do: history.record
    projection = get_in(cards, ["theatre_standing", "presentation", face])
    valve = ClaspedSections.valve()
    valve_site = valve.flap.site
    reading = get_in(cards, ["theatre_standing", "regarding", face])
    tube = ClaspedSections.course("A").sections
    points = Enum.map(tube, & &1.center)
    current_turn = TraversalingPurchase.current(TraversalingPurchase.course(cards))

    %{
      seat: seat,
      valve: valve(cards),
      valve_site: CardRelationings.point(valve_site, face),
      inkwell: CardRelationings.point(Authorship.inkwell(), face),
      reading: reading,
      footing: ClaspedSections.footing(),
      support: ClaspedSections.table(face),
      local: valve,
      history: history,
      phase: phase(record, piece, projection, current_turn["index"]),
      all: for(piece <- cards["versions"], piece["conjoint"], do: history(cards, piece)),
      needle: get_in(current_turn, ["plane", "needle"]),
      course: if(record && record["aperture"], do: points, else: []),
      recursion: framing(cards, face)
    }
  end

  def paths(model, things, current, prospective, face) do
    medium = TraversalingPurchase.medium()
    threshold = CardThreshold.source()
    cob = ClaspedSections.table("A").cob
    pitton = medium["sacral"]
    valve = model.local.flap
    toward = (prospective && prospective.plane["center"]) || current["origin"]
    %{"left" => left_hip, "right" => right_hip} = medium["hips"]
    hip_midpoint = scale(add(left_hip, right_hip), 0.5)
    [mouth_to_slate] = threshold["paths"]["c-mouth-to-slate"]
    mix = things["mixing"]["point"]
    slate = threshold["slate"]["center"]
    glass = things["glass"]["point"]
    inkwell = Authorship.inkwell()

    tamping =
      ReciprocalRegistration.initial()
      |> ReciprocalRegistration.command("plane", %{"plane" => "constitutional:HERE"})
      |> ReciprocalRegistration.command("pose", %{"pose" => "tamp"})
      |> ReciprocalRegistration.read()
      |> get_in([:tamping, :boundary])

    departure = if prospective, do: get_in(prospective.plane, ["needle", "pin"])
    needle = departure || get_in(current, ["plane", "needle", "pin"])

    reference =
      (prospective && get_in(prospective.plane, ["needle", "referenceLine"])) ||
        get_in(current, ["plane", "needle", "referenceLine"])

    eye =
      case model.reading do
        "ninth" -> get_in(medium, ["tongue", "cup", "centers", "camera"])
        "eleventh" -> CardRelationings.native_point(model.recursion.floor, face)
        _ -> medium["eye"]
      end

    native = [
      {"gallery-door", things["gallery-door"]["paths"]},
      {"gallery-wedging-way", [ClaspedSections.gallery_passage()]},
      {"mixing", things["mixing"]["paths"]},
      {"little-flap", [valve.outline ++ [hd(valve.outline)]]},
      {"tongue-whole", [[pitton, valve.site, cob]]},
      {"tongue-closing", [[medium["seat"], medium["zero"]]]},
      {"cob-conjoint", [[medium["seat"], cob]]},
      {"slate", threshold["paths"]["c-slate"]},
      {"slate-mark", threshold["paths"]["c-slate-square"]},
      {"tamping", [tamping ++ [hd(tamping)]]},
      {"glass", things["glass"]["paths"]},
      {"shoulder-light", [[medium["projectioning"], slate]]},
      {"conjoint-regarding", [[eye, toward]]},
      {"looking-glass", [[slate, glass]]},
      {"windbag", [model.seat["airCourse"]["windbagPorts"] ++ [mix, inkwell, slate]]},
      {"sound-cup", [[hip_midpoint, medium["soundCup"]]]},
      {"voicing", [[left_hip, pitton, right_hip], [pitton, hip_midpoint | mouth_to_slate]]},
      {"roundabout-material", [model.course]},
      {"elected-needle", if(needle, do: [[needle, toward]], else: [])},
      {"retained-pin-line", if(reference, do: [reference], else: [])}
    ]

    native =
      if model.history do
        table = things["table"]["point"]
        gallery = things["gallery-door"]["point"]
        native ++ [{"material-wedging", [[slate, gallery, toward], [table, cob]]}]
      else
        native
      end

    signed =
      for {office, paths} <- native, path <- paths, length(path) > 1 do
        %{office: office, points: Enum.map(path, &CardRelationings.point(&1, face))}
      end

    case model.reading do
      "eleventh" ->
        curves =
          Enum.map(model.recursion.curves, &%{office: "registered-footing-curvature", points: &1})

        signed ++
          curves ++
          [
            %{office: "footing-accumulation", points: model.recursion.curve},
            %{
              office: "eleventh-reference",
              points: [model.recursion.floor, model.recursion.maximum.point]
            },
            %{
              office: "ceiling-condition",
              points: [model.recursion.floor, model.recursion.ceiling]
            }
          ]

      "ninth" ->
        signed ++
          [
            %{
              office: "ninth-reference",
              points: [model.recursion.camera, CardRelationings.point(cob, face)]
            }
          ]

      _ ->
        signed
    end
  end

  defp phase(%{"standing" => "RE-ZIPPERED"}, _, _, _), do: "AT REST · CONFIRMED"
  defp phase(%{"standing" => "PROVISIONALLY PINNED"}, _, _, _), do: "QUALIFIED PRETEND RE-STEP"
  defp phase(%{}, _, "standing", _), do: "UP FOR Regarding"
  defp phase(%{}, _, _, _), do: "STAGING FOR STANDING"
  defp phase(nil, %{"conjoint" => %{"from" => turn}}, _, turn), do: "STANDING FOR STAGING"
  defp phase(_, _, _, _), do: "AT REST"

  # A list is sufficient for the filed, geometry-only ClosingFraming
  # witness. Material history requires the original Motor and its versions.
  def framing(cards, face) when is_map(cards) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []
    project_frame(turns, face, cards)
  end

  def framing(turns, face) when is_list(turns), do: project_frame(turns, face, nil)

  defp project_frame(turns, face, cards) do
    source = TraversalingPurchase.medium()
    camera = get_in(source, ["tongue", "cup", "centers", "camera"])
    zero = source["zero"]
    # The whole inaugural CUBICAL frame supplies the rise. Local gallery lintels do not.
    frame = GeometryExploration.frame()
    rise = frame.ceiling - frame.ground

    footings =
      for turn <- turns,
          point = turn["projectedFooting"],
          do: %{turn: turn["index"], point: point}

    {completed, floor, _} =
      Enum.reduce(turns, {[], zero, []}, fn turn, {completed, floor, prior} ->
        ceiling = add(floor, [0, rise, 0])

        pair = prior ++ [turn]

        accepted =
          cond do
            is_nil(cards) ->
              Enum.all?(Map.keys(turn), &(&1 in ~w(index wholeFraming))) and
                turn["wholeFraming"] == %{
                  "standing" => "acquired",
                  "floor" => floor,
                  "ceiling" => ceiling
                }

            is_map(turn["wholeFraming"]) ->
              OrdinaryFraming.confirmed?(cards, pair, floor, ceiling)

            true ->
              false
          end

        keep = Enum.take(pair, -2)

        if accepted,
          do: {[%{turn: turn["index"], point: ceiling} | completed], ceiling, keep},
          else: {completed, floor, keep}
      end)

    ceiling = add(floor, [0, rise, 0])
    high = Enum.max_by(footings, &Enum.at(&1.point, 1), fn -> %{point: floor, turn: nil} end)
    project = &CardRelationings.point(&1, face)

    curves =
      for turn <- turns,
          %{"curvature" => %{"path" => path}, "fromFace" => registered} <- [turn["anchored"]] do
        Enum.map(path, &(CardRelationings.native_point(&1, registered) |> project.()))
      end

    %{
      zero: project.(zero),
      camera: project.(camera),
      floor: project.(floor),
      ceiling: project.(ceiling),
      approaching_floor: project.(ceiling),
      approaching_ceiling: project.(add(ceiling, [0, rise, 0])),
      maximum: %{high | point: project.(high.point)},
      completed: completed |> Enum.reverse() |> Enum.map(&%{&1 | point: project.(&1.point)}),
      footings: Enum.map(footings, &%{&1 | point: project.(&1.point)}),
      curves: curves,
      curve: Enum.map([zero | Enum.map(footings, & &1.point)], project)
    }
  end
end
