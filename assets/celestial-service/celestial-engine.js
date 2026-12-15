import {Body, DefineStar, Equator, Horizon, Observer} from "../manifold-service/astronomy.js"

// SIMBAD α UMi, ICRS J2000. Fixed catalogue direction for this comparison.
DefineStar(Body.Star1, 2.530301, 89.264109, 433)

const bodies = [
  Body.Sun, Body.Moon, Body.Mercury, Body.Venus, Body.Mars, Body.Jupiter,
  Body.Saturn, Body.Uranus, Body.Neptune, Body.Star1
]

export function observeCelestial({latitude, longitude, utc}) {
  if (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
      !Number.isFinite(longitude) || Math.abs(longitude) > 180 ||
      typeof utc !== "string" || !/^\d{4}-\d\d-\d\dT\d\d:\d\d$/.test(utc)) {
    throw new RangeError("Enter a valid private latitude, longitude and UTC minute.")
  }

  const time = new Date(utc + ":00Z")
  if (!Number.isFinite(time.valueOf()) || time.toISOString().slice(0, 16) !== utc ||
      time.getUTCFullYear() < 1900 || time.getUTCFullYear() > 2100) {
    throw new RangeError("Elect a UTC minute between 1900 and 2100.")
  }

  const observer = new Observer(latitude, longitude, 0)
  return bodies.map(body => {
    const equator = Equator(body, time, observer, true, true)
    const horizon = Horizon(time, observer, equator.ra, equator.dec)
    return {body: body === Body.Star1 ? "Polaris" : body, altitude: horizon.altitude, azimuth: horizon.azimuth}
  })
}

if (typeof WorkerGlobalScope !== "undefined" && globalThis instanceof WorkerGlobalScope) {
  globalThis.onmessage = ({data}) => {
    try {
      globalThis.postMessage({positions: observeCelestial(data)})
    } catch (error) {
      globalThis.postMessage({refusal: error instanceof RangeError ? error.message : "Celestial calculation unavailable."})
    }
  }
}
