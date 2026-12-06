defmodule PublicSituationMachineTurnZero.Architecture.AnchoredProjectioning do
  @moduledoc "Deterministic PRETEND registers for the Twenty-Second Projectioning Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    ConjointDiorama,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, scale: 2, norm: 1]

  def registration(index, previous, receiving, election) do
    prior = ProjectioningManifold.inherited_plane(previous)
    face = election["fromFace"] || "A"

    from =
      get_in(election, ["conjoint", "pin"]) ||
        if(previous,
          do: previous["projectedFooting"] || previous["origin"],
          else: prior["center"]
        )

    prior = ConjointDiorama.departure(prior, election)

    appointed = CardRelationings.point(from, face)
    native = CardRelationings.native_point(appointed, face)
    local = CardThreshold.chart(native, prior["center"], prior["basis"])
    inherited = CardThreshold.resolve(local, receiving["center"], receiving["basis"])
    sections = ProjectioningManifold.wedging(prior, receiving["center"])
    path = Enum.map(sections, & &1["center"])
    arc = Bearingings.arc(path, face)
    developed = arc["developed"]
    chord = arc["chord"]
    departure = receiving["pocket"]

    %{
      "index" => [index, departure["source"], departure["sourceAddress"]],
      "preceding" =>
        previous &&
          (get_in(previous, ["anchored", "index"]) ||
             [previous["index"], previous["aperture"], previous["address"] || [0, 0]]),
      "office" => "new aperture · Diagonal A",
      "fromFace" => face,
      "curvature" => arc,
      "reciprocalCurvature" => Bearingings.arc(path, if(face == "A", do: "B", else: "A")),
      "wordStanding" =>
        Map.new(
          ["A", "B"],
          &{&1, Bearingings.word_standing(prior["center"], receiving["center"], &1)}
        ),
      "fromChart" => appointed,
      "inheritedLocal" => local,
      "inheritedProjectioning" => inherited,
      "return" => from,
      "chartResidual" => norm(sub(native, from)),
      "calibrationing" => calibrationing(local),
      "six" => chord,
      "developed" => developed,
      "seven" =>
        variance(developed, chord, election["stagingFraction"] || election["interpolation"])
    }
  end

  def preview(previous, pocket, address, election) do
    prior = ProjectioningManifold.inherited_plane(previous)

    plane = ConjointDiorama.receiving(pocket, address, election, prior)

    registration(((previous && previous["index"]) || 0) + 1, previous, plane, election)
  end

  def append(turn) do
    here = ProjectioningManifold.reliable()["here"]["center"]

    %{
      "office" => "YT TOWARD YT FROM HERE",
      "anchor" => turn["anchored"] && turn["anchored"]["index"],
      "return" => turn["return"],
      "seat" => turn["seat"],
      "line" => [here, turn["origin"]]
    }
  end

  def calibrationing([_u, v, _normal] = local) do
    [first, second, third | _] = CardThreshold.source()["seam"]["halfSections"]
    [from | _] = first["path"]
    developed = length_of(first["path"])
    additional = Enum.map([second, third], &length_of(&1["path"]))
    nominal = third["extent"]
    furnished = first["extent"]
    # The reliable HERE v ordinate increases toward the Seat. YT is the opposite sense.
    inherited = -v
    credited = min(max(inherited, 0), nominal - furnished)
    available = nominal - furnished - credited

    %{
      "source" => "Twentieth C SEAM quarter trace · bounded correspondence",
      "medium" => furnished,
      "sampledMedium" => developed,
      "additional" => additional,
      "target" => nominal,
      "inheritedLocal" => local,
      "inheritedTowardYT" => inherited,
      "credited" => credited,
      "available" => available,
      "overrun" => max(furnished + inherited - nominal, 0),
      "references" => [from, List.last(first["path"]), List.last(second["path"])],
      "projectioningReference" => List.last(third["path"]),
      "success" => abs(furnished + credited + available - nominal) < 1.0e-10
    }
  end

  def gauge(previous, current, prospective, fraction) do
    %{
      "preceding" => previous,
      "current" => current,
      "prospective" => prospective,
      "particular" =>
        if(prospective, do: variance(prospective["developed"], prospective["six"], fraction)),
      "gimbalizing" => CardRelationings.continuing()["pivot"]["lower"]["step"],
      "regarding" => CardRelationings.continuing()["bearing"]["degrees"]
    }
  end

  def tongue(seam, seat) do
    native =
      CardThreshold.source()["seam"]["halfSections"]
      |> Enum.flat_map(& &1["path"])
      |> Enum.dedup()

    source_chord = sub(List.last(native), hd(native))
    receiving_chord = sub(seat, seam)
    native_basis = return_basis(source_chord)
    receiving_basis = return_basis(receiving_chord)
    ratio = norm(receiving_chord) / norm(source_chord)

    path =
      Enum.map(native, fn point ->
        point
        |> CardThreshold.chart(hd(native), native_basis)
        |> scale(ratio)
        |> CardThreshold.resolve(seam, receiving_basis)
      end)

    %{
      "office" => "Return ALONG THROUGH SIX · PRETEND",
      "path" => path,
      "seat" => seat,
      "predecessor" => seam,
      "developed" => length_of(path),
      "seatResidual" => norm(sub(List.last(path), seat)),
      "oneTenth" => ProjectioningManifold.one_tenth(),
      "engagement" => nil
    }
  end

  defp return_basis([0, y, z] = chord) do
    tangent = scale(chord, 1 / norm(chord))
    normal = scale([0, z, -y], 1 / norm(chord))
    [[1, 0, 0], normal, tangent]
  end

  def variance(developed, chord, fraction) do
    available = developed - chord
    particular = if is_number(fraction), do: fraction * available
    remaining = available - (particular || 0)

    %{
      "available" => available,
      "humanFraction" => fraction,
      "particular" => particular,
      "remaining" => remaining,
      "three" => %{"reliable" => chord, "projected" => chord + (particular || 0)},
      "four" => %{"developed" => developed, "return" => developed - remaining},
      "reciprocalResidual" => abs(chord + (particular || 0) - (developed - remaining))
    }
  end

  defp length_of(path) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)
  end
end
