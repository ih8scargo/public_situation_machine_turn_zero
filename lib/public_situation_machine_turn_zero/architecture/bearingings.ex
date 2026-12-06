defmodule PublicSituationMachineTurnZero.Architecture.Bearingings do
  @moduledoc "Zeroeth reference and signed expression of the appointed reference arc."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, ProjectioningManifold}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, norm: 1, dot: 2, cross: 2]

  def signed_angle(from, toward, axis),
    do: :math.atan2(dot(cross(from, toward), axis), dot(from, toward)) * 180 / :math.pi()

  def zeroeth(face) when face in ["A", "B"] do
    guide = ProjectioningManifold.reliable()["guide"]
    from = CardRelationings.point(guide["origin"], face)
    toward = CardRelationings.point(add(guide["origin"], guide["axis"]), face)

    %{
      "face" => face,
      "from" => from,
      "toward" => toward,
      "axis" => sub(toward, from),
      "degrees" => guide["degrees"],
      "width" => guide["width"]
    }
  end

  def word_standing(origin, destination, face) do
    {here, there} = if face == "A", do: {origin, destination}, else: {destination, origin}
    here = CardRelationings.point(here, face)
    there = CardRelationings.point(there, face)

    %{
      "face" => face,
      "HERE" => here,
      "THERE" => there,
      "FROM HERE" => here,
      "FROM THERE" => there,
      "OVER ACROSS" => sub(there, here),
      "return" => CardRelationings.native_point(there, face)
    }
  end

  def arc(path, face) do
    projected = Enum.map(path, &CardRelationings.point(&1, face))
    zero = zeroeth(face)
    direction = sub(List.last(projected), hd(projected))
    chord = norm(direction)

    developed =
      projected
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)

    %{
      "law" =>
        "SEVENTH SEGMENTATIONING · ABSORPTIONING ENABLEMENTING · STANDING TOWARD VARIANCE FROM THE REFERENCE ARC",
      "zeroeth" => zero,
      "path" => projected,
      "chord" => chord,
      "developed" => developed,
      "alongGuide" => dot(direction, zero["axis"]),
      "bearingFromGuide" =>
        if(chord > 0,
          do:
            :math.acos(max(-1.0, min(1.0, dot(direction, zero["axis"]) / chord))) * 180 /
              :math.pi()
        ),
      "rest" => ["SIX", "EIGHT"],
      "calibratedPhysicalFit" => nil
    }
  end
end
