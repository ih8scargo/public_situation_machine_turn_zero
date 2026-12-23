# Run from the pinned clean Gobbs checkout under Mix without starting the app.
alias PublicSituationMachineTurnZero.Workshop.LayeringZero
alias PublicSituationMachineTurnZero.Architecture.{AtRestBodilySection, Computatorium}

{"e17d7153bb0215859971074b728389fa3e398f6c\n", 0} = System.cmd("git", ["rev-parse", "HEAD"])
layer = LayeringZero.model()
body = AtRestBodilySection.read()
parts = Map.new(layer.pieces, &{&1.id, &1})
footing = Map.fetch!(parts, "footing:first")
180 = length(footing.faces)
4 = Enum.count(body.feet, &is_nil(&1.contact))
civic = File.read!("priv/grounding/eighteenth/civic-registration.json") |> Jason.decode!()

cards = PublicSituationMachineTurnZero.Architecture.CardMotor.initial()
footings = PublicSituationMachineTurnZero.Architecture.AtRestFootings.read(cards).footings
[first | _] = footings
true = first.aperture == hd(first.trial.entry_sections).corners
false = first.acquired

data = %{
  reference: Map.take(first, [:station, :aperture, :acquired, :awake]),
  air:
    PublicSituationMachineTurnZero.Architecture.SeatEqualization.read(
      PublicSituationMachineTurnZero.Architecture.CardMotor.initial()
    )["airCourse"]
    |> Map.take(~w(cushionTrial seatPan occupiedDisplacement transmissionRatio)),
  bar: parts["transverse:bar"].faces,
  version: layer.version,
  center: layer.center,
  seat: layer.seat,
  midpoint: layer.opening.midpoint,
  body: Map.take(body, [:table, :cob, :seat, :foot, :feet, :down]),
  bounds: Map.new(Computatorium.native_world()["stock"], fn {name, s} -> {name, s["bounds"]} end),
  globe: civic["registration"]["cob"],
  tube: hd(civic["card"]["paths"]),
  cuts: parts["footing:opening"].paths,
  cells: Enum.chunk_every(footing.faces, 6),
  upright: parts["footing:upright"].faces,
  course:
    Map.new(~w(cob:approach cob:bank cob:roundabout cob:return), fn name ->
      {name, hd(parts[name].paths)}
    end)
}

File.write!(System.fetch_env!("SCOOP_INPUT"), Jason.encode!(data))
