alias PublicSituationMachineTurnZero.Architecture.InscriptionResolution
alias PublicSituationMachineTurnZero.Workshop.RailRecovery

source = InscriptionResolution.model()

letters =
  Enum.map(source["letters"], fn letter ->
    Map.take(letter, ["id", "index", "letter", "word"])
  end)

candidates =
  Enum.map([1, -1], fn hand ->
    ribbon = RailRecovery.ribbon(source, hand)
    %{hand: hand, frames: ribbon.twist}
  end)

document = %{
  source: source["version"],
  letters: letters,
  twist: source["twist"],
  candidates: candidates
}

path = Path.join(__DIR__, "return-interval.json")
bytes = Jason.encode!(document, pretty: true) <> "\n"

if "--check" in System.argv() do
  # Jason maps have independent field order. Compare the complete decoded witnesses.
  unless Jason.decode!(File.read!(path)) == Jason.decode!(bytes) do
    raise "N TOWARD M return witness differs"
  end
else
  File.write!(path, bytes)
end
