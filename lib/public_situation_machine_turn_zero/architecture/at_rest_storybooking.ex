defmodule PublicSituationMachineTurnZero.Architecture.AtRestStorybooking do
  @moduledoc "Read the locked File, retained SEVENTH and elected private derivative through the same receiver."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRegarding,
    CardRelationings,
    CardThreshold,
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
