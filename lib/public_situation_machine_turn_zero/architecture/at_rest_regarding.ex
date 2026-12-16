defmodule PublicSituationMachineTurnZero.Architecture.AtRestRegarding do
  @moduledoc "Source-local reversible Card views. No election here enters the material Motor."
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    NinthPerch,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  # Bill Sixteenth fed2d3b1 terminal-tunnel/recover.exs. These are trial
  # viewpoints in each registered face, never an independent Human's Eye.
  def standings(chart) when chart in ~w(A B) do
    two = CivicInstrument.source()["cross"]["paths"] |> hd() |> Enum.take(4)
    reliable = ProjectioningManifold.reliable()
    flat = NinthPerch.read()
    [a, _, _, d] = flat.readable.corners
    size = norm(sub(d, a))
    four = Computatorium.measures().contiguous_square
    projected = ProjectioningManifold.square(reliable["guide"]["origin"], basis(two), four)
    inscribed = ProjectioningManifold.square(flat.origin, flat.readable.basis, size)

    for {id, name, source, corners} <- [
          {"two", "TWO Cross", "CivicInstrument · cross/paths/0", two},
          {"monitor", "Monitor-centered FOUR", "Seventeenth C · monitor-FOUR-projected-HERE",
           projected["corners"]},
          {"flat", "NINTH rectangular Flat", "NinthPerch · readable", flat.readable.corners},
          {"inscribed", "NINTH inscribed square", "Bill Fifteenth · inscribed comparison",
           inscribed["corners"]}
        ] do
      Map.merge(approach(corners, reliable["here"], chart), %{id: id, name: name, source: source})
    end
  end

  defp basis([a, b, _, d]) do
    u = unit(sub(b, a))
    v = unit(sub(d, a))
    [u, v, cross(u, v)]
  end

  defp approach([a, b, corner, d] = corners, here, chart) do
    [u, v, n] = axes = basis(corners)
    width = norm(sub(b, a))
    height = norm(sub(d, a))
    center = scale(add(a, corner), 0.5)
    offset = add(scale(n, max(1.2, width * 1.6)), add(scale(u, 0.24), scale(v, 0.32)))
    from = add(center, offset)
    opposite = sub(center, offset)
    point = &CardRelationings.point(&1, chart)
    signed = Enum.map(corners, point)

    view = fn eye, target ->
      ray = sub(point.(target), point.(eye))
      hit = ProjectioningManifold.incidence(signed, point.(eye), ray)
      %{eye: eye, focus: target, signed_eye: point.(eye), signed_focus: point.(target), hit: hit}
    end

    # Normalize each planar coordinate separately. The two NINTH scales differ.
    [sx, sy] = [width / here["extent"], height / here["extent"]]

    correspondences =
      for original <- here["corners"] do
        [x, y, z] = CardThreshold.chart(original, here["center"], here["basis"])
        mapped = CardThreshold.resolve([sx * x, sy * y, z], center, axes)
        [r, s, t] = CardThreshold.chart(mapped, center, axes)
        recovered = CardThreshold.resolve([r / sx, s / sy, t], here["center"], here["basis"])
        %{here: point.(original), target: point.(mapped), inverse: norm(sub(original, recovered))}
      end

    %{
      chart: chart,
      basis: Enum.map(axes, &ClaspedSections.vector(&1, chart)),
      width: width,
      height: height,
      diagonal: :math.atan2(height, width) * 180 / :math.pi(),
      corners: corners,
      signed: signed,
      correspondence: correspondences,
      from: view.(from, center),
      through: view.(from, corner),
      toward: view.(opposite, center),
      interior: view.(from, add(center, scale(sub(corner, center), 0.9)))
    }
  end

  # Bill CR-077: the direction normal to the receipt does not run along YT.
  def receiver(
        %{
          plane: %{
            "corners" => [a, b, c, d] = corners,
            "center" => center,
            "basis" => [xt, yt, normal] = axes
          }
        } = source,
        chart
      )
      when chart in ~w(A B) do
    lower = scale(add(a, b), 0.5)
    upper = scale(add(c, d), 0.5)

    valid =
      norm(sub(scale(add(lower, upper), 0.5), center)) < 1.0e-9 and
        norm(sub(cross(xt, yt), normal)) < 1.0e-9 and abs(dot(xt, yt)) < 1.0e-9 and
        norm(sub(sub(b, a), sub(c, d))) < 1.0e-9 and
        Enum.all?([{sub(b, a), xt}, {sub(d, a), yt}], fn {edge, axis} ->
          norm(edge) > 1.0e-9 and norm(sub(unit(edge), axis)) < 1.0e-9
        end)

    if valid do
      point = &CardRelationings.point(&1, chart)
      signed = Enum.map(corners, point)
      [x, y, n] = Enum.map(axes, &ClaspedSections.vector(&1, chart))
      eye = point.(NinthPerch.read().groundward.eye)
      ray = sub(point.(center), eye)
      hit = fn direction -> ProjectioningManifold.incidence(signed, eye, direction) end

      # A keeps the registered THROUGH ray. B starts at the addressed
      # upper-right and looks toward the already acquired section.
      approaches =
        Map.new(standings(chart), fn row ->
          corner = row.through.focus

          {origin, target} =
            if chart == "A", do: {row.through.eye, corner}, else: {corner, center}

          direction = sub(point.(target), point.(origin))
          incidence = ProjectioningManifold.incidence(signed, point.(origin), direction)

          {row.id,
           %{
             eye: origin,
             focus: target,
             hit: incidence,
             forward_inside:
               not is_nil(incidence) and incidence.inside and incidence.parameter > 0
           }}
        end)

      %{
        approaches: approaches,
        monitor: Computatorium.native_world()["stock"]["cb:monitor"]["bounds"],
        identity:
          Map.take(source, [:pocket, :address, :turn, :material, :preceding, :draft_revision]),
        phase: if(Map.has_key?(source, :turn), do: "acquired", else: "prepared"),
        chart: chart,
        corners: signed,
        native: corners,
        centered: [lower, center, upper],
        second_xt: Enum.map([a, b], point),
        toward_yt: Enum.map([lower, center, upper], point),
        axes: %{xt: x, yt: y, receipt_normal: n},
        forward: hit.(ray),
        backward: hit.(scale(ray, -1)),
        outside:
          ProjectioningManifold.incidence(signed, add(eye, scale(x, norm(sub(b, a)))), ray),
        inverse:
          Enum.zip_with(corners, signed, fn p, q ->
            norm(sub(p, CardRelationings.native_point(q, chart)))
          end)
          |> Enum.max()
      }
    end
  end

  def receiver(_, _), do: nil
end
