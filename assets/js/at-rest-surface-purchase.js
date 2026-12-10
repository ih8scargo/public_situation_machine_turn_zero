export function takeSurfacePurchase(point, position) {
  return {previous: [...position], offset: point.map((value, i) => value - position[i])}
}

export function purchasedPosition(purchase, point) {
  return point.map((value, i) => value - purchase.offset[i])
}
