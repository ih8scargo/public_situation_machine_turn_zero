defmodule PublicSituationMachineTurnZero.Architecture.AtRestClosure do
  @moduledoc "The finite Footing comparison bound to the held ON-ON occasion."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEncompassing,
    AtRestFootings,
    AtRestSuccessor,
    CardRelationings,
    CardThreshold,
    Computatorium,
    InauguralComingAboard,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @relations ~w(from through toward)
  @footings ~w(first second)
  @epsilon 1.0e-9

  def begin(cards, holding, election) do
    receipt = get_in(cards, ["inaugural_coming_aboard", "evidence"])

    pocket =
      Enum.find(
        InauguralComingAboard.pockets(receipt["door"]),
        &(&1["key"] == election.subject.pocket)
      )

    with %{} = pocket <- pocket do
      footings = AtRestFootings.read(cards)
      successor = AtRestSuccessor.read(cards, holding)
      fit = fit(successor, footings, pocket)

      {:ok,
       %{
         fit: fit,
         held: Map.take(election.subject, [:source, :revision, :pocket, :address, :turn]),
         from_here: election.instrument.from_here,
         six: election.instrument.six,
         origin_station: election.approach.bar_scan,
         side: election.side,
         native: footings.native,
         relations: [0 | Enum.map(footings.footings, & &1.station)],
         hold: "from",
         reclasp: false,
         selected: nil,
         half: 0,
         receiving_boundary:
           receiving_boundary(receipt["door"], pocket, successor, fit, election.instrument.light),
         approach: light_approach(fit, pocket, election.instrument),
         opening: successor.opening,
         ceiling: successor.ceiling,
         encompassing: AtRestEncompassing.read(cards, election),
         letter: 1
       }}
    else
      _ -> {:error, "The held ON-ON subject needs an elected Pocketing in the signed ROOMING."}
    end
  end

  def operate(%{reclasp: false} = state, %{"action" => "hold", "value" => relation})
      when relation in @relations,
      do: {:ok, %{state | hold: relation}}

  def operate(%{reclasp: false} = state, %{
        "action" => "shift",
        "relation" => relation,
        "delta" => delta
      })
      when relation in @relations and delta in [-1, 1] do
    index = Enum.find_index(@relations, &(&1 == relation))
    stations = List.update_at(state.relations, index, &(&1 + delta))

    cond do
      relation == state.hold ->
        {:error, "The held #{String.upcase(relation)} reference cannot move."}

      hd(stations) < 0 || List.last(stations) >= length(state.native) ||
          Enum.uniq(Enum.sort(stations)) != stations ->
        {:error, "The relative movement would leave the ordered native interval."}

      true ->
        {:ok, %{state | relations: stations, selected: nil, half: 0}}
    end
  end

  def operate(%{reclasp: false} = state, %{"action" => "reclasp"}),
    do: {:ok, %{state | reclasp: true}}

  def operate(state, %{"action" => "letter", "value" => address}) when is_integer(address) do
    if Enum.any?(state.encompassing.letters, &(&1["index"] == address)),
      do: {:ok, %{state | letter: address}},
      else: {:error, "Elect a native inscription-letter address from this held Road."}
  end

  def operate(state, %{"action" => "fit", "value" => which}) when which in @footings do
    if state.fit.carriers[which].centered_clear,
      do: {:ok, %{state | selected: which, half: 0}},
      else: {:error, "This centered source section leaves the finite collar bore."}
  end

  def operate(state, %{"action" => "fit", "value" => "coincident"}) do
    %{segment_a: first, segment_b: second} = state.fit.interference
    {:error, "Coincident Footings occupy the shared section at #{first} and #{second}."}
  end

  def operate(state, %{"action" => "fit", "value" => "offset"}) do
    %{offset_margin: margin, thickness: offset} = state.fit

    {:error,
     "The first carrier shifted #{offset} along the receiving V axis interferes with both collars (margin #{Float.round(margin, 6)})."}
  end

  def operate(%{selected: selected, half: half} = state, %{"action" => "half"})
      when selected in @footings and half < 2,
      do: {:ok, %{state | half: half + 1}}

  def operate(_state, %{"action" => "entry"}),
    do:
      {:error,
       "Successor entry remains held at the outer-stock mount. The native Ceiling and same-Door entry, and separately issued RE-STEP are required."}

  def operate(%{reclasp: true}, %{"action" => action})
      when action in ["hold", "shift", "reclasp"],
      do:
        {:error,
         "RE-CLASPING is prepared. Return to the held ON-ON source before re-referencing."}

  def operate(_, _),
    do: {:error, "Elect one centered Footing and stay within the two HALF approach."}

  def read(state) do
    state
    |> Map.drop([:native, :approach])
    |> Map.put(:relations, Enum.map(state.relations, &Enum.at(state.native, &1)))
    |> Map.put(:light, Enum.at(state.approach, state.half))
    |> Map.update!(:receiving_boundary, fn boundary ->
      Map.put(boundary, :carrier, get_in(state.fit, [:carriers, state.selected, :address]))
    end)
  end

  defp receiving_boundary(door, pocket, successor, fit, light) do
    survey = ResponsiveApproach.rooming(door)
    [_, %{opening: mouth}, _] = fit.interfaces
    [floor_a, ceiling_a] = fit.normals.a
    [floor_b, ceiling_b] = fit.normals.b
    reciprocal = Enum.map(mouth, &CardRelationings.point(&1, "B"))
    returned = Enum.map(reciprocal, &CardRelationings.native_point(&1, "B"))

    %{
      door: Map.take(survey, ~w(id floorSource thresholdSource)),
      pocket: pocket["key"],
      shared: %{
        ceiling:
          successor.ceiling
          |> Map.take([:a, :b, :qualification])
          |> Map.put(:receiving_normal, %{a: ceiling_a, b: ceiling_b}),
        flooring:
          successor.opening
          |> Map.take([:a, :b, :mounted_entry])
          |> Map.put(:receiving_normal, %{a: floor_a, b: floor_b}),
        separation: norm(sub(successor.ceiling.a, successor.opening.a)),
        trial_mouth: %{
          a: mouth,
          b: reciprocal,
          returned: returned,
          residual: mouth |> Enum.zip_with(returned, &norm(sub(&1, &2))) |> Enum.max()
        }
      },
      support: %{stock: fit.nearest_stock, installed: fit.mounted, receipt: fit.receipt},
      light: %{
        source: light.source,
        origin: light.origin,
        direction: light.direction,
        incidence: ProjectioningManifold.incidence(mouth, light.origin, light.direction)
      }
    }
  end

  defp fit(successor, footings, pocket) do
    %{floor: floor, ceiling: boundary} = successor.frame
    up = unit(sub(boundary, floor))
    [pocket_xt | _] = pocket["basis"]
    xt = unit(sub(pocket_xt, scale(up, dot(pocket_xt, up))))
    basis = [up, xt, cross(up, xt)]
    place = &CardThreshold.resolve(&1, boundary, basis)
    [u, v] = pocket["halfSpans"]
    [first | _] = footings.footings
    stock = first.trial.thickness

    carriers =
      footings.footings
      |> Enum.zip(@footings)
      |> Map.new(fn {foot, key} ->
        vertices =
          Enum.map(foot.trial.entry_sections, fn section ->
            Enum.map(section.corners, &sub(&1, foot.trial.entrance))
          end)

        flat = Enum.concat(vertices)
        margins = for {span, axis} <- [{u, 1}, {v, 2}], do: span - max_abs(flat, axis, 0)

        {key,
         %{
           address: foot.id,
           source: foot.trial.id <> ":segment-0",
           interval: Enum.map(foot.trial.entry_sections, & &1.address),
           section: Enum.map(vertices, &Enum.map(&1, place)),
           margins: margins,
           centered_clear: Enum.all?(margins, &(&1 > @epsilon))
         }}
      end)

    first_vertices =
      Enum.flat_map(first.trial.entry_sections, fn section ->
        Enum.map(section.corners, &sub(&1, first.trial.entrance))
      end)

    interfaces =
      for w <- [-stock, 0, stock] do
        %{
          opening: frame_edges(w, u, v, place),
          outside: frame_edges(w, u + stock, v + stock, place)
        }
      end

    %{
      authority: "cd17d508f7e84965afe9a6ce66a3fb50ead3b183 · Footing inlet trial",
      a: boundary,
      b: CardRelationings.point(boundary, "B"),
      floor: floor,
      basis: basis,
      inside: [2 * u, 2 * v],
      outside: [2 * (u + stock), 2 * (v + stock)],
      thickness: stock,
      contact_area: 4 * ((u + stock) * (v + stock) - u * v),
      normals: %{a: [up, scale(up, -1)], b: [vector(up, "B"), vector(scale(up, -1), "B")]},
      axial_intervals: [[-stock, 0], [0, stock]],
      interfaces: interfaces,
      nearest_stock: nearest_stock(interfaces),
      carriers: carriers,
      offset_margin: v - max_abs(first_vertices, 2, stock),
      interference: footings.interference,
      mounted: nil,
      receipt: nil
    }
  end

  defp frame_edges(w, u, v, place),
    do: Enum.map([[w, -u, -v], [w, u, -v], [w, u, v], [w, -u, v]], place)

  defp nearest_stock(interfaces) do
    axes = interfaces |> Enum.flat_map(& &1.outside) |> Enum.zip_with(&Enum.min_max/1)

    Computatorium.native_world()["stock"]
    |> Enum.map(fn {id, %{"bounds" => [low, high]}} ->
      distances =
        Enum.zip_with([axes, low, high], fn [{a, b}, lo, hi] -> max(0, max(lo - b, a - hi)) end)

      %{id: id, bound_separation: norm(distances)}
    end)
    |> Enum.min_by(& &1.bound_separation)
  end

  defp max_abs(points, axis, offset),
    do: points |> Enum.map(&abs(Enum.at(&1, axis) + offset)) |> Enum.max()

  defp vector(delta, chart),
    do: sub(CardRelationings.point(delta, chart), CardRelationings.point([0, 0, 0], chart))

  defp light_approach(fit, pocket, instrument) do
    [up, xt | _] = fit.basis
    reliable = ProjectioningManifold.reliable()
    span = norm(sub(fit.a, fit.floor))

    for extent <- [1, 0.5, 0] do
      point = add(fit.a, scale(up, -extent))
      direction = unit(sub(point, instrument.light.origin))
      projected_up = dot(direction, up)

      crossing =
        ProjectioningManifold.incidence(
          instrument.crossing.corners,
          instrument.light.origin,
          direction
        )

      four =
        ProjectioningManifold.incidence(
          reliable["here"]["corners"],
          instrument.light.origin,
          direction
        )

      %{
        a: point,
        b: CardRelationings.point(point, "B"),
        local_height: dot(sub(point, fit.floor), up) / span,
        light_origin: instrument.light.origin,
        yaw: degrees(:math.atan2(dot(direction, xt), dot(direction, pocket["signedRay"]))),
        pitch: degrees(:math.atan2(projected_up, norm(sub(direction, scale(up, projected_up))))),
        crossing: crossing,
        four: four,
        qualified: false
      }
    end
  end

  defp degrees(radians), do: radians * 180 / :math.pi()
end
