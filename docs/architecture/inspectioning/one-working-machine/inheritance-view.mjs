const repoRoot = new URL("../../../../", import.meta.url);

const el=id=>document.getElementById(id);
const host="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/";
const local=n=>new URL(n,import.meta.url).href;
const node=(type,text)=>Object.assign(document.createElement(type),{textContent:text});
const link=(text,href)=>Object.assign(node("a",text),{href});
const plates={
  seat:"second/plates/d1-seat.svg","reg-square":"third/plates/standing-i-sail-cloth.svg",
  cup:"third/plates/standing-m-re-sounding.svg",sail:"third/plates/standing-i-sail-cloth.svg",slate:"second/plates/e2-letters.svg",
  cage:"second/plates/e2-letters.svg",valve:"second/plates/d2-cushion.svg",tube:"third/exchange-plates/c-one-composition.svg",
  table:"second/plates/e1-gallery.svg",floor:"second/plates/e1-gallery.svg",ball:"third/ninth-plates/c-opening.svg",
  contraption:"third/continuing-plates/b-continuing-coil.svg",footings:"third/continuing-plates/a-xt-here-and-four.svg",
  cob:"third/reciprocal-offices/one-machine.svg",glass:"third/exchange-plates/d-retained-regarding.svg",
  voice:"third/plates/standing-m-re-sounding.svg",hook:"third/plates/standing-m-re-sounding.svg"
};

export function loadInheritance(inventory,toys,focus,readback) {
  const {baseline,entries,historicalVariants}=inventory;
  const sourcePrefix=host+baseline+"/";
  const plateRoot="docs/architecture/inspectioning/machine-atlas/";
  let visible=24;
  const resources=[
    ["Bill Eleven handoff","bill-eleven.md"],
    ["Viewer and appliance-shell requirements","viewer-requirements.md"],
    ["Conjoint LiveView build plan","conjoint-build-plan.md"],
    ["Current Machine composition","renewal.md"],
    ["Circumambulationing and governing registers","circumambulationing.md"],
    ["Standing Verification and proposed tests","verification.md"],
    ["Joint Registrationing Schedule","schedule.json"],
    ["Signed Motor and Tube witnesses","motor-witness.json"],
    ["Changed files, startup and Human procedure","README.md"]
  ];
  el("inheritance-links").append(...resources.map(([label,path])=>link(label,local(path))));
  const all=entries.map(([path,hash,kind,standing])=>({path,hash,kind,standing,revision:baseline,local:!path.includes("/one-working-machine/")}))
    .concat(historicalVariants.map(([path,hash,revision,kind,standing])=>({path,hash,revision,kind,standing,local:false})));
  el("inheritance-kind").append(...[...new Set(all.map(item=>item.kind))].sort()
    .map(name=>Object.assign(node("option",name),{value:name})));
  function renderInventory(){
    const query=el("inheritance-query").value.toLowerCase().trim(), kind=el("inheritance-kind").value;
    const results=all.filter(item=>(!kind||item.kind===kind)&&(!query||item.path.toLowerCase().includes(query)));
    el("inheritance-count").textContent=results.length+" results · "+entries.length+" baseline files · "+
      historicalVariants.length+" earlier file witnesses";
    const listed=results.slice(0,visible).map(item=>{
      const li=node("li","");
      const href=item.local && ["Plate","Figure","Activity"].includes(item.kind) ? new URL(item.path,repoRoot) : host+item.revision+"/"+item.path;
      li.append(link(item.path.split("/").at(-1),href),
        node("span"," · "+item.kind+" · "+item.standing+" · "+item.revision.slice(0,8)),node("div",item.path));
      return li;
    });
    el("inheritance-items").replaceChildren(...listed);
    el("inheritance-more").hidden=visible>=results.length;
  }
  el("inheritance-query").addEventListener("input",()=>{visible=24;renderInventory();});
  el("inheritance-kind").addEventListener("change",()=>{visible=24;renderInventory();});
  el("inheritance-more").addEventListener("click",()=>{visible+=24;renderInventory();});
  const entriesByID=new Map(toys.map(t=>[t.id,t]));
  const sorted=[...toys].sort((a,b)=>a.name.localeCompare(b.name));
  el("toy-thing").append(...sorted.map(t=>Object.assign(node("option",t.name),{value:t.id})));
  el("toy-thing").value="toy";
  function renderToy(){
    const t=entriesByID.get(el("toy-thing").value);
    const source=t.ancestry==="renewal.md" ? local(t.ancestry) : sourcePrefix+t.ancestry;
    const plate=plateRoot+(plates[t.locality]??"second/plates/g1-computering.svg");
    const links=node("div","");links.className="row";
    links.append(link("Ancestry",source),link("Architectural plate",new URL(plate,repoRoot)),
      link("Standing verification",local("verification.md")),link("Joint register",local("circumambulationing.md")),
      link("Earlier Atlas activity",new URL(plateRoot+"second/viewer.html",repoRoot)));
    if (t.compositionAddress) links.append(link("Regard in COMPOSEMENTING",
      local("composition.html?thing="+encodeURIComponent(t.compositionAddress.split("/").at(-1)))));
    el("toy-entry").replaceChildren(node("h3",t.name),node("p",t.office),node("p",t.standing),links);
    el("toy-regard").disabled=!t.locality;
    readback(t);
  }
  el("toy-thing").addEventListener("change",renderToy);
  el("toy-regard").addEventListener("click",()=>focus(entriesByID.get(el("toy-thing").value).locality));
  return {renderInventory,renderToy,choose(id){ if(entriesByID.has(id)) el("toy-thing").value=id; }};
}
