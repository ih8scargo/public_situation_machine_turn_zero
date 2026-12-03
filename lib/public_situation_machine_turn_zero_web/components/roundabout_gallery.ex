defmodule PublicSituationMachineTurnZeroWeb.RoundaboutGallery do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.RoundaboutGallery, as: Gallery

  @repository "https://github.com/ih8scargo/public_situation_machine_turn_zero"
  @tenth "fcbdeb70a81486c3ab4114d2e4eb767c571323a4"

  def initial, do: Gallery.initial()

  def update(state, "gallery_filter", %{"gallery" => filters}), do: Gallery.filter(state, filters)
  def update(state, "gallery_select", %{"id" => id}), do: Gallery.select(state, id)
  def update(state, "gallery_page", %{"where" => where}), do: Gallery.page(state, where)
  def update(state, "gallery_time", %{"occasion" => id}), do: Gallery.discrete(state, id)

  def update(state, "gallery_related", %{"thing" => thing, "bearing" => bearing}),
    do: Gallery.related(state, thing, bearing)

  def update(state, "gallery_clear", _), do: Gallery.clear_relation(state)
  def update(state, "gallery_return", _), do: Gallery.return(state)
  def update(state, "gallery_compare", _), do: Gallery.compare(state, true)
  def update(state, "gallery_close_comparison", _), do: Gallery.compare(state, false)
  def update(state, _event, _params), do: state

  attr :gallery, :map, required: true

  def eleventh_gallery(assigns) do
    view = Gallery.view(assigns.gallery)

    assigns =
      assign(assigns,
        view: view,
        bearings: Gallery.bearings(),
        repo: @repository,
        tenth: @tenth,
        form:
          to_form(
            %{
              "bearing" => assigns.gallery.bearing,
              "from" => assigns.gallery.from,
              "through" => assigns.gallery.through,
              "query" => assigns.gallery.query
            },
            as: :gallery
          )
      )

    ~H"""
    <section
      id="machine-gallery"
      phx-hook=".ContinuingGallery"
      class="roundabout-gallery"
      aria-labelledby="machine-gallery-heading"
    >
      <header class="roundabout-gallery-header">
        <h2 id="machine-gallery-heading">ROUNDABOUT Regarding Gallery</h2>
        <p>ALONG THROUGH THE ROAD. · THROUGH ALONG THE CATERPILLAR TUNNEL.</p>
        <button id="gallery-compare-eighth" type="button" phx-click="gallery_compare">
          Compare Eighth Fieldside and the current Diorama
        </button>
      </header>

      <.form for={@form} id="gallery-filter" phx-change="gallery_filter" class="roundabout-bearing">
        <label for="gallery-bearing">Bearinging</label>
        <select name="gallery[bearing]" id="gallery-bearing">
          {Phoenix.HTML.Form.options_for_select(@bearings, @gallery.bearing)}
        </select>
        <label for="gallery-query">Find within this Bearinging</label>
        <input id="gallery-query" name="gallery[query]" value={@gallery.query} phx-debounce="200" />
        <fieldset>
          <legend>ALONG THROUGH Time</legend>
          <label for="gallery-from">From</label>
          <select id="gallery-from" name="gallery[from]">
            <option
              :for={{occasion, index} <- @view.occasions}
              value={index}
              selected={index == @gallery.from}
            >
              {occasion["name"]}
            </option>
          </select>
          <label for="gallery-through">Through</label>
          <select id="gallery-through" name="gallery[through]">
            <option
              :for={{occasion, index} <- @view.occasions}
              value={index}
              selected={index == @gallery.through}
            >
              {occasion["name"]}
            </option>
          </select>
        </fieldset>
      </.form>
      <p :if={@view.related_name} id="gallery-related-locality">
        From {@view.related_name}
        <button type="button" phx-click="gallery_clear">Regard all locality relations</button>
      </p>
      <p id="gallery-range" aria-live="polite">
        {@view.from["date"]} · {@view.from["name"]} → {@view.through["date"]} · {@view.through["name"]}
      </p>

      <div :if={@gallery.detail} class="roundabout-gallery-detail" id="gallery-provenance">
        <button id="gallery-return" phx-click="gallery_return" type="button">
          Return to this Bearinging
        </button>
        <h3>{@gallery.detail.label}</h3>
        <p>{@gallery.detail.summary}</p>
        <p :if={@gallery.detail.office} id="gallery-office">{@gallery.detail.office}</p>
        <p :if={@gallery.detail.office_scope} id="gallery-office-scope">
          {@gallery.detail.office_scope}
        </p>
        <p :if={@gallery.detail.geometry}>{@gallery.detail.geometry}</p>
        <p :if={@gallery.detail.standing}>{@gallery.detail.standing}</p>
        <button
          :if={@gallery.detail.comparison}
          id="gallery-detail-comparison"
          type="button"
          phx-click="gallery_compare"
        >
          Compare alongside the current Diorama
        </button>
        <button
          :if={@gallery.detail.renderable}
          type="button"
          data-gallery-regard={@gallery.detail.renderable}
        >
          Bring this Thing toward HERE through the COB
        </button>
        <.link :if={@gallery.detail.route} href={@gallery.detail.route} target="_blank" rel="noopener">
          Open this retained Engineering rehearsal
        </.link>
        <ul :if={@view.related != []} id="gallery-locality-relations">
          <li :for={{key, name} <- @view.related}>
            {name}
            <button
              type="button"
              phx-click="gallery_related"
              phx-value-bearing="thing"
              phx-value-thing={key}
            >
              Regard this Thing
            </button>
            <button
              type="button"
              phx-click="gallery_related"
              phx-value-bearing="activity"
              phx-value-thing={key}
            >
              Related workshops
            </button>
            <button
              type="button"
              phx-click="gallery_related"
              phx-value-bearing="geometry"
              phx-value-thing={key}
            >
              Related geometry
            </button>
          </li>
        </ul>
        <details class="roundabout-source">
          <summary>Exact source and evidence scope</summary>
          <p>{@gallery.detail.source_kind}</p>
          <p>Recorded occasion {@gallery.detail.provenance}</p>
          <.link
            :if={@gallery.detail.revision}
            href={source_url(@repo, @gallery.detail)}
            target="_blank"
            rel="noopener"
          >
            Open the pinned repository source
          </.link>
          <code :if={@gallery.detail.file}>{@gallery.detail.file}</code>
          <code :if={@gallery.detail.revision}>{@gallery.detail.revision}</code>
          <code :if={@gallery.detail.blob}>Git object {@gallery.detail.blob}</code>
          <p :if={is_nil(@gallery.detail.standing)}>
            The source retains its own qualification at this occasion.
          </p>
          <ul :if={@view.prior != []}>
            <li :for={record <- @view.prior}>
              <.link href={source_url(@repo, record)} target="_blank" rel="noopener">
                {record.provenance} · {record.standing || "Other recorded source occurrence"}
              </.link>
              <button type="button" phx-click="gallery_time" phx-value-occasion={record.start}>
                Slice at this occasion
              </button>
            </li>
          </ul>
        </details>
      </div>

      <div :if={is_nil(@gallery.detail)}>
        <button
          :if={@gallery.history != []}
          id="gallery-return-bearing"
          phx-click="gallery_return"
          type="button"
        >
          Return to the originating Bearinging
        </button>
        <p :if={@view.count == 0} id="gallery-no-record">
          No indexed witness stands in this Bearinging and interval. Broaden the Time slice or withdraw the local filter.
        </p>
        <ol :if={@view.count > 0} id="gallery-occurrences">
          <li :for={row <- @view.rows}>
            <button
              type="button"
              phx-click="gallery_select"
              phx-value-id={row.id}
              data-gallery-row={row.id}
              data-gallery-regard={row.renderable}
            >
              <span>{row.label}</span>
              <span>{row.kind}</span>
            </button>
          </li>
        </ol>
        <div :if={@view.pages > 1} class="roundabout-pagination">
          <button
            type="button"
            phx-click="gallery_page"
            phx-value-where="previous"
            disabled={@view.page <= 1}
          >
            Previous
          </button>
          <span>{@view.page} / {@view.pages} · {@view.count} available source occurrences</span>
          <button
            type="button"
            phx-click="gallery_page"
            phx-value-where="next"
            disabled={@view.page >= @view.pages}
          >
            Next
          </button>
        </div>
      </div>

      <details class="roundabout-gallery-custody">
        <summary>Standing registers and scope of the Gallery</summary>
        <p>
          {@view.census.paths} indexed public paths, {@view.census.epochs} source epochs, {@view.census.things} Things, {@view.census.relations} directed Relationings and {@view.census.poses} poses. The inherited {@view.census.inherited} entries and {@view.census.variants} variants remain in their exact source custody.
        </p>
        <p>
          The Eighth is the mounted historical comparison. Other historical specimens are
          source-only here unless a retained same-Machine rehearsal is named.
          An indexed source is available FOR Regarding in its recorded scope.
        </p>
        <ul>
          <li><.link href="/machine/inaugural-inspectioning">Inaugural Inspectioning</.link></li>
          <li>
            <.link href={@repo <> "/blob/" <> @tenth <>
              "/docs/architecture/constitutional-operationings/developmental-inscriptionings.md#L142-L168"}>
              Exact reciprocal Inscriptioning source
            </.link>
            ·
            <.link href={@repo <> "/blob/" <> @tenth <>
              "/docs/architecture/constitutional-operationings/prepositioning-register.md"}>
              Protected Prepositionings
            </.link>
          </li>
          <li>
            <.link href={@repo <> "/blob/" <> @tenth <> "/giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md"}>
              THE REGISTER OF PROTECTED MORPHOLOGIES · inherited scope
            </.link>
          </li>
          <li>
            <.link href={@repo <> "/blob/codex/eleventh-composementing/giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md"}>
              THE REGISTER OF RECOGNIZABLE DEFORMATIONINGS
            </.link>
          </li>
        </ul>
      </details>
    </section>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ContinuingGallery">
      export default {
        mounted() {
          this.regard = event => {
            const trigger = event.target.closest("[data-gallery-regard]")
            if (!trigger) return
            document.getElementById("machine-viewer")?.dispatchEvent(
              new CustomEvent("human-machine-regard", {detail: {thing: trigger.dataset.galleryRegard}})
            )
          }
          this.el.addEventListener("click", this.regard)
        },
        destroyed() {
          this.el.removeEventListener("click", this.regard)
        }
      }
    </script>
    """
  end

  attr :gallery, :map, required: true

  def historical_comparison(assigns) do
    ~H"""
    <section
      :if={@gallery.comparison}
      id="gallery-aperture-comparison"
      phx-hook=".ComparisonReturn"
      class="gallery-aperture-comparison"
      aria-labelledby="gallery-comparison-title"
    >
      <header>
        <h3 id="gallery-comparison-title">Eighth Fieldside · historical PRETEND</h3>
        <button
          id="gallery-close-comparison"
          type="button"
          aria-label="Release the historical comparison and return"
          phx-click="gallery_close_comparison"
        >
          Return
        </button>
      </header>
      <iframe
        id="gallery-historical-frame"
        title="Eighth ordinary Python workshop, compared with the living Phoenix Diorama"
        src="/machine/gallery/specimen"
        sandbox="allow-scripts allow-same-origin"
        referrerpolicy="no-referrer"
      />
    </section>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ComparisonReturn">
      export default {
        mounted() {
          this.el.dispatchEvent(new CustomEvent("machine:historical-comparison", {bubbles: true}))
          document.getElementById("machine-at-rest")?.scrollIntoView({block: "start"})
          this.el.querySelector("#gallery-close-comparison")?.focus({preventScroll: true})
        },
        destroyed() {
          const origin = document.getElementById("gallery-detail-comparison") ||
            document.getElementById("gallery-compare-eighth")
          origin?.focus()
        }
      }
    </script>
    """
  end

  defp source_url(repo, %{revision: revision, file: nil}), do: repo <> "/commit/" <> revision

  defp source_url(repo, row) do
    url = repo <> "/blob/" <> row.revision <> "/" <> URI.encode(row.file)
    if row.fragment, do: url <> "#" <> URI.encode(row.fragment), else: url
  end
end
