defmodule PublicSituationMachineTurnZero.Architecture.ResoundingReadiness do
  @moduledoc "Read-only issued and receiving references for the current Human Fashioning."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningLaw,
    ProjectioningManifold,
    ResoundingReceiver,
    ResponsiveApproach,
    TerminalBearinging,
    TheatreStanding,
    ThereHereRegard,
    TraversalingPurchase,
    TwoZeroLocalities
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @workshop "686e3f6207386ecbf9008106e1edee3f9e0aa760 · Weaving, PINNING and RE-SOUNDING"
  @receiving "6167f51d339917d943bf7f4957f1006118cec5b9 · SECOND XT Correspondencing"

  def bar(pivot) do
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    catalogue = law.catalogue
    letters = catalogue.letters

    %{
      pivot: pivot,
      source: catalogue.source,
      middle: Enum.at(letters, div(length(letters), 2)),
      extents: law.extent_correspondence,
      opening: Map.take(law.opening, [:address, :registered_boundary, :signed_open_faces]),
      mounting: nil
    }
  end

  def read(cards) do
    current = TheatreStanding.current_turn(cards)
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []
    medium = TraversalingPurchase.medium()
    valve = ClaspedSections.valve()

    retained = CollarRegistration.acquired(turns, current, "A")

    collar = retained || prospective_collar(cards)

    cup = collar && collar["cupToCollar"]
    receipt = current && current["reciprocalSuccession"]
    eye = receipt && receipt["priorEyeToTail"]
    carried = TerminalBearinging.read(cards)
    glass = TwoZeroLocalities.filed_glass(eye)
    [left, right] = Computatorium.reference().bar
    middle = Enum.zip_with(left, right, &((&1 + &2) / 2))

    %{
      source: @workshop,
      bar: bar(middle),
      continuity: continuity(carried, eye, glass),
      centered_receiver: ResoundingReceiver.read(carried, current, eye),
      cloth: %{
        disposition: cloth_disposition(retained, collar),
        valve: valve.flap.outline,
        native_through: get_in(collar || %{}, ["valve", "nativeThrough"]),
        seat_pan_margin: valve.native_margin,
        receiving: cup,
        pinning: get_in(collar || %{}, ["pinning"]),
        sacral: medium["sacral"],
        groundward: medium["groundward"],
        fitted_support: nil
      },
      steering_column: ProjectioningLaw.steering_column("A"),
      twist: twist_read(carried),
      wharf: wharf(cards, medium),
      pending_unbuttoning:
        "RE-SOUNDING affords this presentation. Buttoning keeps its existing election."
    }
  end

  @doc "Read the existing roll comparison without constructing unrelated Sounding panels."
  def twist(cards), do: twist_read(TerminalBearinging.read(cards))

  defp twist_read(carried) do
    %{
      degrees: 180,
      own_ship: "Furnish UP OVER the Observationing Harbor · XT TO XT Regarding",
      reciprocal: "Read the elected approaching presentation · YT TOWARD YT TOWARD HERE",
      direction: "XT TOWARD YT FROM LEFT TO RIGHT",
      recipient_source: @receiving,
      receiving_axis: carried && axis(carried),
      midpoint_comparisons: carried && orientations(carried),
      applied: false,
      signed_intermediate_handoff: nil,
      supported_cup: nil
    }
  end

  defp wharf(cards, medium) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
    cup = medium["soundCup"]
    from_seat = sub(cup, body["seat"])
    cylinder = ResponsiveApproach.source()["cylinder"]

    %{
      seated: %{
        seat: body["seat"],
        sacral: body["sacral"],
        eye: body["eye"],
        light: body["light"],
        cup: cup,
        cup_source: medium["source"],
        from_seat: from_seat,
        along_regarding: dot(from_seat, body["eye"]["direction"])
      },
      cylinder: Map.take(cylinder, ~w(id source threshold)),
      e: ThereHereRegard.opening().e,
      direction:
        "Projectioning THROUGH the local Cylinder through E TOWARD the ENCOUNTERINGMENTING Wharf",
      receiving: AtRestRestep.wharf_receiving(),
      installed_crossing: nil
    }
  end

  @doc "Read the Cup and successive retained Cupping registrations at the current Horn occurrence."
  def cupping(cards, preceding) do
    course = TraversalingPurchase.course(cards) || %{}
    turns = course["turns"] || []
    medium = TraversalingPurchase.medium()

    retained =
      with %{"index" => ^preceding, "ship" => holding} <- List.last(turns),
           true <- is_binary(holding) and holding == course["ship"] do
        for %{"ship" => ^holding, "index" => index} = turn <- Enum.take(turns, -2),
            %{"cupToCollar" => cloth, "openedAt" => opening} <-
              [CollarRegistration.acquired(turns, turn, "A")] do
          %{
            turn: index,
            opened_at: opening,
            sail_cloth: cloth["sailclothSource"],
            bearing: cloth["signedDegrees"],
            projected_footing:
              Map.take(turn["footingCorrespondence"] || %{}, ~w(section index receiving))
          }
        end
      else
        _ -> []
      end

    %{
      prepared: %{cup: medium["soundCup"], source: medium["source"]},
      retained: retained,
      oag: nil,
      qualified_resounding: nil,
      operative_tone: nil,
      observationing_bell: nil
    }
  end

  defp cloth_disposition(nil, nil), do: "filed source comparison"
  defp cloth_disposition(nil, _), do: "prepared comparison"
  defp cloth_disposition(_, _), do: "retained signed comparison"

  defp prospective_collar(%{"views" => %{"A" => %{}}} = cards) do
    CollarRegistration.prospective(
      FurnishingSurface.ordinary_proposal(cards),
      %{"nativePin" => Computatorium.reference().ground, "collar" => nil},
      "A"
    )
  end

  defp prospective_collar(_), do: nil

  defp axis(transfer) do
    native = ProjectioningManifold.bearing_axis()

    %{
      a: %{origin: transfer.charts["A"].head, direction: native},
      b: %{
        origin: transfer.charts["B"].head,
        direction:
          sub(CardRelationings.point(native, "B"), CardRelationings.point([0, 0, 0], "B"))
      }
    }
  end

  defp orientations(transfer) do
    axes = axis(transfer)

    for {chart, selected} <- [{"A", axes.a}, {"B", axes.b}], into: %{} do
      [u | _] = transfer.charts[chart].head_basis

      {chart,
       %{
         original: u,
         positive_midpoint: RoomRibbon.rotate(u, selected.direction, :math.pi() / 2),
         negative_midpoint: RoomRibbon.rotate(u, selected.direction, -:math.pi() / 2),
         inverse_residual:
           u
           |> RoomRibbon.rotate(selected.direction, :math.pi())
           |> RoomRibbon.rotate(selected.direction, -:math.pi())
           |> sub(u)
           |> norm()
       }}
    end
  end

  defp continuity(nil, _eye, _glass), do: nil

  defp continuity(transfer, eye, glass) do
    Map.take(transfer, [:terminal, :head, :terminal_address, :head_address, :road, :charts])
    |> Map.merge(%{eye: eye, glass: glass})
  end
end
