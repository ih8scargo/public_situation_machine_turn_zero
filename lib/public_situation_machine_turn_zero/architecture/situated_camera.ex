defmodule PublicSituationMachineTurnZero.Architecture.SituatedCamera do
  @moduledoc "Finite computational sight through the retained HERE aperture and TAMPING."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestNativeIII,
    AtRestOnOn,
    AtRestStorybooking,
    AtRestStringing,
    CardMotor,
    CardRelationings,
    CardThreshold,
    Computatorium,
    FurnishingSurface,
    HeldPurchase,
    NinthPerch,
    ProjectioningManifold,
    ReciprocalRegistration,
    ResponsiveApproach,
    RetainedFifth,
    SameNeedleAssembly,
    SameMaterialSource,
    TheatreStanding,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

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
    situated = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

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
      situated: situated,
      authored: AtRestOnOn.reference_subject(cards, holding),
      material: held_section(cards, holding, sources["pointingable"].source, situated),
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
      bilateral: AtRestBodilySection.bilateral(frame.where, face, chart),
      regarding: tamp_ray(reference.optics.eye, face),
      projectioning: tamp_ray(reference.optics.light, face),
      independent_camera: read(Computatorium.reference(), reference.situated, chart),
      authored: reference.authored,
      material_section: reference.material[chart],
      locative: %{
        first: reference.locative.first && reference.locative.first.sequence,
        successor: reference.locative.successor && reference.locative.successor["occasion"]
      },
      joint: nil,
      refusal:
        "A finite meeting of the independent Rays through the same authored receiving succession remains unregistered."
    }
  end

  # Read the filed material alongside the prepared TAMPING interval. The live
  # Pointer continues to be a view-local observation in either chart.
  defp held_section(cards, holding, source, situated) do
    with true <- AtRestStringing.authorized?(cards, holding),
         %{turn: %{"ship" => ^holding, "reciprocalSuccession" => receipt} = turn} <-
           SameMaterialSource.read(cards),
         ^source <- get_in(receipt, ~w(fifth purchase pointingable source)),
         %{phase: phase} = native <- RetainedFifth.read(cards, turn, "A"),
         true <- phase in ~w(confirmed retained) do
      ninth = NinthPerch.read()
      table = table_projection(turn["plane"], ninth)

      Map.new(~w(A B), fn chart ->
        point = &CardRelationings.point(&1, chart)
        fifth = RetainedFifth.read(cards, turn, chart)
        [from, toward] = fifth.purchase["xtTowardYt"]
        pointer = HeldPurchase.pointer(situated, chart)
        needle = receipt["needleFrom"]

        {chart,
         %{
           turn: turn["index"],
           opening: fifth.purchase["opening"],
           phase: fifth.phase,
           receiver: fifth.purchase["receiver"],
           ordered_four: fifth.purchase["four"],
           collar_cloth: fifth.purchase["cloth"],
           xt_toward_yt: [from, toward],
           second_yt_reference: fifth.purchase["ytTowardYt"],
           seventh_assembly: SameNeedleAssembly.read(cards, turn, native, chart),
           needle_occasion: needle && needle["occasion"],
           needle_reference: needle && point.(needle["appointment"]["reference"]),
           pinning: fifth.pinning,
           tip_comparison: tip_comparison(pointer, from, toward),
           ninth:
             facing(
               fifth.purchase["four"],
               point.(turn["plane"]["center"]),
               point.(ninth.groundward.eye)
             ),
           table_projection:
             table_presentation(table, native, fifth, chart)
             |> Map.put(:ordinary, ordinary_table(cards, receipt, chart)),
           fifth_point: fifth.purchase["fifthPoint"],
           issued_cut: nil,
           second_yt_contact: nil
         }}
      end)
    else
      _ -> nil
    end
  end

  defp table_projection(plane, ninth) do
    %{table: table, point: fifth, offset: offset, axis: axis, angle: angle, zero: zero} =
      FurnishingSurface.fifth_projection()

    # Retread the constructor's carried displacement, then undo its Guide turn.
    # Keep the producer's Table as the onward origin.
    returned_table = sub(fifth, offset)
    outward = offset |> RoomRibbon.rotate(axis, -angle) |> unit()
    returned_zero = sub(returned_table, scale(outward, norm(sub(table.center, zero))))
    incidence = &ProjectioningManifold.incidence(&1, table.center, offset)

    %{
      source: "FurnishingSurface.fifth_projection/0 · ClaspedSections.table/1 · A",
      from: table.center,
      route_cob: table.cob,
      bodily: Map.take(AtRestBodilySection.read(), [:chord, :source]),
      fifth: fifth,
      offset: offset,
      inverse: %{
        table: returned_table,
        table_residual: norm(sub(returned_table, table.center)),
        zero: returned_zero,
        zero_residual: norm(sub(returned_zero, zero))
      },
      screen: %{
        source: ninth.source,
        readable: incidence.(ninth.readable.corners),
        apertures: Enum.map(ninth.aperture, incidence)
      },
      receiver: %{
        center: plane["center"],
        separation: norm(sub(fifth, plane["center"])),
        incidence: incidence.(plane["corners"]),
        local_corners:
          Enum.map(plane["corners"], &CardThreshold.chart(&1, plane["center"], plane["basis"]))
      }
    }
  end

  defp table_presentation(table, native, signed, chart) do
    project = fn p ->
      p |> CardRelationings.point(chart) |> TheatreStanding.screen(chart) |> Tuple.to_list()
    end

    [_two, finished_table] = native.purchase["twoTowardThree"]

    Map.merge(table, %{
      crossing: %{
        source: "RetainedFifth.read/3 · opening CollarRegistration · TWO–THREE",
        toward_two: Enum.reverse(signed.purchase["twoTowardThree"]),
        finished_to_structural: sub(table.from, finished_table)
      },
      opening_material: native.purchase["openingMaterial"],
      opening_occasion: native.purchase["establishedAt"],
      presentation: %{
        source: "TheatreStanding.screen/2 · fixed chart",
        standing: Enum.map(table.bodily.chord, project),
        projection: Enum.map([table.from, table.fifth], project)
      }
    })
  end

  defp ordinary_table(cards, %{"turn" => turn, "material" => material}, chart) do
    with %{
           "id" => ^material,
           "furnishing" => %{"turn" => ^turn},
           "ordinaryTable" => %{"door" => door} = table
         } = filed <- cards["piece"],
         [^filed | _] <- cards["versions"],
         ^table <- FurnishingSurface.ordinary_table(%{"rooming" => %{"door" => door}}) do
      following = AtRestStorybooking.following(cards, chart)

      [pivot | rim] =
        CardMotor.project(
          [following.pivot | following.table],
          chart,
          CardMotor.view(cards, chart)
        )

      %{
        source: table["tableSource"],
        locality: door,
        turn: turn,
        filed_pivot: CardRelationings.point(table["table"], chart),
        filed_rim: Enum.map(table["tablePath"], &CardRelationings.point(&1, chart)),
        prospective: %{
          degrees: following.degrees,
          pivot: following.pivot,
          rim: following.table,
          screen_pivot: pivot,
          screen_rim: rim
        }
      }
    else
      _ -> nil
    end
  end

  defp tip_comparison(nil, _, _), do: nil

  defp tip_comparison(pointer, from, toward) do
    axis = sub(toward, from)
    offset = sub(pointer.tip, from)
    station = dot(offset, axis) / dot(axis, axis)

    %{
      tip: pointer.tip,
      origin: pointer.origin,
      station: station,
      distance: norm(sub(offset, scale(axis, station)))
    }
  end

  defp facing([a, b, _, d] = corners, center, eye) do
    normal = cross(sub(b, a), sub(d, a))
    ray = sub(center, eye)
    residual = norm(cross(normal, ray)) / (norm(normal) * norm(ray))

    %{
      source: "NinthPerch.read/0 · groundward.eye",
      eye: eye,
      centered_incidence: ProjectioningManifold.incidence(corners, eye, ray),
      normal_residual: residual,
      direct_facing: residual < @epsilon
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
