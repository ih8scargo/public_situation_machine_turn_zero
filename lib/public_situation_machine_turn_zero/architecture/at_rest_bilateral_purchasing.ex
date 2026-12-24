defmodule PublicSituationMachineTurnZero.Architecture.AtRestBilateralPurchasing do
  @moduledoc "Carry the existing bilateral trial and directed reference offices in one prepared Purchasing occurrence."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNettingSweep,
    AtRestOutreading,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    HelicalNext,
    NinthPerch,
    ProjectioningManifold,
    RibbonSection
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  @epsilon 1.0e-9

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
