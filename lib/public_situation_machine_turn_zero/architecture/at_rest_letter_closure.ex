defmodule PublicSituationMachineTurnZero.Architecture.AtRestLetterClosure do
  @moduledoc "Read the held Bar, Bunting and acquired Cord in the same authorized NINTH Regard."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardIncidence,
    BarLettering,
    Bearingings,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ContinuityProduction,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningManifold,
    SeventhReference
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @bar_id "bar-e14"
  @tolerance 1.0e-9

  def entry, do: %{"id" => @bar_id, "word" => "Bar MACHINE · E14"}

  def read(cards, context, clip, room, mode, params) do
    chart = clip.chart
    origin = CardMotor.originating_bar(cards, chart, nil)
    fraction = Map.get(params, "wedge", 0)

    with true <- is_number(fraction) and fraction >= -1 and fraction <= 1,
         true <- Map.get(params, "line_term", origin.term) == origin.term,
         {:ok, %{frame: %{chart: ^chart} = frame}} <- BarLettering.read(cards, origin, "", room) do
      letters = InscriptionResolution.letters()
      sign = &CardRelationings.point(&1, chart)
      reserve = lexical_register()
      law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, letters)

      {installed, native_refusals} =
        case ProjectioningLaw.require_integrated(law) do
          :ok -> {:qualified, []}
          {:error, reasons} -> {:held, reasons}
        end

      line = ContinuityProduction.source_line(cards, context, chart)

      {e, trial} = terminal_trial(letters, origin, frame, mode, sign)
      five = origin.five
      displacement = scale(unit(five.offset), 0.01)

      %{
        e: e,
        trial: trial,
        term: origin.term,
        turn: origin.turn,
        lexical:
          Map.put(reserve, :bunting, Enum.map(letters, &Map.take(&1, ~w(id index letter word)))),
        law:
          Map.merge(law.extent_correspondence, %{
            installed: installed,
            refusals: native_refusals,
            requirements: ProjectioningLaw.requirement_status(law, chart),
            bar_stock: stock_comparison(origin, frame)
          }),
        u13: %{
          source: law.u13.authority,
          identity: law.u13.id,
          line: Enum.map(law.u13.zeroeth.line, sign),
          bearing: ClaspedSections.vector(law.u13.zeroeth.direction, chart)
        },
        u17: %{identity: "FOUR lexical U17", bearing: nil, mount: nil},
        cord: cord(line, chart),
        angle: purchasing_angle(clip, fraction),
        cob_out: %{
          source: five.source,
          from: five.point,
          offset: displacement,
          toward: add(five.point, displacement),
          extent: norm(displacement)
        }
      }
    end
  end

  defp stock_comparison(origin, frame) do
    # CardMotor owns the native-to-chart point transform for the working Bar.
    [from, toward] = endpoints = origin.bar.working.endpoints

    %{
      source: frame.source,
      chart: frame.chart,
      station: frame.origin,
      endpoints: endpoints,
      reciprocal: Enum.reverse(endpoints),
      extent: norm(sub(toward, from)),
      unit: "EX-TENT",
      ordered_section_bounds: nil,
      ordered_cage_correspondence: nil
    }
  end

  defp lexical_register do
    [for_text, four_text] = SeventhReference.inscription_references()
    for_letters = graphemes(for_text)
    four_letters = graphemes(four_text)

    {[{"U", 17}], complement} =
      four_letters |> Enum.with_index(1) |> Enum.split_with(fn {_letter, n} -> n == 17 end)

    ordered =
      for {{letter, index}, {same, extended}} <-
            Enum.zip(Enum.with_index(for_letters, 1), complement) do
        %{letter: letter, for_address: index, four_address: extended, exact: same == letter}
      end

    %{
      sources: [SeventhReference.inscription_ancestry(), for_text, four_text],
      ordered: ordered,
      four:
        Enum.with_index(four_letters, 1)
        |> Enum.map(fn {letter, index} -> %{letter: letter, address: index} end),
      exact_complement: Enum.map(complement, &elem(&1, 0)) == for_letters,
      reserve: %{
        letter: "U",
        lexical_address: 17,
        office: "ONE reserved FOR Projectioning · lexical candidate",
        signed_metric_interval: nil,
        material_debit: nil
      }
    }
  end

  defp graphemes(inscription),
    do: inscription["text"] |> String.replace(" ", "") |> String.graphemes()

  defp terminal_trial(letters, origin, frame, mode, sign) do
    # ONE is the current E appointment. These inset strokes are a PRETEND
    # comparison in the retained working-Bar frame, without a native attachment.
    local = AtRestGroundwardIncidence.e_outline(0.5)
    world = fn [x, y] -> CardThreshold.resolve([x, y, 0], frame.origin, frame.basis) end
    paths = Enum.map(local, fn row -> Enum.map(row, world) end)
    [[post_x, _] | _] = hd(local)
    post_center = world.([post_x, 0])

    terminals =
      for letter <- Enum.drop(letters, 18) do
        sample = List.last(letter["samples"])
        point = sign.(sample["point"])

        %{
          bar_address: letter["index"] - 11,
          cage: letter["id"],
          letter: letter["letter"],
          point: point,
          registered_bar: segment_separation(point, origin.bar.endpoints)
        }
      end

    terminal = List.last(terminals)
    [previous, sample] = List.last(letters)["samples"] |> Enum.take(-2)
    [edge_from, edge_toward] = sample["edges"]
    native_normal = unit(cross(sample["tangent"], sub(edge_toward, edge_from)))
    delta = sub(terminal.point, post_center)

    cage_path =
      Enum.map(letters, fn letter ->
        %{id: letter["id"], points: Enum.map(letter["samples"], &sign.(&1["point"]))}
      end)

    e = %{
      source: frame.source,
      id: @bar_id,
      word: "MACHINE",
      frame_origin: frame.origin,
      paths: paths,
      face_on: local,
      mode: mode,
      receipt: nil,
      head_of_string: nil,
      station_binding: nil
    }

    native = &CardRelationings.native_point(&1, frame.chart)

    {e,
     %{
       source: "BarLettering.read/4 · owner-local station 0, PRETEND E14",
       frame: frame,
       post_center: post_center,
       e25: terminal.point,
       e25_source:
         "civic-registration.json#/registration/inscription/letters/24/samples · final E25",
       e25_preceding: sign.(previous["point"]),
       e25_incoming: ClaspedSections.vector(sample["tangent"], frame.chart),
       e25_sampled_incoming: unit(sub(terminal.point, sign.(previous["point"]))),
       e25_normal: ClaspedSections.vector(native_normal, frame.chart),
       delta: delta,
       reciprocal_delta: scale(delta, -1),
       separation: norm(delta),
       inverse:
         Enum.max(Enum.map([post_center, terminal.point], &norm(sub(&1, sign.(native.(&1)))))),
       seven: terminals,
       cage_path: cage_path,
       binding: nil
     }}
  end

  defp segment_separation(point, [a, b]) do
    axis = sub(b, a)
    parameter = dot(sub(point, a), axis) / dot(axis, axis)
    closest = add(a, scale(axis, min(1, max(0, parameter))))
    %{parameter: parameter, closest: closest, distance: norm(sub(point, closest))}
  end

  defp cord(
         %{native: [_, _ | _] = path, course: %{interval: [start, finish], filed: filed}} = line,
         chart
       ) do
    arc = Bearingings.arc(path, chart)
    [from, toward] = [hd(arc["path"]), List.last(arc["path"])]

    straight =
      if arc["chord"] > @tolerance,
        do: add(from, scale(unit(sub(toward, from)), arc["developed"]))

    %{
      source: "ContinuityProduction.source_line/5 · current owner acquired Road",
      registration: line.registration,
      term: line.authored_revision,
      turn: line.turn,
      pocket: line.pocket,
      address: line.address,
      inverse: line.inverse_residual,
      path: arc["path"],
      developed: arc["developed"],
      chord: arc["chord"],
      straight: if(straight, do: [from, straight]),
      retained_prefix: finish - start,
      filed_after_prefix:
        if(abs(filed.developed - arc["developed"]) < @tolerance,
          do: max(0, filed.developed - finish)
        ),
      paid_out_balance: nil,
      mark:
        Map.take(line.mark_reservation || %{}, [
          :count,
          :next_address,
          :required_extent,
          :shortfall,
          :spatial_mark
        ])
    }
  end

  defp cord(_, _), do: nil

  defp purchasing_angle(%{grounded: ground, surface: face, clip: clip}, fraction) do
    tip = add(face.center, scale(clip.axis, fraction * clip.finite_limit))
    delta = sub(tip, ground.center)
    extent = norm(delta)
    [u, v, normal] = face.basis

    if extent > @tolerance do
      direction = scale(delta, 1 / extent)
      x = dot(direction, u)
      y = dot(direction, v)
      z = dot(direction, normal)
      planar = :math.sqrt(x * x + y * y)

      %{
        source: "grounded-HERE → accepted FIVE, along the current Pointer-derived clip axis",
        domain: [-1, 1],
        fraction: fraction,
        from: ground.center,
        toward: tip,
        direction: direction,
        return_direction: scale(direction, -1),
        extent: extent,
        azimuth: if(planar > @tolerance, do: degrees(:math.atan2(y, x))),
        elevation: degrees(:math.atan2(z, planar)),
        incidence: ProjectioningManifold.incidence(face.corners, ground.center, delta)
      }
    end
  end

  defp degrees(radians), do: radians * 180 / :math.pi()
end
