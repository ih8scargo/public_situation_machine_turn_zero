defmodule PublicSituationMachineTurnZero.Architecture.AtRestRoundaboutGallery do
  @moduledoc "Signed prepared Gallery comparisons. Reading furnishes no material or Detent."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestFiveStations,
    AtRestWobblingSquare,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    GalleryPlan,
    InscriptionResolution,
    ResponsiveApproach,
    SeatBackCap,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @offices [
    "Reliable Seated Standing",
    "Regarding and inaugural Holding",
    "Input and Output Surfacings",
    "Purchasing Surfacing and RE-STEPPING Wall",
    "Pivot and Upstanding for Staging",
    "Excursioning and Closure",
    "SEVENTH up over SIXTH",
    "Correspondencing, RE-SOUNDING and OUTING AMONG WITH"
  ]
  @centered [45, 0, -45, -90, -135, 180, 135, 90]
  @stations [
    {48, 0, 0, "C9"},
    {45, 11.25, 0.03125, "I8"},
    {42, 22.5, 0.06250, "I8"},
    {39, 33.75, 0.09375, "L7"},
    {36, 45, 0.125, "L7"}
  ]
  @sixth 1.23
  @seventh 1.32
  @lower 1.17

  def references(tuple, galleries, chart) do
    collar = collar(chart)
    final_purchases = Enum.map(collar.ordered, &Enum.at(&1, 1))
    apparatus = [collar.comparison["archivedExit"], collar.cup, collar.origin | final_purchases]

    %{
      courses:
        tuple
        |> Enum.with_index()
        |> Map.new(fn {door, index} ->
          {door, bearing(tuple, galleries, chart, apparatus, door, index)}
        end),
      fold: fold(galleries, chart),
      collar: collar,
      stations: stations(chart),
      existing_e:
        Map.take(AtRestWobblingSquare.particularizing_detent(chart), [
          :source,
          :local_e,
          :receiving_normal
        ]),
      letters:
        Enum.map(InscriptionResolution.letters(), &Map.take(&1, ~w(id glyph letter index))),
      first_missing:
        "The offset Camera, centered perimeter and transverse Cupping plane need a signed common transform before a finite material reception.",
      detent_refusal:
        "No signed same-occurrence binding joins these prepared Station and Letter references to an authored Detent or ROOMING. The existing E Detent keeps its own source."
    }
  end

  defp bearing(tuple, galleries, chart, apparatus, door, index) do
    g = galleries[door]
    source = Enum.at(ResponsiveApproach.source()["doors"], index)
    sign = &CardRelationings.point(&1, chart)
    direction = source["bearing"]
    eye = g.regarding.eye
    cob = ResponsiveApproach.cob_base(ResponsiveApproach.initial(), true)
    cob_depth = dot(sub(cob, eye), direction)
    cloth = Enum.map(apparatus, &CardRelationings.native_point(&1, chart))

    %{
      office: Enum.at(@offices, index),
      centered: Enum.at(@centered, index),
      opposite: Enum.at(tuple, rem(index + 4, 8)),
      flanks: Enum.map([3, 5], &Enum.at(tuple, rem(index + &1, 8))),
      extended:
        sign.(GalleryPlan.first_cut(eye, direction, Computatorium.native_world()["eight"]).point),
      cob: %{
        mark: sign.(cob),
        signed_depth: cob_depth,
        residual: norm(sub(cob, add(eye, scale(direction, cob_depth))))
      },
      courses:
        Enum.map(g.pockets, fn pocket ->
          table = pocket.table_camera["A"]

          %{
            ordinal: pocket.ordinal,
            source: pocket.antecedent,
            seated: exposure(eye, direction, pocket, cloth, chart),
            table: exposure(table.mount.origin, table.aimed.forward, pocket, cloth, chart)
          }
        end)
    }
  end

  defp exposure(origin, forward, pocket, cloth, chart) do
    sign = &CardRelationings.point(&1, chart)

    samples =
      [pocket.center | pocket.footprint]
      |> Enum.map(fn target ->
        cuts =
          ["cb:monitor", "cb:seat-back"]
          |> Enum.flat_map(fn stock ->
            case SeatBackCap.read_stock(origin, target, stock) do
              %{length: length} = cut when length > 1.0e-9 ->
                [%{stock: stock, interval: cut.interval, faces: cut.charts[chart].forward}]

              _ ->
                []
            end
          end)
          |> Enum.sort_by(&hd(&1.interval))

        table = SeatBackCap.read_stock(origin, target, "cb:table")

        table =
          if table && table.length > 1.0e-9,
            do: %{interval: table.interval, faces: table.charts[chart].forward}

        %{
          point: sign.(target),
          depth: dot(sub(target, origin), forward),
          cuts: cuts,
          table_stock: table
        }
      end)

    visible = Enum.count(samples, &(&1.depth > 0 and &1.cuts == []))

    aperture = GalleryPlan.read_opening(pocket.footprint, origin, forward)

    %{
      origin: sign.(origin),
      samples: samples,
      visible: visible,
      cloth_depths: Enum.map(cloth, &dot(sub(&1, origin), forward)),
      aperture: Map.get(aperture.charts[chart], :point),
      aperture_depth: aperture.incidence && aperture.incidence.parameter,
      inside_aperture: aperture.incidence && aperture.incidence.inside
    }
  end

  defp fold(galleries, chart) do
    sign = &CardRelationings.point(&1, chart)
    world = Computatorium.native_world()
    [[left, floor, back], _] = world["six"]
    eye = galleries["ROOMING/02"].regarding.eye
    bearings = Map.new(ResponsiveApproach.source()["doors"], &{&1["id"], &1["bearing"]})
    cut = &GalleryPlan.first_cut(eye, bearings[&1], world["six"]).point

    [four, five, six] = Enum.map(~w(ROOMING/04 ROOMING/05 ROOMING/06), cut)
    hinge_x = [left, floor, 0]
    hinge_z = [0, floor, back]
    x_axis = [1, 0, 0]
    z_axis = [0, 0, 1]
    quarter = :math.pi() / 2

    spin = fn point, origin, axis, angle ->
      add(origin, RoomRibbon.rotate(sub(point, origin), axis, angle))
    end

    carried = Enum.map([four, five], &spin.(&1, hinge_x, z_axis, -quarter))
    carried_six = spin.(six, hinge_z, x_axis, quarter)
    [[x, _, z4], [_, _, z5]] = carried
    [_, _, z6] = carried_six
    [hx, _, hz] = eye
    [two_x, _, two_z] = bearings["ROOMING/02"]
    [eight_x, _, eight_z] = bearings["ROOMING/08"]
    two_parameter = (x - hx) / two_x
    z2 = hz + two_parameter * two_z
    z8 = hz - (x - hx) * eight_x / eight_z
    opposite_eight_depth = -(x - hx) / eight_z
    rotated = Enum.map(carried, &spin.(&1, eye, [0, 1, 0], quarter + :math.atan(0.125)))
    [a, b] = rotated
    [dx, _, dz] = sub(b, a)
    [ax, _, az] = sub(a, eye)
    adverse = (ax * dz - az * dx) / (two_x * dz - two_z * dx)

    %{
      original: Enum.map([four, five, six], sign),
      folded: Enum.map(carried ++ [carried_six], sign),
      returned:
        Enum.map(carried, &sign.(spin.(&1, hinge_x, z_axis, quarter))) ++
          [sign.(spin.(carried_six, hinge_z, x_axis, -quarter))],
      hinges:
        Enum.map([[hinge_x, add(hinge_x, z_axis)], [hinge_z, add(hinge_z, x_axis)]], fn line ->
          Enum.map(line, sign)
        end),
      six_transverse: sign.([x, floor, z6]),
      two_extended: sign.([x, floor, z2]),
      eight_transverse: sign.([x, floor, z8]),
      two_depth: two_parameter,
      eight_transverse_depth: opposite_eight_depth,
      eight_course_depths:
        Enum.map([z4, z8, z5], &dot([x - hx, 0, &1 - hz], [eight_x, 0, eight_z])),
      adverse_depth: adverse,
      width: z4 - z5,
      division: [z4 - z6, z6 - z5],
      two_gap: z2 - z4,
      eight_division: [z4 - z8, z8 - z5],
      eight_pockets_x:
        abs(
          hd(
            sub(
              List.last(galleries["ROOMING/08"].pockets).center,
              hd(galleries["ROOMING/08"].pockets).center
            )
          )
        ),
      lower: @lower,
      sixth: @sixth,
      seventh: @seventh,
      interval: @seventh - @lower,
      centered_split: (z4 - z5) / 2,
      rise_trial: x - hx,
      joined_wall: nil
    }
  end

  defp collar(chart) do
    [pocket | _] = CardThreshold.source()["pockets"]
    {:new, plane} = TraversalingPurchase.ordinary_projection(%{}, pocket, [0, 0], 0)
    reference = %{"plane" => plane}
    alignment = %{"nativePin" => plane["center"], "terminal" => nil}
    native = CollarRegistration.prospective(reference, alignment, "A")
    comparison = CollarRegistration.ordered_comparison(native, chart)
    cloth = CollarRegistration.prospective(reference, alignment, chart)["cupToCollar"]
    exit = ClaspedSections.valve().route.closure_rail |> List.last()
    gap = comparison["planeSeparation"]
    normal = List.last(native["cupToCollar"]["collarBasis"])
    projected = sub(exit, scale(normal, gap))
    midpoint = (@sixth + @seventh) / 2
    section = get_in(ClaspedSections.valve(), [:references, "Station 24"])

    %{
      source: native["pocket"],
      section: CardRelationings.point(section, chart),
      cup: cloth["cup"],
      origin: cloth["collar"],
      arithmetic_midpoint: midpoint,
      midpoint_residual: Enum.at(native["cupToCollar"]["collar"], 1) - midpoint,
      exit_rise: Enum.at(exit, 1) - Enum.at(section, 1),
      ordered:
        Enum.zip([cloth["purchases"], cloth["transported"], cloth["recovered"]])
        |> Enum.map(&Tuple.to_list/1),
      inverse_residual: cloth["inverseResidual"],
      detached_projection: CardRelationings.point(projected, chart),
      to_half: 0.50 - abs(gap),
      length_shortfall:
        get_in(comparison, ~w(finiteParallel pointDistance)) -
          get_in(comparison, ~w(lineReturn pretending outgoingExtent)),
      station_24_pan_margin: ClaspedSections.valve().native_margin,
      comparison: comparison
    }
  end

  def stations(chart) do
    body = AtRestBendingableOne.references(chart)
    frame = AtRestFiveStations.read(chart, body.hips, %{}, nil)

    Enum.zip_with(frame.rows, @stations, fn row, {sample, bearing, helix, letter} ->
      Map.merge(Map.take(row, [:station, :id, :reference, :trial, :signed_up]), %{
        sample: sample,
        bearing: bearing,
        plan_bearing: bearing - 90,
        helical_up: helix,
        letter: letter,
        detent: nil
      })
    end)
  end
end
