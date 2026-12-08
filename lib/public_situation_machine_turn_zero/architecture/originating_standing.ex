defmodule PublicSituationMachineTurnZero.Architecture.OriginatingStanding do
  @moduledoc "Signed comparison of the originating Human, the inherited Square offices and P1."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "947418f96630b8e388c4a277d22c48d755a7fdff"
  @source "eb79639e61619a95a1b619cf81fec75508832ec7"
  @zero [0, 0, 0]

  def read do
    reliable = ProjectioningManifold.reliable()
    here = reliable["here"]
    up = ProjectioningManifold.bearing_axis()
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    survey = ResponsiveApproach.source()
    eighth = List.last(survey["doors"])
    [door_a, door_b, _, door_d] = eighth["points"]
    eye = body["eye"]["origin"]
    inward = scale(eighth["bearing"], -1)
    approach_bearing = unit(horizontal(inward, up))
    seated_bearing = unit(horizontal(body["eye"]["direction"], up))
    radians = signed_angle(seated_bearing, approach_bearing, up)
    seat = body["seat"]

    # Seating and approach have separate ordinal origins. The comparison keeps the
    # inherited horizontal support station and rotates the same bodily landmarks.
    pose = &add(seat, RoomRibbon.rotate(sub(&1, seat), up, radians))
    restore = &add(seat, RoomRibbon.rotate(sub(&1, seat), up, -radians))
    approach_eye = pose.(eye)
    near_support = add(seat, scale(up, dot(sub(here["center"], seat), up)))
    near_local = CardThreshold.chart(near_support, here["center"], here["basis"])
    extent = here["extent"] / 2

    frame = FurnishingSurface.geometry(0)
    axle = reliable["guide"]["axis"]

    fold =
      &add(frame.seam_center, RoomRibbon.rotate(sub(&1, frame.seam_center), axle, :math.pi() / 2))

    unfold =
      &add(
        frame.seam_center,
        RoomRibbon.rotate(sub(&1, frame.seam_center), axle, -:math.pi() / 2)
      )

    below = Enum.map(frame.lower, fold)
    [bar_left, bar_right] = Enum.take(below, -2)
    [seam_left, seam_right] = reliable["seam"]
    [bar_left, bar_right] = Enum.sort_by([bar_left, bar_right], &dot(&1, axle))
    stage = [seam_left, seam_right, bar_right, bar_left]
    crossing = CivicInstrument.source()["cross"]["point"]

    [mouth, neck | _] = hd(CardThreshold.source()["paths"]["c-voice"])
    opening = hd(CardThreshold.source()["paths"]["c-cage"]) |> Enum.take(4)
    approach_mouth = pose.(mouth)
    cage_center = opening |> Enum.reduce(@zero, &add/2) |> scale(0.25)
    ray = unit(sub(mouth, neck))
    approach_ray = RoomRibbon.rotate(ray, up, radians)

    points = %{
      "seatedSupport" => seat,
      "seatedEye" => eye,
      "seatedSacral" => body["sacral"],
      "seatedLeftHip" => body["hips"]["left"],
      "seatedRightHip" => body["hips"]["right"],
      "approachSupport" => pose.(seat),
      "approachSacral" => pose.(body["sacral"]),
      "approachLeftHip" => pose.(body["hips"]["left"]),
      "approachRightHip" => pose.(body["hips"]["right"]),
      "approachEye" => approach_eye,
      "nearSupport" => near_support,
      "eighthThreshold" => eighth["threshold"],
      "cylinderThreshold" => survey["cylinder"]["threshold"],
      "crossing" => crossing,
      "seatedMouth" => mouth,
      "approachMouth" => approach_mouth,
      "cageOpeningCenter" => cage_center
    }

    %{
      "authority" => @authority,
      "sourceRevision" => @source,
      "appointments" => %{
        "bodyHeight" => 2,
        "approachSupportOrdinate" => 1,
        "approachBodyUpperOrdinate" => 3,
        "seatOrdinate" => 2,
        "seatedBodyUpperOrdinate" => 4,
        "landingingAcross" => Computatorium.measures().cubical,
        "legacyCircularDiameter" => 4,
        "approachSections" => [4, 4],
        "worldEight" => Computatorium.native_world()["eight"]
      },
      "human" => %{
        "seatedDatumWorld" => sub(seat, scale(up, 2)),
        "approachDatumWorld" => sub(pose.(seat), up),
        "sharedEyeWorldHeight" => dot(eye, up),
        "eyeHeightResidual" => dot(sub(approach_eye, eye), up),
        "pivot" => seat,
        "axis" => up,
        "approachDegrees" => radians * 180 / :math.pi(),
        "approachLocalInNearSquare" => near_local,
        "approachWithinNearSquare" => Enum.all?(Enum.take(near_local, 2), &(abs(&1) < extent)),
        "bodyInverseResidual" => inverse_residual([eye, body["sacral"], mouth], pose, restore),
        "surveyDirection" => approach_bearing,
        "remaining" =>
          "The survey furnishes an inward bearing. The physical support station along the approach, independent Body yaw at that station and installed support remain open."
      },
      "squares" => %{
        "foldDegrees" => 90,
        "foldAxle" => [frame.seam_center, axle],
        "nearNormal" => normal(here["corners"]),
        "foldedNormal" => normal(below),
        "foldInverseResidual" => inverse_residual(frame.lower, fold, unfold),
        "foldEdgeLengthResidual" => abs(edge_length(below) - edge_length(frame.lower)),
        "crossingToStageEdge" => norm(sub(crossing, scale(add(seam_left, seam_right), 0.5))),
        "remaining" =>
          "The folded THERE and intervening Stage are rigid comparisons on the inherited Bar and S-E-A-M. Their mounted closing and finite OVER ACROSS passage remain open."
      },
      "pointing" => pointing(crossing, eye, up, survey["pointer"]),
      "eighthDoor" => %{
        "survey" => Map.take(eighth, ~w(id source points threshold bearing)),
        "surveySpan" => [norm(sub(door_b, door_a)), norm(sub(door_d, door_a))],
        "cylinder" => Map.take(survey["cylinder"], ~w(id source points threshold width height)),
        "mount" => nil
      },
      "p1" => %{
        "originatingToCage" =>
          ProjectioningManifold.incidence(opening, approach_mouth, approach_ray),
        "seatedToCage" => ProjectioningManifold.incidence(opening, mouth, ray),
        "seatedMouthDistance" => norm(sub(cage_center, mouth)),
        "approachMouthDistance" => norm(sub(cage_center, approach_mouth)),
        "remaining" =>
          "Exact bodily issue, mounted Voice-to-Cage transform and carrier thickness remain held."
      },
      "charts" => %{
        "A" => chart("A", points, here["corners"], below, stage),
        "B" => chart("B", points, here["corners"], below, stage)
      }
    }
  end

  defp pointing(crossing, eye, up, inherited) do
    direction = unit(Computatorium.axes().out)
    extent = inherited["extent"]
    toward = add(crossing, scale(direction, extent))
    from = add(crossing, scale(direction, -extent))
    seated = unit(sub(crossing, eye))
    angle = :math.atan2(norm(cross(seated, direction)), dot(seated, direction))
    elevated = :math.asin(dot(direction, up))

    %{
      "source" =>
        "CivicInstrument.source/0 · Cross; Computatorium.axes/0 · OUT; responsive-registration.json#/pointer",
      "origin" => crossing,
      "extent" => extent,
      "outComparison" => [crossing, toward],
      "reciprocalComparison" => [crossing, from],
      "cobAtTerminalComparison" => toward,
      "outAngleFromSeatedEyeDegrees" => angle * 180 / :math.pi(),
      "outElevationDegrees" => elevated * 180 / :math.pi(),
      "inheritedPointing" => inherited,
      "ninth" => Computatorium.ninth_join(),
      "tenthSeamMount" => nil,
      "remaining" =>
        "The prior finite extent has a Cross-centered comparison. The TENTH S-E-A-M, dashboard mount and supported under-Table sweep remain open."
    }
  end

  def rooming_token(cards, %{locality: "ROOMING/01"}) do
    if TheatreStanding.current_turn(cards), do: FurnishingSurface.ordinary_occasion(cards)
  end

  def rooming_token(_, _), do: nil

  def table(cards, proposal) do
    acquired =
      (get_in(TraversalingPurchase.course(cards), ["turns"]) || [])
      |> Enum.flat_map(fn
        %{"reciprocalSuccession" => %{"ribbonSection" => binding} = receipt} = turn ->
          [
            %{
              "turn" => turn["index"],
              "preceding" => turn["preceding"],
              "pocket" => turn["aperture"],
              "address" => turn["address"],
              "binding" => binding,
              "receivingFrame" => get_in(receipt, ["road", "receivingFrame"]),
              "collarTransport" =>
                Map.take(
                  get_in(receipt, ["receivingFitment", "collar"]) || %{},
                  ~w(source openedFrom from toward relativeBearing recovered inverseResidual nativeTransportResidual)
                ),
              "fashioningInterval" =>
                Map.take(
                  receipt["fashioningInterval"] || %{},
                  ~w(road turn revision fraction developed interval chord)
                ),
              "standing" => "acquired computationally"
            }
          ]

        _ ->
          []
      end)

    prepared =
      if Enum.empty?(acquired) && is_nil(proposal["draftDigest"]) do
        %{
          "standing" => "prepared inaugural reference",
          "head" => %{"id" => "inaugural/prepared-head", "display" => "0"},
          "tail" => %{"id" => "inaugural/interim-tail", "display" => "0"},
          "pocket" => proposal["pocket"]
        }
      else
        Map.take(proposal, ~w(pocket address from draftDigest apertureOffice))
      end

    %{
      "acquired" => acquired,
      "prospective" => prepared,
      "table" =>
        Map.take(
          proposal["workingTable"] || %{},
          ~w(door source table tablePath tableSource sourceTable reciprocal)
        ),
      "mount" => nil,
      "remaining" =>
        "The TURN order and source intervals are available. Physical capacity, mounted Paper Billboard and axial or circumferential placement remain held."
    }
  end

  defp chart(face, points, here, there, stage) do
    convert = &CardRelationings.point(&1, face)
    native = &CardRelationings.native_point(&1, face)

    %{
      "landmarks" => Map.new(points, fn {name, point} -> {name, convert.(point)} end),
      "nearHERE" => Enum.map(here, convert),
      "foldedTHERE" => Enum.map(there, convert),
      "stageSEAM" => Enum.map(stage, convert),
      "inverseResidual" =>
        inverse_residual(Map.values(points) ++ here ++ there ++ stage, convert, native)
    }
  end

  defp horizontal(point, up), do: sub(point, scale(up, dot(point, up)))

  defp signed_angle(from, toward, up),
    do: :math.atan2(dot(up, cross(from, toward)), dot(from, toward))

  defp inverse_residual(points, forward, inverse),
    do: points |> Enum.map(&norm(sub(&1, inverse.(forward.(&1))))) |> Enum.max()

  defp edge_length([a, b | _]), do: norm(sub(b, a))

  defp normal([a, b, _, d]) do
    unit(cross(sub(b, a), sub(d, a)))
    |> Enum.map(fn value -> if value == 0, do: 0.0, else: value end)
  end
end
