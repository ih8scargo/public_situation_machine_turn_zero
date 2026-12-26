defmodule PublicSituationMachineTurnZero.Architecture.AtRestOnOn do
  @moduledoc "The session-local NINTH Bar election and the signed prospective section it moves."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestClosure,
    AtRestFieldSide,
    AtRestNativeIII,
    AtRestStringing,
    AtRestTableGauge,
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    HeadTailRegistration,
    InauguralComingAboard,
    NinthPerch,
    ProjectioningManifold,
    ResoundingReadiness,
    ResponsiveApproach,
    RibbonSection,
    SensoryRegarding,
    SeventhStaging,
    TheatreStanding,
    TransverseRegarding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @bar "transverse-bar"
  @position_tolerance 1.0e-6

  def initial_station(cards), do: approach(cards).bar_scan

  def instrument(sources), do: instrument(sources, Computatorium.reference())

  defp instrument(sources, reference) do
    bar = sources[@bar]
    crossing = sources["projectioning-crossing"]
    light = sources["projectioning-light"]
    eye = sources["regarding-eye"]
    [left, right] = reference.bar
    corners = crossing.registration["corners"]

    %{
      bar: %{
        id: bar.id,
        source: bar.source,
        endpoints: [left, right],
        center: midpoint(left, right),
        what_for: ResoundingReadiness.bar(midpoint(left, right))
      },
      from_here: NinthPerch.read().groundward.here["center"],
      crossing: %{source: crossing.source, corners: corners},
      eye: ray(eye, corners),
      light: ray(light, corners),
      half: AtRestTableGauge.signed_half(),
      six: Computatorium.native_world()["six"],
      limit: TransverseRegarding.limit(),
      piton: %{
        source: "R62 · tuple:gimbalizing-piton · SIX Return",
        mount: nil,
        refusal:
          "The source Bar and R62 PITON have separate identities. Their physical attachment is unregistered."
      }
    }
  end

  def begin(cards, sources, holding, receiver_revision) do
    reference = Computatorium.reference()
    instrument = instrument(sources, reference)

    with :ok <- eligible(cards, holding),
         %{inside: true, parameter: t} when t > 0 <- instrument.eye.hit,
         %{} = subject <- authored_subject(cards, holding) do
      approach = approach(cards)

      {:ok,
       %{
         revision: receiver_revision,
         instrument: instrument,
         prepared_seam: reference.seam,
         subject: subject,
         token: token(),
         approach: approach,
         prior: approach,
         closure: nil,
         contact: nil,
         side: nil,
         regarding_side: nil
       }}
    else
      {:error, _} = error ->
        error

      %{inside: _} ->
        {:error, "The Eye does not receive within the forward finite Projectioning Thing."}

      _ ->
        {:error,
         "Fashion a signed String with a finite section and directed Tail in this Holding and Pocketing."}
    end
  end

  @doc "Read PRETEND Weighting beside the elected signed placement."
  def weighting(%{side: side, contact: contact, subject: subject, station: station}) do
    medium = TraversalingPurchase.medium()
    point = &CardRelationings.point(&1, side)
    piece = medium["machinePiece"]
    [collar_axis] = piece["fittings"]["collar"]

    %{
      affordmenting: "PRETEND",
      reference: %{machine_piece: 3, cob: 1, conjoint: 4},
      regarding: %{
        source: medium["source"],
        side: side,
        machine_piece: piece["id"],
        collar_axis: Enum.map(collar_axis, point),
        seat: point.(medium["seat"]),
        sacral: point.(medium["sacral"]),
        bar_contact: point.(contact),
        station: station,
        subject: subject,
        conditioning: medium["standing"]
      },
      oag_re_reference: nil
    }
  end

  defp eligible(cards, holding) do
    cond do
      !AtRestStringing.authorized?(cards, holding) ->
        {:error,
         "Recover the signed Holding and confirmed Pocketing before taking ON-ON Purchase."}

      ClaspedPassage.active(cards) || SeventhStaging.current(cards) ||
          FurnishingSurface.read(cards)["clasp"] ->
        {:error, "ON-ON requires stopped, UN-CLASPED material with no active STAGING."}

      true ->
        :ok
    end
  end

  @doc "Read ordered edge poses against the finite, unextended source Bar. No WIDTH election."
  def wall_registration(%{seam: [a, b], bar: [u, v]} = ref, l, r, [p, q, s, t], eye) do
    left = TransverseRegarding.move_section(ref, %{bar_scan: l}, [p, t])
    right = TransverseRegarding.move_section(ref, %{bar_scan: r}, [q, s])
    [p1, t1] = left.points
    [q1, s1] = right.points
    [p0, t0] = left.inverse
    [q0, s0] = right.inverse
    axis = scale(sub(b, a), 1 / norm(sub(b, a)))
    along = fn x, y -> dot(sub(x, y), axis) end
    grips = [left.grip, right.grip]
    margins = for g <- grips, do: min(along.(g, u), along.(v, g))
    center = midpoint(a, b)
    inverse = [p0, q0, s0, t0]
    residual = Enum.zip_with(inverse, [p, q, s, t], fn x, y -> norm(sub(x, y)) end) |> Enum.max()

    # Incidence uses three corners. Check the omitted corner and the two axes
    # before treating the ordered edges as a single rectangle.
    h = midpoint(p, s)
    u1 = sub(q1, p1)
    v1 = sub(t1, p1)
    error = norm(sub(s1, add(q1, v1)))

    rectangular =
      l == r and error < 1.0e-9 and norm(u1) > 1.0e-9 and norm(v1) > 1.0e-9 and
        abs(dot(u1, v1)) < 1.0e-9 * norm(u1) * norm(v1)

    cuts =
      if rectangular do
        %{
          forward: ProjectioningManifold.incidence([p1, q1, s1, t1], eye, sub(h, eye)),
          reverse: ProjectioningManifold.incidence([q1, p1, t1, s1], h, sub(eye, h))
        }
      end

    %{
      stations: [l, r],
      degrees: [left.fold, right.fold],
      corners: [p1, q1, s1, t1],
      inverse: inverse,
      registration: %{
        fixed: [eye, h],
        center_shift: if(rectangular, do: norm(sub(midpoint(p1, s1), h))),
        corner_error: error,
        cuts: cuts,
        grips: %{a: grips, b: Enum.map(grips, &CardRelationings.point(&1, "B"))},
        slide: Enum.map(grips, &along.(&1, center)),
        margins: margins,
        common: (l + r) / 2,
        differential: (r - l) / 2,
        projected: along.(q1, p1),
        original: along.(q, p),
        chord: norm(sub(q1, p1)),
        span_change: [norm(sub(q1, p1)) - norm(sub(q, p)), norm(sub(s1, t1)) - norm(sub(s, t))],
        residual: residual,
        width: nil,
        station_arrival: nil
      }
    }
  end

  @doc "Read two simultaneous Bar purchases without advancing either the held station or its token."
  def preview_pair(
        %{revision: revision, token: token, closure: nil, prepared_seam: [_, _] = seam} = state,
        revision,
        cards,
        holding,
        %{
          "token" => token,
          "side" => side,
          "source" => source,
          "contacts" => [
            %{"id" => l, "point" => lp, "delta" => dl},
            %{"id" => r, "point" => rp, "delta" => dr}
          ]
        }
      )
      when side in ["A", "B"] and is_integer(l) and is_integer(r) and l != r and
             is_integer(dl) and is_integer(dr) do
    station = state.approach.bar_scan
    limit = state.instrument.limit

    with :ok <- check_subject(cards, holding, state.subject),
         true <- state.regarding_side in [nil, side],
         %{source: ^source, endpoints: [left, right]} <- state.instrument.bar,
         {:ok, a} <- contact(lp, left, right),
         {:ok, b} <- contact(rp, left, right),
         mid = midpoint(left, right),
         true <- dot(sub(a, mid), sub(right, left)) < 0,
         true <- dot(sub(b, mid), sub(right, left)) > 0,
         true <- abs(station + dl) <= limit and abs(station + dr) <= limit,
         %{"corners" => [_, _, _, _] = face} <- state.subject.receiver do
      # Apply the existing single-station pose to each ordered edge of FOUR.
      # Equal stations recover the ordinary rigid pose. No strain law is assumed.
      # Only the neutral seam survives from begin/4 in this socket. Never reuse a pose.
      reference = %{seam: seam, bar: [left, right]}

      trial =
        wall_registration(
          reference,
          station + dl,
          station + dr,
          face,
          state.instrument.eye.origin
        )

      prior = TransverseRegarding.move_section(reference, state.approach, face)

      preview = %{
        receiver_revision: revision,
        subject: Map.take(state.subject, [:source, :revision, :pocket, :address, :turn]),
        side: side,
        source: source,
        station: station,
        contacts: [%{id: l, point: a, delta: dl}, %{id: r, point: b, delta: dr}],
        common: (dl + dr) / 2,
        differential: (dr - dl) / 2,
        prior: prior.points,
        registration: trial.registration,
        corners: trial.corners,
        seam_preview: seam_preview(seam, face, prior, trial, side)
      }

      course =
        PublicSituationMachineTurnZero.Architecture.SeatedWedging.pair(
          cards,
          holding,
          revision,
          state.subject,
          preview
        )

      {:ok, state,
       %{pair: Map.merge(preview, %{wedging: course, directed: AtRestFieldSide.read(preview)})}}
    else
      {:error, _} = error -> error
      _ -> {:error, "Hold opposite halves of the same signed Bar within its station limits."}
    end
  end

  def preview_pair(_, _, _, _, _), do: {:error, "Recover both contacts on the current Bar."}

  defp seam_preview(seam, [p, q, s, t], prior, trial, chart) do
    [p0, q0, s0, t0] = prior.points
    [p1, q1, s1, t1] = trial.corners
    [l, r] = trial.stations
    [a, b] = seam
    sign = &CardRelationings.point(&1, chart)

    edges =
      for {office, source, before, after_pose, station} <- [
            {"left", [p, t], [p0, t0], [p1, t1], l},
            {"right", [q, s], [q0, s0], [q1, s1], r}
          ] do
        %{
          office: office,
          source: Enum.map(source, sign),
          before: Enum.map(before, sign),
          regarded: Enum.map(after_pose, sign),
          displacement:
            Enum.zip_with(after_pose, before, &ClaspedSections.vector(sub(&1, &2), chart)),
          station: station
        }
      end

    %{
      source: "ON-ON finite Bar · ordered prepared receiver edges",
      axis: ClaspedSections.vector(scale(sub(b, a), 1 / norm(sub(b, a))), chart),
      local_seam: Enum.map(seam, sign),
      fixed_reference: Enum.map(trial.registration.fixed, sign),
      edges: edges,
      inverse_residual: trial.registration.residual,
      mounted_deformation: nil,
      lanterning: nil
    }
  end

  def operate(%{revision: revision, token: token} = state, revision, %{
        "token" => token,
        "operation" => "return"
      }) do
    next = %{
      state
      | token: token(),
        approach: state.prior,
        contact: nil,
        side: nil,
        regarding_side: nil,
        closure: nil
    }

    {:ok, next, %{token: next.token, returned: true, station: state.prior.bar_scan}}
  end

  def operate(
        %{revision: revision, token: token, closure: nil, contact: [_ | _]} = state,
        revision,
        %{"token" => token, "operation" => "reciprocal", "side" => side}
      )
      when side in ["A", "B"] and side != state.regarding_side do
    next = %{state | token: token(), regarding_side: side}
    {:ok, next, %{token: next.token, reading: reading(next)}}
  end

  def operate(%{revision: revision, token: token}, revision, %{
        "token" => token,
        "operation" => "reciprocal"
      }),
      do:
        {:error,
         "Reciprocal Regarding needs the opposite Face of the current held Bar without an active Footing trial."}

  def operate(%{revision: revision, token: token, closure: nil} = state, revision, %{
        "token" => token,
        "operation" => "move",
        "station" => station,
        "source" => source,
        "point" => point,
        "side" => side
      })
      when is_integer(station) and side in ["A", "B"] do
    with %{source: ^source, endpoints: [left, right]} <- state.instrument.bar,
         {:ok, contact} <- contact(point, left, right),
         true <-
           is_nil(state.contact) ||
             (norm(sub(state.contact, contact)) <= @position_tolerance &&
                state.regarding_side == side),
         true <- abs(station) <= state.instrument.limit,
         true <- station != state.approach.bar_scan do
      approach =
        ResponsiveApproach.command(state.approach, "bar-regarding", %{
          "station" => Integer.to_string(station)
        })

      next = %{
        state
        | token: token(),
          approach: approach,
          contact: contact,
          side: state.side || side,
          regarding_side: side
      }

      event = %{kind: "Selectioning", sound: "THUMP/CLUNK", id: next.token}
      {:ok, next, %{token: next.token, reading: reading(next), selectioning: event}}
    else
      false when abs(station) > state.instrument.limit ->
        {:error,
         "ON-ON stops at the signed Bar limits. The held section remains at its last station."}

      false when station == state.approach.bar_scan ->
        {:error, "The held section is already at that station."}

      _ ->
        {:error,
         "Recover the same finite Bar contact and elected A/B face before drawing TOWARD HERE."}
    end
  end

  def operate(_, _, _),
    do: {:error, "The ON-ON election is stale. Recover the current signed source."}

  # Tone is an existing Human preference. Its use here also needs a current
  # authored draft and TURN. A second tab must re-read a changed profile.
  def tone_reference(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    profile = cards["sounding_profile"]

    %{
      guard:
        digest(
          {Map.take(proposal, ~w(from draftDigest pocket address)),
           FurnishingSurface.read(cards)["draftSource"], profile}
        ),
      hz: if(profile, do: profile["hz"], else: 440),
      level: if(profile, do: profile["level"], else: 0.10)
    }
  end

  def comparison(%{"ratio" => ratio, "eligible" => true} = measured, %{hz: hz, level: level})
      when is_number(ratio) and ratio > 0 and ratio < 1 and is_number(hz) and hz >= 80 and
             hz <= 880 and
             is_number(level) and level >= 0 and level <= 0.10 and hz * ratio >= 80 do
    {:ok,
     Map.merge(measured, %{
       "hz" => hz,
       "level" => level,
       "endpoint" => hz * ratio,
       "standing" => "prospective",
       "secure" => nil
     })}
  end

  def comparison(_, _),
    do: {:error, "No comparison within 80–880 Hz at this Tone. Secure purchase pending."}

  def appoint_profile(cards, %{"profile_guard" => guard} = data) do
    if guard == tone_reference(cards).guard do
      SensoryRegarding.appoint_profile(cards, data)
    else
      {:error, "Recover the current Tone before replacing it."}
    end
  end

  defp digest(term),
    do: term |> :erlang.term_to_binary([:deterministic]) |> FurnishingSurface.digest()

  def sound(
        %{revision: revision, token: token, contact: [_ | _], closure: nil} = state,
        revision,
        %{"token" => token}
      ) do
    %{seven: length, subject: subject} = reading(state)

    with %{"eligible" => true} = measured <-
           SensoryRegarding.ratio(
             length["three"]["reliable"],
             length["four"]["developed"],
             length["particular"]
           ) do
      {:ok, state,
       %{
         sound:
           Map.merge(measured, %{
             "source" => subject.source,
             "revision" => subject.revision,
             "station" => state.approach.bar_scan
           })
       }}
    else
      _ -> {:error, "The held Bar has no positive SEVENTH extent for native length Sounding."}
    end
  end

  def sound(_, _, _),
    do:
      {:error,
       "Recover the current held authored section and signed Bar station before Sounding."}

  def scan(%{revision: revision, token: token, contact: [_ | _]} = state, revision, %{
        "token" => token
      }) do
    ray = state.instrument.light

    {origin, hit} =
      case state.closure do
        nil ->
          {ray.origin, ray.hit}

        closure ->
          aim = Enum.at(closure.approach, closure.half)
          {aim.light_origin, aim.crossing}
      end

    reason =
      case hit do
        %{parameter: t} when t <= 0 -> "Projectioning Light meets the plane behind its origin."
        %{inside: false} -> "Projectioning Light misses the finite Crossing."
        nil -> "Projectioning Light has no directed plane incidence."
        _ -> "Actual mounted Light and receiving relation remain unqualified."
      end

    {:ok, state,
     %{scan: %{source: ray.source, origin: origin, hit: hit, receipt: nil, refusal: reason}}}
  end

  def scan(_, _, _),
    do: {:error, "Recover the current ON-ON source before requesting its Light Scan."}

  def closure(state, revision, cards, holding, params),
    do: closure(state, revision, cards, holding, params, false)

  def closure(
        %{revision: revision, token: token, contact: [_ | _]} = state,
        revision,
        cards,
        holding,
        %{"token" => token} = params,
        include_return
      ) do
    with :ok <- check_subject(cards, holding, state.subject),
         :ok <- current_pose(state, cards) do
      action = params["action"]
      result = closure_step(state, cards, holding, params)

      case result do
        {:ok, closure} ->
          next = %{state | closure: closure, token: token()}
          reply = %{token: next.token, closure: AtRestClosure.read(closure)}

          reply =
            if include_return,
              do:
                Map.put(
                  reply,
                  :out_reading,
                  AtRestClosure.operation_read(state.closure || closure, result, action)
                ),
              else: reply

          {:ok, next, reply}

        {:error, reason} when include_return and is_map(state.closure) ->
          reading = AtRestClosure.operation_read(state.closure, result, action)
          {:ok, state, %{refusal: reason, out_reading: reading}}

        error ->
          error
      end
    end
  end

  def closure(_, _, _, _, _, _),
    do: {:error, "Take the current signed ON-ON Purchase before re-referencing the Footings."}

  defp current_pose(state, cards) do
    if state.prior == approach(cards),
      do: :ok,
      else: {:error, "Recover the held Pointer and Table pose before comparing the Footings."}
  end

  defp closure_step(%{closure: nil} = state, cards, holding, %{"action" => "begin"}),
    do: AtRestClosure.begin(cards, holding, state)

  defp closure_step(%{closure: %{} = closure}, _cards, _holding, params),
    do: AtRestClosure.operate(closure, params)

  defp closure_step(_, _, _, _), do: {:error, "Open the held Footing fitting first."}

  def reference_subject(cards, holding) do
    if AtRestStringing.authorized?(cards, holding) do
      case authored_subject(cards, holding) do
        %{} = subject ->
          Map.take(subject, [:source, :revision, :pocket, :address, :turn, :head, :tail, :file])

        nil ->
          nil
      end
    end
  end

  def check_subject(cards, holding, subject) do
    with :ok <- eligible(cards, holding),
         ^subject <- authored_subject(cards, holding) do
      :ok
    else
      _ -> {:error, "Recover the current signed Road in this Holding."}
    end
  end

  defp authored_subject(cards, holding) do
    proposal = FurnishingSurface.ordinary_proposal(cards)

    case proposal["authoringFrame"] do
      %{"region" => %{"holding" => ^holding}} -> subject(cards, proposal, nil)
      _ -> retained_subject(cards, holding)
    end
  end

  defp retained_subject(cards, holding) do
    with nil <- TheatreStanding.current_turn(cards),
         %{
           first: %{
             holding: ^holding,
             door: door,
             pocket: first,
             address: [u, v],
             sequence: occasion
           },
           successor: %{
             "holding" => ^holding,
             "door" => door,
             "source" => next,
             "predecessor" => %{"pocket" => first, "occasion" => occasion},
             "through" => %{"toward" => target},
             "materialReceipt" => nil
           }
         } <-
           AtRestNativeIII.locative_receipts(cards),
         ^next <- get_in(cards, ["pocket", "key"]),
         %{"draftRegion" => %{"holding" => ^holding, "pocket" => ^first}} <-
           FurnishingSurface.read(cards),
         %{"footprint" => footprint} <-
           Enum.find(InauguralComingAboard.pockets(door), &(&1["key"] == next)),
         {:ok, elected, _, _} <-
           CardThreshold.change(cards, "A", "elect_pocket", %{"id" => first}),
         {:ok, origin, _, _} <-
           CardThreshold.change(elected, "A", "particularize", %{"u" => u, "v" => v}),
         proposal = FurnishingSurface.ordinary_proposal(origin),
         %{"region" => %{"holding" => ^holding, "pocket" => ^first}} <- proposal["authoringFrame"] do
      # Reconstruct the elected origin in memory for measurement. The persisted
      # receiver and authored draft both stay in the sole Groundward writer.
      subject(cards, proposal, %{source: next, point: target, corners: footprint})
    else
      _ -> nil
    end
  end

  defp subject(cards, proposal, successor) do
    road = FurnishingSurface.road_registration(proposal)

    case road do
      %{"path" => [_, _ | _]} ->
        cage = RibbonSection.section(road)

        registration =
          HeadTailRegistration.read(proposal, road, TheatreStanding.current_turn(cards))

        tail = registration["tail"]

        if tail["direction"] do
          %{
            source: RibbonSection.identity(road),
            revision: proposal["draftDigest"],
            section: hd(cage["native"]["faces"]),
            head: registration["head"],
            tail: tail,
            file:
              Map.take(
                get_in(FurnishingSurface.read(cards), ~w(draftSource descriptor)) || %{},
                ~w(id source revision)
              ),
            pocket: proposal["pocket"],
            address: proposal["address"],
            receiver: proposal["plane"],
            successor: successor,
            course: Enum.map(proposal["wedgings"], & &1["center"]),
            turn: proposal["from"]
          }
        end

      _ ->
        nil
    end
  end

  defp reading(state) do
    %{subject: subject, instrument: instrument, approach: approach, contact: contact} = state
    side = state.regarding_side
    reference = Computatorium.reference()
    moved = TransverseRegarding.move_section(reference, approach, subject.section)
    sign = &CardRelationings.point(&1, side)

    curve =
      Bearingings.arc(
        TransverseRegarding.move_section(reference, approach, subject.course).points,
        side
      )

    from = instrument.eye.hit.point
    toward = subject.tail["point"]

    %{
      station: approach.bar_scan,
      fold: moved.fold,
      grip: moved.grip,
      contact: contact,
      side: side,
      purchase_side: state.side,
      subject: Map.take(subject, [:source, :revision, :pocket, :address, :turn]),
      original: subject.section,
      section: moved.points,
      chart_section: Enum.map(moved.points, sign),
      restored: moved.inverse,
      return_residual:
        Enum.zip_with(moved.inverse, subject.section, &norm(sub(&1, &2))) |> Enum.max(),
      head: subject.head,
      tail: subject.tail,
      file: subject.file,
      optics: %{eye: signed_ray(instrument.eye, side), light: signed_ray(instrument.light, side)},
      ray_meeting: ray_meeting(subject, instrument),
      draw: [from, toward],
      succeeding_projection: succeeding_projection(subject, side),
      receivers: [
        receiver(
          "TWO–THREE",
          instrument.crossing.source,
          instrument.crossing.corners,
          instrument.eye.origin,
          from,
          side
        ),
        receiver("THREE–FOUR", subject.pocket, subject.receiver["corners"], from, toward, side)
      ],
      seven:
        AnchoredProjectioning.variance(
          curve["developed"],
          curve["chord"],
          abs(approach.bar_scan) / instrument.limit
        ),
      reading: "Prospective signed section. Occupied Footing and installed receipt remain held."
    }
  end

  defp succeeding_projection(%{successor: nil}, _side), do: nil

  defp succeeding_projection(%{successor: next, tail: tail}, side) do
    receiver("FROM WITHIN", next.source, next.corners, tail["point"], next.point, side)
  end

  defp receiver(office, source, corners, from, toward, side) do
    chart = &CardRelationings.point(&1, side)
    return = &CardRelationings.native_point(&1, side)
    hit = ProjectioningManifold.incidence(corners, from, sub(toward, from))

    %{
      office: office,
      source: source,
      signed_endpoints: Enum.map([from, toward], chart),
      returned: Enum.map([from, toward], &return.(chart.(&1))),
      corners: corners,
      hit: hit,
      mounted: false,
      finite:
        match?(%{inside: true, parameter: t} when t > 0 and t <= 1 + @position_tolerance, hit)
    }
  end

  defp ray_meeting(subject, instrument) do
    %{
      source: subject.source,
      authored_revision: subject.revision,
      turn: subject.turn,
      plane: instrument.crossing.source,
      regard_parameter: instrument.eye.hit && instrument.eye.hit.parameter,
      illumination_parameter: instrument.light.hit && instrument.light.hit.parameter,
      established: false,
      required:
        "An independently admitted same-material finite meeting across the signed succession."
    }
  end

  defp signed_ray(ray, side) do
    from = CardRelationings.point(ray.origin, side)
    toward = CardRelationings.point(add(ray.origin, ray.direction), side)
    %{source: ray.source, from: from, direction: sub(toward, from), incidence: ray.hit}
  end

  defp ray(thing, corners) do
    %{"origin" => origin, "direction" => direction} = thing.registration

    %{
      source: thing.source,
      origin: origin,
      direction: direction,
      hit: ProjectioningManifold.incidence(corners, origin, direction)
    }
  end

  defp contact([x, y, z] = point, left, right)
       when is_number(x) and is_number(y) and is_number(z) do
    edge = sub(right, left)
    t = dot(sub(point, left), edge) / dot(edge, edge)
    resolved = add(left, scale(edge, t))

    if t >= 0 && t <= 1 && norm(sub(resolved, point)) <= @position_tolerance do
      {:ok, resolved}
    end
  end

  defp contact(_, _, _), do: nil
  defp approach(cards), do: ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
  defp midpoint(left, right), do: scale(add(left, right), 0.5)
  defp token, do: Base.url_encode64(:crypto.strong_rand_bytes(15), padding: false)
end
