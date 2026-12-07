export const SeventhSounding = {
  mounted() {
    this.enabled = false;
    this.muted = false;
    this.epoch = 0;
    this.listeners = new AbortController();
    const options = {signal:this.listeners.signal};
    this.button = this.el.querySelector("#sounding-enable");
    this.mute = this.el.querySelector("#sounding-mute");
    this.output = this.el.querySelector("#sounding-playback");
    this.button.addEventListener("click", () => this.enableAudio(), options);
    this.mute.addEventListener("click", () => {
      this.muted = !this.muted;
      this.mute.setAttribute("aria-pressed", String(this.muted));
      this.present();
    }, options);
    document.addEventListener("visibilitychange", () => {
      if (document.hidden) {
        this.enabled = false;
        this.epoch += 1;
        this.present();
      }
    }, options);
    this.observer = new MutationObserver(() => this.present());
    this.observer.observe(this.el, {attributes:true, attributeFilter:["data-reading", "data-operable"]});
    this.present();
  },

  async enableAudio() {
    const epoch = ++this.epoch;
    this.enabled = false;
    this.stopNotes();
    let available = false;

    try {
      if (window.AudioContext || window.webkitAudioContext) {
        this.tone ||= await import("tone");
        await this.tone.start();
        available = this.tone.getContext().state === "running";
      }
    } catch {
      available = false;
    }

    if (epoch !== this.epoch) return;
    const {token} = JSON.parse(this.el.dataset.reading);
    this.pushEvent("sounding-affordance", {action:"browser", token, available}, () => {
      if (epoch !== this.epoch) return;
      this.enabled = available;
      this.el.dataset.audio = available ? "running" : "unavailable";
      this.present();
    });
  },

  present() {
    const reading = JSON.parse(this.el.dataset.reading);
    this.button.disabled = this.el.dataset.operable !== "true";
    this.button.textContent = this.enabled ? "Browser audio enabled" : "Enable browser audio";
    const measure = reading.sounding.mappings[reading.sounding.election];
    const profile = reading.profile;
    this.el.dataset.renderedProfile = profile ? JSON.stringify([profile.hz, profile.level]) : "";
    const frequencies = measure && profile ? [profile.hz, profile.hz * measure.ratio] : [];
    const ready = !this.button.disabled && this.enabled && !this.muted && measure?.eligible &&
      frequencies.every(hz => Number.isFinite(hz) && hz >= 20 && hz <= 880);

    if (!ready) {
      this.stopNotes();
      this.output.textContent = this.muted ? "Muted" :
        this.el.dataset.audio === "unavailable" ? "Browser audio unavailable" : "Quiet";
      return;
    }

    const signature = JSON.stringify([reading.token, frequencies, profile.level]);
    if (signature === this.signature) return;
    this.stopNotes();

    try {
      this.gain = new this.tone.Gain(profile.level / 2).toDestination();
      this.notes = [];
      for (const hz of frequencies) {
        const oscillator = new this.tone.Oscillator(hz, "sine").connect(this.gain);
        this.notes.push(oscillator);
        oscillator.start();
      }
      this.signature = signature;
      this.el.dataset.nodes = String(this.notes.length);
      this.el.dataset.frequencies = JSON.stringify(this.notes.map(note => note.frequency.value));
      this.output.textContent = `SIX ${frequencies[0].toFixed(2)} Hz · prospective ${frequencies[1].toFixed(2)} Hz`;
    } catch {
      this.stopNotes();
      this.output.textContent = "Browser audio unavailable";
    }
  },

  stopNotes() {
    for (const oscillator of this.notes || []) {
      try { oscillator.stop(); } finally { oscillator.dispose(); }
    }
    this.notes = [];
    this.gain?.dispose();
    this.gain = null;
    this.signature = null;
    this.el.dataset.nodes = "0";
    this.el.dataset.frequencies = "[]";
  },

  disconnected() {
    this.epoch += 1;
    this.enabled = false;
    this.present();
  },

  destroyed() {
    this.epoch += 1;
    this.listeners.abort();
    this.observer.disconnect();
    this.stopNotes();
  }
};
