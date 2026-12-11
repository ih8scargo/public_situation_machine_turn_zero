import { Oscillator, Gain, start, getContext } from "tone";
import paper from "paper/dist/paper-core";

const scope = new paper.PaperScope();
scope.setup(document.querySelector("canvas"));
const path = new scope.Path({ segments: [[1, 2], [4, 6]] });
window.probe = { length: path.length, audioBeforeActivation: getContext().state };
document.querySelector("button").addEventListener("click", async () => {
  try {
    await start();
    const gain = new Gain(0).toDestination();
    const oscillator = new Oscillator(220, "sine").connect(gain).start();
    window.probe.frequency = oscillator.frequency.value;
    oscillator.stop().dispose();
    gain.dispose();
    window.probe.audioAfterActivation = getContext().state;
  } catch (error) {
    window.probe.error = error.message;
  }
});
