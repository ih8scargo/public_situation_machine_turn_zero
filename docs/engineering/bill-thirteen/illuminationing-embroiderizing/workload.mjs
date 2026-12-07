// Import as STEERING_PLAYWRIGHT in the existing browser witness.
// The observer stores only event categories, sizes and elapsed timings.
import {appendFileSync} from "node:fs";
import {performance} from "node:perf_hooks";

const upstream = await import(process.env.PSM_AUDIT_PLAYWRIGHT);
const output = process.env.PSM_AUDIT_WORKLOAD;
const observations = [];

function watch(page) {
  const viewport = page.viewportSize();
  page.on("websocket", socket => {
    const pending = new Map();
    socket.on("framesent", ({payload}) => {
      if (typeof payload !== "string") return;
      const [, ref, topic, event, body] = JSON.parse(payload);
      if (!topic?.startsWith("lv:") || event !== "event") return;
      pending.set(ref, {
        kind: body.event,
        first: performance.now(),
        requestBytes: Buffer.byteLength(payload),
      });
    });
    socket.on("framereceived", ({payload}) => {
      if (typeof payload !== "string") return;
      const [, ref, topic, event] = JSON.parse(payload);
      if (!topic?.startsWith("lv:")) return;
      if (event === "diff") {
        observations.push({viewport, kind: "unsolicited-diff", replyBytes: Buffer.byteLength(payload)});
      } else if (event === "phx_reply" && pending.has(ref)) {
        const {kind, first, requestBytes} = pending.get(ref);
        pending.delete(ref);
        observations.push({
          viewport, kind, requestBytes, replyBytes: Buffer.byteLength(payload),
          elapsedMilliseconds: Math.round(10 * (performance.now() - first)) / 10,
        });
      }
    });
  });
  return page;
}

process.on("exit", () => appendFileSync(output, JSON.stringify(observations) + "\n"));

export const chromium = {
  async launch(options) {
    const browser = await upstream.chromium.launch(options);
    const newContext = browser.newContext.bind(browser);
    const newPage = browser.newPage.bind(browser);
    browser.newPage = async (...args) => watch(await newPage(...args));
    browser.newContext = async (...args) => {
      const context = await newContext(...args);
      const createPage = context.newPage.bind(context);
      context.newPage = async (...pageArgs) => watch(await createPage(...pageArgs));
      return context;
    };
    return browser;
  },
};
