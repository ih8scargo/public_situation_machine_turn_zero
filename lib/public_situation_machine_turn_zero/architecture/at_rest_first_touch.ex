defmodule PublicSituationMachineTurnZero.Architecture.AtRestFirstTouch do
  @moduledoc "The inaugural signed input and its separate, retained HALF references."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStagePlate,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @controls ~w(keyboard-or-assistive touch-control pointer-control unmeasured-command)
  @screen_modes ~w(touch pointer)
  @epsilon 1.0e-9

  def capture(cards, nil, holding), do: capture(cards, %{"mode" => "unmeasured-command"}, holding)

  def capture(cards, %{"mode" => mode} = input, holding)
      when mode in @controls or mode in @screen_modes do
    monitor = AtRestStagePlate.first_touch_monitor()

    with {:ok, presentation} <- presentation(mode, input, monitor) do
      halves =
        Computatorium.registration().inscriptions
        |> Enum.filter(&(&1.id in ["half-here", "half-across"]))
        |> Enum.zip_with(["human-retained", "cob-toward-finger"], fn row, id ->
          %{
            "id" => id,
            "extent" => 0.5,
            "materialTransferred" => false,
            "preparedReference" => %{
              "source" => row.source,
              "A" => row.points,
              "B" => Enum.map(row.points, &CardRelationings.point(&1, "B")),
              "return" => row.points
            },
            "actualEndpoint" => nil
          }
        end)

      {:ok,
       %{
         "office" => "FIRST TOUCH Chaining",
         "holding" => holding,
         "occasion" => cards["sequence"] + 1,
         "mode" => mode,
         "before" => "rest",
         "after" => "seated",
         "turn" => 0,
         "extent" => 1,
         "halves" => halves,
         "chaining" => chaining(halves, holding, cards["sequence"] + 1),
         "registeredMonitor" => monitor.source,
         "bodilyEye" => monitor.eye,
         "bodilyEyeTowardMonitor" => monitor.centerward,
         "presentation" => presentation,
         "poofingCrossLock" => nil,
         "actualFinger" => nil,
         "materialEffect" => "none"
       }}
    end
  end

  def capture(_, _, _),
    do: {:error, "Elect FIRST TOUCH from the current signed screen or accessible control."}

  defp chaining([human, cob], holding, occasion) do
    # These filed consecutive witnesses supply a prepared joint only. They do
    # not bind the finger, Screen ray or original material purchase.
    with [here, joint] <- human["preparedReference"]["A"],
         [^joint, toward] <- cob["preparedReference"]["A"] do
      %{
        "holding" => holding,
        "occasion" => occasion,
        "office" => "Prepared ONE · two consecutive HALF offices",
        "sourceOrder" => [human["id"], cob["id"]],
        "A" => [here, joint, toward],
        "B" => Enum.map([here, joint, toward], &CardRelationings.point(&1, "B")),
        "return" => [here, joint, toward],
        "actualJoint" => nil,
        "actualEndpoints" => nil
      }
    end
  end

  defp presentation(mode, input, _monitor) when mode in @controls do
    if Map.keys(input) == ["mode"] do
      {:ok,
       %{
         "viewport" => nil,
         "finitePoint" => nil,
         "standing" => "Input has no measured screen XY."
       }}
    else
      {:error, "Use screen-local coordinates only with the appointed presentation ray."}
    end
  end

  defp presentation(
         mode,
         %{"viewport" => [u, v], "origin" => origin, "ray" => ray, "monitor" => source},
         %{source: source, dimensions: [width, height | _], faces: %{"A" => face}} = monitor
       )
       when mode in @screen_modes and is_number(u) and is_number(v) and
              u >= 0 and u <= 1 and v >= 0 and v <= 1 do
    with true <- point?(origin) and point?(ray),
         true <- abs(norm(ray) - 1) < 1.0e-6 do
      [across, upward, _normal] = face.basis

      corners =
        for {x, y} <- [{-0.5, -0.5}, {0.5, -0.5}, {0.5, 0.5}, {-0.5, 0.5}] do
          face.origin |> add(scale(across, x * width)) |> add(scale(upward, y * height))
        end

      cut = ProjectioningManifold.finite_incidence(corners, origin, ray)

      report = %{
        "viewport" => [u, v],
        "rayA" => %{"origin" => origin, "direction" => ray},
        "rayB" => %{
          "origin" => CardRelationings.point(origin, "B"),
          "direction" => ClaspedSections.vector(ray, "B")
        },
        "faceSource" => source
      }

      {:ok, Map.merge(report, read_cut(cut, monitor))}
    else
      _ -> {:error, "Recover the bounded viewport and its directed presentation ray."}
    end
  end

  defp presentation(_, _, _),
    do:
      {:error,
       "FIRST TOUCH is outside the signed Monitor presentation or its source has changed."}

  defp read_cut(%{inside: true, parameter: t, point: point, uv: uv}, monitor) when t > @epsilon do
    b = CardRelationings.point(point, "B")

    %{
      "standing" => "Finite forward presentation",
      "uv" => uv,
      "depth" => t,
      "local" =>
        Enum.map(monitor.faces["A"].basis, &coordinate(point, monitor.faces["A"].origin, &1)),
      "finitePoint" => %{
        "A" => point,
        "B" => b,
        "return" => CardRelationings.native_point(b, "B")
      }
    }
  end

  defp read_cut(_, _),
    do: %{"standing" => "Finite forward Monitor contact refused", "finitePoint" => nil}

  defp coordinate(point, origin, axis),
    do: Enum.sum(Enum.zip_with(sub(point, origin), axis, &Kernel.*/2))

  defp point?([x, y, z]), do: Enum.all?([x, y, z], &(is_number(&1) and abs(&1) <= 100))
  defp point?(_), do: false
end
