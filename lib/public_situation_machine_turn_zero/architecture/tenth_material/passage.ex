defmodule PublicSituationMachineTurnZero.Architecture.TenthMaterial.Passage do
  @moduledoc """
  Server-side correspondence for the Fourteenth's bounded computational RE-STEP.

  The elected ROOMING comes from the LiveView's constitutional encounter. The
  signed crossing and readback come from the source chart, independent of the
  browser's camera, submitted geometry, or claimed occupied clearance.
  """

  @source Path.expand(
            "../../../../docs/architecture/inspectioning/one-working-machine/fourteenth-geometry-authority.json",
            __DIR__
          )
  @external_resource @source
  @chart Jason.decode!(File.read!(@source))
  @room "rooming:pretend/01"
  @pocket @room <> "/pocketing/01"
  @epsilon 1.0e-8

  def elected?(%{phase: :pocketing, room: "ROOMING/01"}), do: true
  def elected?(_), do: false

  def witness(
        %{
          "room" => @room,
          "pocket" => @pocket,
          "term" => term,
          "revision" => revision,
          "source" => source,
          "fieldside" => %{"observation" => "seat", "sourceRevision" => source_revision}
        } = draft,
        pose
      ) do
    seam = @chart["seam"]

    with true <- elected?(pose),
         {:ok, crossing} <- signed_crossing(seam),
         {:ok, plane} <- back_plane(draft) do
      {:ok,
       %{
         "chart" => @chart["revision"],
         "inheritedGeometry" => @chart["source"],
         "authority" => "qualified computational PRETEND",
         "term" => term,
         "draftRevision" => revision,
         "origination" => source,
         "sourceRevision" => source_revision,
         "room" => @room,
         "pocket" => @pocket,
         "seam" => seam["id"],
         "aperture" => seam["nearAperture"],
         "course" => [seam["comparisonFrom"], crossing, seam["comparisonToward"]],
         "arrival" => @chart["table"]["receiverId"],
         "backPlane" => plane,
         "clasp" => "B held toward A",
         "occupiedReceipt" => nil
       }}
    else
      false -> {:error, :pocketing}
      {:error, _reason} = error -> error
    end
  end

  def witness(_, _), do: {:error, :field_source}

  def signed_crossing(%{
        "id" => "AI:seam",
        "nearAperture" => "near-aperture:monitor-center",
        "from" => [west, y, z],
        "toward" => [east, y, z],
        "center" => [x, y, z],
        "normal" => [0, 0, 1] = normal,
        "comparisonFrom" => [a, b, c] = from,
        "comparisonToward" => [d, e, f] = toward
      })
      when east - west == 4 and 2 * x == west + east and is_number(y) and is_number(z) and
             is_number(a) and is_number(b) and is_number(c) and is_number(d) and is_number(e) and
             is_number(f) do
    center = [x, y, z]
    before = dot(subtract(from, center), normal)
    beyond = dot(subtract(toward, center), normal)

    if before < 0 and beyond > 0 do
      crossing = translate(from, subtract(toward, from), -before / (beyond - before))

      if separation(crossing, center) < @epsilon,
        do: {:ok, crossing},
        else: {:error, :seam}
    else
      {:error, :seam}
    end
  end

  def signed_crossing(_), do: {:error, :seam}

  def back_plane(%{"wedging" => %{"anchor" => [x, y, z] = origin}})
      when is_number(x) and is_number(y) and is_number(z) do
    [u, v, glass] = @chart["seam"]["center"]
    [rx, ry, rz] = @chart["table"]["receiver"]
    [tx, _, tz] = @chart["table"]["center"]
    [dx, dy] = [x - u, y - v]

    if abs(z - glass) < @epsilon and abs(dx) <= 0.5 and abs(dy) <= 0.5 do
      receiver = [rx + 0.25 * dx, ry, rz - 0.25 * dy]
      radial = subtract(receiver, [tx, ry, tz])
      [ax, _, az] = Enum.map(radial, &(&1 / separation(radial, [0, 0, 0])))

      {:ok,
       %{
         "source" => origin,
         "sourceBasis" => [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
         "origin" => receiver,
         "tangent" => [ax, 0, az],
         "across" => [az, 0, -ax],
         "normal" => [0, 1, 0],
         "span" => 0.25,
         "signedCoefficients" => [dx, dy],
         "office" => "prospective Table STAGING and retained B Surface"
       }}
    else
      {:error, :wedging}
    end
  end

  def back_plane(_), do: {:error, :wedging}

  defp subtract([a, b, c], [x, y, z]), do: [a - x, b - y, c - z]
  defp dot([a, b, c], [x, y, z]), do: a * x + b * y + c * z

  defp translate([a, b, c], [x, y, z], t), do: [a + t * x, b + t * y, c + t * z]

  defp separation(a, b) do
    delta = subtract(a, b)
    :math.sqrt(dot(delta, delta))
  end
end
