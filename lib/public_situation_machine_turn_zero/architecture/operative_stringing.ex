defmodule PublicSituationMachineTurnZero.Architecture.OperativeStringing do
  @moduledoc "The Stringing and Chaining custody of the elected signed ordinary Road."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClosingFraming,
    Computatorium,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.OpeningSliceProjection

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @joint_source "CR-037 · 165f2877aa0771c3a9e296a051338bfd151bd373 · ordered Workshop Stringing joint"

  @doc "Read the same ordered association before and after the guarded computational TURN."
  def read(proposal, road, head_tail, authored_source) do
    receiving = head_tail["receiving"]
    finite = receiving["finite"]
    head = head_tail["head"]
    tail = head_tail["tail"]
    result = head_tail["result"]
    contact = match?(%{"standing" => "finite comparative contact"}, finite)
    [zero | _] = Computatorium.native_world()["fixed"]["zero_one"]
    a_frame = receiving["frame"]
    sign = &CardRelationings.point(&1, "B")
    signed_origin = sign.([0, 0, 0])

    b_frame = %{
      "center" => sign.(a_frame["center"]),
      "basis" => Enum.map(a_frame["basis"], &sub(sign.(&1), signed_origin))
    }

    %{
      "origin" => "A",
      "reciprocal" => "B",
      "term" => proposal["draftDigest"],
      "pocket" => proposal["pocket"],
      "authoredSource" => authored_source,
      "preceding" => head_tail["predecessor"],
      "turn" => head_tail["nextTurn"],
      "result" => result,
      "machineDatum" => %{
        "office" => "TENTH · ONE ZERO · READY-ING-MENTING",
        "zeroA" => zero,
        "zeroB" => CardRelationings.point(zero, "B"),
        "sixthSource" => "ClosingFraming.offices/0",
        "sixth" =>
          Enum.map(ClosingFraming.offices(), fn office ->
            %{
              "key" => office.key,
              "source" => office.source,
              "A" => office.a,
              "B" => office.b
            }
          end)
      },
      "humanDatum" => %{
        "office" => "Constitutioning Human Machine Piece · one elected Line",
        "head" => Map.take(head, ~w(source originating projected authoredPredecessor)),
        "tail" => Map.take(tail, ~w(point charts direction)),
        "seventhSource" => "AnchoredProjectioning.lettering_chart/2",
        "seventh" => get_in(road, ["projection", "seven"])
      },
      "receiver" =>
        receiving
        |> Map.take(~w(pocket address frame signedTailPurchase))
        |> Map.put("finite", finite)
        |> Map.put("frameB", b_frame),
      "sourceLetter" => head_tail["carrier"]["identity"],
      "stringing" => %{
        "appointment" => proposal["pocket"],
        "extent" => 1.5,
        "occasion" => "newly appointed Pocketing",
        "scope" => "Human apparatus · taking on, reserving and holding extent",
        "physicalIssue" => nil,
        "physicalGather" => nil
      },
      "chaining" => %{
        "source" => "Globular reservations FOR Projectioning",
        "road" => Map.take(road, ~w(identity registration interval developed receivingAddress)),
        "terminal" => tail["point"],
        "disposition" => disposition(contact, result),
        "physicalSecuring" => nil
      },
      "release" => "Exact Return relinquishes prospective Regarding in its signed occurrence",
      "physicalRefusal" =>
        "Installed issue, release and gathering require signed stock and support",
      "v15" => %{
        "contract" => OpeningSliceProjection.contract(),
        "source" => "opening-slice-projection-v15-witness.json#/resolved_material/0",
        "originalLetter" => "doorway:letter-R",
        "workshopReservation" => "ROOM/wedge-1",
        "ordinaryCorrespondence" => nil,
        "disposition" => "same-occurrence native correspondence unqualified"
      }
    }
  end

  defp disposition(false, _result), do: "finite receiver refused"
  defp disposition(true, nil), do: "prospective reservation"
  defp disposition(true, _result), do: "retained computational reservation"

  @doc "Read budget quantities without changing the filed custody or treating a reservation as payout."
  def budget(%{"stringing" => stringing, "chaining" => chaining} = custody, road, phase)
      when phase in [:prepared, :held, :filed] and is_map(road) do
    %{
      phase: phase,
      term: custody["term"],
      pocket: custody["pocket"],
      receiver: get_in(custody, ["receiver", "address"]),
      head: get_in(custody, ["humanDatum", "head"]),
      tail: get_in(custody, ["humanDatum", "tail"]),
      receipt: if(phase == :filed, do: custody["result"]),
      holds: %{
        stringing:
          "Opening stock, payout and remaining supply need an authorized measured issue and gather on the supported route.",
        chaining:
          "The Road reserves geometry. Actual allocation and securing need a separate signed material receipt.",
        wall_pin:
          "The historical Seventeenth Wall pin retains TERM, Line, Head, Tail, last toe and Road. This elected receiver lacks its signed continuation.",
        ordinary_correspondence: custody["v15"]["disposition"]
      },
      stringing: %{
        appointment: Map.take(stringing, ~w(appointment extent occasion scope)),
        road: Map.take(road, ~w(registration interval developed chord)),
        opening_supply: nil,
        issued: stringing["physicalIssue"],
        paid_out: nil,
        released: nil,
        secured: nil,
        gathered: stringing["physicalGather"],
        returned: nil,
        remaining_supply: nil
      },
      chaining: %{
        source: chaining["source"],
        available_allocation: nil,
        reservation: Map.take(chaining, ~w(road disposition)),
        used: nil,
        returned: nil,
        secured: chaining["physicalSecuring"],
        remaining_allowance: nil
      }
    }
  end

  def budget(_, _, _), do: nil

  @doc "Bill's ordered comparison on the filed Table bore and reliable seam."
  def joint(chart) do
    [ring, _, [start, finish]] = Computatorium.stringing_sections()["table-bore"]
    sign = &CardRelationings.point(&1, chart)
    sides = length(ring) - 1
    [x, _, z] = start
    center = [x, Enum.at(finish, 1), z]
    radius = norm(sub(hd(ring), center))
    [_, reliable_end] = ProjectioningManifold.reliable()["seam"]

    # The recovered lower guide and upper bend retain the CR-037 trial placements.
    lower_guide = [x, 2.80, z]
    lower_stop = [x, 3.0, z]
    upper_pickup = [6, 4.10, -1]
    upper_gap = sub(sign.(upper_pickup), sign.(reliable_end))

    %{
      source: @joint_source,
      bore: Enum.map([start, finish], sign),
      centered_margin: radius * :math.cos(:math.pi() / sides) - norm([0.06, 0, 0.01]),
      lower: %{
        guide: sign.(lower_guide),
        stop: sign.(lower_stop),
        occupation: Enum.at(lower_stop, 1) - Enum.at(lower_guide, 1),
        receiver: "pp-computer · closed lower THREE"
      },
      upper: %{
        pickup: sign.(upper_pickup),
        receiver: sign.(reliable_end),
        residual: upper_gap,
        office: "reliable S-E-A-M"
      },
      installed_continuation: nil
    }
  end
end
