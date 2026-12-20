defmodule PublicSituationMachineTurnZero.Architecture.AtRestRecursive do
  @moduledoc "Source-bound Diorama and prospective recursive framing in the ordinary Machine."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestWall,
    AtRestBodilySection,
    AtRestFootings,
    AtRestHarbor,
    AtRestOnOn,
    AtRestSeatBack,
    AtRestSuccessor,
    AtRestStringing,
    FurnishingSurface,
    AtRestTableGauge,
    CardRelationings,
    CardMotor,
    ConjointRegard,
    HelicalNext,
    CardThreshold,
    ClaspedPassage,
    Computatorium,
    NinthPerch,
    ProjectioningManifold,
    RetainedFifth,
    SeventhReference,
    TraversalingPurchase
  }

  @revision "9360fd15bc0135c83901158243a61214cac502fc"
  @corner_offices ["TOWARD Folder", "Succeeding FROM", "TOWARD File File", "Inherited FROM"]

  def read(cards, sources, holding) do
    world = Computatorium.native_world()
    reference = ProjectioningManifold.reliable()
    table = Computatorium.registration().optics
    perch = NinthPerch.read()
    course = held_course(cards, holding)
    instrument = AtRestOnOn.instrument(sources)
    material = AtRestStringing.read(cards, sources, holding)

    %{
      source: @revision,
      atlas: atlas(sources),
      volumes: Map.take(world, ~w(six eight)),
      four: reference["here"],
      transverse: reference["seam"],
      working_seam: Computatorium.reference().seam,
      table: table,
      body: paths(sources, ~w(seated-human seat-cushion un-vanishing)),
      voicing: hd(CardThreshold.source()["paths"]["c-voice"]),
      divisions: divisions(world["eight"], table.finished_table),
      ninth: [perch.origin, perch.eighth_reference],
      five: sources["reciprocal-five"].registration.reciprocal_five,
      purchasing: AtRestTableGauge.flats(),
      seventh: SeventhReference.registered_zero(cards),
      gauge: AtRestTableGauge.gauge(),
      corners: corners(reference["here"]["corners"]),
      chronology: chronology(course),
      coiling: AtRestFootings.read(cards),
      on_on: Map.put(instrument, :station, AtRestOnOn.initial_station(cards)),
      successor: AtRestSuccessor.read(cards, holding),
      material: material,
      draft_occasion: FurnishingSurface.ordinary_occasion(cards),
      seat_back: AtRestSeatBack.read(cards, sources),
      infrastructure: infrastructure(cards, sources, world, instrument, material, course)
    }
  end

  # The original Appliance scene remains the geometric authority. The atlas
  # indexes that scene and adds signed, read-only connections from the Card
  # and optical readers. No second owner is constructed from a chart.
  def atlas(sources) do
    medium = TraversalingPurchase.medium()
    [sail] = medium["machinePiece"]["fittings"]["sail"]
    screen = ProjectioningManifold.reliable()["monitor"]
    helix = HelicalNext.reference()

    bearings =
      for d <- ConjointRegard.doors() do
        request = %{"door" => d.id, "index" => d.index, "source" => d.source, "extent" => ""}
        # Prepared geometry only. The acquired comparison stays in NINTH.
        camera = ConjointRegard.attach(%{chart: "A"}, request, %{}, helix).conjoint.camera

        Map.merge(
          d,
          Map.take(camera, [:yaw, :from, :first, :threshold, :face, :opening, :prepared])
        )
      end

    cards =
      for n <- 0..9 do
        Map.new(~w(A B), fn side ->
          face = CardMotor.face(n, side)
          path = hd(face[if(side == "A", do: "paths", else: "across")])

          {side,
           %{
             id: face["id"],
             title: face["title"],
             path: path,
             world: Enum.map(path, &CardRelationings.native_point(&1, side))
           }}
        end)
      end

    %{
      seating: AtRestWall.seated(sources),
      scissors: AtRestWall.scissoring(),
      screen: screen["corners"],
      center: screen["center"],
      seat: medium["seat"],
      cup: medium["soundCup"],
      sacral: medium["sacral"],
      cloth: Enum.take(sail, 4),
      bearings: bearings,
      cards: cards,
      pivot: FurnishingSurface.geometry(0).pivot_lower,
      hinge: sources["working-seam"].origin,
      public_sources:
        Map.new(sources, fn {id, t} ->
          {id, %{source: t.source, a: t.origin, b: reciprocal(t.origin)}}
        end)
    }
  end

  defp corners(points) do
    Enum.zip_with(
      [points, @corner_offices, ~w(lower-left lower-right upper-right upper-left)],
      fn [point, office, location] ->
        %{location: location, office: office, a: point, b: reciprocal(point)}
      end
    )
  end

  defp divisions([[left, _, lo], [right, _, hi]], [x, y, z]) do
    for i <- 0..4 do
      at = lo + i * (hi - lo) / 4
      point = [x, y, at]

      %{
        z: at,
        offset: at - z,
        a: point,
        b: reciprocal(point),
        horizon: [[left, y, at], [right, y, at]]
      }
    end
  end

  defp held_course(cards, holding) when is_binary(holding) do
    case TraversalingPurchase.course(cards) do
      %{"ship" => ^holding} = course -> course
      _ -> nil
    end
  end

  defp held_course(_, _), do: nil

  defp chronology(course) do
    for turn <- (course && course["turns"]) || [],
        turn["ship"] == course["ship"],
        is_integer(turn["index"]),
        point = turn["projectedFooting"] || get_in(turn, ["plane", "center"]),
        match?([_, _, _], point) do
      %{
        turn: turn["index"],
        point: point,
        reciprocal_point: reciprocal(point),
        point_office: if(turn["projectedFooting"], do: "projected Footing", else: "plane center"),
        revision: turn["revision"] || turn["ordinaryRevision"],
        material: turn["material"],
        predecessor: turn["preceding"],
        source: turn["pocket"] || turn["source"] || turn["aperture"]
      }
    end
    |> Enum.sort_by(& &1.turn)
  end

  defp infrastructure(cards, sources, world, instrument, material, course) do
    turn = TraversalingPurchase.current(course)
    wall = AtRestHarbor.issuing_reference(sources, "A")

    retained =
      if turn && turn["ship"] == course["ship"], do: RetainedFifth.read(cards, turn, "A")

    center = ClaspedPassage.frame(nil)["center"]

    %{
      fixed_optics: %{
        eye: Map.take(instrument.eye, [:source, :hit]),
        light: Map.take(instrument.light, [:source, :hit]),
        mounted_width: nil,
        installed_screen_offset: nil
      },
      bar: Map.take(instrument.bar, [:id, :source, :endpoints]),
      piton: instrument.piton,
      prepared_pinning:
        AtRestBodilySection.pinning() |> Map.take([:half, :translated, :inverse_residual]),
      axle:
        Map.take(AtRestAxleSection.read(), [:source, :origin, :width, :bore, :axial_interval]),
      issuing:
        Map.take(wall, [:source, :wall, :prepared_route, :prepared_through, :fitted_contact]),
      head: get_in(material, [:section, :head, "source"]),
      retained_purchase:
        retained &&
          %{
            phase: retained.phase,
            opening: retained.purchase["opening"],
            established_at: retained.purchase["establishedAt"]
          },
      six_return: %{center: center, extent: 6, signed_endpoints: nil},
      groundward_to_ceiling: world["fixed"]["post"],
      tone_profile:
        cards
        |> AtRestOnOn.tone_reference()
        |> Map.take([:hz, :level])
        |> Map.put(:elected, is_map(cards["sounding_profile"]))
    }
  end

  defp paths(sources, addresses) do
    for address <- addresses, thing = sources[address], shape <- thing.shapes, do: shape.points
  end

  defp reciprocal(point), do: CardRelationings.point(point, "B")
end
