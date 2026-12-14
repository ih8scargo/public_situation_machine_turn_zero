defmodule PublicSituationMachineTurnZero.Architecture.BoundedStageOne do
  @moduledoc "Read-only NINTH registration and Seat phase comparison for the bounded Appliance."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    ClosingFraming,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    InscriptionResolution,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, SnailBody}

  import MaterialRibbon, only: [add: 2, scale: 2, unit: 1]

  @phase_source "ClaspedSections.seat_pan/2 · Station 24"
  @charge "98b8c9d00915d011e2631072d39f18b2104673a8"
  @case_ids ~w(pending opening horn)
  @watch "inspection/earline-final-integrationing · c401fdc1188144b6d7ebf23d5fa452431ea009a7"

  def registration(build, shell, sources) do
    instrument = AtRestOnOn.instrument(sources)
    bar = instrument.bar
    [pocket | _] = CardThreshold.source()["pockets"]
    [opening | _] = CivicInstrument.source()["cross"]["paths"]
    civic = Enum.take(opening, 4)
    framework = ClosingFraming.offices()
    foot = shell.ground.point
    seat = sources["seat"].origin

    %{
      revision: build,
      geometry_revision: shell.revision,
      authority: @charge,
      enrichment: @watch,
      bar: bar,
      wheel: %{
        source: "ResponsiveApproach.control/2 · regard-toward-xt/yt",
        degrees: 24,
        limit: 1
      },
      traction: %{
        source: shell.line.source,
        application: "Positive scale on each signed input delta",
        coefficients: %{
          sensitivity: 0.94,
          acceleration: 0.12,
          deceleration: 0.14,
          damping: 0.08,
          resistance: 0.03
        }
      },
      cards: %{
        ground:
          card(
            "ZERO · Groundward",
            sources["rail"].source,
            foot,
            "BE-HOLDING the same COB at World ZERO.",
            "The post and axle foot retain their native support address."
          ),
        seat:
          card(
            "ONE · Seat",
            sources["seat"].source,
            seat,
            "BE-HOLDING at the Traversaling Seat.",
            "Seated Eye TWO and selected Traversaling Seat THREE have separate sources from physical Seat ONE."
          ),
        table:
          card(
            "THREE · Table and S-E-A-M",
            sources["table"].source,
            sources["table"].origin,
            "Table and the working S-E-A-M stand together.",
            "The structural Table and finished Table surface are distinct."
          ),
        ceiling:
          card(
            "SIX · Ceiling and Flooring",
            hd(framework).source,
            Enum.at(framework, 1).a.center,
            "Regard the prepared Ceiling and prospective Flooring.",
            "The former Ceiling can become successor Flooring through separately qualified RE-STEP."
          )
      },
      seat: %{
        point: signed(seat),
        eye: signed(sources["regarding-eye"].origin),
        axle: signed(foot),
        structural_table: signed(Computatorium.registration().optics.structural_table),
        finished_table: signed(AtRestTableGauge.table().finished_table),
        reference_camera: signed(Computatorium.reference().camera)
      },
      framing: framework,
      wedging: %{
        source: sources["pointingable"].source,
        point: signed(sources["pointingable"].origin),
        seam:
          Map.new(
            ["A", "B"],
            &{&1, Enum.map(shell.wedging_needle.wedging.seam, fn p -> chart(p, &1) end)}
          ),
        historical: instrument.crossing,
        civic: %{
          source: sources["projectioning-cross"].source,
          point: signed(sources["projectioning-cross"].origin),
          face: civic
        },
        prepared: %{
          source: pocket["key"],
          point: signed(pocket["center"]),
          face: pocket["footprint"]
        },
        regarding_degrees: 180,
        projection_degrees: 135,
        swap_residual: 45,
        needle: shell.wedging_needle.needle,
        needle_route: %{
          a: shell.wedging_needle.needle.route,
          b: Enum.map(shell.wedging_needle.needle.route, &chart(&1, "B"))
        },
        hold:
          "UP UPON Needle needs signed support and contact. The right-of-Seat finite face, HALF FOR HERE and HALF FOR HERE FROM OVER ACROSS FROM HERE and opened-phase UP OVER remain unregistered."
      },
      phase: phase_registration(instrument, pocket),
      alongside: alongside(),
      affordmentings: affordmentings()
    }
  end

  def phase_registration(sources) do
    [pocket | _] = CardThreshold.source()["pockets"]
    phase_registration(AtRestOnOn.instrument(sources), pocket)
  end

  defp phase_registration(instrument, pocket) do
    aimed = EmbodiedRegarding.receiving(pocket, [0, 0], 0, "A")
    pan = ClaspedSections.valve()
    closed = ClaspedSections.seat_pan(pan.references["Station 24"], "A")

    %{
      source: @phase_source,
      margin: closed["nativeStation24"]["margin"] || pan.native_margin,
      mounted_actuation: pan.installed_actuation,
      closed_eye: finite(instrument.eye, instrument.crossing.corners),
      closed_light: finite(instrument.light, instrument.crossing.corners),
      aimed_eye: aimed["eye"],
      aimed_light: aimed["projection"],
      receiver: pocket["key"],
      receiver_footprint: pocket["footprint"],
      receiver_basis: pocket["basis"],
      opened_yt_toward_yt: %{
        moving_pan_polygon: nil,
        finite_forward_interval: nil,
        carried_emitter_transform: nil,
        signed_assent: nil,
        refusal:
          "Mouthing toward the Harbor retains the native Seat-back block. A separately appointed opened YT toward YT passage requires the moving Seat Pan polygon, its own supported forward interval and the independently assenting receiver."
      }
    }
  end

  def context(build, geometry, owner, standing, cards) do
    %{
      revision: build,
      geometry_revision: geometry,
      owner_scope: FurnishingSurface.digest(:erlang.term_to_binary({owner, "bounded NINTH"})),
      turn: standing.turn,
      draft_digest: FurnishingSurface.digest(FurnishingSurface.read(cards)["text"])
    }
  end

  def read(params, current, registration) do
    with :ok <- guards(params, current),
         {:ok, phase} <- phase(params, current, registration.phase) do
      {:ok,
       Map.merge(phase, Map.take(current, [:revision, :geometry_revision, :turn, :draft_digest]))}
    end
  end

  defp guards(p, c) do
    cond do
      p["revision"] != c.revision -> {:error, :stale_revision}
      p["geometry_revision"] != c.geometry_revision -> {:error, :stale_geometry_revision}
      p["owner_scope"] != c.owner_scope -> {:error, :foreign_owner}
      p["turn"] != c.turn -> {:error, :stale_turn}
      p["draft_digest"] != c.draft_digest -> {:error, :stale_draft}
      p["chart"] not in ["A", "B"] -> {:error, :unregistered_chart}
      p["source"] != @phase_source -> {:error, :wrong_source}
      true -> :ok
    end
  end

  defp phase(%{"action" => action, "receiver" => receiver}, _, %{receiver: expected})
       when action in @case_ids and receiver != expected,
       do: {:error, :wrong_receiver}

  defp phase(%{"action" => "pending"}, _current, _source),
    do: {:ok, %{phase: "pending", opened: false}}

  defp phase(%{"action" => "horn", "already_rolled" => true}, _, _), do: {:error, :duplicate_roll}

  defp phase(
         %{
           "action" => action,
           "elected" => true,
           "pending" => true,
           "receiver" => receiver
         },
         _,
         %{receiver: receiver} = source
       )
       when action in ["opening", "horn"] do
    {:ok,
     %{
       phase: if(action == "horn", do: "horn-refused", else: "opening-refused"),
       opened: false,
       rolled: false,
       source: source.source,
       limit:
         "The post-opening Seat Pan polygon or changed finite ray path and signed receiving ASSENT are unregistered. The independent fixed Light misses the closed face. RE-SOUNDING needs the same asymmetric Letter on the assenting Tuple Ship monitor."
     }}
  end

  defp phase(%{"action" => action}, _, _) when action in ["opening", "horn"],
    do: {:error, :missing_election_or_assent}

  defp phase(_, _, _), do: {:error, :unregistered_phase}

  defp card(label, source, point, short, longer) do
    %{
      label: label,
      source: source,
      anchor: point,
      signed: signed(point),
      short: short,
      noticing: longer,
      relief: "Exterior NINTH · mounted Cylinder label surface unregistered"
    }
  end

  defp signed(point), do: %{a: point, b: chart(point, "B")}
  defp chart(point, side), do: CardRelationings.point(point, side)

  defp finite(ray, corners) do
    origin = chart(ray.origin, "B")

    direction =
      MaterialRibbon.sub(chart(MaterialRibbon.add(ray.origin, ray.direction), "B"), origin)

    %{
      a: ray,
      b: %{
        origin: origin,
        direction: direction,
        hit:
          ProjectioningManifold.incidence(Enum.map(corners, &chart(&1, "B")), origin, direction)
      }
    }
  end

  defp alongside do
    arc = SnailBody.reference_arc()

    samples =
      Enum.map([96, 108, 120], fn i ->
        frame = Enum.at(arc.samples, i)

        frame
        |> Map.put(:index, i)
        |> Map.put(:signed, signed(frame.point))
        |> Map.put(:wheel_contacts, contacts(frame.address, arc.length))
        |> Map.put(:local_camera, shoulder(frame))
      end)

    %{
      source: arc.version,
      sample_count: length(arc.samples),
      purchases: length(arc.purchases),
      stations: samples,
      interval: [hd(samples).address, List.last(samples).address],
      letter_rail:
        for id <- ["inscription-letter-18", "inscription-letter-19"] do
          id |> InscriptionResolution.curved_cage() |> Map.take(~w(id letter interval source))
        end,
      contacts: %{
        source: "docs/cob-alongside.md · historical four-wheel contact",
        axles: [-0.22, 0.22],
        sides: [-0.22, 0.22],
        radial_drop: 0.30
      },
      camera: %{
        source: "docs/cob-alongside.md · historical shoulder pose",
        behind: 1.35,
        up: 0.65,
        depression: 0.14,
        installed_transform: nil
      },
      remaining:
        "The local finite arc is addressed. The installed Tube, traveling Camera transform, coiling Meld and common closure axis are held."
    }
  end

  # The offsets belong to the historical ALONGSIDE rehearsal. This local frame has
  # no installed Tube or outer Camera transform.
  defp contacts(distance, length) do
    for {axle, prefix} <- [{-1, "rear"}, {1, "front"}],
        {side, suffix} <- [{-1, "left"}, {1, "right"}] do
      sample = SnailBody.arc_frame((distance + axle * 0.22) / length)

      contact =
        add(sample.point, add(scale(sample.radial, side * 0.22), scale(sample.binormal, -0.30)))

      %{
        id: prefix <> "-" <> suffix,
        source_frame: sample.address,
        point: signed(contact),
        center: signed(add(contact, scale(sample.binormal, 0.10)))
      }
    end
  end

  defp shoulder(frame) do
    origin = add(frame.point, add(scale(frame.tangent, -1.35), scale(frame.binormal, 0.65)))
    direction = unit(add(frame.tangent, scale(frame.binormal, -0.14)))
    zero_b = chart([0, 0, 0], "B")

    %{
      origin: signed(origin),
      direction: %{a: direction, b: MaterialRibbon.sub(chart(direction, "B"), zero_b)}
    }
  end

  defp affordmentings do
    [
      {"pending", "PENDING UN-BUTTONING", "SeventhStaging · pending Station 24",
       "Stage the local read before electing an opening."},
      {"horn", "RE-SOUNDING Horn", "HornTunneling.release/1 · signed 180°",
       "Opened finite path, directed Horn and same assenting Tuple Ship monitor remain held."},
      {"observation", "Observationing CLASP", "AtRestHarbor.read/1 · Harbor Bellows",
       "Read the Harbor. Signed Holding, scoped receiver and active ordinary CLASP are required for the act."},
      {"bell", "Bells, SESSIONING and Lanterning",
       "AtRestSounding · ordinary Selectioning; Workshop.Lanterning",
       "Read the separate occasion. Audible or mounted work needs its own consent, consumer and current source."},
      {"foot", "Foot-RESTING", "AtRestFootings.read/1 · prepared Footings 12 and 24",
       "The Footing has a separate addressed support comparison. Loaded contact and release remain held."},
      {"step", "RE-STEP", "TerminalBearinging.between/3 · receipt lineage",
       "Requires same Door, exact predecessor, supported receiver, explicit authority and a qualified receipt."},
      {"airplane", "Little RE-ZIPPERING Airplane",
       "TwoArrows.receipt/4 · tail/reZippering; TenthMaterial.SeventeenthTurn",
       "YT TOWARD XT FROM HERE and the XT Motor carry separate PINNING. UN-CLASPING FOR Seating leaves the material position held. Departure and post-RE-STEP steering-column locality require the signed mount and receipt."},
      {"reseat", "RE-SEATING", "OrdinaryFraming.admit/2 · same occupied Door",
       "A qualified re-entry and occupied same-Holding source are required."}
    ]
    |> Enum.map(fn {id, label, source, limit} ->
      %{id: id, label: label, source: source, limit: limit}
    end)
  end
end
