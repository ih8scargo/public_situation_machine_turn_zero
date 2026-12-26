defmodule PublicSituationMachineTurnZero.Architecture.AtRestTupleship do
  @moduledoc "Source-bound ordinary presentation of the current NINTH TupleShip."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAkimbo,
    AtRestAirinessDoll,
    AtRestCageRay,
    AtRestCenterRegarding,
    AtRestConjoint,
    AtRestCurvedLeaves,
    AtRestFiveSeven,
    AtRestFourPoints,
    AtRestCubicalRegarding,
    AtRestGalleryHandle,
    AtRestGroundwardGallery,
    AtRestNinthCrossing,
    AtRestPlaneRegister,
    AtRestReciprocalGallery,
    AtRestReseatingPurchase,
    AtRestTableGauge,
    AtRestStagePlate,
    AtRestToeCurvature,
    AtRestTransverseRegarding,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    FurnishingSurface,
    HelicalNext,
    InscriptionResolution,
    OrdinaryFraming,
    ResponsiveApproach,
    RoundaboutRegarding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "bd9deb04dd12b5c87a67e94fe599effdeb3ab822"
  @card_names ~w(ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINE)
  @witness "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @witness_path Path.expand("../../../" <> @witness, __DIR__)
  @external_resource @witness_path
  @assembly_ribbon @witness_path
                   |> File.read!()
                   |> Jason.decode!()
                   |> get_in(["assembly", "ribbon"])
  @cages Enum.map(InscriptionResolution.curved_cages(), fn cage ->
           native = cage["native"]
           face = native["materialFace"]

           sections =
             Enum.zip(["from", "toward"], Enum.take(native["faces"], 2))
             |> Enum.map(fn {side, corners} -> Map.put(native[side], "corners", corners) end)

           Map.take(cage, ~w(id word letter index interval source))
           |> Map.put("sections", sections)
           |> Map.put(
             "boundary",
             Enum.map(face, &hd/1) ++ Enum.reverse(Enum.map(face, &List.last/1))
           )
         end)
  @flat_source "AtRestTableGauge.flats/0 · ProjectioningManifold.reliable/0"

  def read(reading, cards, %{roundabout: reference} = basis, phase) do
    chart = reading.chart
    preview = CardMotor.view(cards, chart)
    draft = FurnishingSurface.read(cards)
    coil = RoundaboutRegarding.read(reference, chart)
    fixed_eye = HelicalNext.regarding(basis, chart)
    door = AtRestConjoint.roundabout_passage(chart)
    flats = AtRestTableGauge.flats()
    a = flats.from["corners"]
    b = Enum.map(flats.points, & &1.toward)
    bent = Enum.map(flats.points, & &1.prospect)
    [needle | _] = reading.motor_course.interfaces
    [_, _, _, optics | _] = Enum.map(reading.fifth_regarding.studies, & &1.evidence)
    [_, _, _, _, copper | _] = Enum.map(reading.axle_regarding.studies, & &1.evidence)

    %{
      authority: @authority,
      chart: chart,
      frame: %{
        origin: CardRelationings.point([0, 0, 0], chart),
        axes: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &ClaspedSections.vector(&1, chart))
      },
      state: %{
        build: phase.revision,
        geometry_revision: phase.geometry_revision,
        turn: phase.turn,
        card: preview.card["ordinal"],
        draft: draft_state(draft, phase),
        material: reading.material.standing,
        acquired: not is_nil(reading.material[:material_receipt]),
        prospective_only: true
      },
      zeros: %{
        lower: reading.conjoint_zero.lower.native_mouth,
        upper: reading.conjoint_zero.upper.native_eye,
        eye: optics.eye,
        light: optics.light,
        voicing: optics.voicing
      },
      cards: Enum.map(0..9, &card(&1, chart)),
      caging: %{
        source: "InscriptionResolution · CivicInstrument registration",
        lineage: InscriptionResolution.road_identity(),
        glyph_intervals: length(@cages),
        glyphs:
          Enum.map(
            @cages,
            &Map.put(&1, "signed_anchor", CardRelationings.point(hd(&1["boundary"]), chart))
          ),
        needle: Map.take(needle, [:source, :reference]),
        detached_author_to_cage_joint: nil
      },
      elevator: %{
        source: coil.spatial_source,
        stations: coil.stations,
        signed_quarters: coil.quarters,
        fixed_eye: %{
          source: fixed_eye.source,
          eye: fixed_eye.fixed_eye,
          stations: fixed_eye.stations
        },
        next_junction: coil.junction,
        occupied_support: nil,
        paired_door: nil
      },
      ribbon: %{
        source: @witness <> "#/assembly/ribbon",
        sections: ribbon_sections(chart),
        side_order: %{outside: [0, 1, 2, 3], inside: [3, 2, 1, 0]},
        copper: Map.take(copper.copper_tunnel, [:name, :source, :standing, :exact_pin_plate]),
        fitted_crystal_ball: nil,
        enclosure: nil
      },
      gallery: %{
        source: door.source,
        address: door.door,
        boundary: door.door_boundary,
        surveyed_doors: surveyed_doors(chart),
        rail: Map.take(coil.rail, [:source, :revision, :destination]),
        flats: %{
          source: @flat_source,
          retained: polygon(a, chart),
          quarter_turn: polygon(b, chart),
          prepared: polygon(bent, chart),
          common_edge: signed(flats.common_edge, chart),
          inverse_residual: Enum.max(Enum.map(flats.points, & &1.residual)),
          source_order: [0, 1, 2, 3],
          bound_authored_content: nil
        },
        mounted_transfer: nil
      },
      pathway: %{
        source: "Grounding.situation_pathway/5 · existing Situation Cartridge",
        readying: "Own ROOMING",
        share: nil,
        separately_consented_return: nil
      }
    }
    |> then(&Map.put(&1, :center, AtRestCenterRegarding.read(reading, basis, &1)))
    |> then(&Map.put(&1, :cubical, AtRestCubicalRegarding.read(reading, &1)))
    |> then(&Map.put(&1, :planes, AtRestPlaneRegister.read(reading, &1)))
    |> Map.put(:akimbo, AtRestAkimbo.read(reading, chart))
    |> then(&Map.put(&1, :transverse, AtRestTransverseRegarding.read(reading, &1)))
    |> then(&Map.put(&1, :ninth_crossing, AtRestNinthCrossing.read(reading, &1, cards)))
    |> then(&Map.put(&1, :reseating_purchase, AtRestReseatingPurchase.read(&1, cards)))
    |> then(&Map.put(&1, :gallery_handle, AtRestGalleryHandle.read(reading, &1)))
    |> then(&Map.put(&1, :cage_ray, AtRestCageRay.read(reading, &1)))
    |> then(&Map.put(&1, :reciprocal_gallery, AtRestReciprocalGallery.read(reading, &1)))
    |> then(&Map.put(&1, :five_seven, AtRestFiveSeven.read(reading, &1, cards)))
    |> then(&Map.put(&1, :curved_leaves, AtRestCurvedLeaves.read(&1, reading.appointed_body)))
    |> then(&Map.put(&1, :groundward_gallery, AtRestGroundwardGallery.read(&1, basis, cards)))
    |> then(&Map.put(&1, :four_points, AtRestFourPoints.read(&1, reading, cards)))
    |> then(&Map.put(&1, :airiness_doll, AtRestAirinessDoll.read(reading, &1.four_points)))
    |> then(&Map.put(&1, :toe_curvature, AtRestToeCurvature.read(&1, reading)))
    |> then(&Map.put(&1, :stage_plate, AtRestStagePlate.read(&1, reading, cards)))
    |> then(fn tuple ->
      put_in(
        tuple,
        [:akimbo, :seam],
        AtRestAkimbo.seam(reading, tuple.akimbo, tuple.stage_plate.pretending.marks, cards)
      )
    end)
    |> put_in([:stage_plate, :turn_references], turn_references(cards, chart))
  end

  @doc "Read owner-local references from the existing filed TURN and its signed opening."
  def turn_references(cards, chart) do
    course = TraversalingPurchase.course(cards)

    for %{"index" => index, "preceding" => prior, "reciprocalSuccession" => receipt} = turn <-
          (course && course["turns"]) || [],
        %{"occasion" => occasion} <- [OrdinaryFraming.restep_event(cards, turn)],
        %{"revision" => term, "material" => material, "tailLink" => %{"current" => link}} <-
          [receipt],
        %{"file" => %{"authoredRevision" => ^term, "file" => file, "folder" => folder}} <-
          [get_in(receipt, ["groundwardCoursing", "weaving"])],
        %{"id" => _, "revision" => _} <- [file],
        %{"point" => [_, _, _]} = tail <- [get_in(receipt, ["headTail", "tail"])] do
      %{
        turn: index,
        predecessor: prior,
        file: Map.take(file, ~w(id revision)),
        folder: folder,
        term: term,
        material: material,
        prior_material: get_in(receipt, ["predecessor", "material"]),
        occurrence: occasion,
        receipt_link: link,
        tail: CardRelationings.point(tail["point"], chart)
      }
    end
  end

  defp draft_state(%{"text" => text}, phase) do
    %{
      status:
        if(String.trim(text) == "", do: "Empty owner-local draft", else: "Owner-local draft"),
      revision: if(String.trim(text) != "", do: phase.draft_digest),
      marks: String.length(text)
    }
  end

  defp card(ordinal, chart) do
    face = CardMotor.face(ordinal, chart)
    opposite = CardMotor.face(ordinal, if(chart == "A", do: "B", else: "A"))
    regarding = CardMotor.regarding_controls(ordinal, chart)

    %{
      ordinal: ordinal,
      name: Enum.at(@card_names, ordinal),
      face: Map.take(face, ~w(id title office source course object)),
      counterpart: Map.take(opposite, ~w(id title office source course object)),
      paths: face["paths"],
      signed_paths: Enum.map(face["paths"], &signed(&1, chart)),
      controls: regarding.moves,
      signed_pointer: regarding.half
    }
  end

  defp surveyed_doors(chart) do
    for {door, index} <- Enum.with_index(ResponsiveApproach.doors(%{locality: nil})) do
      %{
        id: door["id"],
        points: signed(door["points"], chart),
        threshold: CardRelationings.point(door["threshold"], chart),
        bearing: ClaspedSections.vector(door["bearing"], chart),
        source: "responsive-registration.json#/doors/#{index}"
      }
    end
  end

  @doc "Read the existing assembly Ribbon and its ordered working strips in a signed chart."
  def ribbon_sections(chart) do
    sections =
      Enum.map(@assembly_ribbon, fn row ->
        %{
          id: row["id"],
          center: CardRelationings.point(row["point"], chart),
          vertices: signed(row["vertices"], chart)
        }
      end)

    pairs = Enum.chunk_every(sections, 2, 1, :discard)
    tail = List.last(sections)
    strips = Enum.map(pairs, fn [from, toward] -> strip(from, toward, from) end)
    [from, toward] = List.last(pairs)
    strips ++ [strip(from, toward, tail)]
  end

  defp strip(from, toward, selected) do
    [a, b, _, _] = from.vertices
    [d, c, _, _] = toward.vertices
    normal = unit(cross(sub(b, a), sub(d, a)))

    surface = %{
      vertices: [a, b, c, d],
      along: [from.id, toward.id],
      normal: normal,
      inverse_normal: scale(normal, -1)
    }

    Map.put(selected, :open_strip, surface)
  end

  defp polygon([a, b, _, d] = corners, chart) do
    edges = Enum.chunk_every(corners ++ [a], 2, 1, :discard)
    lengths = Enum.map(edges, fn [from, toward] -> norm(sub(toward, from)) end)

    %{
      native: corners,
      signed: signed(corners, chart),
      dimensions: [norm(sub(b, a)), norm(sub(d, a))],
      edge_chords: lengths
    }
  end

  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
