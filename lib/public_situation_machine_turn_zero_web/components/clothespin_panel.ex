defmodule PublicSituationMachineTurnZeroWeb.ClothespinPanel do
  @moduledoc false
  use Phoenix.Component

  attr :id, :string, required: true

  def toy_box(assigns) do
    ~H"""
    <section
      id={@id}
      class="clothespin-panel"
      phx-hook="ClothespinToyBox"
      phx-update="ignore"
      aria-labelledby={"#{@id}-heading"}
    >
      <header class="clothespin-heading">
        <div>
          <p>PRETEND · Projectioning Crossing</p>
          <h2 id={"#{@id}-heading"}>Pull the Toy Box open FROM HERE</h2>
        </div>
        <button type="button" data-clothespin-camera>Use clothespin camera</button>
      </header>

      <figure class="clothespin-figure">
        <svg viewBox="0 0 640 220" role="img" aria-label="Clothespin and wagon across the Monitor">
          <path class="clothespin-floor" d="M22 190H577L620 212H22Z" />
          <path class="clothespin-glass" d="M286 45l66 26v110l-66-26Z" />
          <path class="clothespin-glass-grid" d="M296 57v94m12-89v94m12-89v94m12-89v94m11-90v94" />
          <path data-toy-incoming class="clothespin-ray" d="M191 156 319 101" />
          <path data-toy-folded class="clothespin-ray clothespin-ray-folded" d="M319 101 513 132" />
          <circle class="clothespin-fold" cx="319" cy="101" r="5" />

          <path data-toy-handle class="clothespin-handle" d="M190 156H441l23 12" />
          <g data-toy-tab transform="translate(185 156)">
            <rect class="clothespin-tab" x="0" y="-5" width="16" height="10" rx="2" />
          </g>
          <g data-toy-pin transform="translate(173 156)">
            <path class="clothespin-jaw" data-toy-upper d="M-90 -13-49-7 6-16 17-13 5-7-47 0-90-7Z" />
            <path class="clothespin-jaw" data-toy-lower d="M-90 13-49 7 6 16 17 13 5 7-47 0-90 7Z" />
            <circle class="clothespin-pin" cx="-48" cy="0" r="6" />
          </g>

          <g data-toy-wagon transform="translate(462 0)">
            <ellipse class="clothespin-shadow" cx="72" cy="193" rx="78" ry="5" />
            <circle class="clothespin-wheel" cx="25" cy="182" r="11" />
            <circle class="clothespin-wheel" cx="101" cy="182" r="11" />
            <circle class="clothespin-hub" cx="25" cy="182" r="4" />
            <circle class="clothespin-hub" cx="101" cy="182" r="4" />
            <path class="clothespin-wagon" d="M0 153H120l19-12-6 22-14 9H6Z" />
            <path class="clothespin-box" d="M15 127H106v30H15Zm91 0 18-9v29l-18 10Z" />
            <path class="clothespin-interior" d="M15 127H106l18-9H33Z" />
            <path data-toy-lid class="clothespin-lid" d="M13 127H107l19-10H32Z" />
          </g>
        </svg>
        <figcaption>
          <span>Groundward · FROM HERE</span><span>Monitor</span><span>Fieldside</span>
        </figcaption>
      </figure>

      <div class="clothespin-manual">
        <button type="button" data-toy-grip aria-pressed="false">Squeeze clothespin</button>
        <label>
          Pull the tab FROM HERE
          <input data-toy-travel type="range" min="0" max="100" value="0" disabled />
        </label>
      </div>

      <div data-clothespin-setup class="clothespin-setup" hidden>
        <div class="clothespin-camera-view" data-camera-view>
          <video
            data-clothespin-video
            autoplay
            playsinline
            muted
            aria-label="Local clothespin camera"
          />
          <span class="clothespin-target" data-clothespin-target aria-hidden="true"></span>
          <span class="clothespin-tip" data-clothespin-tip aria-hidden="true" hidden></span>
        </div>
        <p>
          Put a matte <b class="clothespin-pink">hot pink</b>
          dot on one jaw and a matte <b class="clothespin-blue">cyan</b>
          dot on the other. Face both dots toward the camera. Frames stay in this browser.
        </p>
        <div class="clothespin-calibration">
          <button type="button" data-jaws-open disabled>Set open jaws</button>
          <button type="button" data-jaws-pinched disabled>Set squeezed jaws</button>
        </div>
      </div>
      <p data-clothespin-status role="status">Clothespin open · Toy Box closed.</p>
    </section>
    """
  end
end
