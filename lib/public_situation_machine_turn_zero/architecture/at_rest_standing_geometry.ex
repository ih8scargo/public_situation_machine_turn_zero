defmodule PublicSituationMachineTurnZero.Architecture.AtRestStandingGeometry do
  @moduledoc "Source readback for TWO, FIVE, TENTH and the shared signed Body."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAgar,
    AtRestCenteredCourse,
    AtRestClosingRegister,
    AtRestGlass,
    AtRestGroundwardReciprocal,
    AtRestRoomingSequence,
    AtRestSeatContact,
    AtRestStanchion,
    ClaspedSections,
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def read(chart, tenth) when chart in ~w(A B) do
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
    unposed = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    [groundward, seat] = AtRestStanchion.reference_line("A")
    glass = AtRestGlass.screen_incidence(chart)
    optics = Computatorium.optics()
    table = ClaspedSections.table(chart)
    world = Computatorium.native_world()["stock"]
    sign = &CardRelationings.point(&1, chart)

    points = [
      {"groundward", groundward, "TraversalingPurchase.medium/0 · groundward"},
      {"seat", seat, "TraversalingPurchase.medium/0 · seat"},
      {"sacral", unposed["sacral"], "EmbodiedRegarding.read/4 · sacral"},
      {"left-hip", unposed["hips"]["left"], "EmbodiedRegarding.read/4 · hips/left"},
      {"right-hip", unposed["hips"]["right"], "EmbodiedRegarding.read/4 · hips/right"},
      {"seated-eye", unposed["eye"]["origin"], "EmbodiedRegarding.read/4 · eye/origin"},
      {"fixed-eye-bar-tip", unposed["eyeBar"]["tip"], unposed["eyeBar"]["source"]},
      {"sound-cup", unposed["hipRegistration"]["cup"],
       "EmbodiedRegarding.read/4 · hipRegistration/cup"},
      {"table-camera", optics.invariant_camera, optics.source}
    ]

    readings =
      Enum.map(points, fn {id, point, source} ->
        signed = sign.(point)
        inverse = CardRelationings.native_point(signed, chart)

        %{
          id: id,
          native: point,
          signed: signed,
          inverse: inverse,
          inverse_residual: norm(sub(inverse, point)),
          source: source
        }
      end)

    reciprocal = AtRestGroundwardReciprocal.read(chart, readings)

    %{
      chart: chart,
      groundward_reciprocal: reciprocal,
      rooming_floor_trials: AtRestRoomingSequence.floor_trials(chart, reciprocal),
      rooming_joins: AtRestRoomingSequence.source_joins(),
      rooming_marks: AtRestRoomingSequence.marks(chart),
      closing_register: AtRestClosingRegister.read(chart, reciprocal),
      agar: AtRestAgar.read(chart),
      seat_contact: AtRestSeatContact.read(chart, readings, reciprocal, tenth),
      body: %{
        points: readings,
        fixed_eye_bar: body["eyeBar"],
        light: body["light"],
        yaw:
          Enum.map([-45, 0, 45], fn degrees ->
            EmbodiedRegarding.read(degrees, "monitorPlane", nil, chart)
            |> Map.take(~w(degrees axis seat sacral hips eye))
          end),
        hip_pitch:
          Enum.map([-45, 0, 45], fn degrees ->
            AtRestCenteredCourse.hip_trial(
              %{points: [body["hips"]["left"], body["sacral"], body["hips"]["right"]]},
              degrees,
              %{office: :signed_body_read},
              chart
            )
          end),
        inventory: inventory(),
        representation: if(chart == "A", do: :native_a, else: :signed_shared_geometry),
        independently_filed_b: nil
      },
      two: %{
        source: glass.source,
        direction: sub(glass.toward, glass.from),
        forward: [glass.from, glass.toward],
        inverse: [glass.toward, glass.from],
        faces: glass.faces,
        mounted: nil,
        required:
          "Present the retained held P, its actual issuing ray and same-occurrence finite receiving face."
      },
      five: %{
        source: optics.source,
        structural: sign.(optics.structural_table),
        finished: sign.(optics.finished_table),
        camera: sign.(optics.invariant_camera),
        radius: table.radius,
        bore: table.bore,
        cross_to_finished: [glass.toward, sign.(optics.finished_table)],
        mounted: nil
      },
      tenth: %{
        source: "EncompassingCards.reference/2 · tenth",
        filed: tenth,
        fitted_corners: nil,
        required:
          "File the ordered TENTH corners and their supported same-occurrence receiving transform."
      },
      native_stock: %{
        seat_back: stock(world["cb:seat-back"], chart),
        glass: stock(world["cb:glass"], chart)
      }
    }
  end

  defp stock(%{"bounds" => [[a, b, z0], [x, y, z1]] = bounds, "revision" => revision}, chart) do
    faces =
      for z <- [z0, z1] do
        corners =
          Enum.map(
            [[a, b, z], [x, b, z], [x, y, z], [a, y, z]],
            &CardRelationings.point(&1, chart)
          )

        %{corners: corners, basis: ProjectioningManifold.finite_basis(corners)}
      end

    %{revision: revision, dimensions: sub(List.last(bounds), hd(bounds)), faces: faces}
  end

  defp inventory do
    piece = TraversalingPurchase.medium()["machinePiece"]
    segments = piece["lower"] ++ piece["upper"]
    endpoints = Enum.flat_map(segments, & &1)

    %{
      segments: length(segments),
      endpoint_instances: length(endpoints),
      unique_exact_coordinates: endpoints |> Enum.uniq() |> length(),
      historical_twenty_nine_association: nil,
      required:
        "Compare the archived landmark IDs with the active source roles before registering an association."
    }
  end
end
