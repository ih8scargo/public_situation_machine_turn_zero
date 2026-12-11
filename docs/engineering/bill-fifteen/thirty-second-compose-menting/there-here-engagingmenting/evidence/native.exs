alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestAxleSection,
  AtRestBodilySection,
  AtRestFurnishing,
  AtRestGlass,
  AtRestScene,
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  OriginatingStanding,
  OutingProjection,
  ProjectioningManifold,
  RibbonOrientation,
  RibbonSection,
  StringingStanding,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.{
  LayeringZero,
  LayeringZeroSecuring,
  SnailBody,
  SnailWeave,
  SnailWeaveGeometry
}

alias PublicSituationMachineTurnZero.Grounding.Cabinet

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
reliable = ProjectioningManifold.reliable()
native_world = Computatorium.native_world()
volume = VolumetricStanding.registration()
stringing = StringingStanding.read(volume["axial"], volume["crossing"], nil)
seat = CardRelationings.source()["seat"]
threshold_source = hd(hd(CardThreshold.source()["seam"]["halfSections"])["path"])
chart_b = &CardRelationings.point(&1, "B")
source_axes = Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], chart_b)

return_paths =
  for {name, from} <- [
        {"CardMotor.threshold_yes", threshold_source},
        {"HarborGauge.read", reliable["guide"]["origin"]}
      ] do
    result = AnchoredProjectioning.tongue(from, seat)
    Map.merge(result, %{"consumer" => name, "pathB" => Enum.map(result["path"], chart_b)})
  end

{:ok, own_cards} =
  CardMotor.command(cards, :ft, "ordinary_aboard", %{"holding" => "detached-groundward"})

{:ok, drafted} =
  CardMotor.command(own_cards, :ft, "ordinary_text", %{"text" => "T", "turn" => "0"})

draft = FurnishingSurface.ordinary_proposal(drafted)
draft_road = FurnishingSurface.road_registration(draft)
glass = AtRestGlass.read(drafted)
cages = InscriptionResolution.curved_cages()
letters = InscriptionResolution.model()
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
standing = OriginatingStanding.read()
bobbining = AtRestFurnishing.read(sources, drafted)
body = SnailBody.model(SnailBody.new())
weave = SnailWeaveGeometry.model(SnailWeave.new())
layering = LayeringZero.model()
return_piece = Enum.find(layering.pieces, &(&1.id == "cob:return"))
terminal = List.last(hd(return_piece.paths))
securing = LayeringZeroSecuring.specimens(layering.center, layering.center, terminal)

sample_indices = [1, 3, 4, 9, 13, 18, 19, 25]

sampled_letters =
  for n <- sample_indices do
    entry = Enum.at(letters["letters"], n - 1)
    cage = Enum.at(cages, n - 1)

    %{
      source: Map.take(entry, ~w(id word index letter relations)),
      trial: [hd(entry["samples"]), List.last(entry["samples"])],
      native: Map.take(cage["native"], ~w(from toward leadingToe trailingToe ribbon))
    }
  end

historical =
  for face <- ["A", "B"], into: %{} do
    {face, RibbonOrientation.directed_history(face)}
  end

# Two synthetic tuple labels exercise the existing read-only scoped presentation.
# No Cabinet delivery, authenticated owner access, or material operation is invoked.
file = %{
  "holding" => "detached-origin",
  "turn" => 1,
  "reference" => "example-file/1",
  "material" => "example-piece/1"
}

receipt = %{
  "turn" => 1,
  "material" => "example-piece/1",
  "revision" => "example-revision/1",
  "road" => road
}

part = RibbonSection.section(road)["native"]
[x, y, z] = chart_b.(part["from"]["origin"])

view = %{
  "source" => "example-common-frame",
  "eye" => [x, y + 2, z],
  "basis" => [[-1, 0, 0], [0, 0, -1], [0, -1, 0]],
  "occluders" => []
}

grant = %{
  "origin" => "detached-origin",
  "audience" => "detached-receiver",
  "reference" => "example-file/1",
  "revision" => "example-revision/1",
  "comparison" => view
}

read = &OutingProjection.read(file, receipt, &1, &2, &3, &4)

