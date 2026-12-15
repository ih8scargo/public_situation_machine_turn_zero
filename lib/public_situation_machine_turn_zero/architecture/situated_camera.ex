defmodule PublicSituationMachineTurnZero.Architecture.SituatedCamera do
  @moduledoc "Finite computational sight through the retained HERE aperture and TAMPING."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    AtRestOnOn,
    CardRelationings,
    Computatorium,
    NinthPerch,
    ProjectioningManifold,
    ReciprocalRegistration,
    ResponsiveApproach,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [dot: 2, norm: 1, sub: 2]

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

  @doc "Recover the two registered ends of the reliable-center TAMP OUT comparison."
  def tamping_reference(cards, sources, holding) do
    native =
      ReciprocalRegistration.initial()
      |> ReciprocalRegistration.command("plane", %{"plane" => "constitutional:HERE"})

    square = ReciprocalRegistration.read(native).tamping

    tamp =
      native
      |> ReciprocalRegistration.command("pose", %{"pose" => "tamp"})
      |> ReciprocalRegistration.read()
      |> Map.fetch!(:tamping)

    axis = sub(tamp.where, square.where)
    here = NinthPerch.read().groundward.here["center"]
    optics = AtRestOnOn.instrument(sources)

    %{
      source:
        "nineteenth-registration.json#/planes/1 · constitutional:HERE · Square and TAMP OUT",
      appointment: "927d8114fa53e6cbc000dc52c6232807ec7ccaca",
      pointingable: sources["pointingable"].source,
      here: here,
      axis: axis,
      out_is_away: dot(sub(square.where, here), axis) > @epsilon,
      frames: %{"square" => square, "tamp" => tamp},
      optics: Map.take(optics, [:eye, :light]),
      situated: ResponsiveApproach.restore(get_in(cards, ["native", "A"])),
      authored: AtRestOnOn.reference_subject(cards, holding),
      locative: AtRestNativeIII.locative_receipts(cards)
    }
  end

  def tamping_step(%{out_is_away: true}, "square", "away"), do: {:ok, "tamp"}
  def tamping_step(%{out_is_away: true}, "tamp", "toward"), do: {:ok, "square"}

  def tamping_step(_, _, _),
    do: {:error, "TAMPING refuses beyond the registered Square–TAMP OUT interval."}

  def tamping_comparison(reference, position, chart) do
    frame = reference.frames[position]
    project = &CardRelationings.point(&1, chart)
    square = reference.frames["square"]
    face = Enum.take(frame.boundary, 4)

    [[p, q], [r, s]] =
      Enum.map(["square", "tamp"], fn section ->
        point = reference.frames[section].where
        [point, project.(point)]
      end)

    %{
      source: reference.source,
      appointment: reference.appointment,
      pointingable: reference.pointingable,
      chart: chart,
      position: position,
      center: project.(frame.where),
      native_center: frame.where,
      boundary: Enum.map(face, project),
      native_boundary: face,
      native_reference_boundary: Enum.take(square.boundary, 4),
      held_here: project.(reference.here),
      interval: %{from: q, toward: s, a: [p, r], extent: norm(reference.axis)},
      axis: sub(project.(r), project.(p)),
      displacement: sub(project.(frame.where), project.(square.where)),
      inverse_residual:
        norm(sub(frame.where, CardRelationings.native_point(project.(frame.where), chart))),
      regarding: tamp_ray(reference.optics.eye, face),
      projectioning: tamp_ray(reference.optics.light, face),
      independent_camera: read(Computatorium.reference(), reference.situated, chart),
      authored: reference.authored,
      locative: %{
        first: reference.locative.first && reference.locative.first.sequence,
        successor: reference.locative.successor && reference.locative.successor["occasion"]
      },
      joint: nil,
      refusal:
        "A finite meeting of the independent Rays through the same authored receiving succession remains unregistered."
    }
  end

  defp tamp_ray(ray, face) do
    %{
      source: ray.source,
      origin_a: ray.origin,
      direction_a: ray.direction,
      crossing: ray.hit,
      proposed_plane: ProjectioningManifold.incidence(face, ray.origin, ray.direction)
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
