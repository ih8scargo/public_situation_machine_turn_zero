defmodule PublicSituationMachineTurnZero.Architecture.ReceivedHailing do
  @moduledoc """
  Receipt of one private Hailing at the receiver's own saved TWO.
  Geometry is reconstructed from the two current signed sources. No TURN,
  new material, inferred mounting, or copied String is produced.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    ReciprocalOptics,
    AtRestCobRecognition,
    AtRestRegarding,
    AtRestRestep,
    AtRestSeamAccounts,
    AtRestStorybooking,
    CommonPittoning,
    ConjointReferenceBar,
    CardRelationings,
    CardThreshold,
    CollarRegistration,
    ConstitutionalAlignment,
    DirectedHarbor,
    DirectedSleeve,
    FurnishingSurface,
    J06ReferenceIncidence,
    ProjectioningManifold,
    ResponsiveApproach,
    SameMaterialCourse,
    StorybookingCourse,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1, unit: 1, dot: 2, cross: 2]

  @epsilon 1.0e-9

  def offer(false, _, _, _, _), do: {:ok, nil}

  def offer(true, %{kind: "acquired", turn: turn} = source, pick, frame, cards) do
    with %{} = phase <- AtRestStorybooking.phase(turn),
         true <- phase == source.phase and turn["index"] == source.index,
         {:ok, _} <- AtRestStorybooking.replay(turn),
         %{} = section <-
           SameMaterialCourse.selected_faces(
             cards,
             turn,
             source.term,
             pick["start"],
             pick["count"]
           ),
         %{} = a <-
           side(
             frame,
             cards,
             source,
             turn["plane"],
             turn["deformation"]["carried"],
             source.phase,
             "A"
           ) do
      # Original receipts retain their existing grant IDs. New offers
      # seal the local presentation and the exact two-record reference.
      offered = Map.put(a, :section, section)

      case turn["reciprocalSuccession"]["tailLink"] do
        nil ->
          {:ok, Map.delete(offered, :projection)}

        link ->
          continuity = AcquiredTail.course(cards, turn, "A")

          {:ok,
           Map.merge(offered, %{occurrence: link, tail: continuity && continuity.current.tail})}
      end
    else
      _ -> :unavailable
    end
  end

  def offer(_, _, _, _, _), do: :unavailable

  def binding(nil), do: nil
  def binding(section), do: DirectedHarbor.seal(section)

  # A prepared B has its own authenticated authored frame. Use the native
  # projection and SEVENTH transfer without opening or sweeping that TURN.
  def prepare(a, source, frame, cards, grant, author \\ nil)

  def prepare(a, %{kind: "saved"} = source, frame, cards, grant, author) do
    with true <- __MODULE__.binding(a) == grant["section"] and grant["from"] == a.frame,
         true <- grant["toward"] == frame["identity"],
         %{side: b, proposal: plan} <- local_receiver(source, frame, cards, "B"),
         true <- a.frame != b.frame and a.pocket == b.pocket and a.address == b.address,
         %{} = purchase <- common(a.plane, b.plane) do
      # Neither side's private identity or unselected text is a presentation field.
      prepared_receiver = prepared_receiver(b, frame, plan, grant)
      b = if Map.has_key?(a, :projection), do: b, else: Map.delete(b, :projection)
      id = DirectedHarbor.seal({grant, a, b, purchase})

      %{
        id: id,
        particular: grant["binding"],
        issuing: a,
        receiving: b,
        purchase: purchase,
        prepared_receiver: prepared_receiver,
        j06_reference: j06_reference(a, author),
        prepared_cloth:
          CollarRegistration.prospective(plan, ConstitutionalAlignment.read(cards, "A"), "A")[
            "cupToCollar"
          ]
      }
    else
      _ -> nil
    end
  end

  def prepare(_, _, _, _, _, _), do: nil

  defp j06_reference(%{turn: turn, source: source, term: term}, %{
         id: source,
         index: turn,
         term: term,
         turn: filed
       }),
       do: SameMaterialCourse.j06_reference(filed)

  defp j06_reference(_, _), do: nil

  @doc "Recover the saved TWO receiver in the current owner's own local chart."
  def local_receiver(
        %{kind: "saved", index: index, term: term, file: file} = source,
        frame,
        cards,
        chart
      )
      when chart in ~w(A B) and is_integer(index) and index >= 0 and is_map(file) do
    with %{} = plan <- FurnishingSurface.ordinary_proposal(cards),
         %{"revision" => ^term, "region" => region} <- plan["authoringFrame"],
         true <- plan["from"] == index and plan["draftDigest"] == term,
         true <- plan["holdingCourse"] == frame["holding"],
         true <- region == plan["region"],
         true <- current_predecessor?(cards, frame, region, index),
         %{} = descriptor <- get_in(FurnishingSurface.read(cards), ~w(draftSource descriptor)),
         true <- file == Map.take(descriptor, Map.keys(file)),
         true <- plan["pocket"] == source.pocket and plan["address"] == frame["two"]["address"],
         %{"center" => center, "basis" => basis} = plane <- plan["plane"],
         {fraction, _, _, _, _, seventh} <-
           TraversalingPurchase.seventh_transfer(center, basis, plan["control"]),
         %{} = receiver <-
           side(
             frame,
             cards,
             source,
             plane,
             seventh,
             %{
               office: "prepared",
               prepared: fraction,
               carried: nil
             },
             chart
           ) do
      %{side: receiver, proposal: plan}
    else
      _ -> nil
    end
  end

  def local_receiver(_, _, _, _), do: nil

  defp current_predecessor?(cards, frame, region, 0) do
    is_nil(TheatreStanding.current_turn(cards)) and frame["antecedent"]["turn"] == 0 and
      region["turn"] == 0 and region["holding"] == frame["holding"] and
      is_nil(region["predecessor"])
  end

  defp current_predecessor?(cards, frame, region, index) do
    holding = frame["holding"]

    with %{"index" => ^index, "ship" => ^holding, "reciprocalSuccession" => receipt} <-
           TheatreStanding.current_turn(cards),
         %{
           "material" => material,
           "revision" => revision,
           "headTail" => %{
             "result" => %{"turn" => ^index, "material" => material, "revision" => revision}
           }
         } <-
           receipt do
      frame["antecedent"] == %{"turn" => index, "material" => material, "revision" => revision} and
        region["turn"] == index and region["holding"] == holding and
        region["predecessor"] == material
    else
      _ -> false
    end
  end

  defp signed_screen(b) do
    sign = &CardRelationings.point(&1, "B")
    direction = &sub(sign.(&1), sign.([0, 0, 0]))

    %{
      origin: sign.(b.plane["center"]),
      basis: Enum.map(b.plane["basis"], direction),
      corners: Enum.map(b.plane["corners"], sign)
    }
  end

  # The same grant, ordered faces, two sources and purchase are sealed in r.id.
  # Never promote an ancillary preview or the local Table pivot into a visit.
  defp screen_reference(r), do: DirectedHarbor.seal({:prepared_screen, r.id})

  defp prepared_readback(r, b) do
    [low, high] = r.issuing.section.bounds

    %{
      reference: screen_reference(r),
      receiver: signed_screen(b),
      address: b.address,
      pocket: b.pocket,
      extent: [low + 1, high],
      visiting_pivot: nil
    }
  end

  defp prepared_receiver(b, frame, plan, grant) do
    sign = &CardRelationings.point(&1, "B")
    direction = &sub(sign.(&1), sign.([0, 0, 0]))
    [_, _, normal] = b.plane["basis"]
    reliable = ProjectioningManifold.reliable()
    table = b.projection

    receiver = %{
      chart: "B",
      frame: b.frame,
      source: b.source,
      here: %{point: sign.(b.here), source: frame["one"]["source"]},
      bearing: %{
        degrees: plan["bearing"],
        normal: direction.(normal),
        source: plan["bearingSource"]
      },
      receiver: signed_screen(b),
      first_monitor: %{
        source: "ProjectioningManifold.reliable/0 · seam",
        seam: Enum.map(reliable["seam"], sign),
        eye: sign.(b.rays["eye"]["origin"]),
        light: sign.(b.rays["light"]["origin"])
      },
      second_table: %{
        source: frame["room"]["tableSource"],
        door: table.door,
        pivot: sign.(table.pivot),
        path: Enum.map(table.path, sign)
      },
      grant: DirectedHarbor.seal({grant["nonce"], grant["binding"], grant["toward"]})
    }

    receiver =
      case plan["opticalPurchase"] do
        %{"directedReceiving" => true} ->
          Map.put(receiver, :selected_wedging, %{
            turn: b.turn,
            term: b.term,
            pocket: b.pocket,
            address: b.address,
            bearing: receiver.bearing,
            disposition: "prepared for RE-SEATING"
          })

        _ ->
          receiver
      end

    Map.put(receiver, :revision, DirectedHarbor.seal(receiver))
  end

  defp side(frame, cards, source, plane, seventh, phase, chart) do
    with true <- norm(sub(plane["center"], frame["two"]["pointA"])) < @epsilon,
         %{inverse: residual} when residual < @epsilon <-
           AtRestRegarding.receiver(%{plane: plane}, chart),
         %{} <- StorybookingCourse.overlap(seventh, seventh) do
      pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
      stock = FurnishingSurface.geometry(FurnishingSurface.read(cards)["pivot"])

      %{
        frame: frame["identity"],
        source: source.id,
        term: source.term,
        turn: source.index,
        phase: phase,
        address: frame["two"]["address"],
        pocket: source.pocket,
        here: frame["one"]["pointA"],
        chart: chart,
        plane: Map.take(plane, ~w(center basis corners)),
        seventh: seventh,
        projection: ReciprocalOptics.local(cards, pose),
        squares: [stock.pivot_upper, stock.pivot_lower],
        rays: ReciprocalOptics.posed_rays(pose)
      }
    end
  end

  # Both finite Screens must stand on the very same signed address. When
  # their normals differ the common cut is a bounded line, not an area.
  def common(
        %{"center" => p, "basis" => [_, _, n], "corners" => first} = a,
        %{"center" => q, "basis" => [_, _, m], "corners" => second} = b
      ) do
    if norm(sub(p, q)) < @epsilon do
      axis = cross(n, m)

      if norm(axis) < @epsilon do
        if overlap = StorybookingCourse.overlap(first, second) do
          %{kind: "coplanar", origin: p, boundary: overlap.polygon, area: overlap.area}
        end
      else
        line = unit(axis)

        limit =
          for plane <- [a, b],
              u <- Enum.take(plane["basis"], 2),
              c = abs(dot(u, line)),
              c > @epsilon do
            abs(dot(sub(hd(plane["corners"]), plane["center"]), u)) / c
          end
          |> Enum.min()

        if limit > @epsilon do
          %{
            kind: "line",
            origin: p,
            boundary: [sub(p, scale(line, limit)), add(p, scale(line, limit))],
            area: 0.0
          }
        end
      end
    end
  end

  @doc "Attach the receiving owner's prepared Facing to the same privately offered course."
  def bind_reseating(r, %{wall_facing: %{} = wall, holding_zeroes: zeroes}, author, meta) do
    %{issuing: a, receiving: b} = r
    turn = author.turn
    term = author.term

    with true <- a.source == author.id and a.term == term and a.phase == author.phase,
         true <- wall.frame == b.frame and wall.source == b.source and wall.phase == b.phase,
         %{"revision" => ^term, "material" => material} = witness when is_binary(material) <-
           turn["reciprocalSuccession"] do
      reseating = %{
        reference: DirectedHarbor.seal({r.id, wall.reference, meta.reference}),
        office: "RE-SEATING FOR Standing",
        issuing: %{
          order: ~w(THREE FOUR),
          source: meta.reference,
          file: meta.file,
          revision: term,
          turn: meta.turn,
          phase: meta.phase,
          extent: meta.extent,
          particular: meta.particular,
          material_reference: DirectedHarbor.seal({r.particular, material}),
          appointments: Map.take(get_in(turn, ["surface", "extents"]) || %{}, ~w(out up)),
          condition:
            Map.take(witness["condition"] || %{}, ~w(station count if branch then status)),
          accounts: appointed_accounts(witness, meta.extent, a.section.bounds, author.extent)
        },
        receiving: %{
          order: ~w(ONE TWO),
          facing: wall,
          holding_zeroes: zeroes,
          footing_courses: %{
            "FROM WITHIN" => "AtRestClosure · within",
            "ALONGSIDE WITH TOWARD" => "AtRestClosure · alongside"
          },
          standing_toward: Map.take(turn["footingCorrespondence"] || %{}, ~w(index section))
        }
      }

      Map.put(r, :reseating, reseating)
    else
      _ -> r
    end
  end

  def bind_reseating(r, _, _, _), do: r

  defp appointed_accounts(witness, [first, last], bounds, authored_extent) do
    custody = witness["stringingCustody"] || %{}

    %{
      stringing: Map.take(custody["stringing"] || %{}, ~w(appointment extent occasion)),
      selected_j06: %{bounds: bounds, extent: List.last(bounds) - hd(bounds)},
      chaining:
        if(first == 1 and last == authored_extent,
          do: Map.take(custody["chaining"] || %{}, ~w(source road disposition))
        )
    }
  end

  def preview(r) do
    b = r.receiving

    %{
      reference: r.particular,
      turn: b.turn,
      address: b.address,
      pocket: b.pocket,
      phase: b.phase,
      term: b.term,
      frame: b.frame,
      elected_facing: get_in(r, [:reseating, :receiving, :facing, :reference]),
      recepting_square: r[:recepting_square],
      prepared_receiver: r[:prepared_receiver],
      projected_hailing: projected_hailing(r),
      screen_reference: screen_reference(r),
      standing: standing(r, "awaiting election"),
      wharf_receiving: AtRestRestep.wharf_receiving(),
      signed: Enum.map(b.seventh, &CardRelationings.point(&1, "B"))
    }
  end

  # Recheck the registration under Grounding's current two-row grant. A shared
  # center, an earlier section or the visitor's own prepared plane cannot stand in.
  def read(
        %{id: _, particular: _, purchase: _, issuing: a, receiving: b} = r,
        %{"binding" => _, "section" => _} = grant
      ) do
    if is_map(a) and is_map(b) and r.id == DirectedHarbor.seal({grant, a, b, r.purchase}) and
         r.particular == grant["binding"] and __MODULE__.binding(a) == grant["section"] do
      if a[:chart] == "A" and b[:chart] == "B" and a.frame == grant["from"] and
           b.frame == grant["toward"] and a.frame != b.frame and is_integer(b.turn) and
           b.turn >= 0 and
           a.turn > 0 and b.phase.office == "prepared" do
        registered(r, a, b)
      end
    end
  end

  def read(_, _), do: nil

  defp projected_hailing(%{issuing: a, receiving: b} = registration) do
    charts =
      Map.new(~w(A B), fn chart ->
        sign = &CardRelationings.point(&1, chart)

        {chart,
         %{
           from_five: FurnishingSurface.fifth_projection(chart).point,
           own_two: sign.(b.plane["center"]),
           receiving_screen: Enum.map(b.plane["corners"], sign)
         }}
      end)

    %{
      scope: "projected Hailing FOR Regarding",
      registration: registration.id,
      particular: registration.particular,
      source: "FurnishingSurface.fifth_projection/0",
      from: %{office: "FIVE · Purchasing Surfacing", rooming: a.frame, turn: a.turn},
      toward: %{
        office: "TENTH · addressed Hailing",
        rooming: b.frame,
        turn: b.turn,
        pocket: b.pocket,
        address: b.address,
        regarding_from: "own TWO"
      },
      charts: charts
    }
  end

  defp registered(r, a, b) do
    # Transport actual points, never the near/far coordinates of B's own File.
    pairs = Enum.zip(a.section.near, a.section.far)

    converted =
      for {p, q} <- pairs, do: {transport(p, a.plane, b.plane), transport(q, a.plane, b.plane)}

    inverse =
      Enum.zip_with(pairs, converted, fn {p, q}, {x, y} ->
        max(
          norm(sub(p, transport(x, b.plane, a.plane))),
          norm(sub(q, transport(y, b.plane, a.plane)))
        )
      end)
      |> Enum.max()

    if inverse < @epsilon do
      issuing = presentation(a, pairs, r.purchase)
      receiving = presentation(b, converted, r.purchase)
      optics = ReciprocalOptics.interface(issuing.seams, receiving.seams)
      receiving_gap = depth_gap(receiving.traces, a.section.bounds)
      reference = J06ReferenceIncidence.read(r, issuing, receiving, a.section.bounds, converted)

      reading = %{
        standing: standing(r, "received"),
        wharf_receiving: AtRestRestep.wharf_receiving(),
        correspondence: %{
          shared_boundary: reciprocal_coordinates(r.purchase.boundary, a.plane, b.plane),
          offered_endpoints:
            reciprocal_coordinates(a.section.near ++ a.section.far, a.plane, b.plane)
        },
        finite_receiving: %{
          common_forward_light: optics && optics.same_forward_address,
          through_selected_span:
            length(receiving.traces) == 4 and
              Enum.all?(receiving.traces, &(&1.position == "through")),
          gap: receiving_gap,
          mounted_width: nil
        },
        registration: r.id,
        recepting_square: r[:recepting_square],
        rainbow_comparison: rainbow_comparison(r, a, b),
        projected_hailing: projected_hailing(r),
        cob_recognition:
          AtRestCobRecognition.hailing(r, %{
            issuance: %{
              "center" => transport(a.plane["center"], a.plane, b.plane),
              "basis" => a.plane["basis"]
            },
            recipient: b.plane
          }),
        prepared_screen: prepared_readback(r, b),
        particular: r.particular,
        bounds: a.section.bounds,
        order: DirectedHarbor.seal(a.section.identities),
        issuing_term: DirectedHarbor.seal({r.particular, a.term, a.phase}),
        receiving_term: b.term,
        purchase: r.purchase,
        inverse: inverse,
        issuing: issuing,
        optical_course: optics,
        optical_approach: optical_approach(a, b, issuing, receiving),
        reference_incidence: reference,
        reference_bar: ConjointReferenceBar.read(a, b, issuing, receiving),
        pretending_departure: pretending_departure(reference, a.section.bounds, optics),
        issuing_tail_in_b: if(a[:tail], do: CardRelationings.point(a.tail, "B")),
        receiving: receiving,
        issuing_gap: depth_gap(issuing.traces, a.section.bounds),
        receiving_gap: receiving_gap,
        selectioning: selectioning(r, receiving_gap),
        receiving_native: b.seventh,
        frame_comparison: CommonPittoning.compare(issuing.incidence, receiving.incidence),
        issuing_in_b: cut(a, r.purchase, "B"),
        reexpressed: traces(pairs, a.seventh, "B"),
        mounted: nil
      }

      if r[:reseating] do
        reading
        |> Map.put(:reseating, r.reseating)
        |> Map.put(:seam_accounts, AtRestSeamAccounts.read(r, optics, receiving_gap))
      else
        reading
      end
    end
  end

  # Only the existing accepted section and the recipient's own opening are in scope.
  defp rainbow_comparison(%{recepting_square: %{medium: %{bearing: bearing}}}, a, b) do
    sign = &CardRelationings.point(&1, "B")
    cross = &transport(&1, a.plane, b.plane)
    [from, toward] = [sign.(cross.(a.plane["center"])), sign.(b.plane["center"])]

    %{
      source: "ReceivedHailing.read/2 · registered Screen transport · signed B",
      issuing: %{
        square: Enum.map(a.plane["corners"], &sign.(cross.(&1))),
        center: from,
        turn: a.turn
      },
      receiving: %{
        square: Enum.map(b.plane["corners"], sign),
        center: toward,
        turn: b.turn,
        own_sacral: bearing.toward
      },
      comparison: [from, toward, bearing.toward],
      inverse:
        norm(sub(a.plane["center"], transport(cross.(a.plane["center"]), b.plane, a.plane))),
      peer_pittoning: nil
    }
  end

  defp rainbow_comparison(_, _, _), do: nil

  defp selectioning(%{prepared_receiver: receiver}, %{side: "before"} = gap) do
    %{
      disposition: "finite stop FOR prospective Selectioning",
      stopping: gap,
      selected_wedging: receiver[:selected_wedging],
      accepted_interval: nil
    }
  end

  defp selectioning(_, _), do: nil

  defp pretending_departure(
         %{filed_reference: %{source: source, turn: turn}, eighth_turn: %{split: %{} = split}},
         [2, 10] = depth_interval,
         %{same_forward_address: false}
       ) do
    %{
      office: "Preserve the filed departure FOR PRETENDING",
      source: source,
      turn: turn,
      depth_interval: depth_interval,
      original_early_gap: split.original,
      detached_early_gap: split.trial,
      unit: "J06 source depth",
      measured_out_by: nil,
      actual_finite_passage: false
    }
  end

  defp pretending_departure(_, _, _), do: nil

  defp optical_approach(a, b, issuing, receiving) do
    {from, toward} = ray_endpoints(a.rays["eye"])
    transported = [transport(from, a.plane, b.plane), transport(toward, a.plane, b.plane)]
    [start, finish] = Enum.map(transported, &CardRelationings.point(&1, b.chart))

    inverse =
      Enum.zip_with([from, toward], transported, fn point, carried ->
        norm(sub(point, transport(carried, b.plane, a.plane)))
      end)
      |> Enum.max()

    furnished = %{origin: start, direction: sub(finish, start)}
    following = finite_following(receiving.screen, furnished, receiving.rays)

    %{
      order: ["furnishing Ray", "approaching Ray", "approaching Light"],
      furnishing: %{
        turn: issuing.turn,
        phase: issuing.phase,
        provenance: issuing.provenance,
        ray: issuing.rays["eye"],
        light: issuing.rays["light"],
        first_offered_occurrence: List.first(a.section.identities),
        offered_screen: issuing.screen
      },
      furnished_ray_in_approaching_chart:
        Map.merge(furnished, %{
          source: "Signed issuing Screen-to-approaching Screen transport",
          inverse_residual: inverse
        }),
      approaching: %{
        turn: receiving.turn,
        phase: receiving.phase,
        provenance: receiving.provenance,
        ray: receiving.rays["eye"],
        light: receiving.rays["light"],
        own_screen: receiving.screen,
        ray_interface: get_in(receiving, [:seams, :readings, "eye", :interface]),
        light_interface: get_in(receiving, [:seams, :readings, "light", :interface])
      },
      finite_following: following
    }
  end

  @doc "Test the three retained rays against the same addressed finite Screen."
  def finite_following(screen, furnished, %{"eye" => eye, "light" => light}) do
    cuts = %{
      furnished: screen_cut(screen, furnished),
      own_ray: screen_cut(screen, eye),
      own_light: screen_cut(screen, light)
    }

    shared =
      case cuts do
        %{
          furnished: %{standing: "forward interior", hit: %{point: p}},
          own_ray: %{standing: "forward interior", hit: %{point: q}},
          own_light: %{standing: "forward interior", hit: %{point: r}}
        } ->
          if norm(sub(p, q)) < @epsilon and norm(sub(p, r)) < @epsilon, do: p

        _ ->
          nil
      end

    %{screen: screen, cuts: cuts, common_forward_point: shared}
  end

  defp screen_cut(screen, %{origin: origin, direction: direction}) do
    hit = ProjectioningManifold.incidence(screen, origin, direction)

    standing =
      cond do
        norm(direction) < @epsilon -> "stopped"
        is_nil(hit) -> "parallel"
        hit.parameter <= @epsilon -> "behind or at origin"
        not hit.inside -> "outside finite Screen"
        true -> "forward interior"
      end

    return_line = if standing == "forward interior", do: [hit.point, origin]
    %{standing: standing, hit: hit, return_to_origin: return_line}
  end

  defp ray_endpoints(%{"origin" => from, "direction" => direction}),
    do: {from, add(from, direction)}

  defp standing(r, hailing) do
    %{
      readiness: %{
        office: "Traversaling Furnishing",
        turn: r.receiving.turn,
        receiver: "independent prepared TWO",
        reseating: if(r[:reseating], do: "elected for Regarding", else: "unelected")
      },
      furnished: %{
        office: "Furnishing Traversaling",
        turn: r.issuing.turn,
        hailing: hailing
      },
      acquisition: %{standing: "held", turn: nil, tail_pinning: nil}
    }
  end

  # Read the same registered points in each owner's own receiver basis.
  # The receiving representation does not move the issuing points.
  defp reciprocal_coordinates(points, issuing, receiving) do
    Enum.map(points, fn point ->
      left = CardThreshold.chart(point, issuing["center"], issuing["basis"])
      right = CardThreshold.chart(point, receiving["center"], receiving["basis"])

      from_left = CardThreshold.resolve(left, issuing["center"], issuing["basis"])
      from_right = CardThreshold.resolve(right, receiving["center"], receiving["basis"])

      %{
        issuing: left,
        receiving: right,
        forward_residual:
          norm(
            sub(CardThreshold.chart(from_left, receiving["center"], receiving["basis"]), right)
          ),
        reverse_residual:
          norm(sub(CardThreshold.chart(from_right, issuing["center"], issuing["basis"]), left))
      }
    end)
  end

  # Report a separation only when every finite hit lies strictly on the
  # same side of the elected span. A missing comparison cannot prove contact.
  def depth_gap(traces, [first, last]) when length(traces) == 4 and last > first do
    parameters = for %{hit: %{inside: true, parameter: t}, interval: "beyond"} <- traces, do: t

    if length(parameters) == 4 do
      {lo, hi} = Enum.min_max(parameters)
      span = last - first

      cond do
        hi < 0 -> %{side: "before", distance: -hi * span, depth: first + hi * span}
        lo > 1 -> %{side: "after", distance: (lo - 1) * span, depth: first + lo * span}
        true -> nil
      end
    end
  end

  def depth_gap(_, _), do: nil

  @doc "Read a fixed point in each ordered face frame and measure the signed round trip."
  def face_coordinates(points, issuing, receiving),
    do: reciprocal_coordinates(points, issuing, receiving)

  defp transport(point, from, to) do
    local = CardThreshold.chart(point, from["center"], from["basis"])
    world = CardThreshold.resolve(local, from["center"], from["basis"])
    coordinates = CardThreshold.chart(world, to["center"], to["basis"])
    CardThreshold.resolve(coordinates, to["center"], to["basis"])
  end

  defp cut(side, purchase, chart) do
    sign = &CardRelationings.point(&1, chart)
    line = if purchase.kind == "line", do: Enum.map(purchase.boundary, sign)

    CommonPittoning.read(
      Enum.map(side.plane["corners"], sign),
      Enum.map(side.seventh, sign),
      line
    )
  end

  defp presentation(side, pairs, purchase) do
    sign = &CardRelationings.point(&1, side.chart)
    screen = Enum.map(side.plane["corners"], sign)
    point = sign.(purchase.origin)

    rays =
      for {name, ray} <- side.rays, into: %{} do
        origin = sign.(ray["origin"])
        direction = sub(sign.(ray["direction"]), sign.([0, 0, 0]))

        {name,
         %{
           origin: origin,
           direction: direction,
           retained: ProjectioningManifold.incidence(screen, origin, direction),
           toward_purchase: ProjectioningManifold.incidence(screen, origin, sub(point, origin))
         }}
      end

    section = Enum.map(side.seventh, sign)
    samples = traces(pairs, side.seventh, side.chart)

    %{
      chart: side.chart,
      seams: ReciprocalOptics.read(side, purchase),
      acquired_tail: side[:tail],
      incidence: cut(side, purchase, side.chart),
      turn: side.turn,
      phase: side.phase,
      here: sign.(side.here),
      provenance:
        DirectedHarbor.seal({side.frame, side.source, side.term, side.turn, side.phase}),
      squares: Enum.map(side.squares, &Enum.map(&1, sign)),
      screen: screen,
      section: section,
      purchase: Enum.map(purchase.boundary, sign),
      rays: rays,
      traces: samples,
      perpendicular: perpendicular(samples, section)
    }
  end

  # Only quote this minimum if all four nearest segment ends project
  # inside the finite face. Edge and corner minima need a different witness.
  defp perpendicular(samples, [a, b, _, d] = section) do
    normal = unit(cross(sub(b, a), sub(d, a)))

    distances =
      for %{interval: "beyond", hit: %{parameter: t}, from: p, toward: q} <- samples,
          t < 0 or t > 1,
          endpoint = if(t < 0, do: p, else: q),
          hit = ProjectioningManifold.incidence(section, endpoint, normal),
          hit.inside,
          do: abs(hit.parameter)

    if length(distances) == 4, do: Enum.min(distances)
  end

  defp traces(pairs, plane, chart) do
    sign = &CardRelationings.point(&1, chart)
    section = Enum.map(plane, sign)
    Enum.map(pairs, fn {p, q} -> DirectedSleeve.trace(sign.(p), sign.(q), section, chart) end)
  end
end
