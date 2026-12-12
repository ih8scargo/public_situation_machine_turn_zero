defmodule Earline.ResponsiveSectionWitness do
  use Phoenix.Component

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CageCensus,
    CardRelationings,
    InscriptionResolution
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  def read_source do
    scene = AtRestScene.read()
    # The initial component reads the same native Things as the ordinary aperture.
    # Moving the viewer, or opening one section, leaves their registered source intact.
    essential =
      Enum.filter(scene.things, &(&1.id in ~w(bodily-cob seat working-seam ninth-perch)))

    %{
      geometry: scene.geometry_revision,
      frame: scene.frame,
      things: Enum.map(essential, &Map.take(&1, [:id, :source, :origin, :shapes]))
    }
  end

  def elective_pair do
    cage = InscriptionResolution.curved_cage("inscription-letter-18")
    station_index = 96
    station = Enum.at(SnailBody.reference_arc().samples, station_index)
    addressed = CageCensus.resolve("EIGHT/0/0/0")

    # Letter coordinates stay in the Letter's own frame. The Snail station and EIGHT
    # cell carry separate chart/scope records until a signed mount qualifies the join.
    %{
      letter: %{
        id: cage["id"],
        glyph: cage["letter"],
        source: cage["source"],
        frame: "native Letter-local",
        interval: cage["interval"],
        forward: cage["native"]["from"],
        toward: cage["native"]["toward"],
        near: hd(cage["native"]["faces"]),
        far: Enum.at(cage["native"]["faces"], 1)
      },
      coil: %{
        id: "snail-radial-arc-v1",
        station: station_index,
        source: "SnailBody.reference_arc/0",
        point: station.point,
        tangent: station.tangent,
        frame: "Snail-local"
      },
      cell: %{
        id: addressed["id"],
        A: addressed["center"],
        B: addressed["frameB"],
        inverse: CardRelationings.native_point(addressed["frameB"], "B")
      }
    }
  end

  attr :source, :map, required: true
  attr :detail, :map, default: nil

  def surface(assigns) do
    ~H"""
    <section id="ordinary-aperture" data-geometry={@source.geometry} data-frame={@source.frame}>
      <%!-- One signed source packet. A renderer hook owns camera and mesh state on the stable canvas. --%>
      <div
        id="ordinary-native-projection"
        phx-update="ignore"
        data-world={Jason.encode!(@source.things)}
      >
        <canvas id="ordinary-regarding" aria-label="Bug-Eyed Aperture" tabindex="0">
          Regard the registered Things by their source addresses.
        </canvas>
      </div>
      <%!-- Consoling reads the elected signed source. The authorized writer stays at its existing source. --%>
      <aside id="ordinary-consoling" aria-label="Consoling">
        <%= if @detail do %>
          <section id={"section-#{@detail.letter.id}"} data-native={Jason.encode!(@detail)}>
            <h2>Letter {@detail.letter.glyph}</h2>
            <p>Signed source interval {Enum.join(@detail.letter.interval, " to ")}</p>
            <p>Snail station {@detail.coil.station}. The common mount awaits qualification.</p>
          </section>
        <% end %>
      </aside>
    </section>
    """
  end
end

alias Earline.ResponsiveSectionWitness, as: Witness
initial = Witness.read_source()
detail = Witness.elective_pair()
true = length(initial.things) == 4
true = detail.letter.interval == [0.68, 0.72]

true =
  Enum.zip(detail.cell[:A], detail.cell.inverse)
  |> Enum.all?(fn {a, b} -> abs(a - b) < 1.0e-12 end)

false = detail.letter.frame == detail.coil.frame

render = fn source, selected ->
  %{__changed__: nil, source: source, detail: selected}
  |> Witness.surface()
  |> Phoenix.HTML.Safe.to_iodata()
  |> IO.iodata_to_binary()
end

before = render.(initial, nil)
after_election = render.(initial, detail)
true = render.(initial, nil) == before

# Local component demonstration. Use the same parser technology as Phoenix tests.
if Code.ensure_loaded?(LazyHTML) do
  for html <- [before, after_election] do
    document = LazyHTML.from_fragment(html)
    1 = document |> LazyHTML.filter("#ordinary-regarding") |> Enum.count()
    1 = document |> LazyHTML.filter("#ordinary-native-projection") |> Enum.count()
  end
end

IO.puts(
  Jason.encode!(%{
    geometry: initial.geometry,
    source_ids: Enum.map(initial.things, & &1.id),
    initial_html_bytes: byte_size(before),
    selected_html_bytes: byte_size(after_election),
    elective_bytes: byte_size(after_election) - byte_size(before),
    selected_native_cage_and_coil: detail,
    exact_render_after_return: true,
    scope:
      "Isolated HEEx component rendered under the compiled 4402 modules. No running LiveView or client-side mesh is mounted by this script."
  })
)
