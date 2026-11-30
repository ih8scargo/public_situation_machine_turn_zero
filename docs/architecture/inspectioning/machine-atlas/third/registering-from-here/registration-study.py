"""Detached readback. No numerical Seat-to-SEAM mount, acquisition, or app dependencies."""

from dataclasses import dataclass
from fractions import Fraction as Q
import json


RELATIONS = (
    "XT TO XT",
    "XT TOWARD XT",
    "XT TOWARD YT",
    "YT TOWARD YT",
    "YT TOWARD XT",
)
CORNERS = ((0, 0), (4, 0), (4, 4), (0, 4))


@dataclass(frozen=True)
class Square:
    identity: str
    side: int = 4
    corners: tuple = CORNERS

    @property
    def edges(self):
        return tuple(zip(self.corners, self.corners[1:] + self.corners[:1]))

    @property
    def diagonals(self):
        lower_left, lower_right, upper_right, upper_left = self.corners
        return (lower_left, upper_right), (upper_left, lower_right)


@dataclass(frozen=True)
class ConstitutionalRegistration:
    here: Square = Square("THIS HERE Square")
    toward: Square = Square("TOWARD Square")
    seat: str = "seated constitutional datum FROM HERE"
    common_reference: str = "THE LAWFUL QUADRANGLING MENTING"
    over_across: str = "seated datum TOWARD fixed transverse SEAM"
    seam: str = "full-width transverse cursor SEAM TOWARD XT"
    seam_endpoints: tuple = ((0, "h"), (4, "h"))
    distance: None = None
    height: None = None


@dataclass(frozen=True)
class Monitor:
    width_mm: int
    height_mm: int
    distance_mm: int
    eye_offset_mm: int
    viewport: tuple


@dataclass(frozen=True)
class Projection:
    """Centered square fit with a view-local, distance-dependent off-axis shift."""

    scale_px: Q
    origin: tuple

    @classmethod
    def from_monitor(cls, monitor, regarded_u):
        # 350 mm and 4/5 are fit parameters of this detached display comparison.
        # Neither is a constitutional or physical aperture prescription.
        width, height = monitor.viewport
        square_mm = min(monitor.width_mm, monitor.height_mm) * Q(4, 5)
        px_per_mm = min(Q(width, monitor.width_mm), Q(height, monitor.height_mm))
        fit = square_mm * px_per_mm / 4
        shift = Q(monitor.eye_offset_mm * 350, monitor.distance_mm) * px_per_mm
        return cls(fit, (Q(width, 2) + shift - fit * regarded_u, Q(height, 2) + 2 * fit))

    def project(self, uv):
        u, v = uv
        x, y = self.origin
        return x + self.scale_px * u, y - self.scale_px * v

    def resolve(self, xy):
        px, py = xy
        x, y = self.origin
        return (px - x) / self.scale_px, (y - py) / self.scale_px

    def symbolic_seam(self, endpoints, head_height="h"):
        x, y = self.origin
        assert all(height == head_height for _, height in endpoints)
        # Both endpoints share y - scale * h. No assumed midpoint or mounted Y.
        return tuple((x + self.scale_px * u, (y, -self.scale_px)) for u, _ in endpoints)


registration = ConstitutionalRegistration()
before = (registration, RELATIONS)
# Existing authored source and account are opaque read-only detached specimens.
# The lexical unit and integers have no constitutional material conversion.
material_account = ("detached File File/revision 1", "1.50 trial allotment", "nil receipt")
before_account = material_account
assert registration.here.identity != registration.toward.identity
assert registration.distance is None and registration.height is None
assert registration.here.diagonals[0][::-1] != registration.here.diagonals[1]

cases = [
    Monitor(530, 300, 610, 0, (1280, 800)),
    Monitor(620, 350, 740, 31, (1920, 1080)),
    Monitor(68, 150, 350, -12, (390, 844)),
]
panel_widths = set()
partly_offscreen = 0
for monitor in cases:
    for regarded_u in (Q(7, 4), Q(2), Q(9, 4)):
        readback = Projection.from_monitor(monitor, regarded_u)
        for square in (registration.here, registration.toward):
            for edge in (*square.edges, *square.diagonals):
                for point in edge:
                    assert readback.resolve(readback.project(point)) == point
            assert readback.resolve(readback.project((2, 2))) == (2, 2)
            lo, hi = readback.symbolic_seam(registration.seam_endpoints)
            assert lo[1] == hi[1]
            assert (hi[0] - lo[0]) / readback.scale_px == square.side
            panel_widths.add(hi[0] - lo[0])
            assert 0 < hi[0] and lo[0] < monitor.viewport[0]
        if lo[0] < 0 or hi[0] > monitor.viewport[0]:
            partly_offscreen += 1
        assert (registration, RELATIONS) == before
        assert material_account == before_account

assert len(panel_widths) == len(cases)
assert partly_offscreen == 3
print(json.dumps({
    "squares": [registration.here.identity, registration.toward.identity],
    "side_extents": registration.here.side,
    "ordered_edges": registration.here.edges,
    "diagonals_A_B": registration.here.diagonals,
    "ordered_relations": RELATIONS,
    "seam": registration.seam,
    "seam_endpoints_local": registration.seam_endpoints,
    "seat_to_seam_distance": registration.distance,
    "seam_height": registration.height,
    "monitor_cases": len(cases),
    "readbacks": len(cases) * 3,
    "partly_offscreen_readbacks": partly_offscreen,
    "projected_widths_px": [str(width) for width in sorted(panel_widths)],
    "roundtrip": "exact rational arithmetic",
    "receipt": None,
}, ensure_ascii=False, indent=2))
