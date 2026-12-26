defmodule PublicSituationMachineTurnZero.Architecture.AtRestRibbonRegistration do
  @moduledoc "Read-only CR-282 office, ordered Ribbon and full-plan references on the accepted Harbor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterRegarding,
    AtRestInscriptioning,
    AtRestOagRegarding,
    AtRestScene,
    AtRestStationRegistration,
    CageCensus,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    CubicalFaceRegistration,
    HeadTailRegistration,
    HelicalNext,
    InscriptionResolution,
    NinthPerch
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @passage "ribbon-passageway"
  @crossing "projectioning-crossing"
  @floor_source "Computatorium.native_world/0 · source-world.json#/eight"
  @foot_source "giraffe/toykitassemblementing/toy-kit-moving-image · FREE FOOT RESTINGING THING"

  @doc "Role and codepoint are assigned independently. The old endpoint addresses remain usable."
  def offices do
    [
      %{
        id: "string-head",
        glyph: "O",
        codepoint: "U+004F",
        office: "LETTER O · Head of String",
        letter: "I11",
        eye: "I26",
        endpoint: 0
      },
      %{
        id: "zero-for-head",
        glyph: "0",
        codepoint: "U+0030",
        office: "Numeral ZERO FOR the Head",
        reference: "string-head"
      },
      %{
        id: "string-tail",
        glyph: "I",
        codepoint: "U+0049",
        office: "LETTER I · Interim Interim Tail of String",
        letter: "I16",
        eye: "I27",
        endpoint: 1
      },
      %{
        id: "one-for-tail",
        glyph: "1",
        codepoint: "U+0031",
        office: "Numeral ONE FOR the Tail",
        reference: "string-tail",
        passage: @passage
      },
      %{id: @crossing, glyph: "+", codepoint: "U+002B", office: "PLUS · Projectioning Crossing"}
    ]
  end

  def read(chart, scope, stage, local_four, own_groundward, advance) do
    traversaling = get_in(stage, [:hairpin, :traversaling])
    passage = ribbon(traversaling, scope, chart)
    crossing = crossing(chart)
    floor = floor_plan(chart)
    helix = advance.helix
    reference = HelicalNext.reference()
    joint = joint(chart, scope, reference)
    caging = AtRestCenterRegarding.caging_return(reference, chart)
    five = get_in(stage, [:seventh_bridge, :helix])
    rows = datums(passage, crossing, floor, joint) ++ caging_datums(caging)

    %{
      chart: chart,
      scope: scope,
      offices: offices(),
      optical_i: %{id: "optical-eye-regarding", source: "AtRestBilateralPurchasing.centered/4"},
      doll_head: %{
        id: "doll-head",
        native: [0, 0, 0],
        point: CardRelationings.point([0, 0, 0], chart),
        keyboard_source: nil,
        disposition: :held
      },
      passage: passage,
      crossing: crossing,
      floor: Map.merge(floor, %{own_groundward: own_groundward, own_working_four: local_four}),
      diagonal: diagonals(local_four.corners, chart, scope),
      layering: ClaspedSections.landing_section(chart),
      helix: %{
        source: helix.source,
        step: helix.step,
        pitch: helix.pitch,
        radius: helix.radius,
        ordinals: Enum.map(helix.stations, & &1.index),
        datum_stations: Enum.take_every(helix.stations, 8),
        gallery_samples: Enum.map(0..8, &%{station: &1, sample: 96 - 12 * &1}),
        terminal_binding: helix.terminal_binding,
        inverse_residual: helix.inverse_residual
      },
      joint: joint,
      bunting:
        Map.put(
          caging,
          :five_reference,
          five && Map.take(five, [:source, :stations, :common_caging_point])
        ),
      datums: rows,
      effect: :none
    }
  end

  @doc "The elected FIVE's original source before any carrier or material joint is admitted."
  def selected_joint(
        %{scope: %{screen: screen, extent: extent}, joint: joint},
        %{
          recipient: %{screen: screen},
          receipt: receipt,
          extent: extent,
          material_point: point,
          material_datum: datum,
          authored_occurrence: occurrence
        }
      ) do
    %{
      receipt: receipt,
      occurrence: occurrence,
      original_material_point: point,
      original_material_datum: datum,
      carrier_keys: [joint.civic.key, joint.transported.key, joint.bunting_cage.key],
      selected_carrier: nil,
      authorized_mount: nil,
      first_missing:
        cond do
          is_nil(point) -> "material_point"
          is_nil(datum) -> "material_datum"
          true -> "same_occurrence_ordered_carrier_and_face"
        end
    }
  end

  def selected_joint(_, _), do: nil

  defp ribbon(
         %{
           interim_strings:
             %{interim_head: head, interim_interim_tail: tail, road: road} = strings,
           forward: %{"path" => [_from, _toward | _] = path},
           road: road
         } = traversaling,
         %{turn: turn} = scope,
         chart
       )
       when strings.originating_turn == turn do
    bend = HeadTailRegistration.ordered_terminal_bend(path)

    return_scope =
      scope
      |> Map.put(:office, @passage)
      |> Map.put(:source, traversaling.source)
      |> Map.merge(%{
        offering_road: scope.road,
        offering_term: scope.term,
        offering_file: scope.file,
        road: road,
        term: strings.term,
        file: traversaling.file
      })

    %{
      id: @passage,
      label: "RE-STRINGING · finite Ribbon Passageway",
      source: traversaling.source,
      scope: return_scope,
      file: traversaling.file,
      authored_address: %{pocket: traversaling.pocket, address: traversaling.address},
      record_two: traversaling.two,
      head: head,
      tail: tail,
      forward: path,
      reciprocal: Enum.reverse(path),
      native_return: Enum.map(path, &CardRelationings.native_point(&1, chart)),
      chart_inverse_residual: traversaling.chart_inverse_residual,
      bend: bend,
      finite_aperture_comparison: aperture_comparison(bend, chart),
      endpoint_arrival: traversaling.terminal_arrival,
      parameter: %{
        source: "ClaspedSections.valve_partition/2",
        forward: [0, 1],
        reciprocal: [1, 0]
      },
      out_reading:
        AtRestStationRegistration.out_read(return_scope, chart, :ribbon_regard, path, path),
      original_point: nil,
      original_datum: nil,
      pin: %{phase: :held, original: nil, next_pin: nil},
      receiving_face: %{source: @foot_source, actual: nil},
      first_missing:
        "Original authored material point and datum at the signed finite FREE FOOT RESTINGING THING receiver"
    }
  end

  defp ribbon(_, scope, _) do
    %{
      id: @passage,
      label: "RE-STRINGING · finite Ribbon Passageway",
      scope: scope,
      first_missing: "The same owner's ordered authored Road at the accepted Screen",
      forward: nil,
      original_point: nil,
      original_datum: nil,
      pin: %{phase: :held, original: nil, next_pin: nil}
    }
  end

  def crossing(chart) do
    crossing = AtRestScene.projectioning_crossing()

    %{
      id: crossing.id,
      source: crossing.source,
      point: CardRelationings.point(crossing.origin, chart),
      corners: sign(crossing.registration["corners"], chart),
      illumination: :dark,
      status: :held,
      receipt: nil,
      incidence: nil,
      first_missing:
        "A lawful Projectioning ON receipt through this same installed finite Crossing"
    }
  end

  defp floor_plan(chart) do
    world = Computatorium.native_world()
    [[xmin, y, zmin], [xmax, ymax, zmax]] = native = world["eight"]
    %{"primary_Z" => primary, "alternate_X" => alternate} = world["partitions"]
    full = plan(xmin, xmax, y, zmin, zmax)
    seam = [[xmin, y, primary], [xmax, y, primary]]
    forward = sign(seam, chart)
    layer = trunc(primary - zmin)

    pairs =
      for x <- 0..7 do
        inside = cage_face("EIGHT/#{x}/0/#{layer - 1}", "Z/1", chart)
        opposite = cage_face(inside.neighbor, "Z/-1", chart)
        cage_return(inside, opposite)
      end

    %{
      appointment: %{
        volume: [8, 8, 8],
        plan: [8, 8],
        each_half: [8, 4],
        installed_coordinates: nil,
        installed_seam: nil
      },
      source: @floor_source,
      qualification: :native_cage_plan_comparison,
      native_bounds: native,
      signed_bounds: sign(native, chart),
      pitch: 1,
      lattice: %{
        cells: 8 ** 3,
        directed_faces: 6 * 8 ** 3,
        paired_interfaces: 3 * 7 * 8 ** 2,
        exterior_faces: 6 * 8 ** 2
      },
      native_volume: [xmax - xmin, ymax - y, zmax - zmin],
      ordered_four: sign(full, chart),
      native_return: Enum.map(sign(full, chart), &CardRelationings.native_point(&1, chart)),
      half_here: half(:here, plan(xmin, xmax, y, zmin, primary), forward, chart),
      half_over_across:
        half(:over_across, plan(xmin, xmax, y, primary, zmax), Enum.reverse(forward), chart),
      seam: %{
        source: "source-world.json#/partitions/primary_Z",
        forward: forward,
        reciprocal: Enum.reverse(forward),
        toward_over_across: ClaspedSections.vector([0, 0, 1], chart),
        toward_here: ClaspedSections.vector([0, 0, -1], chart),
        bottom_layer_pairs: pairs,
        disposition: :prepared,
        installed: nil
      },
      alternate_partition: %{
        source: "source-world.json#/partitions/alternate_X",
        edge: sign([[alternate, y, zmin], [alternate, y, zmax]], chart),
        disposition: :separate_comparison
      },
      approach: %{
        degrees: 180,
        qualification: :human_pretend,
        material_effect: :none,
        signed_up: ClaspedSections.vector([0, 1, 0], chart),
        signed_forward_after: ClaspedSections.vector([-1, 0, 0], chart),
        signed_transverse_after: ClaspedSections.vector([0, 0, -1], chart),
        installed_approach: nil
      },
      cubical_comparison:
        Map.take(Computatorium.measures(), [:cubical, :contiguous_square, :footing])
    }
  end

  defp plan(low, high, y, zmin, zmax),
    do: [[low, y, zmin], [high, y, zmin], [high, y, zmax], [low, y, zmax]]

  defp half(side, corners, line, chart),
    do: %{side: side, ordered_four: sign(corners, chart), toward_other: line}

  defp diagonals([ll, lr, ur, ul], chart, scope) do
    for {id, [from, toward] = forward} <- [{:a, [ll, ur]}, {:b, [ul, lr]}], into: %{} do
      {id,
       %{
         name: id,
         chart: chart,
         forward: forward,
         reciprocal: [toward, from],
         offset: AtRestStationRegistration.offset(chart, from, toward),
         return: forward,
         effect: :none,
         scope: scope
       }}
    end
  end

  defp joint(chart, scope, reference) do
    original = "inscription-letter-18"
    civic = original |> InscriptionResolution.curved_cage() |> CubicalFaceRegistration.read(chart)
    leading = civic.toes.leading
    transported = AtRestInscriptioning.transported_cage(reference.roundabout, chart, original)
    transported_faces = transported.face_registration
    transported_toe = transported_faces.toes.leading
    bunting = AtRestInscriptioning.transported_cage(reference.roundabout, chart, original, 8)
    bunting_faces = bunting.face_registration
    bunting_toe = bunting_faces.toes.leading
    inside = cage_face("EIGHT/0/0/0", "X/1", chart)
    other = cage_face(inside.neighbor, "X/-1", chart)
    outside = cage_face("EIGHT/0/0/0", "X/-1", chart)

    %{
      civic: %{
        source: civic.source,
        carrier: :curved_civic,
        revision: "5da5984a43350802814d26c028a3c80aaa719daa",
        key: [:curved_civic, civic.source, leading.face],
        ordered_toes: [civic.toes.leading, civic.toes.trailing],
        face: Enum.find(civic.faces, &(&1.id == leading.face)),
        toe: leading,
        eligible_as_eight_face: false
      },
      transported: %{
        source: transported.source,
        carrier: transported.carrier,
        revision: "1196d15d06b3f5737da3b34137fed6743d51021d",
        subdivisions: 4,
        key: [:transported_coil, transported.carrier, transported_toe.face],
        interval: transported["interval"],
        face: Enum.find(transported_faces.faces, &(&1.id == transported_toe.face)),
        ordered_toes: [transported_faces.toes.leading, transported_faces.toes.trailing],
        eligible_as_eight_face: false
      },
      bunting_cage: %{
        source: bunting.source,
        carrier: bunting.carrier,
        revision: "1196d15d06b3f5737da3b34137fed6743d51021d",
        key: [:transported_bunting_cage, bunting.carrier, bunting_toe.face],
        subdivisions: 8,
        face: Enum.find(bunting_faces.faces, &(&1.id == bunting_toe.face)),
        ordered_toes: [bunting_faces.toes.leading, bunting_faces.toes.trailing],
        eligible_as_eight_face: false
      },
      cage: Map.put(cage_return(inside, other), :exterior, outside),
      original_material_point: nil,
      original_material_datum: nil,
      authorized_mount: nil,
      acquired_helix_to_toe: nil,
      first_missing:
        "Same authored material point AND datum through this accepted B58/FIVE and ordered finite Letter/Card–Cage–Helix–Toe receiver",
      out_reading:
        AtRestStationRegistration.held_read(
          scope,
          chart,
          :letter_cage_helix_to_toe,
          [leading.point],
          "Original material point and datum, and their authorized finite joint, are absent."
        )
    }
  end

  defp cage_return(inside, other) do
    %{
      selected: inside,
      reciprocal: other,
      same_interface: inside.interface == other.interface,
      center_residual: norm(sub(inside.point, other.point)),
      normal_residual:
        norm(sub(List.last(inside.basis), Enum.map(List.last(other.basis), &(-&1)))),
      return: inside,
      effect: :none
    }
  end

  defp aperture_comparison(nil, _), do: nil

  defp aperture_comparison(bend, chart) do
    [near, far] = Enum.map(NinthPerch.read().aperture, &sign(&1, chart))

    for {id, segment} <- [incoming: bend.incoming, outgoing: bend.outgoing], into: %{} do
      {id,
       %{
         near: AtRestOagRegarding.segment_opening(near, segment),
         far: AtRestOagRegarding.segment_opening(far, segment),
         reverse_near: AtRestOagRegarding.segment_opening(near, Enum.reverse(segment)),
         reverse_far: AtRestOagRegarding.segment_opening(far, Enum.reverse(segment))
       }}
    end
  end

  defp cage_face(cell, suffix, chart) do
    address = cell <> "/face/" <> suffix
    row = Enum.find(CageCensus.resolve(cell)["faces"], &(&1["id"] == address))

    %{
      id: address,
      point: CardRelationings.point(row["origin"], chart),
      corners: sign(row["corners"], chart),
      native: row["origin"],
      basis: if(chart == "A", do: row["basis"], else: row["basisB"]),
      interface: row["interface"],
      neighbor: row["neighbor"],
      opposite: row["opposite"],
      source: row["source"]
    }
  end

  defp datums(passage, crossing, floor, joint) do
    civic = joint.civic
    pair = joint.cage

    [
      %{
        id: @crossing,
        label: "PLUS · Projectioning Crossing (held)",
        point: crossing.point,
        source: crossing.source
      },
      %{
        id: "eight-floor-seam-from",
        label: "EIGHT floor comparison · seam FROM",
        point: hd(floor.seam.forward),
        source: floor.source
      },
      %{
        id: "eight-floor-seam-toward",
        label: "EIGHT floor comparison · seam TOWARD",
        point: List.last(floor.seam.forward),
        source: floor.source
      },
      %{
        id: civic.toe.face,
        label: "Civic Letter 18 · leading rim/Toe",
        point: civic.toe.point,
        source: civic.source
      },
      %{
        id: "transported-coil/inscription-letter-18/leading-rim",
        label: "Transported coil N18 · leading rim/Toe",
        point: hd(joint.transported.ordered_toes).point,
        source: joint.transported.carrier
      },
      Map.merge(pair.selected, %{label: "EIGHT · interior face"}),
      Map.merge(pair.reciprocal, %{label: "EIGHT · reciprocal face"}),
      Map.merge(pair.exterior, %{label: "EIGHT · exterior face"})
    ] ++ office_datums(passage)
  end

  defp caging_datums(caging) do
    [
      %{
        id: "bunting/u13/helical-two",
        label: "Bunting U13 CENTER → prepared Helical TWO",
        point: caging.u13.point,
        source: caging.source
      },
      %{
        id: "bunting/n18-m19/seam",
        label: "Bunting N18 → M19 centerline seam",
        point: caging.n18.trailing.point,
        source: caging.source
      }
    ]
  end

  defp office_datums(%{head: head, tail: tail, source: source, id: passage, scope: scope}) do
    [
      %{
        id: "string-head",
        label: "LETTER O · prepared Head",
        point: head.point,
        source: head.source
      },
      %{
        id: "zero-for-head",
        label: "Numeral ZERO FOR O",
        point: head.point,
        source: head.source,
        re_reference: "string-head"
      },
      %{id: "string-tail", label: "LETTER I · prepared Tail", point: tail.point, source: source},
      %{
        id: "one-for-tail",
        label: "Numeral ONE FOR I · finite Ribbon",
        point: tail.point,
        source: source,
        re_reference: "string-tail",
        passage: passage,
        ribbon_occurrence:
          Map.take(scope, [:reference, :road, :file, :term, :turn, :receiving_holding])
      }
    ]
  end

  defp office_datums(_), do: []

  defp sign(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
