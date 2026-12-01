import { mountComposition } from "./composition-view.mjs";

const root = document.getElementById("conjoint-atlas");
const snapshotFile = new URL("composition.json",import.meta.url);
const encode = new TextEncoder();
const hex = bytes => [...new Uint8Array(bytes)].map(n=>n.toString(16).padStart(2,"0")).join("");

try {
  const response = await fetch(snapshotFile,{cache:"no-store"});
  if (!response.ok) throw Error("Registered snapshot unavailable");
  const snapshot = await response.json();
  const {revision,...body} = snapshot;
  if (hex(await crypto.subtle.digest("SHA-256",encode.encode(JSON.stringify(body))))!==revision) {
    throw Error("Registered snapshot digest differs");
  }
  const params=new URL(location.href).searchParams;
  const sourceURL=(path,revision=snapshot.inherited)=>new URL(path,
    "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"+revision+
    "/docs/architecture/inspectioning/one-working-machine/");
  mountComposition(root,snapshot,{sourceURL,initialThing:params.get("thing"),inspection:params.get("inspection")});
} catch (error) {
  root.textContent=error.message;
  root.setAttribute("role","alert");
}