{:ok, received} = read.(grant, "detached-receiver", "A", 0)
{:ok, pivoted} = read.(grant, "detached-receiver", "A", 24)
{:ok, returned} = read.(grant, "detached-receiver", "A", 0)
true = received == returned
nil = received["receipt"]
{:error, wrong} = read.(grant, "third-party", "A", 0)
{:error, missing_frame} = read.(Map.delete(grant, "comparison"), "detached-receiver", "A", 0)
{:error, stale} = read.(%{grant | "revision" => "earlier"}, "detached-receiver", "A", 0)

lanes = %{
  "personal" => %{"folder" => %{"id" => "detached-origin"}},
  "work" => %{"folder" => %{"id" => "detached-receiver"}}
}

{:error, no_horn} = Cabinet.incoming_horn(nil, "work", lanes, "example-file/1")

{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])

IO.puts(
  Jason.encode!(%{
    executable: String.trim(sha),
    world: %{
      chartBOrigin: chart_b.([0, 0, 0]),
      chartBUnitPoints: source_axes,
      axle: native_world["stock"]["cb:square-axle"]["bounds"],
      monitor: native_world["stock"]["cb:monitor"]["bounds"],
      glass: native_world["stock"]["cb:glass"]["bounds"],
      seat_back: native_world["stock"]["cb:seat-back"]["bounds"]
    },
    groundward: %{
      sixReturns: return_paths,
      xtGroundward: Enum.find(Computatorium.registration().inscriptions, &(&1.id == "xt-to-xt")),
      firstSix: volume["landinging"] |> Map.take(~w(base top source diameter height axisA axisB)),
      axial: volume["axial"],
      axleCoupon: AtRestAxleSection.read(),
      zeroeth: Bearingings.zeroeth("A"),
      pointing: standing["pointing"],
      pendingNeedle: CardThreshold.source()["tongue"]["needle"],
      headTail: HeadTailRegistration.read(draft, draft_road, nil),
      halfRead: AtRestBodilySection.pinning(),
      charts:
        Enum.map([0, 0.5, 1], &AnchoredProjectioning.lettering_chart(draft_road["path"], &1))
    },
    curvature: %{
      version: letters["version"],
      relations: letters["relations"],
      twist: letters["twist"],
      assignments:
        Enum.map(letters["letters"], &Map.take(&1, ~w(id index letter word relations))),
      opening: Map.take(glass, [:one, :two, :glass, :receiver, :addresses]),
      originalSourceFirstNine:
        Enum.map(Enum.take(cages, 9), &Map.take(&1["native"], ~w(from toward centerline))),
      trialFirstNine: Enum.flat_map(Enum.take(letters["letters"], 9), & &1["samples"]),
      samples: sampled_letters,
      n18Orientation:
        RibbonOrientation.read(Enum.at(cages, 17), "A", nil) |> Map.delete("historicalG"),
      history: historical,
      openingAncestry: layering.opening.inscription
    },
    comparison: %{
      heldGroundward: native_world["fixed"]["post"],
      couch: standing["human"],
      cob: bobbining.cob,
      stringing: stringing["thing"],
      light: bobbining.light,
      seat: standing["charts"]["A"]["landmarks"]["seatedSupport"],
      snail: %{
        body: body.instrumentation,
        eyeRay: Enum.find(body.lines, &(&1.id == "projection-ray-0")).points,
        along: Enum.map([0, 1 / 6, 0.5, 1], &SnailBody.arc_frame/1),
        arcLength: SnailBody.arc_length(),
        layers:
          Enum.filter(body.surfaces, &(&1.id in ["inner-aperture", "ordinary-flat-monitor"])),
        weave:
          Map.take(weave, [
            :within_eye,
            :within_toward,
            :clearance,
            :bearinging,
            :projection_relay,
            :ray_checks
          ])
      }
    },
    cartridge:
      Enum.filter(
        securing,
        &(&1.id in ~w(securing:cartridge-floor securing:cartridge-left securing:cartridge-right securing:cartridge-stop securing:string-key))
      ),
    received: %{
      handed: received,
      pivoted: pivoted,
      exactReturn: returned == received,
      wrongAudience: wrong,
      missingFrame: missing_frame,
      staleGrant: stale,
      noHorn: no_horn
    }
  })
)
