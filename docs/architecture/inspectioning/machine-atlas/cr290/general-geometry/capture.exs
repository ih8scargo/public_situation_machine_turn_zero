# A read of public constructors on the exact application cut. No owner, process, or database.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCenterRegarding, AtRestEmbodiedCob, AtRestFiveStations, AtRestGlass, AtRestReceivingCourse,
  AtRestRibbonRegistration, AtRestScene, AtRestSeamRegarding, AtRestStagePlate,
  AtRestWobblingSquare, CardMotor, CardRelationings, ClaspedSections, CollarRegistration,
  Computatorium, EncompassingCards, FurnishingSurface, HelicalNext, InauguralComingAboard,
  InscriptionResolution, NinthPerch, ResponsiveApproach, TraversalingPurchase
}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

[expected] = System.argv()
{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^expected = String.trim(commit)

body = TraversalingPurchase.medium()
world = Computatorium.native_world()
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
ref = EncompassingCards.reference(sources)
coil = HelicalNext.reference()
collar = CollarRegistration.neutral(body["seat"])

cards = for ordinal <- 0..9 do
  faces = Map.new(~w(A B), fn chart ->
    card = CardMotor.face(ordinal, chart)
    read = CardMotor.nav_regard(ordinal, chart)
    {chart, Map.merge(read, %{
      native: Map.take(card, ~w(id ordinal label title filing)),
      available_without_piece: Enum.uniq(CardRelationings.available(ordinal, chart, nil)),
      available_with_piece: Enum.uniq(CardRelationings.available(ordinal, chart, %{}))
    })}
  end)
  %{ordinal: ordinal, faces: faces}
end

charts = Map.new(~w(A B), fn chart ->
  sign = &CardRelationings.point(&1, chart)
  square = CardRelationings.square_office_binding(chart)
  six = AtRestReceivingCourse.tongue_reference(body["seat"], chart)
  true = six.return_path == Enum.reverse(six.ordered_path)
  true = six.inverse_residual < 1.0e-12 and is_nil(six.engagement)

  table = AtRestFiveStations.table_frame(chart)
  datum = FurnishingSurface.fifth_projection(chart)
  true = norm(sub(datum.point, sign.(FurnishingSurface.fifth_projection("A").point))) < 1.0e-12

  {chart, %{
    squares: square,
    six: six,
    framing: AtRestFiveStations.prospective_framing(chart),
    five: datum,
    table: table,
    tenth: ref.charts[chart].tenth,
    voice: ref.charts[chart].furnishing.voice,
    office: AtRestEmbodiedCob.seated_eye_offset(chart),
    optical: AtRestGlass.screen_incidence(chart),
    collar: CollarRegistration.ordered_comparison(collar, chart),
    fold: Enum.map([-1, 0, 1], &AtRestWobblingSquare.fold_image([0, 0, 0], chart, &1)),
    detent: AtRestWobblingSquare.particularizing_detent(chart),
    caging: AtRestCenterRegarding.caging_return(coil, chart)
  }}
end)

letters = Enum.map(InscriptionResolution.curved_cages(), fn item ->
  Map.take(item, ~w(id index letter word source interval))
  |> Map.put("endpoints", Enum.map(~w(from toward), &item["native"][&1]))
  |> Map.put("toes", Map.take(item["native"], ~w(leadingToe trailingToe)))
end)

doors = Enum.map(ResponsiveApproach.source()["doors"], fn row ->
  Map.take(row, ~w(id source origin bearing points first))
  |> Map.put("inaugural_prepared_pockets", Enum.map(InauguralComingAboard.pockets(row["id"]), & &1["key"]))
end)

names = fn path, pattern ->
  Regex.scan(pattern, File.read!(path), capture: :all_but_first)
  |> List.flatten()
  |> Enum.uniq()
  |> Enum.sort()
end

live = "lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex"
template = "lib/public_situation_machine_turn_zero_web/live/at_rest_live_ordinary.html.heex"
rooming = "assets/js/at-rest-rooming-fashion.js"
aperture = "assets/js/at-rest-aperture.js"
inventory = %{
  files: [live, template, rooming, aperture],
  literalLiveEventNames: names.(live, ~r/def handle_event\(\s*"([^"]+)"/),
  literalLiveClauses: length(Regex.scan(~r/def handle_event\(\s*"[^"]+"/, File.read!(live))),
  literalTemplateEventNames: names.(template, ~r/phx-(?:click|change|submit|blur|keydown|keyup)="([^"]+)"/),
  ordinaryJS: %{
    rooming: names.(rooming, ~r/(?:pushEvent|pushEventTo|sendPreference)\(\s*"([^"]+)"/),
    aperture: names.(aperture, ~r/(?:pushEvent|pushEventTo|sendPreference)\(\s*"([^"]+)"/)
  }
}

payload = %{
  inventory: inventory,
  executable: expected,
  charts: charts,
  cards: cards,
  world: Map.take(world, ~w(eight fixed stock)),
  monitor: AtRestStagePlate.first_touch_monitor(),
  prepared_monitor: AtRestSeamRegarding.prepared_monitor_entry(),
  dry_body: Map.take(body, ~w(seat groundward sacral eye soundCup)),
  route: ClaspedSections.valve().route,
  cloth: collar["cupToCollar"],
  stations: Computatorium.stations(Computatorium.reference()),
  joins: Computatorium.joining_lines(),
  doors: doors,
  letters: letters,
  letter_offices: AtRestRibbonRegistration.offices(),
  inscription_road: InscriptionResolution.road_identity(),
  ninth_join: Computatorium.ninth_join(),
  ninth_regard: NinthPerch.reciprocal_regard()
}
IO.puts(Jason.encode!(payload))
