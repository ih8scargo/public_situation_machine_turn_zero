import paper from "paper/dist/paper-core";

export const TablePlaneRegarding = {
  mounted() {
    this.canvas = this.el.querySelector("canvas");
    this.output = this.el.querySelector("output");
    this.listeners = new AbortController();
    this.motion = matchMedia("(prefers-reduced-motion: reduce)");
    this.scope = new paper.PaperScope();
    try {
      this.scope.setup(this.canvas);
    } catch {
      this.output.textContent = "Table Canvas unavailable";
      return;
    }
    this.frameOrigin = null;
    this.canvas.addEventListener("pointerup", event => this.regardPoint(event), {
      signal:this.listeners.signal
    });
    this.motion.addEventListener("change", () => this.shimmer(), {signal:this.listeners.signal});
    this.observer = new MutationObserver(() => this.renderReading());
    this.observer.observe(this.el, {attributes:true, attributeFilter:["data-reading", "data-operable"]});
    this.renderReading();
  },

  renderReading() {
    const next = JSON.parse(this.el.dataset.reading);
    if (next.token !== this.reading?.token) this.selected = null;
    this.reading = next;
    this.scope.activate();
    this.scope.project.clear();

    this.contour = new this.scope.Path({
      segments:next.table.points.map(point => this.toCanvas(point)),
      closed:true, strokeColor:"#e7c783", strokeWidth:2
    });
    for (const point of next.table.points) {
      new this.scope.Path.Circle({center:this.toCanvas(point), radius:3, fillColor:"#e7c783"});
    }
    const centerline = new this.scope.Path({
      segments:next.table.middleTrace.map(point => this.toCanvas(point)),
      strokeColor:"#6dbeba", strokeWidth:1, dashArray:[5, 4]
    });
    const acquired = next.jacket.acquired.slice(-2);
    for (const [index, stitch] of acquired.entries()) {
      new this.scope.Path({
        segments:stitch.path.map(point => this.toCanvas(this.local(point))),
        strokeColor:index === 0 ? "#659eaa" : "#9de0c2",
        dashArray:[3, 3], strokeWidth:1.5
      });
    }
    if (next.vector) {
      new this.scope.Path({
        segments:[next.vector.original, next.vector.towardLocal].map(point => this.toCanvas(point)),
        strokeColor:"#dbe5f5", strokeWidth:2
      });
    }
    if (this.selected !== null) {
      new this.scope.Path.Circle({
        center:this.contour.segments[this.selected].point, radius:6, strokeColor:"#a3ded9"
      });
    }
    this.el.dataset.projects = String(this.scope.projects.length);
    this.el.dataset.nativeLength = String(this.contour.length / this.scale());
    this.el.dataset.intersections = String(this.contour.getIntersections(centerline).length);
    this.el.dataset.drawnPoints = JSON.stringify(this.contour.segments.map(segment => [
      segment.point.x, segment.point.y
    ]));
    this.scope.view.update();
    this.shimmer();
  },

  regardPoint(event) {
    if (this.el.dataset.operable !== "true") return;
    const bounds = this.canvas.getBoundingClientRect();
    const size = this.scope.view.viewSize;
    const point = new this.scope.Point(
      (event.clientX - bounds.left) * size.width / bounds.width,
      (event.clientY - bounds.top) * size.height / bounds.height
    );

    if (this.selected == null) {
      const hit = this.contour.hitTest(point, {segments:true, stroke:false, tolerance:12});
      if (hit?.type === "segment") {
        this.selected = hit.segment.index;
        this.el.dataset.hit = String(this.selected);
        this.output.textContent = `Table vertex ${this.selected + 1} · choose a prospective point`;
        this.renderReading();
      }
      return;
    }

    const center = this.scope.view.center;
    this.pushEvent("sounding-affordance", {
      action:"vector", token:this.reading.token, point:String(this.selected),
      x:(point.x - center.x) / this.scale(), y:(center.y - point.y) / this.scale(), depth:0
    });
    this.selected = null;
    this.output.textContent = "Table proposal submitted";
  },

  scale() {
    return Math.min(this.scope.view.viewSize.width, this.scope.view.viewSize.height) / 9;
  },

  toCanvas([u, v]) {
    const center = this.scope.view.center;
    return new this.scope.Point(center.x + u * this.scale(), center.y - v * this.scale());
  },

  local(point) {
    const delta = point.map((coordinate, index) => coordinate - this.reading.table.origin[index]);
    return this.reading.table.basis.map(axis => axis.reduce((sum, component, i) => sum + component * delta[i], 0));
  },

  shimmer() {
    cancelAnimationFrame(this.frame);
    const source = this.reading.shimmer;
    const sample = datetime => {
      const phase = datetime / source.periodMs;
      const amplitudes = source.faces.map(face => [
        face.id, 0.45 + 0.30 * Math.cos(2 * Math.PI * (phase + face.phase))
      ]);
      const panel = document.getElementById("seventh-cage-cell");
      panel?.querySelectorAll("[data-cage-face]").forEach(node => {
        const value = amplitudes.find(([id]) => id === node.dataset.cageFace)?.[1];
        if (value !== undefined) {
          node.style.boxShadow = `inset 0 -1px rgba(109,190,186,${value})`;
          node.dataset.undulation = String(value);
        }
      });
      this.el.dataset.shimmerSeed = source.seed;
      this.el.dataset.shimmerSample = JSON.stringify(amplitudes.map(([,value]) => value));
    };

    sample(0);
    if (source.still || this.motion.matches) return;
    const animate = datetime => {
      this.frameOrigin ??= datetime;
      sample(datetime - this.frameOrigin);
      this.frame = requestAnimationFrame(animate);
    };
    this.frame = requestAnimationFrame(animate);
  },

  disconnected() {
    cancelAnimationFrame(this.frame);
  },

  reconnected() {
    if (this.observer) this.renderReading();
  },

  destroyed() {
    cancelAnimationFrame(this.frame);
    this.listeners.abort();
    this.observer?.disconnect();
    this.scope.remove();
  }
};
