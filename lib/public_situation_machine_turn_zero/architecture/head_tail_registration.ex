defmodule PublicSituationMachineTurnZero.Architecture.HeadTailRegistration do
  @moduledoc "Native prospective Head, directed Road Tail and the finite receiving comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CageCensus,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    ConstitutionalAlignment,
    EmbodiedRegarding,
    ProjectioningManifold,
    RibbonSection
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "843f480925670427f964d678850570d2274b9bf2"
  @epsilon 1.0e-9

  def read(proposal, road, preceding) do
    register(proposal, road, preceding, RibbonSection.section(road))
  end

  @doc "Return the same prospective carrier used to register this particular Road."
  def read_with_section(proposal, road, preceding) do
    section = RibbonSection.section(road)
    {register(proposal, road, preceding, section), section}
  end

  @doc "Read the prospective string offices in the current ordered Road and signed chart."
  def interim_strings(registration, chart) do
    head = registration["head"]
    terminal = registration["roadTerminal"] || registration
    tail = terminal["tail"]
    sign = &CardRelationings.point(&1, chart)

    %{
      term: head["draftRevision"],
      road: registration["road"]["registration"],
      chart: chart,
      interim_head: %{
        phase: "prospective Head reference",
        source: head["source"],
        point: sign.(head["projected"]["point"]),
        toward: sign.(head["projected"]["toward"])
      },
      interim_interim_tail: %{
        phase: "prospective ordered Road terminal",
        point: sign.(tail["point"]),
        from: if(tail["from"], do: sign.(tail["from"])),
        finite_comparison:
          terminal["finite"]["standing"] || registration["receiving"]["finite"]["standing"],
        confirmation: nil
      }
    }
  end

  defp register(proposal, road, preceding, section) do
    receiver = proposal["plane"]
    head = RibbonSection.head(receiver["center"], nil)
    native = section["native"]
    directed = tail(road["path"], receiver)
    {tail, purchase, entry} = retained_tail(proposal, preceding, directed)
    receipt = preceding && preceding["reciprocalSuccession"]

    read = %{
      "authority" => @authority,
      "circle" => circle(),
      "road" =>
        Map.take(road, ~w(identity registration developed chord fraction receivingAddress)),
      "head" => %{
        "source" => head["cageSource"],
        "originating" => head["civicSource"],
        "projected" => head["needle"],
        "frame" => head["frame"],
        "draftRevision" => proposal["draftDigest"],
        "authoredPredecessor" => get_in(receipt, ["ribbonSection", "authoredHead"])
      },
      "carrier" => %{
        "identity" => RibbonSection.identity(road),
        "nativeToes" => [native["leadingToe"], native["trailingToe"]],
        "chartInverseResidual" =>
          inverse_residual([
            native["leadingToe"],
            native["trailingToe"],
            tail["from"],
            tail["point"]
          ]),
        "projectedToes" => [
          section["projection"]["leadingToe"],
          section["projection"]["trailingToe"]
        ],
        "widthRegistrations" => [0.12, 0.36],
        "thickness" => nil
      },
      "tail" => tail,
      "receiving" => %{
        "pocket" => proposal["pocket"],
        "address" => proposal["address"],
        "frame" => Map.take(receiver, ~w(center basis)),
        "signedTailPurchase" => purchase,
        "finite" => entry,
        "precedingPlanePurchase" =>
          if(preceding, do: ConstitutionalAlignment.purchase(preceding, receiver))
      },
      "seam" => seam_comparison(head),
      "predecessor" => if(receipt, do: Map.take(receipt, ~w(turn material revision))),
      "nextTurn" => proposal["from"] + 1,
      "acquisition" => "prospective",
      "inverse" =>
        "A/B/A retains the native section; planar Projectioning requires the original normal coordinate."
    }

    case directed do
      {^tail, ^purchase, ^entry} ->
        read

      {road_tail, road_purchase, road_entry} ->
        Map.put(read, "roadTerminal", %{
          "tail" => road_tail,
          "signedTailPurchase" => road_purchase,
          "finite" => road_entry
        })
    end
  end

  defp retained_tail(
         %{"apertureOffice" => "retained", "plane" => plane},
         %{
           "plane" => plane,
           "reciprocalSuccession" => %{
             "headTail" => %{
               "tail" => %{"point" => point} = previous,
               "receiving" => %{"signedTailPurchase" => purchase, "finite" => finite}
             }
           }
         },
         {%{"point" => point}, _, _}
       ),
       do: {previous, purchase, native_contact(finite)}

  defp retained_tail(_, _, directed), do: directed

  # Cabinet JSON stores incidence keys as strings. The ordinary read API emits
  # the same native incidence keys for both a prepared and a retained receiver.
  defp native_contact(
         %{
           "contact" => %{
             "parameter" => p,
             "point" => point,
             "uv" => uv,
             "signed" => signed,
             "inside" => inside
           }
         } = finite
       ) do
    %{finite | "contact" => %{parameter: p, point: point, uv: uv, signed: signed, inside: inside}}
  end

  defp native_contact(finite), do: finite

  @doc "Resolve the acquired leading Cage and Pocketing plane only from their bound TURN."
  def acquired(
        %{
          "index" => index,
          "seat" => seat,
          "sacral" => sacral,
          "basis" => basis,
          "plane" => %{
            "corners" => [_, _, _, _] = corners,
            "center" => center,
            "basis" => [_, _, normal]
          },
          "reciprocalSuccession" =>
            %{
              "road" => road,
              "ribbonSection" => binding,
              "turn" => index,
              "material" => material,
              "revision" => revision
            } = receipt
        },
        chart
      )
      when is_map(road) and is_map(binding) and chart in ["A", "B"] do
    identity = RibbonSection.identity(road)

    with true <- Map.take(binding, Map.keys(identity)) == identity,
         true <-
           Map.take(binding, ~w(turn revision material)) ==
             Map.take(receipt, ~w(turn revision material)),
         true <- is_binary(material) and is_binary(revision),
         %{"native" => native} <- RibbonSection.section(road) do
      point = &CardRelationings.point(&1, chart)
      paths = native["faces"] ++ [[native["leadingToe"], native["trailingToe"]]]

      error =
        for path <- [corners, [seat, sacral] | paths], p <- path do
          norm(sub(CardRelationings.native_point(point.(p), chart), p))
        end

      %{
        turn: index,
        term: revision,
        material: material,
        chart: chart,
        registration: identity,
        predecessor: receipt["predecessor"]["turn"],
        seat: point.(seat),
        sacral: point.(sacral),
        basis: Enum.map(basis, &vector(&1, chart)),
        plane: Enum.map(corners, point),
        center: point.(center),
        normal: vector(normal, chart),
        faces_and_toes: Enum.map(paths, &Enum.map(&1, point)),
        native: %{
          corners: corners,
          center: center,
          normal: normal,
          paths: paths,
          body: [seat, sacral]
        },
        inverse_error: Enum.max(error),
        mounted_thickness: nil
      }
    else
      _ -> nil
    end
  end

  def acquired(_, _), do: nil

  def selected_cell(nil), do: nil

  def selected_cell(cell) do
    %{
      "address" => cell["id"],
      "faces" =>
        Enum.map(cell["faces"], fn face ->
          face
          |> Map.take(~w(id interface origin basis originB basisB opposite neighbor))
          |> Map.put("returnError", interface_return(face))
        end),
      "latticeToCarrier" => nil,
      "refusal" =>
        "Exact directed lattice face and curved carrier correspondence is unregistered."
    }
  end

  # The directed neighbour closes a lattice interface only. Neither
  # face appoints a station on the curved Letter carrier.
  defp interface_return(%{"neighbor" => id} = face) when is_binary(id) do
    with %{"faces" => faces} <- CageCensus.resolve(id),
         %{} = opposite <- Enum.find(faces, &(&1["id"] == face["opposite"])),
         true <-
           opposite["opposite"] == face["id"] and opposite["interface"] == face["interface"],
         true <-
           opposite["origin"] == face["origin"] and
             MapSet.new(face["corners"]) == MapSet.new(opposite["corners"]),
         true <- List.last(opposite["basis"]) == scale(List.last(face["basis"]), -1) do
      Enum.map(face["corners"], fn point ->
        local = CardThreshold.chart(point, face["origin"], face["basis"])
        through = Enum.map(face["forward"], &dot(&1, local))
        recovered = CardThreshold.resolve(through, opposite["origin"], opposite["basis"])
        norm(sub(recovered, point))
      end)
      |> Enum.max()
    else
      _ -> nil
    end
  end

  defp interface_return(_), do: nil

  defp circle do
    [left, right] = Computatorium.reference().seam
    midpoint = scale(add(left, right), 0.5)
    monitor = CivicInstrument.source()["registration"]["monitor"]
    root = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["sacral"]
    normal = monitor["normal"]
    horizontal = unit(sub(right, left))
    up = Computatorium.axes().up

    %{
      "root" => root,
      "center" => add(root, scale(normal, dot(sub(midpoint, root), normal))),
      "basis" => [horizontal, up, cross(horizontal, up)],
      "radius" => norm(sub(right, left)) / 2,
      "source" => "civic-registration.json · seated sacral, Transverse Bar and Monitor normal"
    }
  end

  @doc "Compares two directed rays in each signed chart about the supplied native axis."
  def signed_purchase(direction, received, axis) do
    from = sub(direction, scale(axis, dot(direction, axis)))
    toward = sub(received, scale(axis, dot(received, axis)))

    if norm(from) > @epsilon and norm(toward) > @epsilon do
      Map.new(["A", "B"], fn face ->
        {face,
         Bearingings.signed_angle(
           vector(unit(from), face),
           vector(unit(toward), face),
           vector(axis, face)
         )}
      end)
    end
  end

  defp tail(path, receiver) do
    ordered = Enum.dedup(path)
    [point | previous] = Enum.reverse(ordered)
    before = Enum.find(previous, &(norm(sub(point, &1)) > @epsilon))

    if before do
      direction = unit(sub(point, before))
      axis = ProjectioningManifold.bearing_axis()
      [received | _] = receiver["basis"]

      {%{
         "from" => before,
         "point" => point,
         "direction" => direction,
         "precedingBendDegrees" => bend(ordered, direction),
         "charts" => signed_charts(before, point, direction, axis)
       }, signed_purchase(direction, received, axis),
       finite(receiver["corners"], before, sub(point, before))}
    else
      refusal = "The ordered Road has no distinct terminal segment to direct a Tail purchase."

      {%{"point" => point, "from" => nil, "direction" => nil, "refusal" => refusal}, nil,
       %{"standing" => "refused finite contact", "contact" => nil, "refusal" => refusal}}
    end
  end

  defp signed_charts(before, tail, direction, axis) do
    Map.new(["A", "B"], fn face ->
      {face,
       %{
         "from" => CardRelationings.point(before, face),
         "point" => CardRelationings.point(tail, face),
         "direction" => vector(direction, face),
         "axis" => vector(axis, face)
       }}
    end)
  end

  defp vector(value, face) do
    sub(CardRelationings.point(value, face), CardRelationings.point([0, 0, 0], face))
  end

  defp inverse_residual(points) do
    points
    |> Enum.reject(&is_nil/1)
    |> Enum.map(fn point ->
      returned = point |> CardRelationings.point("B") |> CardRelationings.native_point("B")
      norm(sub(point, returned))
    end)
    |> Enum.max()
  end

  @doc "The last three distinct ordered Road points and their directed terminal bend."
  def ordered_terminal_bend(path) do
    with [a, b, c] = ordered <- path |> Enum.dedup() |> Enum.take(-3),
         incoming <- sub(b, a),
         outgoing <- sub(c, b),
         true <- norm(incoming) > @epsilon and norm(outgoing) > @epsilon do
      before = unit(incoming)
      toward = unit(outgoing)
      degrees = bend(ordered, toward)

      %{
        ordered: ordered,
        incoming: [a, b],
        outgoing: [b, c],
        incoming_direction: before,
        outgoing_direction: toward,
        degrees: degrees,
        reciprocal: [c, b, a]
      }
    else
      _ -> nil
    end
  end

  defp bend(path, direction) do
    case Enum.take(path, -3) do
      [a, b, _] ->
        previous = unit(sub(b, a))
        :math.atan2(norm(cross(previous, direction)), dot(previous, direction)) * 180 / :math.pi()

      _ ->
        nil
    end
  end

  defp seam_comparison(head) do
    [from, toward] =
      CardThreshold.source()["paths"]["c-seam-quarter"] |> hd() |> Enum.take(2) |> Enum.reverse()

    direction = sub(toward, from)
    [crossing | _] = CivicInstrument.source()["cross"]["paths"]

    %{
      "crossing" => finite(Enum.take(crossing, 4), from, direction),
      "cage" => finite(Enum.take(head["opening"], 4), from, direction),
      "sixthLeg" => nil,
      "seventhLeg" => nil,
      "commonPoint" => nil,
      "refusal" =>
        "The directed mounted SIXTH and SEVENTH legs and their shared Cage point are unregistered."
    }
  end

  defp finite(corners, from, direction) do
    case ProjectioningManifold.incidence(corners, from, direction) do
      %{parameter: t, inside: inside} = incidence
      when inside and t >= -@epsilon and t <= 1 + @epsilon ->
        %{"standing" => "finite comparative contact", "contact" => incidence}

      incidence ->
        %{"standing" => "refused finite contact", "contact" => incidence}
    end
  end
end
