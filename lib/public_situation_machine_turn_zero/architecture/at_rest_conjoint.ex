defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjoint do
  @moduledoc "One read-only NINTH Regard of the native Groundward apparatus and the held authored occasion."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestAxleSection,
    AtRestBodilySection,
    AtRestNativeIII,
    BoundedStageOne,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    ConstitutionalAlignment,
    FurnishingSurface,
    HelicalNext,
    NinthPerch,
    ProjectioningLaw,
    RoundaboutRegarding,
    ResponsiveApproach,
    TheatreStanding,
    TraversalingPurchase,
    TunnelingReference,
    TwoZeroLocalities,
    UpstandingRegarding
  }

  alias PublicSituationMachineTurnZero.Grounding.Resources

  @authority "2616907bbdabf92cdf5fbf7cc8e45f71d0cf933f"
  @copper "docs/string-ribbon-workshop-reconciliation-2026-11-12.md"
  @medium "TraversalingPurchase.medium/0"

  def file_origin(cards, reading) do
    case {get_in(FurnishingSurface.read(cards), ["draftSource"]), reading} do
      {%{"descriptor" => descriptor, "path" => path}, _} ->
        {:authored, descriptor, path}

      {_, %{file: %{} = descriptor, path: path}} ->
        {:regarded, descriptor, path}

      _ ->
        nil
    end
  end

  def acquired_file_origin(cards) do
    with %{"scope" => scope, "folder" => folder} = descriptor <-
           get_in(TheatreStanding.current_turn(cards), [
             "reciprocalSuccession",
             "ordinaryResource"
           ]),
         {:ok, path} <- folder_path(scope, folder, []) do
      {:acquired, descriptor, path}
    else
      _ -> nil
    end
  end

  defp folder_path(scope, scope, path), do: {:ok, path}

  defp folder_path(scope, folder, path) do
    with %{"parent" => parent} when is_binary(parent) <- Resources.folder(scope, folder),
         false <- folder in path do
      folder_path(scope, parent, [folder | path])
    else
      _ -> :error
    end
  end

  def read(cards, sources, chart, groundward, basis, phase_context) when chart in ["A", "B"] do
    current = TheatreStanding.current_turn(cards)
    approach = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    reference = UpstandingRegarding.source(cards, approach)
    body = AtRestBodilySection.read()
    medium = TraversalingPurchase.medium()
    [seam | _] = hd(CardThreshold.source()["seam"]["halfSections"])["path"]
    reliable_six = AnchoredProjectioning.tongue(seam, body.seat)
    phase = BoundedStageOne.phase_registration(sources)
    valve = ClaspedSections.valve()
    waistband = AtRestBodilySection.waistband()
    computing = TwoZeroLocalities.read("computering", chart, cards)
    native_computing = TwoZeroLocalities.read("computering", "A", cards)
    table = FurnishingSurface.ordinary_table(cards)
    alignment = ConstitutionalAlignment.read(cards, chart)
    native_collar = collar(cards, current, "A")
    signed_collar = if(chart == "A", do: native_collar, else: collar(cards, current, "B"))
    tunnel = TunnelingReference.read(AtRestNativeIII.locative_receipts(cards), chart)
    perch = NinthPerch.read()
    %{from: reciprocal_from, toward: reciprocal_toward} = perch.optics.reciprocal_eye
    placed = RoundaboutRegarding.read(basis.roundabout, chart)
    {:error, missing} = ProjectioningLaw.require_integrated(ProjectioningLaw.read(phase))
    {:error, onward} = HelicalNext.onward(cards)

    %{
      authority: @authority,
      chart: chart,
      material: material(current, reference, chart, alignment, cards["piece"]),
      groundward: groundward,
      reliable_six: reliable_six,
      computing: computing,
      collar: signed_collar,
      optical: %{
        closed_eye: phase.closed_eye,
        closed_light: phase.closed_light,
        opened: phase.opened_yt_toward_yt
      },
      phase: %{
        posture: FurnishingSurface.standing_posture(cards),
        source: phase.source,
        pending: pending(phase, phase_context, chart),
        pan_margin: phase.margin
      },
      route: %{
        tunnel: tunnel,
        gallery: signed(ClaspedSections.gallery_passage(), chart),
        helical: Map.take(placed, [:spatial_source, :quarters, :junction])
      },
      regarding: %{reciprocal_from: reciprocal_from, reciprocal_toward: reciprocal_toward},
      sections:
        sections(
          sources,
          body,
          medium,
          valve,
          waistband,
          native_computing,
          table,
          native_collar,
          placed,
          reference,
          chart
        ),
      held: [
        %{
          office: "Fourth Leg and Foot-Restinging",
          source: body.source,
          required:
            "An attached FROM, receiving face and finite support. The File offset is a separate comparison.",
          evidence: %{contacts: body.feet, axle: AtRestAxleSection.read().stock}
        },
        %{
          office: "Valve, Collar and Sail Cloth",
          source: "ClaspedSections.valve/0 · CollarRegistration.acquired/3",
          required: "An attached Valve feed-through and observed loaded Cloth deformation.",
          evidence: %{
            installed: valve.installed_actuation,
            attachment: get_in(signed_collar, ["valve", "matchedAttachment"])
          }
        },
        %{
          office: "File, Tail and Camera",
          source: "UpstandingRegarding.source/2 · same acquired occasion",
          required:
            "The exact authored File, actual Tail PINNING and same-occasion Camera attachment and finite continuation.",
          evidence: %{camera_join: nil, fitted_tail: get_in(reference, ["tail", "fittedSupport"])}
        },
        %{
          office: "Bodily COB ONWARD",
          source: "HelicalNext.onward/1 · signed receiver",
          required: onward,
          evidence: %{entry: nil, roller_feet_and_line: nil, exit: nil}
        },
        %{
          office: "N18/M19 and RE-SOUNDING",
          source: "ProjectioningLaw.require_integrated/1 · CI-085/086/139",
          required: Enum.join(missing, " "),
          evidence: phase.opened_yt_toward_yt
        },
        %{
          office: "Hamburger RE-STEPPING",
          source: "TransverseRegarding.waistband/3 · Groundward Cylinder",
          required:
            "The intervening Squares, mutually signed incidence, a common Cylinder-to-NINTH frame and Door-to-Computer faces.",
          evidence: %{four_three_four_installed: nil, opened: false}
        }
      ]
    }
  end

  defp pending(phase, current, chart) do
    packet =
      Map.new(current, fn {key, value} -> {Atom.to_string(key), value} end)
      |> Map.merge(%{
        "action" => "pending",
        "chart" => chart,
        "source" => phase.source,
        "receiver" => phase.receiver
      })

    {:ok, pending} = BoundedStageOne.read(packet, current, %{phase: phase})
    Map.put(pending, :return, "PENDING UN-BUTTONING")
  end

  defp material(current, %{} = reference, chart, alignment, piece) do
    state = UpstandingRegarding.initial()

    state =
      if chart == "B",
        do: UpstandingRegarding.apply(reference, state, "grip", %{"token" => reference["token"]}),
        else: state

    reading = UpstandingRegarding.read(reference, state)
    road = reference["road"]

    %{
      standing: "Receipt-bound computational Regard",
      identity: reading["identity"],
      inscription: piece["text"],
      native_bearing: current["bearing"],
      purchase: alignment["purchase"],
      pin: reading["pin"],
      tail: reference["tail"],
      table: Map.take(reading["table"], ~w(source presented)),
      optical_roles: Map.take(reading["crossing"], ~w(source eye projection qualification)),
      redistribution:
        Enum.map([0, 0.5, 1], &AnchoredProjectioning.lettering_chart(road["path"], &1)),
      material_receipt:
        FurnishingSurface.digest(
          :erlang.term_to_binary(current["reciprocalSuccession"], [:deterministic])
        ),
      ordinary_resource:
        Map.take(
          current["reciprocalSuccession"]["ordinaryResource"] || %{},
          ~w(id source revision folder)
        )
    }
  end

  defp material(_, nil, _, _, _),
    do: %{standing: "Prepared native references · no signed material TURN"}

  defp collar(cards, current, chart) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []

    CollarRegistration.acquired(turns, current, chart) ||
      CollarRegistration.prospective(
        FurnishingSurface.ordinary_proposal(cards),
        %{
          "nativePin" => Computatorium.reference().ground,
          "collar" => nil
        },
        chart
      )
  end

  defp sections(
         sources,
         body,
         medium,
         valve,
         waistband,
         computing,
         table,
         collar,
         placed,
         reference,
         chart
       ) do
    fittings = medium["machinePiece"]["fittings"]
    [[first, second, third, fourth | _]] = fittings["sail"]

    [
      section(
        "machine-piece",
        "Constitutioning Human’s Machine Piece",
        @medium,
        Enum.map(fittings["collar"], &path/1) ++ [outline([first, second, third, fourth])]
      ),
      section("foot", "Groundward · Seat and Foot-Restinging", body.source, [
        path(body.axial_comparison),
        point(medium["sacral"])
      ]),
      section(
        "mixing",
        "Mixing Region and Valve",
        "ClaspedSections.valve/0 · signed native route",
        [
          path([valve.route.origin, valve.flap.site, valve.route.toward]),
          outline(valve.flap.outline)
        ]
      ),
      section(
        "computering",
        "Three Terrestrial Computering offices",
        "TwoZeroLocalities.read/3 · Eighteenth Filing",
        Enum.flat_map([computing[:real_pretend], computing[:pretend_pretend]], fn
          %{point: %{native: native}} -> [point(native)]
          _ -> []
        end)
      ),
      section(
        "tunnels",
        "Copper Tunnel and passaging references",
        @copper,
        [path(ClaspedSections.gallery_passage())] ++ shapes(sources["tunneling-reference"])
      ),
      section(
        "table",
        "Table and FIFTH Purchasing Surfacing",
        table["tableSource"] || sources["table"].source,
        [path(table["tablePath"])]
      ),
      section(
        "sail",
        "Collar and four Sail Cloth purchases",
        "CollarRegistration · /piece/fittings/sail/0/0–3",
        cloth_geometry(collar)
      ),
      section(
        "gallery",
        "ROUNDABOUT Gallery",
        sources["gallery-floor"].source,
        shapes(sources["gallery-floor"]) ++ [path(Enum.map(placed.stations, & &1.a))]
      ),
      section(
        "waistband",
        "Hamburger · WAISTBAND and retained curvature",
        waistband.sources.fold,
        [outline(waistband.outline), path(waistband.issued)]
      )
    ]
    |> Kernel.++(material_geometry(reference))
    |> Enum.map(fn section ->
      %{
        section
        | geometry:
            Enum.map(section.geometry, fn shape ->
              Map.put(shape, :signed, signed(shape.points, chart))
            end)
      }
    end)
  end

  defp material_geometry(nil), do: []

  defp material_geometry(%{"road" => road, "pin" => %{"point" => pin}}) do
    [
      section("authored-road", "Acquired Road and retained PINNING", road["registration"], [
        path(road["path"]),
        point(pin)
      ])
    ]
  end

  defp cloth_geometry(%{
         "cupToCollar" => %{"transported" => [_ | _] = points, "collar" => center}
       }),
       do: [outline(points), point(center)]

  defp cloth_geometry(_), do: []

  defp section(id, name, source, geometry),
    do: %{id: id, name: name, source: source, geometry: geometry}

  defp path(points), do: %{points: points, kind: :line}
  defp outline(points), do: %{points: points, kind: :face}
  defp point(center), do: %{points: [center], kind: :point}
  defp shapes(thing), do: Enum.map(thing.shapes, &Map.take(&1, [:kind, :points]))
  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
