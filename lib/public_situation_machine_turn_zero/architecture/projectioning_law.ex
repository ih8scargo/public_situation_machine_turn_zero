defmodule PublicSituationMachineTurnZero.Architecture.ProjectioningLaw do
  @moduledoc """
  The native acceptance read for CI-085 and CI-086. An authored Letter register
  and prepared geometric comparison furnish Regarding. Installed Projectioning
  requires the signed operands named in the binding Human appointment.
  """

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    AtRestNativeIII,
    CardRelationings,
    HarborMouthing,
    ProjectioningLawU13,
    ProjectioningManifold,
    VolumetricStanding,
    HornTunneling,
    InscriptionResolution
  }

  alias PublicSituationMachineTurnZero.Workshop.RailRecovery

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "37c049fd798ce9bf1016d5070f3accc5de9d3247"
  @inscription "THE PUBLIC SITUATION MACHINE"
  @glyphs String.graphemes(String.replace(@inscription, " ", ""))
  @mouthing_authority "50413a6d8308522dba4876ce8d1e9ddd88879d1f"
  @horn_authority "4bcd4d0180da2cafabc1685317a598f3e92c5944"
  @steering_source "docs/architecture/inspectioning/machine-atlas/third/standing-witness.json"
  @steering_path Path.expand("../../../" <> @steering_source, __DIR__)
  @external_resource @steering_path
  @steering @steering_path |> File.read!() |> Jason.decode!() |> Map.take(~w(wheel horn bore))

  def read(phase), do: read(phase, InscriptionResolution.letters())

  def read(phase, source_letters) do
    catalogue = catalogue(source_letters)

    %{
      authority: @authority,
      obligations: ["CI-085", "CI-086"],
      catalogue: catalogue,
      u13: ProjectioningLawU13.read(catalogue, source_letters),
      opening: %{
        address: [18, 19],
        registered_boundary: 18 / 25,
        signed_open_faces: nil,
        phase: phase.opened_yt_toward_yt,
        clear_forward_line: nil
      },
      extent_correspondence: extent_correspondence(catalogue),
      half_turn: %{
        degrees: 180,
        moving_axis: nil,
        intermediate_normal: nil,
        receiving_assent: nil
      },
      gallery: %{transform: "Rail Line only", signed_cage_mount: nil}
    }
  end

  @doc "Read the appointed center and equal-unit trial alongside the unset installed measure."
  def extent_correspondence(catalogue) do
    comparison =
      with %{letters: letters, geometry: %{refused: []}} <- catalogue,
           %{id: "inscription-letter-13", glyph: "U"} = center <- Enum.at(letters, 12) do
        by_letter =
          Map.new(letters, fn %{id: id, index: index} ->
            {id,
             %{
               civic_ordinal: index,
               displayed_ordinal: index + 1,
               letter_boundaries: [index - 1, index],
               trial_bar_boundaries: [index - 0.5, index + 0.5]
             }}
          end)

        %{
          appointment: "3d95ebaecccdcea6a15af3e402ea19dd275c739c · ZEROETH and TWO",
          source: catalogue.source,
          qualification: :equal_unit_trial,
          original: center.id,
          letter_center: 12.5,
          bar_center: 13,
          normalized_center: 0.5,
          bar_interval: [0, 26],
          letter_interval_on_bar: [0.5, 25.5],
          end_halves: [[0, 0.5], [25.5, 26]],
          offset: 0.5,
          addresses: by_letter
        }
      else
        _ -> nil
      end

    %{
      bar_extents: 26,
      letter_extents: 25,
      reserved_projectioning: 1,
      ordered_signed_measure: nil,
      comparison: comparison,
      required: %{
        source:
          "ProjectioningLaw · ordered extent; same original U13 and finite Projectioning Square",
        trigger: "Appoint the measured same-origin bearing and qualifying receiver.",
        evidence:
          "Signed Bar and Letter endpoints, unit calibration, perpendicular Square axes, held center, finite incidence, receiver and inverse in A and B."
      }
    }
  end

  @doc "Furnish independent installed requirements and validated, bounded native witnesses."
  def requirement_status(law, chart) do
    with :ok <- require_registered_sources(law) do
      workshop =
        case ProjectioningLawU13.project_workshop(law.u13, chart) do
          {:ok, evidence} ->
            %{
              standing: :qualified_in_scope,
              evidence: Map.take(evidence, [:scope, :source, :forward, :reverse])
            }

          {:error, refusal} ->
            %{standing: :refused, refusal: refusal}
        end

      %{
        catalogue: :registered,
        obligations:
          Enum.map(installed_obligations(), fn {id, required} ->
            %{
              id: id,
              installed: :unbound,
              required: required,
              bounded: if(id == :u13_return, do: workshop)
            }
          end)
      }
    else
      {:error, reasons} ->
        %{
          catalogue: :refused,
          refusal: reasons,
          obligations:
            Enum.map(installed_obligations(), fn {id, required} ->
              %{id: id, installed: :refused, required: required, bounded: nil}
            end)
        }
    end
  end

  @doc "Require native source identity before evaluating the incomplete installed qualification."
  def require_integrated(law) do
    with :ok <- require_registered_sources(law), do: integrated_requirements()
  end

  @doc "Execute the bounded U13 Workshop projection in the current signed chart."
  def workshop_projection(law, chart) do
    with :ok <- require_registered_sources(law) do
      ProjectioningLawU13.project_workshop(law.u13, chart)
    end
  end

  @doc "Resolve one exact signed Rail contact inside the retained SIX Landinging."
  def six_local_projection(rail, screen, chart) when chart in ~w(A B) do
    native = &CardRelationings.native_point(&1, chart)
    %{"landinging" => landing, "sourceRevision" => revision} = VolumetricStanding.registration()
    [lower_from, lower_toward, _, upper_from] = screen
    normal = unit(cross(sub(lower_toward, lower_from), sub(upper_from, lower_from)))

    stops =
      rail
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.with_index()
      |> Enum.flat_map(fn {[p, q], index} ->
        {from, toward} = if chart == "A", do: {p, q}, else: {q, p}

        with %{inside: true, parameter: t} = hit <-
               ProjectioningManifold.incidence(screen, from, sub(toward, from)),
             true <- t > 0 and t < 1,
             [x, y, z] = point <- native.(hit.point),
             [cx, bottom, cz] <- landing["base"],
             [_, top, _] <- landing["top"],
             radial = norm([x - cx, z - cz]),
             clearance = landing["diameter"] / 2 - radial,
             true <- y > bottom and y < top and clearance > 0,
             %{inside: true} = recovered <-
               ProjectioningManifold.incidence(
                 Enum.map(screen, native),
                 native.(toward),
                 sub(native.(from), native.(toward))
               ),
             inverse = norm(sub(point, recovered.point)),
             true <-
               inverse < 1.0e-9 and abs(t + recovered.parameter - 1) < 1.0e-9 and
                 abs(hit.signed + recovered.signed) < 1.0e-9 do
          [
            %{
              segment: [index, index + 1],
              directed_rail: [from, toward],
              hit: hit,
              ordered_receiver_normal: normal,
              oncoming_receiver_normal: if(hit.signed < 0, do: normal, else: scale(normal, -1)),
              return_a: recovered,
              inverse_residual: inverse,
              radial_clearance: clearance,
              height: y - bottom
            }
          ]
        else
          _ -> []
        end
      end)

    case stops do
      [stop] ->
        {:ok,
         Map.merge(stop, %{
           law: "SIX · local computational Resolutioning",
           scope: "Regarding",
           chart: chart,
           landinging_source: landing["source"],
           landinging_revision: revision
         })}

      _ ->
        {:error, "SIX needs one reciprocal interior Rail contact within the retained Landinging."}
    end
  end

  defp require_registered_sources(%{catalogue: %{refusal: refusal}}), do: {:error, [refusal]}

  defp require_registered_sources(%{catalogue: %{letters: [_ | _]}, u13: %{refusal: refusal}}),
    do: {:error, [refusal]}

  defp require_registered_sources(%{catalogue: %{letters: [_ | _]} = catalogue, u13: u13}) do
    if ProjectioningLawU13.registered?(u13) do
      require_catalogue_geometry(catalogue)
    else
      {:error,
       [
         "The exact appointed U13 CENTER, two UPSTANDING tines, ZEROETH Bearing and signed Return are required."
       ]}
    end
  end

  defp require_registered_sources(%{catalogue: %{letters: [_ | _]}}),
    do: {:error, ["The appointed U13 geometric offices are unregistered."]}

  defp require_registered_sources(_),
    do: {:error, ["The ordered native letter catalogue is required."]}

  defp require_catalogue_geometry(%{geometry: %{refused: []}}), do: :ok

  defp require_catalogue_geometry(%{geometry: %{refused: [_ | _] = ids}}),
    do: {:error, ["The authored Cage geometry differs at " <> Enum.join(ids, ", ") <> "."]}

  defp require_catalogue_geometry(_),
    do: {:error, ["The authored Cage geometry registration is required."]}

  defp integrated_requirements do
    {:error, Enum.map(installed_obligations(), &elem(&1, 1))}
  end

  defp installed_obligations do
    [
      {:ordered_extent,
       "Exact ordered Bar section bounds and signed 26-to-25 extent correspondence."},
      {:finite_opening,
       "Finite opened N18/M19 stock faces, directed line and clear forward sweep through both solids and supports."},
      {:half_turn,
       "Signed moving half-turn trajectory, receiving face and the same identified Letter with ASSENT."},
      {:gallery_mount,
       "Signed Cage-to-Gallery mount tied to the exact originating custody and same receiver."},
      {:u13_return,
       "Mounted U13 maximum UP height, two UPSTANDING tines, CENTER, ZEROETH Bearing and finite FROM CENTER Return TOWARD HERE."}
    ]
  end

  @doc "Read the appointed block with the positive Harbor Regard in each existing chart."
  def harbor_mouthing(%{harbor: harbor}, phase, cards) do
    {source, from, mouth} = HarborMouthing.inlet_mark()
    [gauge_from, gauge_toward] = harbor.gauge.section
    [entry, exit] = harbor.gauge.seat_back
    segment = sub(gauge_toward, gauge_from)
    blocked = Enum.map([entry, exit], &add(gauge_from, scale(segment, &1)))
    gauge = AtRestTableGauge.gauge()

    charts =
      Map.new(["A", "B"], fn face ->
        project = &CardRelationings.point(&1, face)
        registered = HarborMouthing.read(cards, face)
        restored = mouth |> project.() |> CardRelationings.native_point(face)

        {face,
         %{
           chart: face,
           regarding: %{
             available: harbor.four.center.inside && harbor.four.center.parameter > 0,
             from: project.(from),
             mouth: registered["inlet"],
             inverse_residual: norm(sub(mouth, restored)),
             finite_four: %{
               source: harbor.four.source_id,
               forward_parameter: harbor.four.center.parameter,
               point: project.(harbor.four.center.point),
               exterior_uv: harbor.four.off_face.uv
             },
             appointment_occasion: registered["occasion"]
           },
           passage: %{
             standing: "REFUSED",
             signed_block: Enum.map(blocked, project),
             gauge_section: Enum.map([gauge_from, gauge_toward], project),
             interval: [entry, exit],
             extent: norm(sub(List.last(blocked), hd(blocked))),
             seat_pan_margin: phase.margin,
             closed_light: phase.closed_light[if(face == "A", do: :a, else: :b)].hit,
             opened_polygon: phase.opened_yt_toward_yt.moving_pan_polygon
           }
         }}
      end)

    %{
      authority: @mouthing_authority,
      source: source,
      gauge: %{title: gauge.title, source: gauge.source},
      regard: "Mouthing TOWARD THIS ONE OBSERVATIONING HARBOR FROM HERE",
      refusal:
        "The Gauge section crosses the native Seat-back block. Physical passage and the closed-phase Light refuse. Any separately appointed passage requires its own finite qualification.",
      charts: charts
    }
  end

  @doc "Use the retained Rail curve and both original prepared hands without assigning the physical hand."
  def horn_trials do
    source = InscriptionResolution.model()

    Map.new([-1, 1], fn hand ->
      ribbon = RailRecovery.ribbon(source, hand)

      trace =
        Enum.map(ribbon.twist, fn station ->
          station
          |> Map.take([:purchase, :point, :tangent, :normal, :left, :right])
          |> Map.put(:degrees, station.roll * 180 / :math.pi())
        end)

      {hand,
       %{
         source: ribbon.source,
         frame: "N18/M19 prepared Ribbon source coordinates",
         id: ribbon.id,
         head: ribbon.head,
         tail: ribbon.tail,
         signed_hand: hand,
         appointed_hand: ribbon.appointed_handedness,
         trace: trace,
         clearance: ribbon.clearance.status
       }}
    end)
  end

  def steering_column(chart) when chart in ["A", "B"] do
    %{
      source: @steering_source,
      endpoints:
        Enum.map([@steering["wheel"], @steering["horn"]], &CardRelationings.point(&1, chart)),
      bore_radius: @steering["bore"],
      mount: nil,
      signed_ribbon_to_column: nil
    }
  end

  def horn_regarding(trials, phase, cards, chart, %{"ship" => ship, "hand" => hand})
      when ship in ["own", "approaching"] and hand in [-1, 1] and chart in ["A", "B"] do
    reference = &CardRelationings.point(&1, chart)
    retained = AtRestNativeIII.locative_receipts(cards)
    earlier = retained.first
    later = retained.successor
    reading = HornTunneling.read(cards, chart)

    {:ok,
     %{
       authority: @horn_authority,
       chart: chart,
       ship: ship,
       steering_column: steering_column(chart),
       ribbon: if(ship == "approaching", do: trials[hand]),
       n18_m19: [18, 19],
       receiving: %{
         source: phase.receiver,
         prepared_face: Enum.map(phase.receiver_footprint, reference),
         prepared_normal: sub(reference.(List.last(phase.receiver_basis)), reference.([0, 0, 0])),
         own_ship_reference: "ZERO,ZERO",
         approaching: "FROM OVER ACROSS THERE TOWARD HERE",
         physical_face: nil,
         assent: nil
       },
       held: %{
         first_occasion: earlier && earlier.sequence,
         successor_occasion: later && later["occasion"],
         native_horn_elected: is_map(reading["source"])
       },
       consequential:
         "RE-SOUNDING remains REFUSED until the signed moving axis, receiving face, finite transfer and same-Letter ASSENT are registered."
     }}
  end

  def horn_regarding(_, _, _, _, _),
    do:
      {:error,
       "Elect the Human's own Tuple Ship or a signed PRETEND hand for the approaching Tuple Ship."}

  def horn_release(_phase, %{"already_rolled" => true}),
    do: {:error, "The same Letter refuses a duplicate roll."}

  def horn_release(%{receiver: receiver}, %{
        "receiver" => receiver,
        "ship" => "approaching",
        "hand" => hand
      })
      when hand in [-1, 1],
      do:
        {:error,
         "RE-SOUNDING refused. Recover the actual signed hand, steering-column mount, finite opened phase and the same asymmetric Letter on the independently assenting receiving Monitor."}

  def horn_release(%{receiver: receiver}, %{"receiver" => receiver}),
    do:
      {:error,
       "The Human's own Tuple Ship or an unregistered hand refuses approaching RE-SOUNDING."}

  def horn_release(_, _),
    do: {:error, "The Horn refuses the wrong receiving locality."}

  def u13(source_letters) when is_list(source_letters),
    do: ProjectioningLawU13.read(catalogue(source_letters), source_letters)

  defp catalogue_geometry(source_letters) do
    fields = ~w(id index letter word relations samples)

    refused =
      Enum.zip(source_letters, InscriptionResolution.letters())
      |> Enum.reject(fn {submitted, filed} ->
        Map.take(submitted, fields) == Map.take(filed, fields)
      end)
      |> Enum.map(fn {_, filed} -> filed["id"] end)

    %{standing: if(refused == [], do: "REGISTERED", else: "REFUSED"), refused: refused}
  end

  def catalogue(source_letters) when is_list(source_letters) do
    identities =
      source_letters
      |> Enum.with_index(1)
      |> Enum.map(fn {letter, index} ->
        samples = letter["samples"] || []

        interval =
          Enum.map([List.first(samples), List.last(samples)], fn sample ->
            if is_number(sample && sample["purchase"]), do: sample["purchase"] / 25
          end)

        %{id: letter["id"], glyph: letter["letter"], index: index, interval: interval}
      end)

    valid =
      length(identities) == length(@glyphs) &&
        Enum.zip_with(identities, @glyphs, fn letter, glyph ->
          letter.id == "inscription-letter-#{letter.index}" && letter.glyph == glyph &&
            letter.interval == [(letter.index - 1) / 25, letter.index / 25]
        end)
        |> Enum.all?()

    if valid do
      %{
        inscription: @inscription,
        source: "civic-registration.json#/registration/inscription/letters",
        letters: identities,
        geometry: catalogue_geometry(source_letters)
      }
    else
      %{
        refusal:
          "The ordered native 25-letter Cage with inaugural THE and N18/M19 adjacency is required."
      }
    end
  end
end
