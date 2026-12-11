defmodule PublicSituationMachineTurnZero.Architecture.TheatreStanding do
  @moduledoc "Registered Thing geometry and signed readings of the continuing Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ClaspedSections,
    FurnishingSurface,
    ConjointDiorama,
    ConstitutionalAlignment,
    NinthPerch,
    ProjectioningManifold,
    RailContinuity,
    ResponsiveApproach,
    SeatEqualization,
    TheatreMotor,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @filing Path.expand("../../../priv/grounding/eighteenth/configurationings.json", __DIR__)
  @gauge Path.expand(
           "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-f-ledger.json",
           __DIR__
         )
  @external_resource @filing
  @external_resource @gauge
  @source File.read!(@filing) |> Jason.decode!()
  @radii File.read!(@gauge) |> Jason.decode!() |> get_in(["gauge", "radii"])
  @things @source["things"]
  @subjects ~w(apron floor wedging table wall housing bar pittoning)

  def subjects, do: @subjects

  def stations do
    reliable = ProjectioningManifold.reliable()
    [_, _, upper_right, upper_left, _] = hd(@things["ninth"]["paths"])
    [_, housing_tip] = @source["canopy"]["staging"]["wall"]

    [
      station(
        "crossing",
        "Initial Crossing",
        @things["main-projection"]["point"],
        "main-projection"
      ),
      station("here", "Slides into HERE", @things["zero"]["point"], "zero"),
      station("seam", "Squares meet", reliable["guide"]["origin"], "Reliable HERE–Monitor SEAM"),
      station(
        "upper",
        "Upper tip OVER ACROSS",
        midpoint(upper_left, upper_right),
        "NINTH upper edge",
        true
      ),
      station("housing", "THROUGH the Housing tip", housing_tip, "F native Wall tip", true),
      station("upward", "COB UPWARD", @things["cob"]["point"], "cob")
    ]
  end

  defp station(id, title, point, source, provisional \\ false),
    do: %{
      "id" => id,
      "title" => title,
      "point" => point,
      "source" => source,
      "provisional" => provisional
    }

  def referent("apron"), do: @things["apron"]["point"]
  def referent("floor"), do: @things["gallery-floor"]["point"]
  def referent("wedging"), do: CardRelationings.continuing()["wedging"]["center"]
  def referent("table"), do: @things["table"]["point"]
  def referent("wall"), do: @things["wall"]["point"]
  def referent("housing"), do: List.last(@source["canopy"]["staging"]["wall"])
  def referent("bar"), do: @things["bar"]["point"]
  def referent("pittoning"), do: @things["sacral"]["point"]
  def referent("understage"), do: @things["understage"]["point"]
  def referent("crossing"), do: @things["main-projection"]["point"]
  def referent("projectioning-cross"), do: @things["cross"]["point"]
  def here_square, do: @things["here-square"]

  def stage_apron do
    %{
      source:
        "eighteenth/configurationings.json#/folding/down · ProjectioningManifold.reliable/0",
      corners: @source["folding"]["down"],
      pivot: @things["apron"]["point"],
      passage: ProjectioningManifold.reliable()["seam"]
    }
  end

  def underside_lines do
    for id <-
          ~w(here-approaching next-approaching pp-computer rp-computer main-projection lower-door),
        datum = Map.fetch!(@things, id),
        into: %{} do
      {id, Map.take(datum, ~w(name office paths filing))}
    end
  end

  def five_reference, do: hd(@things["five"]["paths"])
  def groundward_landing, do: @things["landinging"]
  def bar_reference, do: hd(@things["bar"]["paths"])
  def ninth_reference, do: hd(@things["ninth"]["paths"])

  def read(cards, face) do
    course = TraversalingPurchase.course(cards)
    turn = TraversalingPurchase.current(course)
    previous = Enum.at(course["turns"], -2)
    theatre = cards["theatre_standing"] || %{}
    chain = stations()
    index = get_in(theatre, ["nav", face]) || 0
    cob = Enum.at(chain, index)
    locked = get_in(theatre, ["lock", face])
    presentation = get_in(theatre, ["presentation", face]) || "table"
    latest = ClaspedPassage.records(cards) |> List.first()
    to = elected_projection(cards, turn)
    current = if to, do: to.anchored, else: turn["anchored"]
    guide = Bearingings.zeroeth(face)
    here = @things["zero"]["point"]
    table = @things["table"]["point"]
    up_cob = add(table, [0, 1, 0])
    out_cob = add(up_cob, scale(ProjectioningManifold.reliable()["guide"]["axis"], 1))
    rail = RailContinuity.read(cards, face)
    material = material(cards, latest, rail)
    pin = last_pin(cards)
    conjoint = if ConjointDiorama.available?(cards), do: ConjointDiorama.read(cards, face)
    base_geometry = geometry(face, presentation, turn, to, material)

    geometry =
      if conjoint,
        do: base_geometry ++ ConjointDiorama.paths(conjoint, @things, turn, to, face),
        else: base_geometry

    %{
      turn: turn["index"],
      alignment: ConstitutionalAlignment.read_turn(turn, previous, face),
      augmentation_panel: get_in(cards, ["augmentation", "panel"]) || 0,
      face: face,
      chapter: index,
      chain: Enum.map(chain, &Map.update!(&1, "point", fn p -> point(p, face) end)),
      cob: point(cob["point"], face),
      locked: locked && Map.update!(locked, "point", &point(&1, face)),
      navigation_ray: Enum.map([here, cob["point"]], &point(&1, face)),
      regarding_ray: Enum.map([@things["eye"]["point"], cob["point"]], &point(&1, face)),
      reading_ray: if(locked, do: Enum.map([locked["point"], cob["point"]], &point(&1, face))),
      subjects:
        Map.new(subjects(), fn subject ->
          origin = if locked, do: locked["point"], else: here
          {subject, sub(point(referent(subject), face), point(origin, face))}
        end),
      grounding: %{
        "offices" => [
          @things["computer"]["office"],
          @things["rp-computer"]["office"],
          @things["pp-computer"]["office"]
        ],
        "hereToTable" => norm(sub(table, here)),
        "hereToTableVector" => sub(point(table, face), point(here, face)),
        "roomingCell" => rooming_cell(here, table),
        "pittoning" => point(@things["sacral"]["point"], face),
        "seat" => point(SeatEqualization.read(cards)["seat"], face)
      },
      presentation: presentation,
      axis: guide,
      marks: %{
        "ZERO" => point(here, face),
        "ONE" => point(SeatEqualization.read(cards)["seat"], face),
        "Initial Crossing" => point(@things["main-projection"]["point"], face),
        "Projectioning Cross" => point(@things["cross"]["point"], face),
        "Tail-regarding" =>
          point((pin && pin.point) || hd(ProjectioningManifold.reliable()["seam"]), face),
        "UP BY ONE" => point(up_cob, face),
        "OUT BY ONE" => point(out_cob, face)
      },
      crossing: crossing(table, face),
      bar_extent:
        Enum.reduce(hd(@things["bar"]["paths"]) |> Enum.chunk_every(2, 1, :discard), 0, fn [a, b],
                                                                                           acc ->
          acc + norm(sub(b, a))
        end),
      wobbling: if(to, do: "TOWARD", else: "FROM"),
      geometry: geometry,
      conjoint: conjoint,
      furnishing: if(conjoint, do: FurnishingSurface.presentation(cards, face)),
      ground_plan: ground_plan(),
      labels:
        Enum.map(
          [
            {"Floor", @things["gallery-floor"]["point"]},
            {"Surfacing", @things["table"]["point"]},
            {"Stage Apron",
             midpoint(hd(@source["folding"]["down"]), Enum.at(@source["folding"]["down"], 1))}
          ],
          fn {label, p} -> {label, point(p, face)} end
        ),
      elections:
        for(
          %{"theatreElection" => %{"election" => election} = rule} = completed <- course["turns"],
          do: %{
            turn: completed["index"],
            exact: election,
            condition: rule["if"],
            effect: rule["then"],
            anchor: completed["anchored"]["index"],
            receiving: point(completed["origin"], face),
            footing: point(completed["projectedFooting"], face)
          }
        ),
      publication: to,
      correspondence: correspondence(current, face),
      fold: fold(previous, turn, to && to.plane, pin, face),
      gauge: %{
        seat: SeatEqualization.read(cards),
        projection: current["seven"],
        actual_pressure: nil
      },
      material: material,
      purchase: (latest && latest["receivingPurchase"]) || turn["claspedPurchaseFrom"],
      next: List.first(ClaspedPassage.elected_pockets(cards)),
      rule: TheatreMotor.read_rule(cards),
      valve: valve()
    }
  end

  def current_turn(cards), do: TraversalingPurchase.current(TraversalingPurchase.course(cards))

  def elected_projection(cards, turn) do
    turn_index = turn["index"]

    case get_in(cards, ["theatre_standing", "election"]) do
      %{"from" => ^turn_index, "pocket" => id, "address" => address} = election ->
        pocket = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == id))
        optics = ConjointDiorama.election(cards, cards["views"]["A"])
        plane = ConjointDiorama.receiving(pocket, address, optics, turn["plane"])

        %{
          election: election,
          plane: plane,
          anchored: AnchoredProjectioning.preview(turn, pocket, address, optics)
        }

      _ ->
        nil
    end
  end

  def last_pin(cards) do
    Enum.find_value(ClaspedPassage.records(cards), fn record ->
      if tail = record["interimInterimTail"],
        do: %{
          point: tail["point"],
          material: record["material"],
          turn: record["aperture"]["index"]
        }
    end)
  end

  defp material(cards, latest, rail) do
    candidate = latest && Enum.find(cards["versions"], &(&1["id"] == latest["material"]))
    %{registered: candidate || rail.string, held: latest, stringing: rail.placement}
  end

  defp rooming_cell(here, table) do
    [x, _, z] = sub(table, here)
    floor_vector = [x, 0, z]

    %{
      "FROM" => [0, 0],
      "THROUGH" => [0, 1],
      "world" => add(here, floor_vector),
      "horizontalExtent" => norm(floor_vector),
      "throughFloorToTable" => norm(sub(table, here)),
      "office" => "HERE–Table horizontal chart · computational address correspondence YELLOW"
    }
  end

  defp crossing(table, face) do
    native = @things["main-projection"]["point"]
    vertical = [hd(table), Enum.at(native, 1), List.last(table)]

    %{
      point: point(native, face),
      above_table: point(vertical, face),
      rise: Enum.at(native, 1) - Enum.at(table, 1),
      from_table: sub(point(native, face), point(table, face))
    }
  end

  defp correspondence(nil, _face), do: nil

  defp correspondence(anchored, face) do
    [from, toward] = @things["five"]["paths"] |> hd()
    signed = sub(point(toward, face), point(from, face))
    horizontal = dot(signed, Bearingings.zeroeth(face)["axis"])
    along = if face == "A", do: horizontal, else: -horizontal
    [from_side, toward_side] = if along >= 0, do: ["left", "right"], else: ["right", "left"]

    %{
      ninth: point(NinthPerch.origin(), face),
      five: point(from, face),
      origin: point(toward, face),
      three: toward_side,
      four: from_side,
      signed: along,
      seven: anchored["seven"],
      rest: anchored["curvature"]["rest"]
    }
  end

  defp fold(previous, current, approaching, pin, face) do
    trial = ClaspedSections.footing()
    present = current["footingCorrespondence"]
    projected = if approaching, do: ProjectioningManifold.projected_footing(approaching)
    axle = CardThreshold.source()["paths"]["c-axle-interval"] |> hd()

    sections =
      Map.new(
        [
          {"inherited", previous && previous["footingCorrespondence"]},
          {"current", present},
          {"approaching", projected}
        ],
        fn {id, footing} ->
          {id, footing && Map.update!(footing, "receiving", &point(&1, face))}
        end
      )

    %{
      sections: sections,
      pin: pin && %{pin | point: point(pin.point, face)},
      returning: Enum.map(AnchoredProjectioning.append(current)["line"], &point(&1, face)),
      axle: Enum.map(axle, &point(&1, face)),
      pin_to_axle: pin && norm(sub(pin.point, List.last(axle))),
      mapped_residual: trial.residual,
      stock: trial.loaded,
      installed_support: nil
    }
  end

  defp ground_plan do
    pivot = CardRelationings.continuing()["pivot"]
    hips = TraversalingPurchase.medium()["hips"]
    hip_center = midpoint(hips["left"], hips["right"])
    cabinet = @things["rp-computer"]["point"]
    panel = Enum.flat_map(@things["rp-computer"]["paths"], & &1)
    {low, high} = Enum.min_max_by(panel, &hd/1)
    radius = (hd(high) - hd(low)) / 2

    %{
      wire: [cabinet, hip_center, pivot["sacral"], @things["zero"]["point"]],
      rings: Enum.map(@radii, &circle(cabinet, radius * &1 / List.last(@radii))),
      center: cabinet
    }
  end

  defp geometry(face, presentation, turn, to, material) do
    table = ResponsiveApproach.table_section(ResponsiveApproach.initial(), nil)
    angle = Map.fetch!(%{"table" => 0, "standing" => 90, "tail" => 45}, presentation)
    axis = ProjectioningManifold.reliable()["guide"]["axis"]
    origin = ProjectioningManifold.reliable()["guide"]["origin"]

    pivot = fn p ->
      add(origin, RoomRibbon.rotate(sub(p, origin), axis, angle * :math.pi() / 180))
    end

    cup = CardRelationings.continuing()["pivot"]
    wire = ground_plan().wire
    seat = cup["seat"]
    [[min_x, _, _], [max_x, _, _]] = SeatEqualization.read(%{})["airCourse"]["cushionTrial"]
    cushion_radius = (max_x - min_x) / 2
    seat_rings = Enum.map(@radii, &circle(seat, cushion_radius * &1 / List.last(@radii)))

    floor = [@source["theatre"]["floor"] | @things["gallery-floor"]["paths"]]
    bar = @things["bar"]["paths"]
    [bottom, top] = hd(@things["zero"]["paths"])
    housing = @source["canopy"]["staging"]["apron"]
    arc = get_in(turn, ["anchored", "curvature", "path"])
    native_face = get_in(turn, ["anchored", "fromFace"]) || "A"
    arc = Enum.map(arc, &CardRelationings.native_point(&1, native_face))
    wall = (to && to.plane["corners"]) || turn["plane"]["corners"]

    string =
      case material.held do
        %{"interimInterimTail" => %{"point" => pin}} -> [[turn["plane"]["center"], pin]]
        _ -> []
      end

    paths = [
      {"apron", [@source["folding"]["down"]]},
      {"ground-arrow", [[@things["apron"]["point"], @things["zero"]["point"]]]},
      {"floor", floor},
      {"crossing-bar", [[bottom, top] | bar]},
      {"wedging",
       Enum.map(
         ProjectioningManifold.wedging(turn["precedingPlane"], turn["plane"]["center"]),
         &closed(&1["corners"])
       )},
      {"table", [Enum.map(table.path, pivot)]},
      {"surface-marks",
       Enum.map(tl(@things["cross"]["paths"]), fn path -> Enum.map(path, pivot) end)},
      {"wall", [closed(wall)]},
      {"housing", housing},
      {"curvature", [arc]},
      {"wire", [wire]},
      {"cushion", [circle(seat, cushion_radius)]},
      {"rings", seat_rings},
      {"stringing", string}
    ]

    for {id, sets} <- paths, path <- sets do
      %{office: id, points: Enum.map(path, &point(&1, face))}
    end
  end

  defp valve do
    valve = ClaspedSections.valve()
    course = ClaspedSections.course("A")
    door = ResponsiveApproach.source()["cylinder"]["threshold"]
    bridge = course.bridge |> hd() |> Enum.take(4) |> Enum.zip_with(&(Enum.sum(&1) / 4))

    %{
      native: valve.native_margin,
      lower: valve.lower,
      upper: valve.upper,
      bridge_difference: course.bridge_receiver_difference,
      bridge_to_door: norm(sub(bridge, door)),
      upper_open: valve.gallery_open,
      actuation: valve.installed_actuation
    }
  end

  defp midpoint(a, b), do: scale(add(a, b), 0.5)
  defp closed(points), do: points ++ [hd(points)]
  defp point(p, face), do: CardRelationings.point(p, face)

  defp circle([x, y, z], radius) do
    Enum.map(0..32, fn sample ->
      t = 2 * :math.pi() * sample / 32
      [x + radius * :math.cos(t), y, z + radius * :math.sin(t)]
    end)
  end

  # One stationary flat-screen chart. Presentation of the Table does not aim a camera.
  def screen([x, y, z], face) do
    if face == "A",
      do: {300 + 34 * (x - 3) + 39 * (z + 1), 423 - 48 * y + 8 * (x - 3)},
      else: {300 + 34 * (x - 6) + 39 * (y - 4.02), 307 + 48 * (z + 2) + 8 * (x - 6)}
  end
end
