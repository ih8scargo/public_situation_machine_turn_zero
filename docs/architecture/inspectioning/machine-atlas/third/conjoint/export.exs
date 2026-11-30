# Export only the existing World-space Layering ZERO pieces used by this Inspectioning.
alias PublicSituationMachineTurnZero.Workshop.LayeringZero

model = LayeringZero.model()

ids = [
  "snail:coil",
  "footing:first",
  "footing:alongside",
  "footing:opening",
  "footing:blocked",
  "cb:wedge-A",
  "cb:wedge-B",
  "cb:table",
  "cb:HERE",
  "xt:zero-one",
  "footing:halfway-bearing",
  "footing:upright",
  "cob:roundabout",
  "cob:return",
  "gallery-door:1:principal",
  "gallery-door:1:ground"
]

pieces =
  Enum.map(ids, fn id ->
    Enum.find(model.pieces, &(&1.id == id)) || raise "Missing Layering ZERO piece #{id}"
  end)

data = [
  "{\n  \"pieces\": [\n",
  Enum.map_join(pieces, ",\n", &("    " <> Jason.encode!(&1))),
  "\n  ]\n}\n"
]

File.write!(Path.join(__DIR__, "layering-zero.json"), data)
