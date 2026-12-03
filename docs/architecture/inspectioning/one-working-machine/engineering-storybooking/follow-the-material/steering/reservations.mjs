import {projectAddress,quarterProjection,signedTransverse} from "./projectioning.mjs"

const segmenter=new Intl.Segmenter(undefined,{granularity:"grapheme"})
export const graphemes=text=>[...segmenter.segment(text)].map(entry=>entry.segment)

export function reserveCharacters(term,text) {
  const source=new Map()
  for (const previous of term.characters ?? []) {
    const matches=source.get(previous.character) ?? []
    matches.push(previous)
    source.set(previous.character,matches)
  }
  let next=term.nextCharacter ?? 1
  const characters=graphemes(text).map(character=>source.get(character)?.shift() ??
    {id:term.id+"/character/"+next++,character})
  return {characters,nextCharacter:next}
}

export function termProjection(term,target,profile) {
  if (term?.localProjection) return term.localProjection
  if (!term?.extent || !target) return null
  const {head,interimTail}=term.extent
  const occupied=term.characters ?? reserveCharacters(term,term.text).characters
  const chart=occupied.length ? quarterProjection(head.point,interimTail.point,
    signedTransverse(head.point,interimTail.point,target.up ?? [0,1,0])) : null
  const boundary=(name,q,point)=>({id:term.id+"/"+name,q,point})
  const spaces=occupied.map((item,i)=>{
    const low=i/occupied.length,high=(i+1)/occupied.length
    return {...item,slot:term.id+"/space/"+(i+1),allocation:"ONE-CUBICAL source address",
      leadingToe:{id:item.id+"/leading-toe",...projectAddress(chart,low)},
      trailingToe:{id:item.id+"/trailing-toe",...projectAddress(chart,high)}}
  })
  return {source:term.source?.id ?? term.id,material:term.material,term:term.id,revision:term.revision,
    pocketing:target.key,road:target.road,head:boundary("head",0,head.point),tail:boundary("interim-tail",1,interimTail.point),
    profile,spaces,chart,
    accounts:{requestedSpaces:spaces.length,requestedStraightExtent:term.extent.length,
      comparedDevelopedExtent:chart?.developed ?? 0,issuedPhysical:null,outstandingPhysical:null,
      gatheredPhysical:null,securedPhysical:null},
    scope:"local appointed Projectioning · occupied joins and RETURN mounting YELLOW"}
}


export const sectionProfile=geometry=>[geometry.operating.route.profile.width/2,geometry.operating.route.profile.thickness/2]
