# Read the exact sealed producer with MIX_ENV=test mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestFootings,
  CardMotor,
  FirstXtLineage,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.GeometryExploration

{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
seal = String.trim(commit)
true = seal == "03e356429609ce12a2f623da522b338eae709c64"

cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)
nil = FirstXtLineage.issuing_origin(cards, "unbound-source-read")
read = AtRestFootings.read(cards)
false = Enum.any?(read.footings, & &1.acquired)

IO.puts(
  Jason.encode!(%{
    seal: seal,
    turn: TheatreStanding.current_turn(cards),
    first_xt_unbound: nil,
    footings: read.footings,
    clause: read.interference,
    signed_intervals: read.signed_intervals,
    presence: read.native_presence,
    historical_trials: read.filed_trials,
    limit_sample: Map.take(GeometryExploration.coil(16), [:points, :minimum_center_height])
  })
)
