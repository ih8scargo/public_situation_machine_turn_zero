defmodule PublicSituationMachineTurnZero.Architecture.AtRestStorybooking do
  @moduledoc "Read the locked File, retained SEVENTH and elected private derivative through the same receiver."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRegarding,
    CardRelationings,
    CardThreshold,
    CollarRegistration,
    Computatorium,
    FirstXtLineage,
    HeldPurchase,
    ReciprocalOptics,
    ResponsiveApproach,
    FurnishingSurface,
    SameMaterialSource,
    TraversalingPurchase,
    VisitingTupleShip
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  # The same ordered reservation is recoverable before and after acquisition.
  # Do not put a LOCK, a profile, or the author's private authoring frame in a Cartridge.
  def local(cards, "A", %{token: token, prepared: p}, _) when is_binary(token) do
    ledger = FurnishingSurface.read(cards)["authoredMarks"]

    with %{digest: order, extent: count} <- SameMaterialSource.reserve(ledger),
         true <-
           ledger["revision"] == p.draft_revision and ledger["source"] == p.documented_source,
         true <-
           ledger["region"]["pocket"] == p.pocket and ledger["region"]["turn"] == p.preceding,
         %{} = optics <- VisitingTupleShip.regard(cards, "A", p.plane, nil),
         %{} = receiver <- AtRestRegarding.receiver(p, "A") do
      %{
        phase: "prepared",
        chart: "A",
        term: p.draft_revision,
        order: order,
        count: count,
        turn: p.preceding,
        pocket: p.pocket,
        address: p.address,
        road: p.reservation["registration"],
        receiver: receiver,
        optics: optics
      }
    else
      _ -> nil
    end
  end

  def local(cards, chart, _, source) do
    with {:ok, course} <- retained(source) do
      read(cards, chart, course, "acquired")
    else
      _ -> nil
    end
  end

  defp retained(%{binding: b, turn: t}) do
    with %{} <- phase(t), {:ok, seventh} <- replay(t) do
      {:ok,
       %{
         "term" => b.term,
         "order" => b.reservation.digest,
         "count" => b.reservation.extent,
         "turn" => b.turn,
         "pocket" => b.pocket,
         "address" => b.address,
         "road" => b.road["registration"],
         "plane" => Map.take(t["plane"], ~w(center basis corners)),
         "seventh" => seventh,
         "standing" =>
           seal({b.material, b.predecessor, b.file, t["reciprocalSuccession"]["pinning"]})
       }}
    end
  end

  defp retained(_), do: :unavailable

  # A retained tunnel inherits its SEVENTH. The new election remains
  # prospective there. A fresh aperture must actually carry its election.
  def phase(%{"deformation" => %{"fraction" => carried}} = turn) do
    office = get_in(turn, ["succession", "office"])
    prepared = get_in(turn, ["reciprocalSuccession", "interpolation", "fraction"])
    fractions = Enum.map(CardThreshold.source()["material"], & &1["fraction"])

    if carried in fractions and (is_nil(prepared) or prepared in fractions) and
         (office == "retained-tunnel" or is_nil(prepared) or prepared == carried) and
         (get_in(turn, ["regarding", "interpolation"]) || 0) == carried do
      %{office: office, prepared: prepared, carried: carried}
    end
  end

  def phase(_), do: nil

  # A receipt attests to a particular signed phase, not merely to four coplanar points.
  def replay(%{
        "plane" => %{"center" => center, "basis" => basis},
        "regarding" => election,
        "deformation" => %{"source" => source, "carried" => carried, "fraction" => fraction}
      }) do
    with true <- Enum.any?(CardThreshold.source()["material"], &(&1["fraction"] == fraction)),
         true <- (election["interpolation"] || 0) == fraction,
         {^fraction, %{"corners" => ^source}, local, axes, partition, ^carried} <-
           TraversalingPurchase.seventh_transfer(center, basis, election),
         inverse <-
           Enum.zip_with(local, carried, fn original, point ->
             [x, y, z] = CardThreshold.chart(point, center, axes)

             offset = FurnishingSurface.coupled_depth(y, partition["interpolation"])
             norm(sub([x, y, z - offset], original))
           end)
           |> Enum.max(),
         true <- inverse < 1.0e-9 do
      {:ok,
       %{"source" => source, "carried" => carried, "fraction" => fraction, "inverse" => inverse}}
    else
      _ -> :unavailable
    end
  end

  def replay(_), do: :unavailable

  defp read(cards, chart, c, phase) do
    plane = c["plane"]
    seventh = c["seventh"]

    with %{} = receiver <-
           AtRestRegarding.receiver(
             %{plane: plane, turn: c["turn"], draft_revision: c["term"]},
             chart
           ),
         %{} = optics <- VisitingTupleShip.regard(cards, chart, plane, seventh["carried"]) do
      %{
        phase: phase,
        chart: chart,
        term: c["term"],
        turn: c["turn"],
        road: c["road"],
        standing: c["standing"],
        order: c["order"],
        count: c["count"],
        pocket: c["pocket"],
        address: c["address"],
        receiver: receiver,
        optics: optics,
        seventh: seventh,
        signed: Enum.map(seventh["carried"], &CardRelationings.point(&1, chart))
      }
    else
      _ -> nil
    end
  end

  # Read one signed occurrence. The current pointer can be absent or move
  # after confirmation. Neither it nor an equal point appoints material.
  def cob(cards, chart) when chart in ~w(A B) do
    with %{turn: t} = source <- SameMaterialSource.read(cards),
         %{} = local <- local(cards, chart, nil, source),
         %{} = ref <-
           CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], t, chart) do
      acquired_cob(cards, source, local, ref)
    else
      _ -> nil
    end
  end

  defp acquired_cob(cards, %{binding: b, turn: t}, local, ref) do
    chart = local.chart
    sign = &CardRelationings.point(&1, chart)
    r = t["reciprocalSuccession"]
    road = r["road"]
    [from, second] = ref["ytTowardYt"]
    [pin, toward] = ref["xtTowardYt"]
    [two, three] = ref["crossing"]["twoTowardThree"]
    # The Collar is registered at the opening TURN. Do not replace its
    # origin with the new terminal of a retained Tunnel.
    with true <- ref["openedAt"] == get_in(t, ~w(succession tunnel openedAt)),
         true <- from == ref["pinning"]["terminal"],
         true <- norm(sub(sub(second, from), sub(toward, pin))) < 1.0e-9,
         true <- ref["crossing"]["threeTowardTwo"] == [three, two],
         true <- local.order == b.reservation.digest and local.turn == b.turn,
         %{"point" => head} <- r["headTail"]["head"]["projected"],
         %{"point" => tail} <- r["headTail"]["tail"],
         true <- tail == r["stringingCustody"]["chaining"]["terminal"] do
      measures = Computatorium.ordinary_road_measures(road)
      [%{signed: cross}, %{signed: four} | _] = AtRestRegarding.standings(chart)
      pose = following(cards, chart)
      # Express the distinct references in the actual purchased frame,
      # retaining signed offsets. No inferred rigid mounting or fold angle.
      center = sign.(t["plane"]["center"])
      axes = local.receiver.axes
      basis = [axes.xt, axes.yt, axes.receipt_normal]
      points = [pose.fifth, second] ++ if(pose.tip, do: [pose.tip], else: [])
      offsets = Enum.map(points, &CardThreshold.chart(&1, center, basis))

      inverse =
        Enum.zip_with(points, offsets, fn p, v ->
          norm(sub(p, CardThreshold.resolve(v, center, basis)))
        end)
        |> Enum.max()

      if inverse < 1.0e-9 do
        %{
          turn: b.turn,
          preceding: b.predecessor,
          opening: ref["openedAt"],
          phase: phase(t),
          pin: sign.(r["pinning"]),
          head: sign.(head),
          tail: sign.(tail),
          interval: road["interval"],
          stringing: r["stringingCustody"]["stringing"]["extent"],
          two: two,
          three: three,
          crossing: cross,
          four: four,
          following: pose,
          seventh: local.signed,
          reference: local.receiver.corners,
          first_xt_lineage: FirstXtLineage.read(cards, t, local.receiver, chart),
          second_xt: local.receiver.second_xt,
          xt_to_xt: ref["xtToXt"],
          xt_toward_yt: [pin, toward],
          yt_toward_yt: [from, second],
          rise: Enum.map(measures.cob.rise, sign),
          division: Enum.map(measures.re_step.points, sign),
          plane: %{
            center: center,
            fifth: hd(offsets),
            second_yt: Enum.at(offsets, 1),
            tip: Enum.at(offsets, 2)
          },
          inverse: Enum.max([inverse, local.seventh["inverse"], local.receiver.inverse]),
          mounting: nil,
          release: nil
        }
      end
    else
      _ -> nil
    end
  end

  # Both the LOCK and ON-ON use the active human controls. Read the actual
  # room's pivot. A handle rotation is not a rotation of the loaded Road.
  def following(cards, chart) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    table = ReciprocalOptics.local(cards, pose)
    sign = &CardRelationings.point(&1, chart)
    pointer = HeldPurchase.pointer(pose, chart)
    geometry = FurnishingSurface.geometry(FurnishingSurface.read(cards)["pivot"])
    m = Computatorium.measures()

    %{
      chart: chart,
      tip: pointer && sign.(ResponsiveApproach.cob_base(pose, true)),
      fifth: sign.(geometry.fifth),
      table: Enum.map(table.path, sign),
      pivot: sign.(table.pivot),
      degrees: table.degrees,
      extents: [m.footing_here, m.footing_there],
      debit: nil
    }
  end

  def acquired_draft(cards, lane, frame) do
    with %{turn: t, binding: b} = source <- SameMaterialSource.read(cards),
         %{
           "savedRooming" => %{"frame" => from, "pending" => pending} = admission,
           "authoredOrigin" => %{"kind" => "groundward-file"} = origin,
           "authoredMarks" => ledger
         } <- t["reciprocalSuccession"],
         %{"two" => draft, "lastAcquisition" => acquired, "consumed" => consumed} <-
           get_in(lane, ["roomingFashion", from]),
         true <-
           acquired == Map.put(admission, "turn", b.turn) and
             consumed[pending] == Map.take(t, ~w(index aperture address)),
         true <-
           frame["antecedent"] == %{
             "material" => b.material,
             "turn" => b.turn,
             "revision" => b.term
           },
         true <-
           frame["holding"] == t["ship"] and t["ship"] == admission["holding"] and
             origin["holding"] == t["ship"],
         true <-
           admission["predecessor"] == origin["predecessor"] and
             origin["predecessor"]["turn"] == b.predecessor,
         true <-
           admission["address"] == b.address and admission["receiver"] == b.pocket and
             admission["authoredRevision"] == b.term,
         true <-
           draft["address"] == b.address and draft["source"] == b.pocket and
             draft["draftRegion"] == ledger["region"],
         true <- draft["authored"] == Map.put(ledger["source"], "kind", "groundward-file"),
         true <-
           draft["authored"]["descriptor"] == origin["descriptor"] and
             draft["authored"]["path"] == origin["folderPath"],
         true <- origin["authoredRevision"] == b.term and origin["material"] == b.material,
         true <- draft["digest"] == b.term and FurnishingSurface.digest(draft["text"]) == b.term,
         {:ok, course} <- retained(source) do
      {:ok, Map.merge(draft, %{"course" => course, "id" => seal({draft["id"], course})})}
    else
      _ -> {:error, :resource}
    end
  end

  def addressed?(%{"course" => course}, frame),
    do:
      frame["two"]["source"] == course["pocket"] and frame["two"]["address"] == course["address"]

  def addressed?(_, _), do: true

  def visit(
        cards,
        frame,
        %{
          "course" => c,
          "text" => text,
          "digest" => term,
          "from" => author,
          "toward" => recipient
        } = receipt
      ) do
    with true <- author != recipient and recipient == frame["identity"],
         true <- addressed?(receipt, frame),
         true <-
           term == c["term"] and term == FurnishingSurface.digest(text) and
             c["count"] == String.length(text),
         %{} = reading <- read(cards, "B", c, "visiting") do
      Map.merge(reading, %{from: author, toward: recipient, id: receipt["id"], text: text})
    else
      _ -> nil
    end
  end

  def visit(_, _, _), do: nil

  defp seal(data), do: FurnishingSurface.digest(:erlang.term_to_binary(data, [:deterministic]))
end
