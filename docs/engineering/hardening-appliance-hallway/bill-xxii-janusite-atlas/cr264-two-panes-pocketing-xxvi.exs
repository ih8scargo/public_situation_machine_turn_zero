defmodule CR264XXVIPocketing do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Floatationing.GlassIncidence

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, distance: 2, dot: 2, scale: 2, sub: 2]

  @tolerance 1.0e-9
  @section_depth 0.06
  @prepared_pocket_depth 0.08
  @square_half 0.035

  def run do
    [pocket | _] = CardThreshold.gallery_rotation("ROOMING/01").pockets

    %{filed_eye: %{finite_glass_hit: false, meeting: false}, stop: %{"id" => "cb:monitor/face/0"}} =
      GlassIncidence.read()

    owners =
      for {owner, charts} <- [{"A", ["A", "B"]}, {"B", ["B", "A"]}] do
        source = %{
          owner: owner,
          receipt: "PRETEND-" <> owner,
          epoch: 1,
          pocket: pocket.antecedent
        }

        native_read = check_native_source(pocket, owner, System.argv())
        prepared = prepare(pocket, source)
        %{ready: ready, alternate: alternate} = ready_and_lock(prepared)
        assert_hold_and_return(prepared, ready, alternate)

        %{
          owner: owner,
          chart_order: charts,
          native_read: native_read,
          reads: Enum.map(charts, &signed_checks(prepared, &1))
        }
      end

    IO.puts(
      Jason.encode!(%{prepared_only: true, pocket_source: pocket.antecedent, owners: owners})
    )
  end

  defp check_native_source(_, _, []), do: :standalone_model

  defp check_native_source(pocket, chart, [directory]) do
    raw = directory |> Path.join(chart <> ".json") |> File.read!() |> Jason.decode!()

    %{
      "chart" => ^chart,
      "floor" => "ROOMING/01",
      "source" => antecedent,
      "center" => center,
      "footprint" => footprint,
      "basis" => basis,
      "seat" => seat,
      "optical_center" => optical
    } = raw

    true =
      {antecedent, center, footprint, basis} ==
        {pocket.antecedent, pocket.center, pocket.footprint, pocket.basis}

    %{
      signed_seat: CardRelationings.point(seat, chart),
      signed_optical_center: optical,
      optical_in_pocket_frame: local(pocket, CardRelationings.native_point(optical, chart))
    }
  end

  defp prepare(pocket, source) do
    %{center: center, basis: basis, footprint: footprint} = pocket
    axes = Enum.map(basis, fn axis -> Enum.map(footprint, &abs(dot(sub(&1, center), axis))) end)
    [half_u, half_v, planar_error] = Enum.map(axes, &Enum.max/1)
    true = planar_error < @tolerance

    squares =
      for {address, pane, depth, ordinate, sign} <- [
            {:g_in, :groundward, -@section_depth, -0.045, 1},
            {:f_out, :fieldside, @section_depth, -0.045, 1},
            {:f_in, :fieldside, @section_depth, 0.045, -1},
            {:g_out, :groundward, -@section_depth, 0.045, -1}
          ],
          into: %{} do
        corners =
          for {u, v} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}] do
            point(pocket, [u * @square_half, ordinate + v * @square_half, depth])
          end

        true =
          Enum.all?(corners, fn corner ->
            inside?(local(pocket, corner), [half_u, half_v, @prepared_pocket_depth])
          end)

        {address,
         %{
           address: address,
           pane: pane,
           source: source,
           corners: corners,
           depth: depth,
           ordinate: ordinate,
           sign: sign
         }}
      end

    %{
      source: source,
      pocket: pocket,
      squares: squares,
      half_u: half_u,
      half_v: half_v,
      center: center,
      phase: :ready,
      lock: nil,
      halfs: nil,
      turn: 0
    }
  end

  defp ready_and_lock(prepared) do
    assert_pair(prepared, :g_in, :f_out)
    assert_pair(prepared, :f_in, :g_out)
    {:error, :unpaired} = pair(prepared, :g_in, :g_out, prepared.source)
    {:error, :unpaired} = pair(prepared, :g_out, :f_in, prepared.source)
    {:error, :source} = pair(prepared, :g_in, :f_out, %{prepared.source | epoch: 0})
    other_owner = if prepared.source.owner == "A", do: "B", else: "A"
    {:error, :source} = pair(prepared, :g_in, :f_out, %{prepared.source | owner: other_owner})

    {:error, :source} =
      elect(prepared, %{prepared.source | receipt: "different-receipt"}, [0, 0, 0])

    {:ok, ready} = elect(prepared, prepared.source, [0, 0, 0])
    {:ok, alternate} = elect(prepared, prepared.source, [0.012, 0, 0])
    {:error, :outside} = elect(prepared, prepared.source, [0, 0, 0.061])
    true = ready.lock != alternate.lock and ready.center == alternate.center
    %{ready: ready, alternate: alternate}
  end

  defp assert_hold_and_return(prepared, ready, alternate) do
    for fit <- [ready, alternate] do
      true = inside?(fit.lock, bounds(fit))
      true = Enum.all?(corners(fit.lock), &inside?(&1, bounds(fit)))
      true = Enum.all?(corners(fit.lock), &inside?(&1, pocket_bounds(fit)))
      false = Enum.all?(corners([0, 0, 0.07]), &inside?(&1, pocket_bounds(fit)))
      %{lock: lock, turn: 0, source: source} = fit
      {:ok, %{lock: ^lock, halfs: [0.03, 0.04], source: ^source}} = adjust(fit, :here, 0.03)
      {:ok, %{lock: ^lock, halfs: [0.04, 0.055], source: ^source}} = adjust(fit, :across, 0.055)
      {:error, :outside} = adjust(fit, :across, 0.07)
      ^prepared = %{fit | phase: :ready, lock: nil, halfs: nil}
    end
  end

  defp assert_pair(prepared, inlet, outlet) do
    {:ok, first, last} = pair(prepared, inlet, outlet, prepared.source)
    pocket = prepared.pocket
    pivot = point(pocket, [0, 0, 0])
    start = point(pocket, [0, first.ordinate, first.depth - first.sign * 0.02])
    finish = point(pocket, [0, last.ordinate, last.depth + last.sign * 0.02])

    for chart <- ["A", "B"] do
      sign = &CardRelationings.point(&1, chart)
      %{inside: true, parameter: entry_t} = cut(first, start, pivot, sign)
      %{inside: true, parameter: exit_t} = cut(last, pivot, finish, sign)
      true = abs(entry_t - 0.25) < @tolerance and abs(exit_t - 0.75) < @tolerance
      %{inside: true, parameter: entry_back} = cut(first, pivot, start, sign)
      %{inside: true, parameter: exit_back} = cut(last, finish, pivot, sign)
      true = abs(entry_t + entry_back - 1) < @tolerance
      true = abs(exit_t + exit_back - 1) < @tolerance
      wrong = point(pocket, [0.08, first.ordinate, first.depth])
      wrong_start = point(pocket, [0.08, first.ordinate, first.depth - first.sign * 0.02])
      %{inside: false} = cut(first, wrong_start, wrong, sign)
    end
  end

  defp pair(%{source: binding, squares: squares}, inlet, outlet, binding)
       when {inlet, outlet} in [{:g_in, :f_out}, {:f_in, :g_out}] do
    first = Map.fetch!(squares, inlet)
    last = Map.fetch!(squares, outlet)
    true = first.sign * (last.depth - first.depth) > 0
    {:ok, first, last}
  end

  defp pair(%{source: binding}, _, _, binding), do: {:error, :unpaired}
  defp pair(_, _, _, _), do: {:error, :source}

  defp elect(%{source: binding, phase: :ready} = prepared, binding, position) do
    if inside?(position, bounds(prepared)),
      do: {:ok, %{prepared | phase: :preview, lock: position, halfs: [0.04, 0.04]}},
      else: {:error, :outside}
  end

  defp elect(_, _, _), do: {:error, :source}

  defp adjust(%{lock: [_, _, depth]} = fit, side, amount) do
    {index, direction} = if side == :here, do: {0, -1}, else: {1, 1}

    if amount > 0 and abs(depth + direction * amount) < @section_depth,
      do: {:ok, %{fit | halfs: List.replace_at(fit.halfs, index, amount)}},
      else: {:error, :outside}
  end

  defp signed_checks(prepared, chart) do
    p = prepared.pocket
    pivot = CardRelationings.point(p.center, chart)

    squares =
      for {id, square} <- prepared.squares, into: %{} do
        signed = Enum.map(square.corners, &CardRelationings.point(&1, chart))
        %{u: u, v: v, normal: n} = ProjectioningManifold.finite_basis(signed)
        native = Enum.map(signed, &CardRelationings.native_point(&1, chart))
        true = Enum.all?(Enum.zip_with(native, square.corners, &distance/2), &(&1 < @tolerance))

        {id,
         %{
           pane: square.pane,
           corners: signed,
           basis: [u, v, n],
           permitted_normal: scale(n, square.sign),
           datum: pivot,
           signed_height: square.ordinate
         }}
      end

    %{chart: chart, center: pivot, pocket_half: pocket_bounds(prepared), squares: squares}
  end

  defp cut(square, from, toward, sign) do
    origin = sign.(from)

    ProjectioningManifold.finite_incidence(
      Enum.map(square.corners, sign),
      origin,
      sub(sign.(toward), origin)
    )
  end

  defp point(%{center: center, basis: basis}, local),
    do: Enum.zip_with(basis, local, &scale/2) |> Enum.reduce(center, &add/2)

  defp local(%{center: center, basis: basis}, point),
    do: Enum.map(basis, &dot(&1, sub(point, center)))

  defp bounds(fit), do: [fit.half_u, fit.half_v, @section_depth]
  defp pocket_bounds(fit), do: [fit.half_u, fit.half_v, @prepared_pocket_depth]

  defp inside?(point, half),
    do: Enum.zip_with(point, half, fn a, b -> abs(a) < b end) |> Enum.all?()

  defp corners(origin) do
    for x <- [-0.02, 0.02], y <- [-0.015, 0.015], z <- [-0.018, 0.018], do: add(origin, [x, y, z])
  end
end

CR264XXVIPocketing.run()
