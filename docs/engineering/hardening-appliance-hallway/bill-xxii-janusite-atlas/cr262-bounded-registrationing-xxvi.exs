defmodule CR262XXVIRegistrationing do
  @moduledoc false
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestQuadrangling,
    CageCensus,
    CardRelationings,
    Computatorium,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningManifold,
    ThereHereRegard
  }

  alias PublicSituationMachineTurnZero.Floatationing.{Diorama, GlassIncidence}
  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

  import MaterialRibbon, only: [add: 2, cross: 2, distance: 2, dot: 2, scale: 2, sub: 2]

  @tolerance 1.0e-9
  @up [0, 1, 0]

  def run do
    glass = GlassIncidence.read()
    cut = glass.projectioning.cut.point
    %{inside: true, parameter: projection_t} = glass.projectioning.cut
    %{inside: true, parameter: 1.0} = glass.aimed_i.cut
    %{finite_glass_hit: false, meeting: false} = glass.filed_eye
    %{mounted: false} = glass.eye_bar
    true = glass.parallel_miss
    true = glass.trial_residual < @tolerance

    u13 = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}).u13
    %{ordinal: 13, nesting_mount: nil, actual_return: %{finite_line: nil}} = u13
    %{angle: 135, remainder: 45, half_turn: 180, operative: nil} = u13.locking

    result = %{
      glass: glass.face,
      projection_t: projection_t,
      aimed_eye_offset: sub(glass.aimed_i.origin, glass.projectioning.origin),
      projection_ledger: ledger(glass.projectioning.origin, cut),
      aimed_eye_ledger: ledger(glass.aimed_i.origin, cut),
      bend: bend(cut),
      election: election(),
      marks: marks(u13.center),
      wedge_and_e: wedge_and_e()
    }

    true = result.projection_ledger != result.aimed_eye_ledger
    IO.puts(Jason.encode!(result))
  end

  defp bend([x, y, z] = cut) do
    [low, high] = Computatorium.native_world()["stock"]["cb:glass"]["bounds"]
    depth = (Enum.at(low, 2) + Enum.at(high, 2)) / 2
    lock = [x, y, depth]
    axis = [0, 0, 1]
    incoming = [-0.25, -:math.sqrt(0.9375), 0]
    outgoing = RoomRibbon.rotate(incoming, axis, -:math.pi() / 4)
    signed_angle = :math.atan2(dot(cross(incoming, outgoing), axis), dot(incoming, outgoing))
    true = near?(signed_angle, -:math.pi() / 4)

    course = fn here, across ->
      [add(lock, scale(incoming, -here)), lock, add(lock, scale(outgoing, across))]
    end

    nominal = [start, ^lock, finish] = course.(0.50, 0.50)
    here_only = [pulled, ^lock, ^finish] = course.(0.48, 0.50)
    across_only = [^start, ^lock, pushed] = course.(0.50, 0.52)
    true = near?(distance(start, lock), 0.50) and near?(distance(lock, finish), 0.50)
    true = near?(distance(pulled, lock), 0.48) and near?(distance(lock, pushed), 0.52)
    true = Enum.all?(nominal ++ here_only ++ across_only, &inside?(&1, low, high))
    [_, ^lock, outside] = course.(0.50, 0.60)
    false = inside?(outside, low, high)
    [_, ^lock, reverse_start] = Enum.reverse(nominal)
    ^start = reverse_start

    %{
      cut: cut,
      section_offset: depth - z,
      bounds: [low, high],
      nominal: signed_read(nominal),
      signed_turn_degrees: signed_angle * 180 / :math.pi(),
      explicitly_oriented_axis: axis,
      in_tangent: incoming,
      out_tangent: outgoing,
      here_only: here_only,
      across_only: across_only,
      rejected_endpoint: outside,
      signed_inverse: signed_read(Enum.reverse(nominal))
    }
  end

  defp marks([_, height, _] = center) do
    letter_o = add(center, [0.04, 0, 0])
    numeral_zero = add(center, [-0.04, 0, 0])
    true = near?(dot(sub(letter_o, center), @up), 0)
    true = near?(dot(sub(numeral_zero, center), @up), 0)
    false = near?(dot(sub(add(letter_o, [0, 0.02, 0]), center), @up), 0)
    true = near?(distance(letter_o, numeral_zero), 0.08)

    plus = add(center, [0.50, -0.25, 0])
    radius = 0.05
    basis = [[1, 0, 0], [0, 0, -1], @up]
    %{"corners" => square} = ProjectioningManifold.square(plus, basis, 2 * radius)
    from = add(plus, [0, 0.10, 0])
    below = add(plus, [0, -0.10, 0])
    lay = add(below, [0.10, 0, 0])
    %{point: hit, parameter: forward_t, inside: true} = finite_cut(square, from, below)
    %{point: reverse, parameter: reverse_t, inside: true} = finite_cut(square, below, from)
    true = distance(hit, plus) < radius
    true = near?(distance(hit, reverse), 0) and near?(forward_t + reverse_t, 1)
    %{inside: false} = offset_cut(square, from, below, [0.06, 0, 0])
    %{point: corner_hit, inside: true} = offset_cut(square, from, below, [0.04, 0, 0.04])
    true = distance(corner_hit, plus) > radius
    :wrong_glyph = glyph_pair("0", "O", "+", "I")
    :wrong_glyph = glyph_pair("O", "0", "I", "+")
    :wrong_glyph = glyph_pair("O", "0", "+", "EYE BAR")
    :comparison = glyph_pair("O", "0", "+", "I")

    %{
      u13: signed_read([center]),
      height: height,
      o_and_0: signed_read([letter_o, numeral_zero]),
      plus_radius: radius,
      down_then_lay: signed_read([from, below, lay]),
      inverse_lay_then_up: signed_read([lay, below, from]),
      aperture_hit: signed_read([hit]),
      aperture_parameters: [forward_t, reverse_t],
      rejected_square_corner_radius: distance(corner_hit, plus)
    }
  end

  defp election do
    standing = %{turn: 0, card_sequence: 1, elected_purchase: nil}
    binding = %{chart: "A", receipt: :fixture_receipt, revision: 1}
    ready = %{standing: standing, source: binding, preview: nil}

    preview = fn state, request, action ->
      case {request, action} do
        {^binding, :human_preview} ->
          %{state | preview: :locked_section}

        {^binding, action} when action in [:decline, :interrupt, :return] ->
          %{state | preview: nil}

        {^binding, :mint} ->
          {:refused, :material_appointment_absent}

        {^binding, :regard} ->
          state

        {_, _} ->
          {:refused, :different_source}
      end
    end

    ^ready = preview.(ready, binding, :regard)

    %{preview: :locked_section, standing: ^standing} =
      offered =
      preview.(ready, binding, :human_preview)

    ^ready = preview.(offered, binding, :decline)
    ^ready = preview.(offered, binding, :interrupt)
    ^ready = preview.(offered, binding, :return)
    {:refused, :material_appointment_absent} = preview.(offered, binding, :mint)

    for altered <- [%{binding | chart: "B"}, %{binding | revision: 0}, %{binding | receipt: nil}] do
      {:refused, :different_source} = preview.(ready, altered, :human_preview)
    end

    %{scoped_preview: true, decline_interrupt_return: true, unchanged_standing: standing}
  end

  defp glyph_pair("O", "0", "+", "I"), do: :comparison
  defp glyph_pair(_, _, _, _), do: :wrong_glyph

  defp finite_cut(square, from, toward),
    do: ProjectioningManifold.finite_incidence(square, from, sub(toward, from))

  defp offset_cut(square, from, toward, shift),
    do: finite_cut(square, add(from, shift), add(toward, shift))

  defp ledger(from, toward) do
    forward = directed_course(from, toward)
    inverse = directed_course(toward, from)

    true =
      Enum.zip(forward, Enum.reverse(inverse))
      |> Enum.all?(fn {a, b} ->
        a.face == b.reciprocal and a.reciprocal == b.face and
          near?(a.t + b.t, 1) and near?(distance(a.point["A"], b.point["A"]), 0)
      end)

    true = length(forward) == length(inverse) and length(forward) > 0

    %{
      from: signed_read([from]),
      toward: signed_read([toward]),
      forward: forward,
      inverse: inverse
    }
  end

  defp directed_course(from, toward) do
    low = hd(Computatorium.native_world()["eight"])
    direction = sub(toward, from)

    stations =
      for {origin, axis} <- Enum.with_index(from),
          component = Enum.at(direction, axis),
          abs(component) > @tolerance,
          plane <- 1..7,
          t = (Enum.at(low, axis) + plane - origin) / component,
          t > @tolerance and t < 1 - @tolerance,
          do: t

    boundaries = [0 | Enum.sort(stations)] ++ [1]

    cells =
      boundaries
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [a, b] ->
        offset = sub(add(from, scale(direction, (a + b) / 2)), low)
        indices = Enum.map(offset, &floor/1)
        %{id: id} = Diorama.address(indices)
        id
      end)

    cells
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.zip(Enum.sort(stations))
    |> Enum.map(fn {[depart, enter], t} ->
      point = add(from, scale(direction, t))
      face = interface(depart, enter)
      reciprocal = interface(enter, depart)
      true = face["interface"] == reciprocal["interface"]

      %{
        cell: depart,
        next: enter,
        face: face["id"],
        reciprocal: reciprocal["id"],
        interface: face["interface"],
        t: t,
        point: Map.new(~w(A B), &{&1, CardRelationings.point(point, &1)})
      }
    end)
  end

  defp interface(depart, enter) do
    Enum.find(CageCensus.resolve(depart)["faces"], &(&1["neighbor"] == enter))
  end

  defp wedge_and_e do
    %{raised_b: wedge} = AtRestQuadrangling.comparison("A")
    true = near?(wedge.plan_degrees, 45) and near?(wedge.chord, 6) and near?(wedge.rise, 2)
    curved_standin = 2 * :math.sqrt(3 * 3 + 0.25 * 0.25)
    true = curved_standin > 6
    %{e: %{addresses: [3]} = e, mounted: nil} = ThereHereRegard.opening()
    true = distance(e.from, e.toward) > 0 and distance(e.start_tangent, e.end_tangent) > 0

    # The opening E, Bar E, and terminal E have different native addresses.
    letters =
      for index <- [3, 25] do
        letter = Enum.find(InscriptionResolution.letters(), &(&1["index"] == index))
        %{"letter" => glyph} = letter
        true = String.upcase(glyph) == "E"
        {index, glyph}
      end

    %{
      wedge: wedge,
      quarter_unit_midpoint_detour: curved_standin,
      e_opening: Map.take(e, [:addresses, :from, :toward, :start_tangent, :end_tangent]),
      bar_e_office: "separate OAG lexical address 14",
      e_addresses: Enum.map(letters, &Tuple.to_list/1)
    }
  end

  defp signed_read(points) do
    Map.new(~w(A B), fn chart ->
      signed = Enum.map(points, &CardRelationings.point(&1, chart))
      recovered = Enum.map(signed, &CardRelationings.native_point(&1, chart))
      true = Enum.zip_with(points, recovered, &distance/2) |> Enum.all?(&near?(&1, 0))
      {chart, signed}
    end)
  end

  defp inside?(point, low, high),
    do: Enum.zip([point, low, high]) |> Enum.all?(fn {p, a, b} -> p > a and p < b end)

  defp near?(left, right), do: abs(left - right) < @tolerance
end

CR262XXVIRegistrationing.run()
