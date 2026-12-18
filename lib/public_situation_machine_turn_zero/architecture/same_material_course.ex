defmodule PublicSituationMachineTurnZero.Architecture.SameMaterialCourse do
  @moduledoc "An on-demand, reversible reading of one retained occurrence. No acquisition or material election."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    AtRestGlass,
    AtRestRegarding,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    DirectedSleeve,
    HeadTailRegistration,
    HelicalNext,
    HeldPurchase,
    ResoundingReceiver,
    ResponsiveApproach,
    SameMaterialSource,
    TerminalBearinging,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.OneCubicalDoorway

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(cards, chart, token, address, helical \\ nil)

  def read(cards, chart, token, address, helical)
      when chart in ~w(A B) and is_binary(token) and is_integer(address) and address > 0 do
    with {%{binding: binding, turn: turn, marks: marks, frame: native_frame}, held} <-
           HeldPurchase.resolve(cards, chart, token),
         %{"address" => ^address} = mark <- Enum.at(marks, address - 1),
         %{} = receiver <-
           AtRestRegarding.receiver(
             %{
               plane: turn["plane"],
               turn: binding.turn,
               material: binding.material,
               draft_revision: binding.term
             },
             chart
           ),
         %{} = frame <-
           if(chart == "A", do: native_frame, else: HeadTailRegistration.acquired(turn, chart)),
         %{} = terminal <- terminal(turn["reciprocalSuccession"], chart, helical, frame) do
      pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

      staged =
        if pose.locality,
          do:
            ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{
              "id" => pose.locality
            })

      occurrence = occurrence(mark, binding.reservation.extent)
      receipt = turn["reciprocalSuccession"]
      crossing = crossing(receipt, occurrence, chart)
      pointer = pointer(pose.pointer, receipt["pinning"], chart)

      %{
        chart: chart,
        binding: binding,
        occurrence: occurrence,
        terminal: terminal,
        frame: frame,
        receiver: receiver,
        seventh: turn["deformation"],
        acquisition: %{
          pin: CardRelationings.point(receipt["pinning"], chart),
          seventh: receipt["stringingCustody"]["humanDatum"]["seventh"]
        },
        crossing: crossing,
        pointer: pointer,
        held: if(held, do: HeldPurchase.describe(held)),
        comparison: held && held.comparison,
        directed: DirectedSleeve.read(turn, chart, terminal, pointer, crossing),
        alongside: AtRestGlass.traversaling_reservation(chart),
        staging: if(staged, do: Map.take(staged, [:locality, :phase, :lock])),
        presentation: presentation(cards, turn, chart, occurrence),
        pinning: nil,
        sleeve: nil
      }
    else
      _ -> nil
    end
  end

  def read(_, _, _, _, _), do: nil

  # Outer faces of this contiguous run in the actual acquired J06. A unit
  # reservation is not a proposed pitch or an election of the Pointer.
  def selected_faces(cards, turn, term, first, count) do
    last = first + count - 1

    with %{turn: ^turn, binding: %{term: ^term, reservation: %{extent: extent}}, marks: marks} <-
           SameMaterialSource.read(cards),
         %{"address" => ^first} = a <- Enum.at(marks, first - 1),
         %{"address" => ^last} = b <- Enum.at(marks, last - 1),
         start <- occurrence(a, extent),
         finish <- occurrence(b, extent),
         run <- %{start | faces: [hd(start.faces), List.last(finish.faces)]},
         %{faces: [near, far]} = section <- crossing(turn["reciprocalSuccession"], run, "A") do
      %{
        bounds: [first - 1, last],
        identities: [start.identity, finish.identity],
        near: Enum.map(near, & &1.native),
        far: Enum.map(far, & &1.native),
        inverse: section.inverse
      }
    else
      _ -> nil
    end
  end

  defp occurrence(%{"address" => i} = mark, count) do
    h = OneCubicalDoorway.unit_half_extent()
    # Local source coordinates only. No Road pitch follows from the unit extent.
    faces =
      for z <- [i - 1, i] do
        [[-h, -h, z], [h, -h, z], [h, h, z], [-h, h, z]]
      end

    %{
      address: i,
      mark: mark["mark"],
      identity: mark["identity"],
      extent: [i - 1, i],
      fraction: [(i - 1) / count, i / count],
      faces: faces
    }
  end

  defp terminal(%{"headTail" => head, "road" => road}, chart, helical, frame) do
    %{here: here} = reservations = AtRestFitment.reservations()

    with [tip, previous | _] <- Enum.reverse(road["path"]),
         true <- norm(sub(tip, previous)) >= here,
         %{"from" => ^previous, "point" => ^tip, "direction" => direction} = tail <- head["tail"],
         true <- direction == unit(sub(tip, previous)),
         [leading, trailing | _] <- frame.faces_and_toes,
         true <- head["carrier"]["nativeToes"] == List.last(frame.native.paths) do
      sign = &CardRelationings.point(&1, chart)
      start = add(tip, scale(direction, -here))

      station =
        Enum.min_by((helical || HelicalNext.reference()).stations, &norm(sub(&1.point, tip)))

      %{
        reservations: reservations,
        signed: tail["charts"][chart],
        road_comparison: Enum.map([start, tip], sign),
        nearest_sample: station.index,
        sample_distance: norm(sub(station.point, tip)),
        carrier: [leading, trailing],
        finite: head["receiving"]["finite"]
      }
    else
      _ -> nil
    end
  end

  # J06 supplies both frames and their order. Compare a unit source extent
  # in those frames without assigning the Road interval as its length.
  defp crossing(receipt, occurrence, chart) do
    with [a, b, _, d] <- receipt["faceA"],
         {:ok, from, toward} <- crossing_frames(receipt) do
      # CR-092. Depth is signed along the receipt normal. UV is the
      # projection on the finite Screen, not a sleeve or a contact.
      edges = [sub(b, a), sub(d, a)]

      samples =
        for face <- occurrence.faces do
          for local <- face do
            original = CardThreshold.resolve(local, from["point"], from["basis"])
            coords = CardThreshold.chart(original, from["point"], from["basis"])
            received = CardThreshold.resolve(coords, toward["point"], toward["basis"])
            signed = CardRelationings.point(received, chart)
            back = CardRelationings.native_point(signed, chart)
            recovered = CardThreshold.chart(back, toward["point"], toward["basis"])

            %{
              source: CardRelationings.point(original, chart),
              signed: signed,
              native: received,
              uv: Enum.map(edges, fn edge -> dot(sub(back, a), edge) / dot(edge, edge) end),
              depth: List.last(recovered),
              inverse_error: norm(sub(recovered, local))
            }
          end
        end

      %{
        id: "J06",
        address: toward["address"],
        faces: samples,
        screen:
          for face <- samples do
            margin = face |> Enum.flat_map(& &1.uv) |> Enum.map(&min(&1, 1 - &1)) |> Enum.min()

            %{
              margin: margin,
              depth: Enum.map(face, & &1.depth),
              on_screen: margin > 1.0e-9 and Enum.all?(face, &(abs(&1.depth) < 1.0e-9))
            }
          end,
        inverse: samples |> List.flatten() |> Enum.map(& &1.inverse_error) |> Enum.max()
      }
    else
      _ -> nil
    end
  end

  @doc "Read the issuing J06 frame already checked by the selected-face producer."
  def j06_reference(%{"index" => turn, "reciprocalSuccession" => receipt}) do
    with [_, _, _, _] = screen <- receipt["faceA"],
         {:ok, from, toward} <- crossing_frames(receipt) do
      %{
        turn: turn,
        source: "reciprocalSuccession.conJointing.weave · J05 toward / J06 from and toward",
        road: receipt["road"]["registration"],
        from: Map.take(from, ~w(point basis address)),
        toward: Map.take(toward, ~w(point basis address)),
        screen: screen
      }
    end
  end

  def j06_reference(_), do: nil

  defp crossing_frames(receipt) do
    road = receipt["road"]

    with [
           %{"id" => "J05", "toward" => common},
           %{"id" => "J06", "from" => from, "toward" => toward, "path" => path}
         ] <- receipt["conJointing"]["weave"],
         true <- common == from and path == road["path"],
         true <- toward["address"] == road["receivingAddress"],
         true <-
           {from["point"], from["basis"]} ==
             {road["fromFrame"]["center"], road["fromFrame"]["basis"]},
         true <-
           {toward["point"], toward["basis"]} ==
             {road["receivingFrame"]["center"], road["receivingFrame"]["basis"]},
         true <-
           Enum.all?([from, toward], fn %{"basis" => [u, v, w]} ->
             abs(dot(cross(u, v), w) - 1) < 1.0e-9 and
               Enum.all?([u, v, w], &(abs(norm(&1) - 1) < 1.0e-9)) and
               norm(sub(cross(u, v), w)) < 1.0e-9 and abs(dot(u, v)) < 1.0e-9
           end) do
      {:ok, from, toward}
    end
  end

  # ResponsiveApproach alone owns the elected Pointer. Never infer its tip
  # from the last Road sample, the Glass, or the computational pin.
  defp pointer(%{cob: cob, tip: tip, extent: extent}, pin, chart) do
    length = AtRestFitment.reservations().here
    delta = sub(tip, cob)

    if norm(delta) >= length and abs(norm(delta) - extent) < 1.0e-9 do
      segment = [sub(tip, scale(unit(delta), length)), tip]
      signed = Enum.map(segment, &CardRelationings.point(&1, chart))

      %{
        cob: CardRelationings.point(cob, chart),
        tip: List.last(signed),
        extent: extent,
        native: segment,
        segment: signed,
        pin_distance: norm(sub(tip, pin)),
        inverse:
          Enum.zip_with(segment, signed, fn a, b ->
            norm(sub(a, CardRelationings.native_point(b, chart)))
          end)
          |> Enum.max()
      }
    end
  end

  defp pointer(_, _, _), do: nil

  defp presentation(cards, turn, chart, occurrence) do
    receipt = turn["reciprocalSuccession"]

    with %{head: head} = transfer <- TerminalBearinging.read(cards),
         true <- head == Map.take(receipt, ~w(turn material revision bearing)),
         [prior, ^turn] <- Enum.take(TraversalingPurchase.course(cards)["turns"], -2),
         %{
           "source" => source,
           "pocket" => pocket,
           "address" => address,
           "eye" => %{"origin" => origin, "direction" => direction}
         } <- prior["reciprocalSuccession"]["opticalPurchase"],
         %{
           "source" => ^source,
           "pocket" => ^pocket,
           "address" => ^address,
           "A" => %{"eye" => ^origin, "direction" => ^direction, "tail" => tail}
         } = eye <- receipt["priorEyeToTail"],
         true <-
           eye["predecessor"] == prior["index"] and eye["successor"] == turn["index"] and
             eye["bearing"] == prior["bearing"],
         true <-
           tail == turn["plane"]["center"] and
             eye["B"]["tail"] == CardRelationings.point(tail, "B"),
         true <-
           eye["B"]["eye"] == CardRelationings.point(origin, "B") and
             eye["B"]["direction"] == ClaspedSections.vector(direction, "B"),
         %{gauge: %{} = gauge} = r <- ResoundingReceiver.read(transfer, turn, eye) do
      key = if chart == "A", do: :a, else: :b
      roll = gauge.material_presentation[key]
      f = transfer.charts[chart]

      %{
        head: head,
        tail: transfer.terminal,
        transfer: f,
        center: gauge[key],
        prior: eye[chart],
        five: r.five[key],
        seventh: r.seventh[key],
        control: r.five_comparison,
        historical: r.historical_fitment,
        hands: gauge.intermediate_contacts.hands,
        roll: roll,
        faces: compare(occurrence.faces, f, roll, chart)
      }
    else
      _ -> nil
    end
  end

  # Retain all three ordinates. Compare the two unit end faces in the
  # appointed frames, including the one Gauge roll. No section is welded.
  defp compare(faces, f, roll, chart) do
    rolled = [roll.rolled_u, roll.axis, roll.rolled_normal]

    for face <- faces do
      for local <- face do
        from = CardThreshold.resolve(local, f.terminal, f.terminal_basis)
        entered = CardThreshold.chart(from, f.terminal, f.terminal_basis)
        head = CardThreshold.resolve(entered, f.head, f.head_basis)

        over =
          CardThreshold.resolve(CardThreshold.chart(head, f.head, f.head_basis), f.head, rolled)

        back = CardThreshold.chart(over, f.head, rolled)
        restored = CardThreshold.resolve(back, f.terminal, f.terminal_basis)

        %{
          from: from,
          head: head,
          rolled: over,
          native: CardRelationings.native_point(over, chart),
          inverse_error: norm(sub(restored, from))
        }
      end
    end
  end
end
