alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestBodilySection,
  AtRestEncompassing,
  AtRestOnOn,
  AtRestScene,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  ConjointDiorama,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  OriginatingStanding,
  ProjectioningManifold,
  SeatEqualization,
  StringingStanding,
  TraversalingPurchase,
  TwoArrows,
  VolumetricStanding
}

command = fn cards, event, arguments ->
  {:ok, result} = CardMotor.command(cards, :ft, event, arguments)
  result
end

holding = "bill-fifteen-detached-mixing"
cards = CardMotor.initial()
aboard = command.(cards, "ordinary_aboard", %{"holding" => holding})
drafted = command.(aboard, "ordinary_text", %{"text" => "TEST STRING", "turn" => "0"})
proposal = FurnishingSurface.ordinary_proposal(drafted)
road = FurnishingSurface.road_registration(proposal)
tail = HeadTailRegistration.read(proposal, road, nil)
arrows = TwoArrows.prepare(proposal, road, nil)
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

encompassing =
  AtRestEncompassing.read(drafted, %{
    instrument: AtRestOnOn.instrument(sources),
    subject: %{
      tail: tail["tail"],
      revision: proposal["draftDigest"],
      pocket: proposal["pocket"],
      address: proposal["address"],
      turn: proposal["from"]
    }
  })

medium = TraversalingPurchase.medium()
origin = OriginatingStanding.read()
threshold = CardThreshold.source()
world = Computatorium.native_world()
volume = VolumetricStanding.registration()
stringing = StringingStanding.read(volume["axial"], volume["crossing"], nil)
reliable = ProjectioningManifold.reliable()
valve = ClaspedSections.valve()
seam = hd(hd(threshold["seam"]["halfSections"])["path"])
sources_of_six = [threshold: seam, harbor: reliable["guide"]["origin"]]

[b_origin, bx, by, bz] =
  for p <- [[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]],
      do: CardRelationings.point(p, "B")

cages = InscriptionResolution.curved_cages()
[cage_first, cage_last] = [hd(cages), List.last(cages)]
collar = ClaspedSections.gallery_passage()
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])

IO.puts(
  Jason.encode!(%{
    executable: String.trim(sha),
    b_origin: b_origin,
    b_unit_points: [bx, by, bz],
    medium:
      Map.take(
        medium,
        ~w(groundward seat sacral hips eye projectioning needle soundCup machinePiece gimbalizing)
      ),
    body: %{
      a:
        EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
        |> Map.take(~w(eye light seat sacral hips hipSections)),
      b:
        EmbodiedRegarding.read(0, "monitorPlane", nil, "B")
        |> Map.take(~w(eye light seat sacral hips hipSections)),
      origin: origin["human"],
      landmarks: origin["charts"]["A"]["landmarks"],
      voice_to_cage: origin["p1"],
      air: SeatEqualization.read(cards)["airCourse"]
    },
    world: %{
      axle: world["stock"]["cb:square-axle"]["bounds"],
      seat: world["stock"]["cb:seat"]["bounds"],
      seat_back: world["stock"]["cb:seat-back"]["bounds"],
      crosses: reliable |> Map.take(~w(guide seam here)),
      table: volume["table"] || world["stock"]["cb:table"],
      xt: Enum.find(Computatorium.registration().inscriptions, &(&1.id == "xt-to-xt")).points
    },
    six:
      Map.new(sources_of_six, fn {id, point} ->
        {id, AnchoredProjectioning.tongue(point, medium["seat"])}
      end),
    valve: valve,
    unqualified_valve_request: elem(ConjointDiorama.open_valve(drafted, holding), 1),
    gallery: collar,
    table_route: ClaspedSections.table("A"),
    up_one_half: Computatorium.ordinary_road_measures(road),
    chamber_bounds: [[2.6, 0.12, -3.4], [3.4, 0.85, -2.6]],
    pan_read: %{
      boundary: ClaspedSections.seat_pan(valve.references["Pan axle underside"], "A"),
      above: ClaspedSections.seat_pan(valve.flap.site, "A"),
      reverse: ClaspedSections.seat_pan(valve.flap.site, "B")
    },
    needle: threshold["tongue"]["needle"],
    pinning: AtRestBodilySection.pinning(),
    unvanishing: %{
      civic:
        Map.take(
          CivicInstrument.source()["registration"]["cob"],
          ~w(point registeredAddress filing)
        ),
      embodied: stringing["unVanishing"],
      axial:
        Map.take(
          stringing["axialPresentation"],
          ~w(crossing tableInverseResidual fittedAssembly embodiedToAxialTransform)
        )
    },
    prepared: %{
      head_tail: tail,
      two_arrows: Map.take(arrows, ~w(head tail receipt acquisition)),
      ordinary: Map.take(proposal, ~w(from pocket address draftDigest)),
      native_letters: Enum.map(cages, &Map.take(&1, ~w(id letter index word interval source))),
      first_cage: Map.take(cage_first["native"], ~w(from toward glyph leadingToe trailingToe)),
      last_cage: Map.take(cage_last["native"], ~w(from toward glyph leadingToe trailingToe)),
      active:
        Map.take(encompassing, [
          :eye,
          :light,
          :relations,
          :held,
          :tail,
          :projection,
          :mount,
          :scan_receipt,
          :landing_receipt,
          :inherited_entry,
          :from_here
        ]),
      active_letters:
        Enum.map(encompassing.letters, &Map.take(&1, [:authored_interval, :toes, :glyph]))
    }
  })
)
