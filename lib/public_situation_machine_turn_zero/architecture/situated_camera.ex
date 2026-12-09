defmodule PublicSituationMachineTurnZero.Architecture.SituatedCamera do
  @moduledoc "Finite computational sight through the retained HERE aperture and TAMPING."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    ProjectioningManifold,
    ReciprocalRegistration,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2]

  @source Path.expand(
            "../../../docs/architecture/inspectioning/machine-atlas/third/joints-witness.json",
            __DIR__
          )
  @external_resource @source
  @sample @source |> File.read!() |> Jason.decode!() |> get_in(["seam", "string"])
  @sample_address "joints-witness.json#/seam/string/4"
  @epsilon 1.0e-9

  def read(reference, state, face) do
    camera = reference.camera
    sample = Enum.at(@sample, 4)
    ray = sub(sample, camera)
    aperture = TransverseRegarding.read(reference, state, nil, "A")["inner"]

    tamping =
      ReciprocalRegistration.initial()
      |> ReciprocalRegistration.command("plane", %{"plane" => "constitutional:HERE"})
      |> ReciprocalRegistration.command("pose", %{"pose" => "tamp"})
      |> ReciprocalRegistration.read()
      |> get_in([:tamping, :boundary])
      |> Enum.take(4)

    entrance = ProjectioningManifold.incidence(aperture, camera, ray)
    exit = ProjectioningManifold.incidence(tamping, camera, ray)

    blocker =
      Computatorium.native_world()["stock"]
      |> Enum.sort()
      |> Enum.find_value(fn {id, %{"bounds" => bounds}} ->
        if solid_between?(bounds, camera, ray), do: id
      end)

    available = is_nil(blocker) && valid_order?(entrance, exit)
    chart = &CardRelationings.point(&1, face)

    %{
      camera: chart.(camera),
      camera_source: "twentieth-c-relationings.json#/tongue/cup/centers/camera",
      aperture_source: "TransverseRegarding.read/4 · inner · reliable HERE",
      tamping_source: "nineteenth-registration.json#/planes/1 · constitutional:HERE · tamp",
      station: state.bar_scan,
      material: @sample_address,
      available: available,
      blocker: blocker,
      inside_aperture: not is_nil(entrance) && entrance.inside,
      inside_tamping: not is_nil(exit) && exit.inside,
      aperture_parameter: entrance && entrance.parameter,
      tamping_parameter: exit && exit.parameter,
      image:
        if available do
          %{
            point: chart.(sample),
            ray: [chart.(camera), chart.(sample)],
            aperture_hit: chart.(entrance.point),
            tamping_hit: chart.(exit.point),
            uv: entrance.uv
          }
        end
    }
  end

  defp valid_order?(%{parameter: a, inside: true}, %{parameter: b, inside: true}),
    do: a > @epsilon && b > a && b < 1 - @epsilon

  defp valid_order?(_, _), do: false

  defp solid_between?([minimum, maximum], camera, ray) do
    [minimum, maximum, camera, ray]
    |> Enum.zip()
    |> Enum.reduce_while({@epsilon, 1 - @epsilon}, fn {min, max, origin, delta}, {entry, exit} ->
      if abs(delta) <= @epsilon do
        if origin >= min && origin <= max, do: {:cont, {entry, exit}}, else: {:halt, nil}
      else
        {lo, hi} = Enum.min_max([(min - origin) / delta, (max - origin) / delta])
        overlap = {Kernel.max(lo, entry), Kernel.min(hi, exit)}
        if elem(overlap, 0) <= elem(overlap, 1), do: {:cont, overlap}, else: {:halt, nil}
      end
    end)
    |> is_tuple()
  end
end
