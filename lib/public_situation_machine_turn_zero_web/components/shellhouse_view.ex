defmodule PublicSituationMachineTurnZeroWeb.ShellhouseView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CivicInstrument,
    FurnishingSurface,
    ResponsiveApproach,
    SheetAugmentation,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZeroWeb.SheetAugmentationView

  def reference do
    approach = ResponsiveApproach.source()
    frame = FurnishingSurface.geometry(0)

    %{
      seam: frame.seam,
      bar: frame.bar,
      upper: frame.upper,
      lower: frame.lower,
      camera: frame.camera,
      here: approach["screens"]["here"],
      perch: approach["screens"]["perch"],
      apron: approach["screens"]["down"],
      cylinder: approach["cylinder"],
      ground: approach["origin"],
      stand: TheatreStanding.referent("understage"),
      reciprocal_computer: approach["screens"]["cabinetCenter"]
    }
  end

  attr :reference, :map, required: true

  def seam(assigns) do
    ref = assigns.reference
    seam = ResponsiveApproach.project(ref.seam, ResponsiveApproach.initial())
    [across, vertical] = hd(seam)
    [right, _] = List.last(seam)

    assigns =
      assign(assigns,
        from: across,
        to: right,
        vertical: vertical,
        seam: CivicInstrument.points(seam),
        bar: project(ref.bar)
      )

    ~H"""
    <svg
      id="shellhouse-seam"
      viewBox={"#{@from - 4} #{@vertical - 6} #{@to - @from + 8} 12"}
      role="img"
      aria-label="Transverse bar at the HERE Square and approaching Landinging SEAM"
      data-world={Jason.encode!(@reference.seam)}
      data-bar={Jason.encode!(@reference.bar)}
      data-here={Jason.encode!(@reference.here)}
      data-monitor={Jason.encode!(@reference.upper)}
      data-lower={Jason.encode!(@reference.lower)}
      data-camera={Jason.encode!(@reference.camera)}
    >
      <polyline class="shellhouse-seam-line" points={@seam} />
      <polyline class="shellhouse-transverse-bar" points={@bar} />
    </svg>
    """
  end

  attr :reference, :map, required: true
  attr :face, :string, required: true
  attr :selected, :integer, required: true
  attr :signed_selection, :boolean, default: false
  attr :turn, :integer, required: true

  def waistband(assigns) do
    native = SheetAugmentation.panels(assigns.face)

    points =
      Enum.flat_map(native, fn square ->
        Enum.map(square["waistband"], &screen(&1, assigns.face))
      end)

    {left, top, width, height} = bounds(points)

    assigns =
      assign(assigns,
        viewbox: "#{left - 6} #{top - 6} #{width + 12} #{height + 12}",
        aspect: "#{width + 12} / #{height + 12}"
      )

    ~H"""
    <svg
      id="shellhouse-waistband-geometry"
      viewBox={@viewbox}
      style={"--waistband-proportion: #{@aspect}"}
      aria-label="FOUR Squares and THREE WEDGING relations"
      data-perch={Jason.encode!(@reference.perch)}
      data-computer={Jason.encode!(@reference.reciprocal_computer)}
      data-material-turn={@turn}
      data-segmentation="NINTH"
    >
      <SheetAugmentationView.waistband
        face={@face}
        selected={@selected}
        signed_selection={@signed_selection}
      />
    </svg>
    """
  end

  attr :reference, :map, required: true

  def apron(assigns) do
    ref = assigns.reference
    apron = ref.apron ++ [hd(ref.apron)]
    mouth = ref.cylinder["points"] ++ [hd(ref.cylinder["points"])]
    paths = [apron, mouth, [ref.ground, ref.cylinder["threshold"]]]
    viewing = ResponsiveApproach.initial()
    flat = Enum.map(paths, &ResponsiveApproach.project(&1, viewing))

    points = Enum.flat_map(flat, fn path -> Enum.map(path, &List.to_tuple/1) end)
    {left, top, width, height} = bounds(points)

    assigns =
      assign(assigns,
        paths: Enum.map(flat, &CivicInstrument.points/1),
        viewbox: "#{left - 6} #{top - 6} #{width + 12} #{height + 12}",
        aspect: "#{width + 12} / #{height + 12}"
      )

    ~H"""
    <svg
      id="shellhouse-apron-geometry"
      viewBox={@viewbox}
      style={"--apron-proportion: #{@aspect}"}
      role="img"
      aria-label="Stage Apron FROM the ROUNDABOUT Gallery toward the Groundward cylinder"
      data-apron={Jason.encode!(@reference.apron)}
      data-cylinder={Jason.encode!(@reference.cylinder["threshold"])}
      data-ground={Jason.encode!(@reference.ground)}
    >
      <polyline class="shellhouse-apron-fold" points={Enum.at(@paths, 0)} />
      <polyline class="shellhouse-cylinder-mouth" points={Enum.at(@paths, 1)} />
      <polyline class="shellhouse-groundward-line" points={Enum.at(@paths, 2)} />
    </svg>
    """
  end

  attr :reference, :map, required: true
  attr :from, :list, required: true
  attr :face, :string, required: true
  attr :office, :string, default: nil

  def connection(assigns) do
    target = CardRelationings.point(assigns.reference.stand, assigns.face)
    [a, b] = assigns.reference.bar
    across = Enum.zip_with(a, b, &((&1 + &2) / 2))

    projected =
      Enum.map(
        [assigns.from, CardRelationings.point(across, assigns.face), target],
        &screen(&1, assigns.face)
      )

    assigns =
      assign(assigns,
        target: target,
        points: Enum.map_join(projected, " ", fn {x, y} -> "#{x},#{y}" end)
      )

    ~H"""
    <polyline
      :if={@office}
      id="shellhouse-regarding-connection"
      class="shellhouse-regarding-connection"
      data-sign={@office}
      data-from={Jason.encode!(@from)}
      data-stand={Jason.encode!(@target)}
      data-via={Jason.encode!(@reference.bar)}
      points={@points}
    />
    """
  end

  defp screen(point, face), do: TheatreStanding.screen(point, face)

  defp project(path),
    do: CivicInstrument.points(ResponsiveApproach.project(path, ResponsiveApproach.initial()))

  defp bounds(points) do
    {left, right} = points |> Enum.map(&elem(&1, 0)) |> Enum.min_max()
    {top, bottom} = points |> Enum.map(&elem(&1, 1)) |> Enum.min_max()
    {left, top, right - left, bottom - top}
  end
end
