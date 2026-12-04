// Lanterning is an appointment for Regarding. The addressed Footings and their
// independently qualified acquisition stay outside this relation.
export function lanterningAppointment(registry, count) {
  const choice = registry.options[count]
  return choice?.count === count ? choice : null
}
