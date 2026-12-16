defmodule PublicSituationMachineTurnZero.Architecture.AtRestFitment do
  @moduledoc "CR-074. Measure the registered course and keep material authority separate from chart transport."
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{
    RoomRibbon,
    RoomToyBox,
    TupleExcursionInheritance
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, dot: 2, norm: 1, cross: 2]

  @authority "5d7962620f51a98b9c8957cc60a0fc7f208a5644"
  @tuple RoomToyBox.new()
         |> RoomToyBox.model()
         |> TupleExcursionInheritance.model()
         |> Map.take([:contract, :relations, :operation])

  def read(assembly, air, chart) when chart in ["A", "B"] do
    [[x, y, z] = start, _] = shaft = TraversalingPurchase.medium()["needle"]
    [[left, base, _], [_, top, near]] = air["cushionTrial"]
    flap = ClaspedSections.valve().flap.site
    [across, _, along] = gap = [left - x, 0, near - z]
    angle = :math.atan2(-across, -along) * 180 / :math.pi()
    thickness = top - base
    [sum, difference] = diagonal = [across - along, -along - across]
    [dx, _, dz] = offset = sub(flap, start)
    foot = CardRelationings.source()["foot"]
    [departure, arrival] = foot["native"]
    course = ClaspedSections.course("A")
    table = ClaspedSections.table("A")
    section = List.last(course.sections)
    [run, _, _] = sub(section.center, table.center)
    point = &CardRelationings.point(&1, chart)
    toward = &ClaspedSections.vector(&1, chart)
    medium = TraversalingPurchase.medium()
    probe = PublicSituationMachineTurnZero.Architecture.ConjointZero.cushion_probe(air, medium)
    [ex, _, ez] = sub(probe.point, medium["sacral"])
    [here, there] = reservations = [0.01, 0.01]

    %{
      chart: chart,
      authority: @authority,
      tuple: @tuple,
      source: "operating-witness.json#/assembly/ribbon → /route/ribbon",
      plan: %{
        extension: :math.sqrt(ex * ex + ez * ez),
        parameter: probe.parameter,
        gap: toward.(gap),
        norm: norm(gap),
        thickness: thickness,
        multiples: [across / thickness, -along / thickness],
        degrees: angle,
        recalled_limits: [angle >= -27 and angle <= 9, angle >= -9 and angle <= 27],
        difference_from_minus_sixteen: angle + 16,
        exact_sixteen_across: -along * :math.tan(16 * :math.pi() / 180),
        counts: for(n <- 1..3, do: [13 * n, 3 * n, 16 * n]),
        sum_difference: diagonal,
        orthonormal: Enum.map(diagonal, &(&1 / :math.sqrt(2))),
        valve: toward.(offset),
        longitudinal_error: sum + dz,
        native: [start, [left, y, near], flap]
      },
      footing: %{
        native: foot["native"],
        signed: Enum.map(foot["native"], point),
        extent: norm(sub(arrival, departure)),
        station: foot["coil"]["station"],
        phase: foot["coil"]["phase"],
        interval: foot["delta"]
      },
      reservations: %{
        offices: ["HERE", "OVER ACROSS"],
        widths: reservations,
        span: difference,
        retained: difference - here - there,
        residual: difference - here - there - dx,
        table_run: run,
        across: toward.([1, 0, 0]),
        table_up: toward.(section.up),
        thickness_across: dot(section.up, [1, 0, 0]) * course.profile["thickness"],
        table: point.(table.center),
        cob: point.(table.cob),
        cob_up: table.cob_up,
        native: [table.center, section.center, table.cob],
        rim_margin: table.rim_margin,
        bore_margin: table.bore_exclusion,
        contact: table.contact,
        rotation_margins: [table.upright, table.twisted, table.raised_twist],
        placement: :unregistered_tip_patch
      },
      course: course(assembly["ribbon"], course.sections, foot["coil"], chart),
      pivots: pivots(shaft, chart)
    }
  end

  defp course(coil, route, foot, chart) do
    source =
      Enum.map(coil, fn row ->
        %{
          id: row["id"],
          center: row["point"],
          vertices: row["vertices"],
          up: row["up"],
          onward: row["normal"]
        }
      end)

    seam = List.last(source)
    shared = Enum.all?([:vertices, :center, :up, :onward], &(seam[&1] == hd(route)[&1]))
    rows = if shared, do: source ++ tl(route), else: source
    [a, b, _, d] = foot["platform"]
    section = Enum.find(source, &(&1.id == foot["section"]))

    margins =
      for p <- section.vertices do
        for edge <- [sub(b, a), sub(d, a)] do
          size = norm(edge)
          along = dot(sub(p, a), edge) / size
          min(along, size - along)
        end
      end

    checks = Enum.map(rows, &check_section(&1, chart))
    pairs = Enum.chunk_every(rows, 2, 1, :discard)

    advances =
      for [from, to] <- pairs do
        delta = sub(to.center, from.center)
        {min(dot(from.onward, delta), dot(to.onward, delta)), [from.id, to.id]}
      end

    {least, at} = Enum.min(advances)
    # Signed travel of each like-indexed corner at both ends. A negative
    # value defeats simple forward transfer. It does not diagnose a collision.
    {corner_minimum, corner_pair, corner} =
      for [from, to] <- pairs,
          {{a, b}, index} <- Enum.with_index(Enum.zip(from.vertices, to.vertices)),
          normal <- [from.onward, to.onward] do
        {dot(sub(b, a), normal), [from.id, to.id], index}
      end
      |> Enum.min()

    selected =
      Enum.filter(
        rows,
        &(&1.id in [
            foot["section"],
            seam.id,
            "Crossing HERE HALF",
            "Crossing OVER ACROSS HALF",
            "Groundward Selectioning Valve",
            "Table support begins",
            "Tail at Table receiving address"
          ])
      )

    %{
      count: length(rows),
      shared: shared,
      from: seam.id,
      toward: hd(route).id,
      centers: Enum.map(rows, & &1.center),
      sections: Enum.map(selected, &check_section(&1, chart)),
      max_inverse: Enum.max(Enum.map(checks, & &1.inverse)),
      max_half_error: Enum.max(Enum.map(checks, & &1.half_error)),
      corner_minimum: corner_minimum,
      corner_pair: corner_pair,
      corner: corner,
      hands: Enum.map(checks, & &1.hand) |> Enum.min(),
      minimum_signed_advance: least,
      limiting_pair: at,
      platform: foot["platform"],
      platform_margin: margins |> List.flatten() |> Enum.min(),
      phase: foot["phase"],
      contact: Enum.min(for [_, y, _] <- section.vertices, do: y - Enum.at(a, 1)),
      ordered_passage: :unqualified
    }
  end

  def check_section(row, chart) do
    sign = &CardRelationings.point(&1, chart)
    vertices = Enum.map(row.vertices, sign)
    signed_up = ClaspedSections.vector(row.up, chart)
    center = sign.(row.center)
    heights = Enum.map(vertices, &dot(sub(&1, center), signed_up))
    errors = Enum.zip_with(heights, [-0.01, -0.01, 0.01, 0.01], &abs(&1 - &2))
    [a, b, c, _] = vertices
    onward = ClaspedSections.vector(row.onward, chart)

    inverse =
      Enum.zip_with(
        vertices,
        row.vertices,
        &norm(sub(CardRelationings.native_point(&1, chart), &2))
      )

    %{
      id: row.id,
      native: row.vertices,
      signed: vertices,
      center: center,
      heights: heights,
      up: signed_up,
      onward: onward,
      hand: dot(cross(sub(b, a), sub(c, b)), onward),
      half_error: Enum.max(errors),
      inverse: Enum.max(inverse)
    }
  end

  # Only the historical body comparison has a common registered locus.
  # The second axis travels with the first rotation. A transposed order is a control.
  defp pivots(shaft, chart) do
    datum = CardRelationings.continuing()["pivot"]
    locus = CardRelationings.source()["pivot"]
    upper = datum["upper"]
    lower = datum["lower"]
    raise_axis = fn v -> rotate(v, upper, 1) end
    about = Map.update!(lower, "axis", raise_axis)
    reverse_upper = Map.update!(upper, "axis", &rotate(&1, lower, 1))
    initial = ResponsiveApproach.initial()
    raised = ResponsiveApproach.command(initial, "tip-table", %{"delta" => 90})
    table = ResponsiveApproach.table_section(initial, nil)
    up = ResponsiveApproach.table_section(raised, nil)
    over = move(shaft, locus, upper, 1)
    ordered = move(over, locus, about, 1)
    reverse = shaft |> move(locus, lower, 1) |> move(locus, reverse_upper, 1)
    back = ordered |> move(locus, about, -1) |> move(locus, upper, -1)
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    bar = Computatorium.reference().bar

    %{
      source: "CardRelationings · continuing pivot / ResponsiveApproach.table_section",
      locus: point.(locus),
      bar: Enum.map(bar, point),
      upper: vector.(upper["axis"]),
      inherited: vector.(about["axis"]),
      degrees: [upper["step"], lower["step"]],
      table_pivot: point.(table.point),
      table_axis: vector.(table.axis),
      table_degrees: raised.table_tilt,
      bar_gap: norm(cross(sub(locus, hd(bar)), upper["axis"])),
      table_inherited:
        vector.(rotate(lower["axis"], %{"axis" => table.axis, "step" => raised.table_tilt}, 1)),
      support_gap: norm(cross(sub(locus, table.point), table.axis)),
      native: [shaft, over, ordered, reverse],
      table: [table.path, up.path],
      signed: Enum.map(ordered, point),
      inverse: Enum.max(Enum.zip_with(back, shaft, &norm(sub(&1, &2)))),
      order_gap: Enum.max(Enum.zip_with(ordered, reverse, &norm(sub(&1, &2)))),
      mounted: false,
      limitation: "The native Bar, turned Table and R62 PITON lack a common supported attachment."
    }
  end

  defp move(points, origin, pivot, sign),
    do: Enum.map(points, &add(origin, rotate(sub(&1, origin), pivot, sign)))

  defp rotate(v, pivot, sign),
    do: RoomRibbon.rotate(v, pivot["axis"], sign * pivot["step"] * :math.pi() / 180)
end
