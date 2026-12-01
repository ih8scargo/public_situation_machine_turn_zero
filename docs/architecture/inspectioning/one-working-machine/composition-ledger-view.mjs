export function ledgerPresentation(ledger,{element,sourceURL,inspect,inspectRelation}) {
  const dialog=element("dialog",{id:"conjoint-ledger","aria-labelledby":"conjoint-ledger-title"});
  const close=element("button",{type:"button",id:"conjoint-ledger-close"},"Close ledger");
  const header=element("header",{});
  header.append(element("h2",{id:"conjoint-ledger-title"},"Architectural Inheritance Ledger"),close);
  const controls=element("div",{class:"conjoint-controls"});
  const query=element("input",{type:"search","aria-label":"Search architectural identities",placeholder:"Search identity, requirement, source…"});
  const status=element("select",{"aria-label":"Architectural standing"});
  for (const name of ["All","Furnished","Conjointly mounted","Detached","Proposed","Missing","YELLOW","HELD"]) {
    status.append(element("option",{value:name},name));
  }
  const kinds=element("select",{"aria-label":"Ledger record type"});
  kinds.append(element("option",{value:"things"},"Things"),element("option",{value:"relations"},"Relationings"));
  const list=element("div",{id:"conjoint-ledger-records"});
  controls.append(query,status,kinds);
  dialog.append(header,controls,list);
  let selectedEntry=null;
  const source = ({path,revision})=>element("a",{href:sourceURL(path,revision),target:"_blank",rel:"noopener"},"Source "+revision.slice(0,12));
  const describe = (definition,rows) => {
    for (const [title,value] of rows) {
      if (value===null || value===undefined || value==="") continue;
      definition.append(element("dt",{},title),element("dd",{},typeof value==="string"?value:JSON.stringify(value)));
    }
  };
  function redraw() {
    if (kinds.value==="relations") {
      status.disabled=true;
      const entries=ledger.relations.filter(row=>JSON.stringify(row).toLowerCase().includes(query.value.trim().toLowerCase()));
      list.replaceChildren(...entries.map(row=>{
        const detail=element("details",{id:"ledger-"+row.id});
        const fields=element("dl",{});
        describe(fields,[["Directed",row.from+" → "+row.to],["Measurement",row.measurement],["Invariant",row.invariant],
          ["Particular",row.particular],["Witness",row.mountedWitness],["Verification",row.verification]]);
        const action=element("button",{type:"button"},"Inspect Relationing");
        action.addEventListener("click",()=>{dialog.close();inspectRelation(row.id);});
        detail.append(element("summary",{},row.id+" · "+row.directed),fields,source(row.source),action);
        return detail;
      }));
      return;
    }
    status.disabled=false;
    const entries=ledger.things.filter(row=>(status.value==="All"||row.status.includes(status.value))&&
      [row.id,row.canonical,row.address,row.source.path].join(" ").toLowerCase().includes(query.value.trim().toLowerCase()));
    list.replaceChildren(...entries.map(row=>{
      const detail=element("details",{id:"ledger-"+row.id});
      detail.open=row.thing!==null && row.thing===selectedEntry;
      const fields=element("dl",{});
      describe(fields,[["Address",row.address],["WHAT FOR",row.whatFor],["Constitutional office",row.constitutionalOffice],
        ["Appointment",row.appointment.status],["Standing",row.status.join(" · ")],["Dimensions",row.appointedDimensions?.join(" · ")??"See source"],
        ["Form",row.form],["Signed locality",row.locality],["Frame",row.frame],["Invariant or particular",row.invariantOrParticular],
        ["Related Things",row.related.join(" · ")],["Operationing",row.operationing],["Atlas",row.atlas],
        ["Appliance",row.appliance],["Verification",row.verification],["YELLOW",row.yellow],["Disclosed substitution",row.substitution]]);
      detail.append(element("summary",{},row.id+" · "+row.canonical+" · "+row.status.join(" / ")),fields,source(row.source));
      if (row.thing) {
        const action=element("button",{type:"button"},"Regard this Thing");
        action.addEventListener("click",()=>{dialog.close();inspect(row.thing);});
        detail.append(action);
      }
      return detail;
    }));
    if (!entries.length) list.append(element("p",{role:"status"},"No matching architectural records."));
  }
  close.addEventListener("click",()=>dialog.close());
  query.addEventListener("input",redraw);
  status.addEventListener("change",redraw);
  kinds.addEventListener("change",redraw);
  function open(id) {
    selectedEntry=id;
    status.value="All";
    kinds.value="things";
    query.value="";
    redraw();
    dialog.showModal();
    if (id) document.getElementById("ledger-AI:"+id)?.scrollIntoView({block:"center"});
  }
  return {dialog,open};
}
