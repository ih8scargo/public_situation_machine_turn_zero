alias PublicSituationMachineTurnZero.Architecture.{
  AtRestSuccessor,
  CageCensus,
  CardMotor,
  CardRelationings,
  ClosingFraming,
  ConjointDiorama,
  OrdinaryFraming,
  ReciprocalRegistration,
  TheatreStanding,
  VolumetricStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
"241d61a88a580ba00dc1bfe206568cb56e92a969" = build

source = ReciprocalRegistration.source()
ground = Enum.find(source["planes"], &(&1["id"] == "grounded-HERE"))
center = [3, 0, -3]
nominal = [3, 2.4, -1]
turn = fn [x, y, z] -> [x, -z, y] end
reverse = fn [x, y, z] -> [x, z, -y] end

corners =
  Enum.map(Enum.take(ground["boundary"], 4), fn p ->
    directed = add(nominal, turn.(sub(p, center)))
    inverse = add(center, reverse.(sub(directed, nominal)))
    %{ground: p, nominal: directed, inverse_residual: norm(sub(p, inverse))}
  end)

census = Map.take(CageCensus.summary(), ~w(addresses localFaces interiorInterfaces boundaryFaces))

%{"addresses" => 512, "localFaces" => 3072, "interiorInterfaces" => 1344, "boundaryFaces" => 384} =
  census

circles = VolumetricStanding.registration()["landinging"]
floor = [3, 0, -2]
first = [3, 6, -2]
second = [3, 12, -2]
third = [3, 18, -2]
pin = [3, 1.75, -2.0875]

arrival = %{
  "index" => 3,
  "aperture" => "fixture",
  "succession" => %{"office" => "new-aperture", "pin" => pin}
}

cards = %{"traversaling_purchase" => %{"turns" => [arrival]}}
record = %{"floor" => floor, "ceiling" => first, "terminal" => pin, "stage" => "entry eligible"}
{:error, wrong_pin} = OrdinaryFraming.acquire(cards, arrival, %{record | "terminal" => [0, 0, 0]})
{:ok, _, accepted} = OrdinaryFraming.acquire(cards, arrival, record)

%{"standing" => "acquired", "receipt" => nil, "actualAcquired" => false} =
  accepted["wholeFraming"]

staged = put_in(accepted, ["wholeFraming", "standing"], "prepared")
shifted = put_in(accepted, ["wholeFraming", "ceiling"], [3, 6.01, -2])

next = %{
  "index" => 4,
  "wholeFraming" => %{"standing" => "acquired", "floor" => first, "ceiling" => second}
}

^floor = ConjointDiorama.framing([staged, shifted, next], "A").floor
%{floor: ^second, ceiling: ^third} = a = ConjointDiorama.framing([accepted, next], "A")
b = ConjointDiorama.framing([accepted, next], "B")
true = second == CardRelationings.native_point(b.floor, "B")
true = third == CardRelationings.native_point(b.ceiling, "B")

initial = AtRestSuccessor.read(CardMotor.initial(), nil)
false = initial.acquired
nil = initial.opening.mounted_entry
nil = circles["mountedGroundwardBinding"]

IO.puts(
  Jason.encode!(%{
    build: build,
    groundward: %{
      record: ground["id"],
      center: center,
      nominal_center: nominal,
      corners: corners,
      round_radius_one_and_half: Map.take(TheatreStanding.groundward_landing(), ~w(point filing)),
      six:
        Map.take(
          circles,
          ~w(base top diameter height axisA axisB inverseResidual postOffset mountedGroundwardBinding)
        ),
      manifold_census: census
    },
    closure: %{
      named_offices: ClosingFraming.offices(),
      prepared_consumer: Map.take(initial, [:ceiling, :opening, :prior_turn, :acquired]),
      synthetic_receipt: accepted["wholeFraming"],
      applied: %{
        a: Map.take(a, [:floor, :ceiling, :completed]),
        b: Map.take(b, [:floor, :ceiling, :completed])
      },
      refusals: %{
        wrong_terminal: wrong_pin,
        prepared_or_displaced_or_missing_predecessor_floor: floor
      }
    }
  })
)
