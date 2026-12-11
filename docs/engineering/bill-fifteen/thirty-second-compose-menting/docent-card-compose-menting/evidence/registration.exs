defmodule DocentRegistration do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CardMotor,
    CardRelationings,
    ClosingFraming,
    Computatorium,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @build "7e7f5057fac36bf552afa6a3144451fc51fb55e6"
  @atlas "docs/architecture/inspectioning/one-working-machine/composition.json"

  def read do
    {@build <> "\n", 0} = System.cmd("git", ["rev-parse", "HEAD"])
    scene = Map.new(AtRestScene.read().things, &{&1.id, &1})
    six = VolumetricStanding.registration()["landinging"]
    six_center = Enum.zip_with(six["base"], six["top"], &((&1 + &2) / 2))
    groundward = Computatorium.native_world()["fixed"]["zero_one"]
    seam = scene["working-seam"].registration
    true = norm(sub(seam.axis, [1, 0, 0])) < 1.0e-12
    globe = Enum.find(scene["cob"].shapes, &(&1.kind == :globe))
    table = scene["table"]
    table_center = table.registration.structural_table

    cards =
      for ordinal <- 0..9 do
        a = CardMotor.face(ordinal, "A")
        b = CardMotor.face(ordinal, "B")
        true = a["returnTo"] == b["id"] and b["returnTo"] == a["id"]

        {:ok, reading} =
          CardMotor.command(CardMotor.initial(), :ft, "card", %{"ordinal" => ordinal})

        %{cob: %{upon: from, toward: toward}} = CardMotor.view(reading, "A")
        true = abs(norm(sub(toward, from)) - 0.5) < 1.0e-12

        %{
          ordinal: ordinal,
          a: Map.take(a, ~w(id source object)),
          b: Map.take(b, ~w(id source object)),
          native_half: [from, toward]
        }
      end

    atlas = File.read!(@atlas) |> Jason.decode!()
    seven = Enum.find(atlas["things"], &(&1["id"] == "seven"))

    %{
      build: @build,
      chart: CardRelationings.source()["chart"],
      seated_eye: scene["regarding-eye"].origin,
      groundward_zero: Enum.at(groundward, 1),
      world_zero: hd(groundward),
      invariant_table_camera: Computatorium.registration().optics.invariant_camera,
      globe: Map.put(globe, :source, scene["cob"].source),
      xt: Map.take(seam, [:from, :toward, :axis, :extent]),
      stations: Computatorium.vertical_rail().stations,
      cards: cards,
      six_bounds: Map.take(six, ~w(base top diameter)),
      elected: %{"1" => scene["seat"].origin, "3" => table_center, "6" => six_center},
      geometry:
        Map.take(scene, ~w(seat table six here working-seam reciprocal-five projectioning-cross))
        |> Map.put("seven", %{
          source: seven["source"],
          origin: seven["anchor"],
          shapes: Enum.map(seven["paths"], &%{kind: :line, points: &1})
        }),
      framing: Map.drop(ClosingFraming.read("A"), ["source"]),
      half: 0.5
    }
  end
end

IO.puts("globalThis.docentNative = " <> Jason.encode!(DocentRegistration.read(), pretty: false))
