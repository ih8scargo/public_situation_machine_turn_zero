defmodule PublicSituationMachineTurnZero.Architecture.StandingLandinging do
  @moduledoc "The ordinary presentation resolved outward from the standing Landinging."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    FiniteRibbonClosure,
    FurnishingSurface,
    InscriptionResolution,
    InauguralComingAboard,
    ProjectioningManifold,
    ResponsiveApproach,
    RoadRelationings,
    RibbonSection,
    SeatEqualization,
    SeatedSection,
    SeventhReference,
    SheetAugmentation,
    TheatreStanding,
    TransverseRegarding,
    UpstandingRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @surface_names [
    "ONE · HERE",
    "TWO · WEDGING",
    "THREE · RE-STEPPING",
    "FOUR · Reciprocal Bearing"
  ]

  def aperture_origin, do: [275, 272]

  def read(cards, approach, proposal, face, frozen_slot \\ nil) do
    native = CivicInstrument.source()["registration"]
    rail = Computatorium.vertical_rail()
    body = EmbodiedRegarding.read(approach.human_pivot, approach.seated_plane, nil, "A")
    [left, right] = Computatorium.reference().seam
    seam_center = scale(add(left, right), 0.5)
    pivot = body["sacral"]
    normal = native["monitor"]["normal"]
    center = add(pivot, scale(normal, dot(sub(seam_center, pivot), normal)))
    axis = unit(sub(right, left))
    radius = norm(sub(right, left)) / 2
    up = Computatorium.axes().up

    circle =
      for index <- 0..64 do
        radians = 2 * :math.pi() * index / 64

        add(
          center,
          add(scale(axis, radius * :math.cos(radians)), scale(up, radius * :math.sin(radians)))
        )
      end

    door =
      Enum.find(
        ResponsiveApproach.source()["doors"],
        &(&1["id"] == proposal["workingTable"]["door"])
      )

    room = hd(CivicInstrument.source()["wedgings"])
    pocket = proposal["receiving"]["point"]
    section_path = Enum.map(proposal["wedgings"], & &1["center"])
    [here_a, here_b | _] = Computatorium.reference().here
    wedging = [here_a, here_b, pocket, here_a]
    table = proposal["workingTable"]["table"]
    writing = proposal["writing"]["from"]
    registered_cross = CivicInstrument.source()["cross"]["point"]
    cross = get_in(proposal, ["opticalPurchase", "target"]) || registered_cross
    current = TheatreStanding.current_turn(cards)
    receiver = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == proposal["pocket"]))
    [a, b | _] = receiver["footprint"]
    bottom = scale(add(a, b), 0.5)
    prepared_native = Map.get(approach, :ordinary_native)

    proposed_road =
      if prepared_native,
        do: prepared_native.road,
        else: FurnishingSurface.road_registration(proposal)

    road =
      proposed_road
      |> Map.take(~w(road fraction developed interval chord path))
      |> Map.put("turn", proposal["from"])
      |> Map.put("revision", proposal["draftDigest"])

    native_optics = ordinary_optics(receiver, proposal, approach)

    optical =
      if(face == "A",
        do: native_optics,
        else: ordinary_optics(receiver, proposal, approach, face)
      )

    reliable = ProjectioningManifold.reliable()
    monitor = reliable["monitor"]
    slate = CardThreshold.source()["slate"]
    monitor_shift = [0, 0, slate[approach.seated_plane] - slate["monitorPlane"]]
    monitor_outline = Enum.map(close(monitor["corners"]), &add(&1, monitor_shift))

    waistband =
      SheetAugmentation.waistband("A").squares
      |> Enum.zip(@surface_names)
      |> Enum.map(fn {panel, name} ->
        index = panel["index"]
        points = if index == 3, do: close(proposal["plane"]["corners"]), else: panel["waistband"]

        point =
          cond do
            index in [0, 1] ->
              hd(points)

            index == 3 && proposal["opticalPurchase"] ->
              scale(add(Enum.at(points, 2), Enum.at(points, 3)), 0.5)

            true ->
              Enum.at(points, 2)
          end

        %{
          index: index,
          name: name,
          points: points,
          address: point,
          source: if(index == 3, do: proposal["pocket"], else: "SheetAugmentation.waistband/1")
        }
      end)

    wedges =
      waistband
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.zip(["RE-CLASPING", "UN-CLASPING", "COMMON ONWARD"])
      |> Enum.map(fn {[from, toward], office} ->
        %{
          office: office,
          edges: Enum.zip_with(Enum.take(from.points, 4), Enum.take(toward.points, 4), &[&1, &2])
        }
      end)

    signing = &CardRelationings.point(&1, face)
    view = projector(center, approach, face)
    course = Map.get(approach, :inaugural_course)

    transverse =
      if SeatEqualization.read(cards)["taken"] && is_nil(frozen_slot) do
        transverse = TransverseRegarding.waistband(Computatorium.reference(), approach, proposal)

        incidence =
          TransverseRegarding.prospective_incidence(transverse, approach, proposal, body, face)

        transverse
        |> project_transverse(view, signing, face, get_in(body, ["light", "origin"]))
        |> Map.put(:incidence, incidence)
      end

    frozen = FurnishingSurface.read(cards)["regardings"] || %{}
    selected_frozen = frozen[frozen_slot]
    overlays = if(selected_frozen, do: [selected_frozen], else: proposal["regardingClasp"] || [])

    divisions =
      case approach.inscription_scale do
        "interval" -> 8
        "letter" -> 4
        _ -> 2
      end

    acquired_road = FurnishingSurface.acquired_road(current)

    arrows = prepared_native && prepared_native.two_arrows
    tail = get_in(arrows, ["tail", "held"])
    pinning = get_in(arrows, ["head", "prospectivePinning", "point"]) || pocket

    active_road =
      if acquired_road && is_nil(proposal["opticalPurchase"]) &&
           is_nil(proposal["ordinaryInterpolation"]),
         do: acquired_road,
         else: proposed_road

    lettering = active_road["projection"]

    letters =
      InscriptionResolution.transport(
        active_road["path"],
        active_road["developed"],
        divisions,
        lettering
      )

    selected_letter = Enum.at(letters, approach.inscription_index)
    inscription = inscription_scope(letters, selected_letter, approach.inscription_scale)
    cages = InscriptionResolution.cages(letters, active_road["fromFrame"]["basis"])
    visible_ids = MapSet.new(inscription, & &1["id"])
    visible_cages = Enum.filter(cages, &MapSet.member?(visible_ids, &1["id"]))
    aperture = ProjectioningManifold.road_aperture(center, approach.road_aperture)
    aperture_outline = Enum.map(aperture["corners"], view)
    relationings = RoadRelationings.read(cards, proposal, active_road, face)

    ribbon_section =
      RibbonSection.read(
        cards,
        proposal,
        active_road,
        hd(cages),
        relationings,
        approach,
        %{"origin" => center, "basis" => [axis, up, cross(axis, up)], "radius" => radius},
        Map.take(optical, ~w(eye projection bearing))
      )

    road_measures = Computatorium.ordinary_road_measures(active_road)
    from_there = from_there(cards["piece"])
    first = hd(section_path)
    movement = sub(List.last(section_path), first)
    axes = Computatorium.axes()

    fifth = Map.get(approach, :fifth_regarding)

    upstanding_source = if fifth, do: UpstandingRegarding.source(cards, approach)
    upstanding = if fifth, do: UpstandingRegarding.read(upstanding_source, fifth)

    regional_resolution = FurnishingSurface.ordinary_resolution(proposal, proposed_road)

    seated_section =
      if transverse,
        do:
          SeatedSection.read(
            cards,
            proposal,
            regional_resolution,
            body,
            transverse.evidence.native
          )

    seventh_reference =
      if Map.get(approach, :seventh_reference) do
        cards
        |> SeventhReference.read(approach, proposal, face, ribbon_section, upstanding)
        |> Map.put("regionalResolution", regional_resolution)
        |> Map.put("prospectiveIncidence", transverse && transverse.incidence)
      end

    finite_closure =
      if Map.get(approach, :finite_closure) do
        FiniteRibbonClosure.read(cards, ribbon_section, upstanding, approach, seventh_reference)
      end

    finite_approach =
      if finite_closure do
        pinning = Enum.at(finite_closure["rows"], 2)["measurements"]["approachingPinning"]
        Enum.map([pinning["origin"], pinning["toward"]], view)
      end

    prepared_stage = if(fifth && is_nil(current), do: UpstandingRegarding.prepared())

    upstanding_view =
      if upstanding do
        read_face = upstanding["face"]
        signed = &CardRelationings.point(&1, read_face)
        camera = projector(signed.(center), %{approach | yaw: upstanding["viewerYaw"]}, read_face)
        path = get_in(upstanding, ["gauge", "cobPath"])

        cob =
          if path do
            List.last(path)
            |> ProjectioningManifold.square(
              upstanding["frames"]["receiver"],
              Computatorium.measures().cob_up
            )
            |> Map.fetch!("corners")
            |> Enum.map(&camera.(signed.(&1)))
          end

        %{
          cob: cob,
          cob_identity: native["cob"]["registeredAddress"],
          pin: view.(upstanding["pin"]["point"]),
          extent: get_in(upstanding, ["gauge", "enVizionizing"]),
          table: Enum.map(upstanding["table"]["presented"], camera),
          crossing: Enum.map(upstanding["crossing"]["presented"], camera),
          material:
            Enum.map(Enum.take(upstanding["projectedMaterial"]["faces"], 2), fn cap ->
              Enum.map(cap, &camera.(signed.(&1)))
            end),
          toes:
            Enum.map(
              ~w(leadingToe trailingToe),
              &camera.(signed.(upstanding["projectedMaterial"][&1]))
            ),
          path: Enum.map(get_in(upstanding, ["gauge", "enVizionizing"]) || [], camera)
        }
      end

    evidence = %{
      grounding: signing.(rail.pinning),
      seat: signing.(body["seat"]),
      sacral: signing.(body["sacral"]),
      medium_fitment: TraversalingPurchase.medium_fitment(),
      central: signing.(center),
      cross: signing.(cross),
      rest_cross: signing.(registered_cross),
      here: Enum.map(Computatorium.reference().here, signing),
      wedge: Enum.map(wedging, signing),
      approach: Enum.map([center, pocket, door["threshold"]], signing),
      pocket: proposal["pocket"],
      rooming: door["id"],
      bearing: approach.yaw,
      guide: 0,
      aperture: %{
        reference: "ProjectioningManifold.reliable/0 · monitor",
        extent: monitor["extent"],
        from: signing.(reliable["guide"]["origin"]),
        monitor_displacement: sub(signing.(monitor_shift), signing.([0, 0, 0])),
        boundary: Enum.map(monitor_outline, signing),
        regarding_scale: approach.distance
      },
      squared_planes: %{
        here: Enum.map(reliable["here"]["corners"], signing),
        toward: Enum.map(monitor["corners"], signing),
        common_edge: Enum.map(reliable["seam"], signing)
      },
      fashioning: %{
        deposited_at: signing.(bottom),
        access: "TWO TOWARD THREE",
        seam: Enum.map(reliable["seam"], signing),
        road: road
      },
      standing: %{
        from: signing.(first),
        up_by: dot(movement, axes.up),
        out_by: dot(movement, axes.out),
        bearing: optical["bearing"],
        displacement: sub(signing.(add(first, movement)), signing.(first)),
        developed: proposed_road["developed"],
        motor_extent: Computatorium.measures().re_step
      },
      optics: optical,
      road_registration: active_road,
      acquired_road: acquired_road,
      road_aperture: Map.put(aperture, "election", approach.road_aperture),
      road_relationings: relationings,
      road_measures: road_measures,
      footing_reference: proposal["footing"]["reliable"],
      represented_receiver:
        if(fitment = proposal["receivingFitment"],
          do: %{
            screen: view.(fitment["tube"]["point"]),
            pocket: view.(pocket),
            point: signing.(fitment["tube"]["point"]),
            needle: signing.(fitment["needle"]["point"]),
            bearing: optical["bearing"]
          }
        ),
      inscription: %{
        source:
          "InscriptionResolution.cages/2 · JANUSITE addresses ALONG THROUGH the ordinary Road",
        divisions: divisions,
        scope: approach.inscription_scale,
        development: active_road["developed"],
        presented: lettering["presented"],
        cage: Enum.at(cages, approach.inscription_index),
        acquired:
          if(acquired_road, do: Map.take(current["reciprocalSuccession"], ~w(material revision))),
        selected:
          Map.update!(selected_letter, "samples", fn samples ->
            Enum.map(samples, fn sample ->
              sample |> Map.update!("point", signing) |> Map.update!("projected", signing)
            end)
          end),
        seven: lettering["seven"]
      },
      relation: %{
        "FROM" => get_in(optical, ["eye", "origin"]),
        "TOWARD" => optical["target"],
        "THROUGHBY" => "finite signed Pocketing · CON-Jointing-Menting J06",
        "sourceFrame" =>
          Enum.map(reliable["here"]["basis"], &sub(signing.(&1), signing.([0, 0, 0]))),
        "receivingFrame" => Enum.map(receiver["basis"], &sub(signing.(&1), signing.([0, 0, 0]))),
        "incoming" => get_in(optical, ["eye", "direction"]),
        "companionBearing" => get_in(optical, ["projection", "direction"]),
        "entry" => get_in(optical, ["eye", "receiving"]),
        "companionEntry" => get_in(optical, ["projection", "receiving"]),
        "exit" => nil,
        "reciprocal" => CardRelationings.native_point(optical["target"], face),
        "turn" => proposal["from"],
        "revision" => proposal["draftDigest"],
        "material" => get_in(cards, ["piece", "id"]),
        "disposition" => if(optical["directedReceiving"], do: "prospective", else: "refused")
      },
      from_there: from_there,
      selected_regarding:
        selected_frozen && Map.take(selected_frozen, ~w(office turn revision bearing pocket)),
      source:
        "source-world.json#/fixed/post → /registration/hips → FurnishingSurface.geometry/1 · SEAM"
    }

    %{
      evidence: evidence,
      transverse: transverse,
      inaugural: if(course, do: InauguralComingAboard.geometry(course, view)),
      origin: view.(rail.pinning),
      center: view.(center),
      cross: view.(cross),
      table: view.(table),
      pocket: view.(pocket),
      pocket_ordinal: receiver["ordinal"],
      pocket_count:
        Enum.count(CardThreshold.source()["pockets"], &(&1["room"] == receiver["room"])),
      bottom: view.(bottom),
      eye_ray: Enum.map([get_in(native_optics, ["eye", "origin"]), pinning], view),
      light_ray: Enum.map([get_in(native_optics, ["projection", "origin"]), pinning], view),
      inscription: Enum.map(visible_cages, &project_cage(&1, view)),
      inaugural_inscription:
        if(!cards["ordinary_aboard"] || (course && !course.authored),
          do:
            Enum.map(
              InscriptionResolution.curved_cages(),
              &project_cage(&1, fn point -> CivicInstrument.inscription_point(point) end)
            )
        ),
      road_aperture: aperture_outline,
      road_measure_lines: %{
        rise: Enum.map(road_measures.cob.rise, view),
        prospective: Enum.map(road_measures.cob.prospective || [], view),
        partition: Enum.map(road_measures.re_step.points, view)
      },
      road_weave:
        Enum.map(relationings["weave"], fn line ->
          path =
            if line["id"] == "J06",
              do: Enum.flat_map(cages, & &1["projection"]["centerline"]),
              else: line["path"]

          %{
            id: line["id"],
            points: Enum.map(path, view),
            disposition: line["chart"]["disposition"]
          }
        end),
      from_there: from_there && Enum.map(from_there["alongside"], view),
      frozen_outlines:
        Enum.map(overlays, fn reading ->
          %{
            id: reading["from"]["id"],
            office: reading["office"],
            outline: Enum.map(close(reading["plane"]["corners"]), view)
          }
        end),
      monitor: Enum.map(monitor_outline, view),
      head_tail: prepared_native && prepared_native.registration,
      two_arrows: arrows,
      acquired_two_arrows: get_in(current, ["reciprocalSuccession", "twoArrows"]),
      tail_staging:
        if(tail && tail["direction"],
          do: Enum.map([tail["origin"], add(tail["origin"], tail["direction"])], view)
        ),
      acquired_head_tail: get_in(current, ["reciprocalSuccession", "headTail"]),
      seventh_reference: seventh_reference,
      regional_resolution: regional_resolution,
      seated_section: seated_section,
      finite_closure: finite_closure,
      finite_approach: finite_approach,
      upstanding: upstanding,
      upstanding_source: upstanding_source,
      upstanding_view: upstanding_view,
      prepared_stage:
        if(prepared_stage,
          do: %{
            reading: prepared_stage,
            stage: Enum.map(prepared_stage["stage"]["corners"], view),
            there: Enum.map(prepared_stage["preparedThere"]["corners"], view)
          }
        ),
      rooming: view.(door["threshold"]),
      rooming_id: door["id"],
      ribbon_section: ribbon_section,
      ribbon_head: Enum.map(ribbon_section["reservation"]["leadingCap"], view),
      ribbon_caps:
        cages
        |> hd()
        |> get_in(["projection", "faces"])
        |> Enum.take(2)
        |> Enum.map(&Enum.map(&1, view)),
      ribbon_needle:
        Enum.map(
          [
            ribbon_section["reservation"]["needle"]["point"],
            ribbon_section["reservation"]["needle"]["toward"]
          ],
          view
        ),
      writing: view.(writing),
      writing_reference: proposal["writing"],
      globe: view.(native["cob"]["point"]),
      cob_identity: native["cob"]["registeredAddress"],
      square_cob:
        native["cob"]["point"]
        |> ProjectioningManifold.square(
          reliable["here"]["basis"],
          Computatorium.measures().cob_up
        )
        |> Map.fetch!("corners")
        |> Enum.map(view),
      circle: Enum.map(circle, view),
      post: Enum.map([rail.pinning, rail.roof], view),
      spine: Enum.map([rail.pinning, body["seat"], body["sacral"], center], view),
      globe_support: Enum.map([center, native["cob"]["point"]], view),
      hips: Enum.map(body["hipSections"], &Enum.map(&1["vertices"], view)),
      waistband:
        Enum.map(waistband, fn panel ->
          Map.merge(panel, %{
            outline: Enum.map(panel.points, view),
            mark: view.(panel.address),
            signed: Enum.map(panel.points, signing)
          })
        end),
      wedges:
        Enum.map(wedges, fn joint ->
          Map.update!(joint, :edges, &Enum.map(&1, fn line -> Enum.map(line, view) end))
        end),
      door: Enum.map(close(door["points"]), view),
      floor: Enum.map(room["floor"], view),
      wedge: Enum.map(wedging, view),
      here: Enum.map(Computatorium.reference().here, view),
      opened_here: Enum.map(FurnishingSurface.geometry(-1).pivot_upper, view),
      leading: Enum.map([cross | section_path] ++ [door["threshold"]], view),
      acquired: if(current, do: Enum.map(close(current["plane"]["corners"]), view)),
      holding: current && get_in(cards, ["piece", "id"]),
      acquired_text: current && get_in(cards, ["piece", "text"])
    }
  end

  defp project_transverse(native, view, sign, face, light) do
    line = &Enum.map(&1, view)

    %{
      station: native.station,
      limit: native.limit,
      seam: line.(native.seam),
      bar: line.(native.bar),
      here_direction: line.(native.here_direction),
      grip: view.(native.grip),
      outline: line.(native.outline),
      squares: Enum.map(native.squares, line),
      crossing: Enum.map(native.crossing, line),
      projection: line.([light, native.target]),
      available: line.(native.available),
      issued: line.(native.issued),
      evidence: %{
        native: native,
        face: face,
        signed_outline: Enum.map(native.outline, sign),
        signed_grip: sign.(native.grip),
        signed_target: sign.(native.target),
        signed_seam: Enum.map(native.seam, sign),
        signed_fold: if(face == "A", do: native.fold, else: -native.fold),
        direction: Bearingings.word_standing(hd(native.issued), List.last(native.issued), face)
      }
    }
  end

  defp inscription_scope(letters, _, "closed"), do: letters
  defp inscription_scope(letters, _, "whole"), do: letters

  defp inscription_scope(letters, selected, "word"),
    do: Enum.filter(letters, &(&1["word"] == selected["word"]))

  defp inscription_scope(_, selected, _), do: [selected]

  defp from_there(%{"ordinaryTable" => %{"table" => origin, "tablePath" => path}} = material) do
    join = Computatorium.ninth_join()
    writing = FurnishingSurface.writing_reference()
    translated = add(origin, writing["translation"])
    chart_origin = CardRelationings.point(origin, "B")

    %{
      "office" => "YT TOWARD YT FROM THERE · ALONGSIDE WITH",
      "source" => join.reference,
      "bearing" => join.down_for_regarding,
      "reciprocalBearing" => join.reciprocal,
      "elevation" => join.elevation_degrees,
      "material" => material["id"],
      "turn" => get_in(material, ["furnishing", "turn"]),
      "revision" => FurnishingSurface.digest(material["text"]),
      "origin" => origin,
      "offset" => writing["translation"],
      "reciprocalCenter" => chart_origin,
      "alongside" =>
        Enum.map(path, fn point ->
          add(translated, sub(CardRelationings.point(point, "B"), chart_origin))
        end),
      "authority" => "own Tuple Ship · reciprocal Presentationing",
      "transfer" => nil
    }
  end

  defp from_there(_), do: nil

  defp ordinary_optics(receiver, proposal, approach, face \\ "A") do
    pivot =
      if optics = proposal["opticalPurchase"] do
        # The signed purchase preserves the embodied pivot separately from the screen Bearing.
        optics["pivot"]
      end

    EmbodiedRegarding.receiving(
      receiver,
      proposal["address"],
      pivot || approach.human_pivot,
      face,
      approach.seated_plane
    )
  end

  defp projector(center, approach, face) do
    approach_angle = approach.yaw * :math.pi() / 180
    handedness = if face == "B", do: -1, else: 1
    size = 48 / approach.distance
    [origin_x, origin_y] = aperture_origin()

    fn world ->
      [x, y, z] = RoomRibbon.rotate(sub(world, center), [0, 1, 0], -approach_angle)
      [origin_x + size * handedness * (x + 0.35 * z), origin_y - size * (y - 0.31 * z)]
    end
  end

  defp close(points), do: points ++ [hd(points)]

  defp project_cage(cage, view) do
    projection = cage["projection"]
    glyph = projection["glyph"]
    [along, across, _] = glyph["basis"]
    point = glyph["point"]
    [x, y] = view.(point)
    [tx, ty] = view.(add(point, along))
    [ax, ay] = view.(add(point, across))
    factor = norm(sub(projection["from"]["origin"], projection["toward"]["origin"])) / 2
    [[left, right] | _] = projection["materialFace"]
    face_width = norm(sub(right, left)) / 2

    %{
      id: cage["id"],
      index: cage["index"],
      word: cage["word"],
      letter: cage["letter"],
      interval: cage["interval"],
      toes: Enum.map([projection["leadingToe"], projection["trailingToe"]], view),
      faces: Enum.map(projection["faces"], &Enum.map(&1, view)),
      ribbons: Enum.map(projection["ribbon"], &Enum.map(&1, view)),
      centerline: Enum.map(projection["centerline"], view),
      glyph: [
        factor * (tx - x),
        factor * (ty - y),
        face_width * (x - ax),
        face_width * (y - ay),
        x,
        y
      ]
    }
  end
end
