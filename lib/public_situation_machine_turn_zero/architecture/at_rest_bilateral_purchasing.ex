defmodule PublicSituationMachineTurnZero.Architecture.AtRestBilateralPurchasing do
  @moduledoc "Carry the existing bilateral trial and directed reference offices in one prepared Purchasing occurrence."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNettingSweep,
    AtRestOutreading,
    AtRestStationRegistration,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    HelicalNext,
    NinthPerch,
    ProjectioningManifold,
    RibbonSection
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  @doc "Regard the two original Voice and Cage sides through the accepted prepared Surfacing."
  def centered(center, targets, scope, chart) when chart in ~w(A B) do
    paths = CardThreshold.source()["paths"]
    [[mouth | _]] = paths["c-voice"]
    [cage] = paths["c-cage"]
    [slate] = paths["c-slate"]
    aperture = Enum.take(cage, 4)
    point = &CardRelationings.point(&1, chart)
    cage_origin = scale(Enum.reduce(aperture, &add/2), 0.25)

    sides = [
      side(:within_voice, "c-voice/0/0", mouth, "c-slate/0", Enum.take(slate, 4), chart),
      side(:across_cage, "c-cage/0/center", cage_origin, "c-cage/0", aperture, chart)
    ]

    %{eye: eye, aimed_light: light} = NinthPerch.read().optics

    originals = %{
      regarding: ray(eye, "NinthPerch.read/0 · original I FOR Regarding", point),
      projectioning: ray(light, "NinthPerch.read/0 · original independent Projectioning", point)
    }

    %{
      center: center,
      sides:
        Enum.map(sides, fn side ->
          Map.merge(side, %{
            arms: Enum.map(targets, &arm(side, &1, scope, chart)),
            original_through_alongs:
              Map.new(originals, fn {office, ray} ->
                {office,
                 Map.merge(ray, %{
                   forward: bounded_cut(side.face.corners, ray.from, ray.toward),
                   reciprocal: bounded_cut(side.face.corners, ray.toward, ray.from)
                 })}
              end)
          })
        end),
      source: "twentieth-c-relationings.json#/paths · CR-220 Voice/Slate and Cage",
      side_separation: norm(sub(point.(mouth), point.(cage_origin))),
      mounting: nil,
      actual_tunneling: nil
    }
  end

  defp side(id, point_source, point, face_source, corners, chart) do
    boundary = Enum.map(corners, &CardRelationings.point(&1, chart))
    %{u: u, v: v, normal: n} = ProjectioningManifold.finite_basis(boundary)
    center = scale(Enum.reduce(boundary, &add/2), 0.25)

    %{
      id: id,
      point_source: "twentieth-c-relationings.json#/paths/" <> point_source,
      from: CardRelationings.point(point, chart),
      face: %{
        source: "twentieth-c-relationings.json#/paths/" <> face_source,
        center: center,
        corners: boundary,
        basis: [u, v, n]
      }
    }
  end

  @doc "Bound a prepared Door ray by its own signed FOUR, with no Wall admission."
  def door_limit([a, b, _, d], center, held, [u, v, 0]) do
    axes = [u, v]
    extent = norm(sub(held, center))

    limits =
      [norm(sub(b, a)) / 2, norm(sub(d, a)) / 2]
      |> Enum.zip(axes)
      |> Enum.flat_map(fn {half, ordinate} ->
        if abs(ordinate) > @epsilon, do: [half / abs(ordinate)], else: []
      end)

    with true <- extent > @epsilon and limits != [],
         scale_limit when scale_limit >= 1 <- Enum.min(limits) do
      maximum = extent * scale_limit
      remaining = maximum - extent

      %{
        scope: :prepared_door_one,
        maximum: maximum,
        appointed: extent,
        available: remaining,
        appointed_share: extent / maximum,
        available_share: remaining / maximum,
        boundary: add(center, scale(sub(held, center), scale_limit)),
        authorized_wall_maximum: nil
      }
    end
  end

  def door_limit(_, _, _, _), do: nil

  defp arm(side, %{id: id, point: point}, scope, chart) do
    scope = Map.merge(scope, %{side: side.id, target: id, side_face: side.face.source})

    %{
      target: id,
      forward: bounded_cut(side.face.corners, side.from, point),
      reciprocal: bounded_cut(side.face.corners, point, side.from),
      return: point,
      out_reading:
        AtRestStationRegistration.out_read(scope, chart, :side_regard, [point], [side.from])
    }
  end

  @doc "Classify a directed face intersection on the finite prepared segment."
  def bounded_cut(corners, from, toward) do
    case ProjectioningManifold.finite_incidence(corners, from, sub(toward, from)) do
      nil ->
        status =
          if ProjectioningManifold.finite_basis(corners),
            do: :parallel_or_coplanar,
            else: :invalid_face

        %{status: status, qualification: :prepared, actual: nil}

      %{parameter: t, inside: inside} = hit ->
        status =
          cond do
            t < -@epsilon -> :behind_origin
            not inside -> :outside_face
            t > 1 + @epsilon -> :outside_segment
            t <= @epsilon -> :at_origin
            t >= 1 - @epsilon -> :at_target
            true -> :finite_prepared_cut
          end

        Map.merge(hit, %{status: status, qualification: :prepared, actual: nil})
    end
  end

  def read(prepared, target, chart) do
    point = &CardRelationings.point(&1, chart)
    from_native = RibbonSection.head(target, nil)
    outreading = AtRestOutreading.read(HelicalNext.reference())
    %{eye: eye, aimed_light: light} = NinthPerch.read().optics
    u = outreading.u13
    references = outreading.charts[chart]

    %{
      un_vanishing: bilateral(from_native, prepared.body, chart, point),
      rays: %{
        regarding: ray(eye, "NinthPerch.read/0 · seated Eye", point),
        projectioning: ray(light, "NinthPerch.read/0 · independent aimed Light", point)
      },
      bar: %{
        source: "AtRestOutreading.read/1 · SeventhReference inscription ancestry",
        endpoints: Enum.map(Computatorium.reference().bar, point),
        inscriptions: outreading.braining_stemming.inscriptions,
        center_crossing: %{addresses: [13, 14], fraction: 13 / 26},
        projectioning_reserve: %{letter: "U", lexical_address: 17, signed_measure: nil}
      },
      u13: %{
        source: u.authority,
        id: u.id,
        center: u.charts[chart].center,
        zeroeth: u.charts[chart].zeroeth,
        tines: u.charts[chart].tines,
        maximum_projectioning_height: u.maximum_projectioning_height,
        workshop_return: u.charts[chart].historical_return,
        actual_return: u.actual_return
      },
      oag: %{
        source: outreading.appointment,
        axes: references.oag,
        origin: point.(eye.from),
        pretend_boundary: outreading.lettering.pretend,
        pretend_returns: references.pretend_returns,
        bodily_reference: outreading.lettering.bodily_reference,
        accepted_harbor: nil,
        terminal_e25: nil
      },
      groundward: groundward(prepared)
    }
  end

  defp bilateral(head, body, chart, point) do
    trial = head["proposedVoiceTransform"]
    voice = signed_frame(trial["source"], chart)
    cage = signed_frame(trial["receiver"], chart)
    bodily = head["bodilyOrigin"]
    from = Enum.map([bodily["mouth"], bodily["neck"], bodily["rearCup"]], point)
    across = Enum.map(trial["incoming"], point)
    returned = Enum.map(across, &reframe(&1, cage, voice))
    projected = Enum.map(from, &reframe(&1, voice, cage))

    %{
      source: "RibbonSection.head/2 · existing reversible Voice/Cage trial",
      seat: body.seat,
      hip_three: body.hip_three,
      within: %{frame: voice, points: from, toward: projected, source: head["voiceSource"]},
      across: %{frame: cage, points: across, toward: returned, source: head["cageSource"]},
      outward_residual: residual(projected, across),
      reciprocal_residual: residual(returned, from),
      slate: point.(bodily["slate"]),
      opening: Enum.map(Enum.take(head["opening"], 4), point),
      signed_opening_depths: trial["signedDepths"],
      bodily_origin: bodily["exactOrigin"],
      mounted_transfer: nil
    }
  end

  defp signed_frame(%{"origin" => origin, "basis" => basis}, chart) do
    %{
      origin: CardRelationings.point(origin, chart),
      basis: Enum.map(basis, &ClaspedSections.vector(&1, chart))
    }
  end

  defp reframe(point, from, toward) do
    point
    |> CardThreshold.chart(from.origin, from.basis)
    |> CardThreshold.resolve(toward.origin, toward.basis)
  end

  defp residual(left, right) do
    left |> Enum.zip_with(right, &norm(sub(&1, &2))) |> Enum.max()
  end

  defp ray(%{from: from, toward: toward}, source, point) do
    from = point.(from)
    toward = point.(toward)
    %{source: source, from: from, toward: toward, direction: sub(toward, from)}
  end

  defp groundward(%{elevations: %{resolved: resolved}, root: root}) do
    from = resolved.toward
    toward = resolved.from
    reverse = sub(toward, from)
    [_, _, up] = root.basis
    cut = ProjectioningManifold.incidence(root.corners, from, reverse)

    %{
      source: "Prepared carried SEVENTH CENTER and own registered Groundward finite face",
      from: from,
      toward: toward,
      direction: reverse,
      inverse_endpoints: [toward, from],
      inverse_direction: sub(from, toward),
      signed_height: dot(reverse, up),
      finite_endpoint:
        cut && AtRestNettingSweep.finite?(cut) && abs(cut.parameter - 1) <= @epsilon,
      cut: cut,
      actual_purchasing_point: nil
    }
  end

  defp groundward(_), do: nil
end
