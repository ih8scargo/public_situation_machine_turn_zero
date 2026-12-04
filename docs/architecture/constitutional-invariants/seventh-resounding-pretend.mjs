import {projectAddress} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/projectioning.mjs"
import {add,dot,scale,subtract} from "../../../assets/js/workshop/floatationing/renderer.js"

const exactAddress = ({material,source,revision,turn}) => ({material,source,revision,turn})
const keyOf = address => JSON.stringify(exactAddress(address))

function throughAperture(world,aperture) {
  const offset = subtract(world,aperture.origin)
  const [right,up,normal] = aperture.axes
  const flat = [dot(offset,right)/4,dot(offset,up)/4]
  const depth = dot(offset,normal)
  const reciprocal = add(aperture.origin,add(scale(right,4*flat[0]),add(scale(up,4*flat[1]),scale(normal,depth))))
  return {flat,depth,reciprocal}
}

export function resoundingComparison(ships,privateStandings) {
  const registered = new Map(ships.map(ship=>[ship.tupleShip,structuredClone(ship)]))
  const privateByShip = new Map(privateStandings.map(({owner,standing})=>[owner,structuredClone(standing)]))
  const offers = new Map()
  const shipFor = identity => {
    const ship = registered.get(identity.tupleShip)
    if (!ship || ship.human!==identity.human) throw Error("unregistered fixture identity")
    return ship
  }
  const standingFor = (owner,address) => {
    const standing = privateByShip.get(owner)
    if (!standing || keyOf(standing)!==keyOf(address)) throw Error("different secured source, material, revision or TURN")
    return standing
  }
  const offerFor = (receiver,id) => {
    const offer = offers.get(id)
    if (!offer || offer.receiver!==receiver) throw Error("no voluntary RE-SOUNDING to this Tuple Ship")
    return offer
  }

  return {
    privateStanding(identity) {
      return structuredClone(privateByShip.get(shipFor(identity).tupleShip))
    },
    appoint({by,toward,address,office}) {
      const owner = shipFor(by).tupleShip
      const receiver = shipFor(toward).tupleShip
      if (office!=="RE-SOUNDING" || owner===receiver) throw Error("require distinct Tuple Ships and express RE-SOUNDING")
      const standing = standingFor(owner,address)
      const id = JSON.stringify([owner,receiver,exactAddress(standing)])
      if (!offers.has(id)) offers.set(id,{owner,receiver,address:exactAddress(standing),assent:false})
      return id
    },
    assent(identity,id) {
      const offer = offerFor(shipFor(identity).tupleShip,id)
      offer.assent = true
    },
    regard(identity,{address,originatingShip,offer,office}) {
      if (office!=="regard-only") throw Error("a received reference affords Regarding only")
      const ship = shipFor(identity)
      if (ship.tupleShip!==originatingShip) {
        const appointed = offerFor(ship.tupleShip,offer)
        if (!appointed.assent || appointed.owner!==originatingShip || keyOf(appointed.address)!==keyOf(address))
          throw Error("require receiving ASSENT for this exact announced Standing")
      }
      const standing = standingFor(originatingShip,address)
      const samples = [0,.25,.5,.75,1].map(q=>{
        const world = projectAddress(standing.projection.chart,q).curved
        return {q,world,...throughAperture(world,ship.aperture)}
      })
      return {address:exactAddress(standing),word:standing.word,tupleShip:ship.tupleShip,
        configuration:ship.configuration,aperture:ship.aperture.id,samples,receipt:null,acquisitions:0}
    },
  }
}
