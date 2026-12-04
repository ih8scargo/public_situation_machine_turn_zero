defmodule PublicSituationMachineTurnZero.Architecture.FifteenthContraption do
  @moduledoc """
  The registered representative CROSS, finite pedal and appointed contact.
  Rehearsal advances a LiveView-local pose. Only the explicit FT transaction
  may use the independently calculated terminal contact to close the Valve.
  """

  @authority Path.expand(
               "../../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption-authority.json",
               __DIR__
             )
  @external_resource @authority
  @chart Jason.decode!(File.read!(@authority))
  @tolerance 1.0e-8

  def inactive, do: %{phase: "inactive", material: nil, origin: nil}

  def advance(current, "read", _exact), do: {:ok, current}

  def advance(%{phase: "inactive"}, "start", exact) do
    reference =
      exact ||
        %{"material" => "fifteenth:registered-pedal-specimen", "source" => @chart["source"]}

    {:ok, %{phase: "rest", material: reference["material"], origin: reference["source"]}}
  end

  def advance(%{phase: "rest"} = pose, "pivot", _), do: {:ok, %{pose | phase: "pivot"}}
  def advance(%{phase: "pivot"} = pose, "step", _), do: {:ok, %{pose | phase: "crossing"}}

  def advance(%{phase: "crossing"} = pose, "lower", _) do
    with {:ok, _} <- terminal_contact(@chart), do: {:ok, %{pose | phase: "down-under"}}
  end

  def advance(%{phase: "down-under"} = pose, "regard", _),
    do: {:ok, %{pose | phase: "upstanding"}}

  def advance(%{phase: phase}, "return", _) when phase != "inactive", do: {:ok, inactive()}
  def advance(_pose, _action, _exact), do: {:error, :pose}

  def readback(pose, success) do
    contacted = pose.phase in ["down-under", "upstanding"]

    Map.merge(pose, %{
      ok: success,
      contact: contacted,
      valve: if(contacted, do: "closed", else: "unchanged"),
      authority: "PRETEND rehearsal",
      receipt: nil
    })
  end

  def witness(%{
        "term" => term,
        "material" => material,
        "source" => source,
        "revision" => revision
      }) do
    with {:ok, transfer} <- terminal_contact(@chart) do
      {:ok,
       Map.merge(transfer, %{
         "schema" => @chart["schema"],
         "originatingTerm" => term,
         "material" => material,
         "originatingSource" => source,
         "authoredRevision" => revision,
         "authority" => "private computational PRETEND",
         "occupiedReceipt" => nil
       })}
    end
  end

  @doc false
  def authority, do: @chart

  def terminal_contact(%{
        "table" => %{
          "surface" => [x, top, z],
          "underside" => underneath,
          "datum" => [x, datum, z],
          "bore" => bore
        },
        "cross" => %{"side" => 2, "id" => cross},
        "crossing" => %{"id" => crossing, "legacyFour" => legacy},
        "profile" => %{
          "width" => width,
          "thickness" => thickness,
          "representativeLength" => length
        },
        "pan" => %{
          "id" => "cb:seat",
          "face" => "seat-pan:UP",
          "low" => [min_x, min_y, min_z],
          "high" => [max_x, max_y, max_z]
        },
        "pedal" => %{
          "id" => pedal,
          "bearing" => [0, -1, 1],
          "target" => "cb:seat",
          "halfWidth" => half_width,
          "halfThickness" => half_thickness,
          "shoeAnkle" => [shoe_x, _, ankle_z],
          "shoeToe" => [shoe_x, _, toe_z]
        },
        "camera" => %{"origin" => [x, eye_y, z], "toward" => [x, top, z]},
        "valve" => %{"id" => valve}
      })
      when underneath < datum and datum < top and min_y < max_y and eye_y - datum == 3 and
             width > 0 and thickness > 0 and length > 0 and half_width > 0 and half_thickness > 0 do
    diagonal = :math.sqrt(2)
    half_projected = (length + thickness) / (2 * diagonal)
    travel_y = top - underneath + 2 * half_projected
    foot_length = abs(toe_z - ankle_z) / 2
    center_z = (min_z + max_z) / 2
    rest = [shoe_x, max_y + half_thickness + travel_y, center_z - travel_y]
    terminal = [shoe_x, max_y + half_thickness, center_z]

    radial =
      travel_y +
        :math.sqrt(
          :math.pow(width / 2, 2) + :math.pow(thickness / 2, 2) + :math.pow(length / 2, 2)
        )

    if foot_length > @tolerance and min_x < shoe_x - half_width and shoe_x + half_width < max_x and
         min_z < center_z - foot_length and center_z + foot_length < max_z and radial < bore do
      {:ok,
       %{
         "cross" => cross,
         "crossing" => crossing,
         "retainedFour" => legacy,
         "crossCourse" => [
           [x, top + half_projected, z],
           [x, top, z + half_projected],
           [x, underneath - half_projected, z + travel_y]
         ],
         "tablePlane" => top,
         "boundedBoreMargin" => bore - radial,
         "invariantCamera" => [x, eye_y, z],
         "scope" =>
           "signed and swept bounded representative through Table; complete loaded transfer unqualified",
         "appointedContact" => %{
           "pedal" => pedal,
           "target" => "cb:seat",
           "face" => "seat-pan:UP",
           "point" => [shoe_x, max_y, center_z],
           "from" => rest,
           "toward" => terminal,
           "travel" => diagonal * travel_y,
           "separation" => travel_y,
           "bearing" => [0, -1 / diagonal, 1 / diagonal],
           "halfProfile" => [half_width, half_thickness, foot_length],
           "overtravel" => "refused",
           "scope" => "bounded computational contact"
         },
         "valve" => valve
       }}
    else
      {:error, :pedal_contact}
    end
  end

  def terminal_contact(_), do: {:error, :pedal_contact}
end
