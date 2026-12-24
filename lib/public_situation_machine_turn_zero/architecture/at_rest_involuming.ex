defmodule PublicSituationMachineTurnZero.Architecture.AtRestInvoluming do
  @moduledoc "Owner-local registration of the prepared Purchasing frame and its read-only comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBilateralPurchasing,
    AtRestBodilySection,
    AtRestNettingSweep,
    AtRestPlaneRegister,
    AtRestPurchasingReferences,
    AtRestStagedAdvance,
    CardRelationings,
    Computatorium,
    ConjointZero,
    DirectedHarbor,
    FurnishingSurface,
    HeldPurchase,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  def read(cards, restep, ground, chart) when chart in ["A", "B"] do
    with %{
           owner_scope: owner_scope,
           turn: turn,
           files: %{prepared: %{status: "registered", file: file} = registered}
         } <-
           ground,
         %{token: token, elected_line: election, prepared: prepared} when is_binary(token) <-
           restep,
         %{
           owner_scope: ^owner_scope,
           preceding: ^turn,
           draft_revision: term,
           source: source,
           road: road,
           pocket: pocket,
           address: address,
           charts: charts
         } <- election,
         %{
           preceding: ^turn,
           draft_revision: ^term,
           documented_source: ^source,
           pocket: ^pocket,
           address: ^address,
           plane: %{"center" => origin, "basis" => basis, "corners" => input}
         } <-
           prepared,
         %{"path" => path, "descriptor" => descriptor} <- source,
         ^file <- DirectedHarbor.seal({:file_file, ground.folder, path, descriptor}),
         true <- input == charts["A"],
         %{
           "draftDigest" => ^term,
           "from" => ^turn,
           "pocket" => ^pocket,
           "address" => ^address,
           "control" => control
         } = proposal <- FurnishingSurface.ordinary_proposal(cards),
         %{"registration" => ^road} = plan <- FurnishingSurface.road_registration(proposal),
         {fraction, _, _, _, _, [_, _, _, _] = carried} <-
           TraversalingPurchase.seventh_transfer(origin, basis, control) do
      register(
        cards,
        restep,
        ground,
        chart,
        registered,
        election,
        input,
        carried,
        fraction,
        plan,
        origin
      )
    else
      _ -> nil
    end
  end

  defp register(
         cards,
         restep,
         ground,
         chart,
         file,
         election,
         input,
         carried,
         fraction,
         plan,
         origin
       ) do
    point = &CardRelationings.point(&1, chart)
    registered = AtRestPlaneRegister.local_groundward(ground, chart)
    root = registered.grounded_here
    native_center = center(carried)
    signed = Enum.map(carried, point)
    output = frame(signed)
    medium = TraversalingPurchase.medium()
    hips = medium["hips"]
    seat = point.(medium["seat"])
    road = Computatorium.ordinary_road_measures(plan).re_step

    halves =
      for line <- Computatorium.registration().inscriptions,
          line.id in ["half-here", "half-across"] do
        Map.update!(line, :points, &Enum.map(&1, point))
      end

    %{
      scope: Map.take(ground, [:owner_scope, :holding, :folder, :occurrence, :predecessor]),
      phase: "authored PRETEND",
      term: election.draft_revision,
      turn: election.preceding,
      pocket: election.pocket,
      address: election.address,
      file: file,
      root: root,
      body: %{
        source: "TraversalingPurchase.medium/0 · held Seat and Hip THREE",
        seat: seat,
        hip_three: Enum.map([hips["left"], medium["sacral"], hips["right"]], point),
        stanchion: Enum.map([medium["groundward"], medium["seat"]], point),
        seat_to_wrist: nil
      },
      prepared: %{
        input: frame(Enum.map(input, point)),
        seventh:
          Map.merge(output, %{
            source: "TraversalingPurchase.seventh_transfer/3",
            fraction: fraction
          }),
        ordered_four: signed,
        active_fifth: nil,
        inverse_residual:
          carried
          |> Enum.zip_with(signed, fn p, q ->
            norm(sub(p, CardRelationings.native_point(q, chart)))
          end)
          |> Enum.max()
      },
      retained: retained(cards, restep, ground, chart),
      halves: halves,
      road: %{
        registration: election.road,
        developed: plan["developed"],
        chord: plan["chord"],
        interval: plan["interval"],
        comparison: Map.update!(road, :points, &Enum.map(&1, point)),
        outgoing_head:
          restep.prepared.head |> get_in(["projected", "toward"]) |> optional_point(point)
      },
      elevations: elevations(root, output),
      wrist: AtRestBodilySection.bilateral(native_center, carried, chart),
      purchasing_references: AtRestPurchasingReferences.local(cards, chart),
      next: %{
        opening: nil,
        sleeve: nil,
        supported_floor_ceiling: nil,
        first_missing:
          "Elect the same-owner FIVE and former Finger opening, then qualify the Machine Cylinder’s signed root, axis and finite receiving frame."
      }
    }
    |> then(
      &Map.put(&1, :bilateral_purchasing, AtRestBilateralPurchasing.read(&1, origin, chart))
    )
    |> then(&Map.put(&1, :staged_advance, AtRestStagedAdvance.local(cards, &1, chart)))
  end

  defp retained(
         cards,
         restep,
         %{turn: turn, term: term, files: %{acquired: %{status: "registered"} = file}},
         chart
       ) do
    with %{turn: ^turn, draft_revision: ^term} <- restep[:acquired],
         %{state: "acquired", seventh: [_, _, _, _] = carried} <-
           HeldPurchase.current(cards, chart, restep, true) do
      %{file: file, term: term, turn: turn, phase: "recorded", seventh: frame(carried)}
    else
      _ -> nil
    end
  end

  defp retained(_, _, _, _), do: nil

  defp elevations(ground, seventh) do
    [_, _, up] = ground.basis
    origin = ground.center
    delta = sub(seventh.center, origin)
    height = dot(delta, up)
    horizontal = sub(delta, scale(up, height))

    if norm(horizontal) > @epsilon do
      angle = ConjointZero.signed_resolution().prepared
      radians = angle * :math.pi() / 180
      heading = scale(horizontal, 1 / norm(horizontal))
      bearing = add(scale(heading, :math.cos(radians)), scale(up, :math.sin(radians)))
      pretend = add(origin, scale(bearing, norm(delta)))

      %{
        origin: origin,
        reference_up: up,
        pretend:
          ray(
            origin,
            pretend,
            up,
            seventh.corners,
            "Appointed NEAR 45° · selected horizontal heading"
          ),
        resolved:
          ray(
            origin,
            seventh.center,
            up,
            seventh.corners,
            "Prepared carried SEVENTH CENTER · resolved geometry"
          ),
        actual_purchase: nil
      }
    end
  end

  defp ray(from, to, up, face, source) do
    direction = sub(to, from)
    rise = dot(direction, up)
    cut = ProjectioningManifold.incidence(face, from, direction)

    %{
      source: source,
      from: from,
      toward: to,
      bearing: scale(direction, 1 / norm(direction)),
      reverse: scale(direction, -1),
      elevation: :math.atan2(rise, norm(sub(direction, scale(up, rise)))) * 180 / :math.pi(),
      cut: cut && Map.put(cut, :finite, AtRestNettingSweep.finite?(cut))
    }
  end

  defp frame([a, b, _, d] = corners) do
    u = sub(b, a)
    v = sub(d, a)
    across = scale(u, 1 / norm(u))
    along = scale(v, 1 / norm(v))

    %{
      center: center(corners),
      corners: corners,
      basis: [across, along, cross(across, along)],
      extents: [norm(u), norm(v)]
    }
  end

  defp center(points), do: scale(Enum.reduce(points, &add/2), 0.25)
  defp optional_point(nil, _), do: nil
  defp optional_point(point, signed), do: signed.(point)
end
