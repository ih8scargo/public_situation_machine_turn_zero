import {readFileSync,writeFileSync} from "node:fs"
import assert from "node:assert/strict"
const file=name=>new URL(name,import.meta.url)
const {A,B,pair}=JSON.parse(readFileSync(file("evidence.json")))
const ink="#172e46", teal="#087872", red="#a33c26", faint="#c4d0d5"
const g=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 570" role="img"><title>CR-143 · signed station recurrence and distinct purchase histories</title><rect width="1000" height="570" fill="#fbfaf6"/><g font-family="system-ui, sans-serif">']
function text(x,y,word,size=16,color=ink,bold=false){
  g.push(`<text x="${x}" y="${y}" font-size="${size}" fill="${color}" font-weight="${bold?700:400}">${word}</text>`)
}
function line(x,y,x2,y2,color=faint){
  g.push(`<path d="M${x} ${y}L${x2} ${y2}" stroke="${color}" stroke-width="2"/>`)
}
text(36,38,"CR-143    /    GOBBS FROM HERE",15,teal,true)
text(36,79,"TURNING ZERO retains the rise",32,ink,true)
text(36,111,"Signed samples in station order    ·    Y in A    /    change in Z from the first station in B")
text(120,155,"Retained Gallery   96 → 0",18,teal,true)
text(557,155,"FOR Projectioning   ·   both ships",18,red,true)
for(const i of [0,4,8,12,16]){
  const y=356-11*i
  line(110,y,930,y)
  text(34,y+6,String(A.stations[i].point.a[1])+" / "+String(B.stations[i].point.regarded[2]-B.stations[0].point.regarded[2]),14)
}
for(const s of A.stations){
  const i=s.index, x=120+50*i, y=268-88*s.point.a[1]
  assert.equal(s.gallery,i<=8?96-12*i:null)
  const color=i<8?teal:i===8?ink:red
  g.push(`<circle cx="${x}" cy="${y}" r="${i%8?5:9}" fill="${color}"/>`)
  text(x-6,389,i,15,color,i%8===0)
  if(i%8===0)text(x-22,y-17,s.degrees+"°",16,color,true)
}
line(36,410,962,410)
text(36,445,"Independent synthetic histories",21,ink,true)
text(36,482,"EIGHT → NINTH",16,teal,true)
text(240,482,"Navigation "+pair.first.approach.occasion+"    →    LOCK    →    confirmation "+pair.first.occasion+"    →    FROM NINTH, TURN 1")
text(36,520,"Motor ZERO",16,teal,true)
text(240,520,"TURN 1 Tail    →    PIN    →    confirmation "+pair.second.occasion+"    →    TURN 2, custody "+pair.second.custody)
text(36,554,"Angular recurrence does not assign a Card, constitute Ground contact or advance either history.",15)
g.push("</g></svg>")
writeFileSync(file("continuity.svg"),g.join("\n")+"\n")
