"""Detached CR-270 synthetic relation witness. No persistence or operations."""
from dataclasses import dataclass, replace
from fractions import Fraction
import unittest


@dataclass(frozen=True)
class Source:
    occurrence: str
    revision: int
    extent: tuple
    text: str

    @property
    def reference(self):
        return self.occurrence, self.revision, self.extent


@dataclass(frozen=True)
class Line:
    address: str
    ingredient: str
    label: str
    amount: object
    unit: str


@dataclass(frozen=True)
class Preparation:
    instance: str
    owner: str
    source: tuple
    lines: tuple


@dataclass(frozen=True)
class Own:
    owner: str
    revision: int
    turn: int
    source: tuple
    preparations: tuple
    provision: tuple


@dataclass(frozen=True)
class Grant:
    subject: str
    recipient: str
    reference: tuple
    revision: int
    extent: tuple
    expires: int
    active: bool = True

    def matches(self, subject, recipient, reference, revision, extent, now):
        return self.active and now < self.expires and (
            self.subject, self.recipient, self.reference, self.revision, self.extent
        ) == (subject, recipient, reference, revision, extent)


MASS_TO_GRAMS = {"g": 1, "kg": 1000}


def grams(line):
    factor = MASS_TO_GRAMS.get(line.unit)
    if factor is None or line.amount is None:
        return None
    return line.amount * factor


def outread(requester, source, own, selected_reference):
    if requester != own.owner:
        raise ValueError("foreign owner")
    if selected_reference != source.reference or own.source != selected_reference:
        raise ValueError("stale selection")

    instances = {}
    for preparation in own.preparations:
        if preparation.owner != requester:
            raise ValueError("foreign preparation")
        if preparation.source != selected_reference:
            raise ValueError("stale preparation")
        if instances.setdefault(preparation.instance, preparation) != preparation:
            raise ValueError("conflicting preparation instance")

    rows = []
    ingredients = {line.ingredient for p in instances.values() for line in p.lines}
    for ingredient in sorted(ingredients):
        demand = [
            (p.instance, line) for p in instances.values() for line in p.lines
            if line.ingredient == ingredient
        ]
        stock = [line for line in own.provision if line.ingredient == ingredient]
        stock_matches = len(stock) == 1
        masses = [grams(line) for _, line in demand]
        available = grams(stock[0]) if stock_matches else None
        known = available is not None and None not in masses
        required = sum(masses) if None not in masses else None
        rows.append({
            "ingredient": ingredient,
            "unit": "g",
            "required": required,
            "unmet": max(0, required - available) if known else None,
            "standing": "resolved" if known else "unresolved",
            "contributions": tuple(sorted((i, line.address) for i, line in demand)),
            "provision_lines": tuple(sorted(line.address for line in stock)),
        })
    return {
        "owner": requester, "source": source.reference, "revision": own.revision,
        "turn": own.turn, "rows": tuple(rows), "operation_performed": False,
    }


def read_notice(view, recipient, ingredient, extent, source_grant=None, notice_grant=None, now=0):
    if source_grant is None or not source_grant.matches(
        view["owner"], recipient, view["source"], view["source"][1], view["source"][2], now
    ):
        return None
    if notice_grant is None or not notice_grant.matches(
        view["owner"], recipient, view["source"], view["revision"], extent, now
    ):
        return None
    if extent != ("row", ingredient):
        return None
    row = next((r for r in view["rows"] if r["ingredient"] == ingredient), None)
    if row is None or row["standing"] != "resolved":
        return None
    return {key: row[key] for key in ("ingredient", "unit", "unmet")}


RECIPE = Source("common/recipe-1/occurrence-1", 1, (1, 6), "Recipe")
TOMATO = Line("B/preparation-1/tomato", "ingredient/tomato", "Tomato", 300, "g")
B_STOCK = Line("B/provision/tomato/1", TOMATO.ingredient, TOMATO.label, 400, "g")
B_PREP = Preparation("B/preparation-1", "B", RECIPE.reference, (TOMATO,))
B = Own("B", 1, 0, RECIPE.reference, (B_PREP,), (B_STOCK,))
A_FIRST = (
    replace(TOMATO, address="A/preparation-1/tomato"),
    Line("A/preparation-1/spinach", "ingredient/spinach", "Spinach", 100, "g"),
)
A_SECOND = (
    replace(A_FIRST[0], address="A/preparation-2/tomato", amount=200),
    replace(A_FIRST[1], address="A/preparation-2/spinach", amount=150),
)
A = Own("A", 1, 0, RECIPE.reference, (
    Preparation("A/preparation-1", "A", RECIPE.reference, A_FIRST),
    Preparation("A/preparation-2", "A", RECIPE.reference, A_SECOND),
), (
    replace(A_FIRST[0], address="A/provision/tomato", amount=200),
    replace(A_FIRST[1], address="A/provision/spinach", amount=50),
))


def regard(owner):
    return outread(owner.owner, RECIPE, owner, owner.source)


class ReciprocalWitness(unittest.TestCase):
    def test_b_only_revision_then_exact_return(self):
        entering = regard(B)
        a_before = regard(A)
        common_before = RECIPE.reference, RECIPE.text
        self.assertEqual(entering["rows"][0]["unmet"], 0)
        changed = replace(B, revision=2, provision=(
            replace(B_STOCK, address="B/provision/tomato/2", amount=125),
        ))
        elected = regard(changed)
        self.assertEqual(elected["rows"][0]["unmet"], 175)
        self.assertEqual(elected["rows"][0]["contributions"], (
            ("B/preparation-1", "B/preparation-1/tomato"),
        ))
        self.assertEqual(elected["rows"][0]["provision_lines"], ("B/provision/tomato/2",))
        self.assertEqual([r["unmet"] for r in a_before["rows"]], [200, 300])
        self.assertEqual(regard(A), a_before)
        self.assertEqual(regard(changed), elected)
        self.assertEqual(regard(B), entering)
        self.assertEqual((RECIPE.reference, RECIPE.text), common_before)
        self.assertEqual(elected["turn"], 0)
        self.assertFalse(elected["operation_performed"])

    def test_rereference_and_additional_preparation_differ(self):
        base = regard(B)
        self.assertEqual(regard(replace(B, preparations=(B_PREP, B_PREP))), base)
        additional = replace(B_PREP, instance="B/preparation-2")
        result = regard(replace(B, preparations=(B_PREP, additional)))
        self.assertEqual(result["rows"][0]["required"], 600)
        self.assertEqual(result["rows"][0]["unmet"], 200)
        conflict = replace(B_PREP, lines=(replace(TOMATO, amount=200),))
        with self.assertRaisesRegex(ValueError, "conflicting"):
            regard(replace(B, preparations=(B_PREP, conflict)))

    def test_owner_and_same_text_new_occurrence_refusals(self):
        with self.assertRaisesRegex(ValueError, "foreign owner"):
            outread("A", RECIPE, B, B.source)
        with self.assertRaisesRegex(ValueError, "foreign preparation"):
            regard(replace(B, preparations=A.preparations))
        new = replace(RECIPE, occurrence="common/recipe-1/occurrence-2")
        self.assertEqual(new.text, RECIPE.text)
        with self.assertRaisesRegex(ValueError, "stale selection"):
            outread("B", new, B, B.source)
        with self.assertRaisesRegex(ValueError, "stale preparation"):
            outread("B", new, replace(B, source=new.reference), new.reference)

    def test_identity_units_and_unknown_hold(self):
        other = replace(B_STOCK, ingredient="ingredient/tomato-other")
        self.assertIsNone(regard(replace(B, provision=(other,)))["rows"][0]["unmet"])
        for stock in ((replace(B_STOCK, unit="mL"),), (replace(B_STOCK, amount=None),), ()):
            row = regard(replace(B, provision=stock))["rows"][0]
            self.assertEqual(row["standing"], "unresolved")
            self.assertIsNone(row["unmet"])
        kg = replace(B_STOCK, unit="kg", amount=Fraction(1, 8))
        self.assertEqual(regard(replace(B, provision=(kg,)))["rows"][0]["unmet"], 175)

    def test_separate_visibility_and_source_grant_no_receipt(self):
        view = regard(B)
        extent = ("row", TOMATO.ingredient)
        source = Grant("B", "A", RECIPE.reference, 1, RECIPE.extent, 10)
        notice = Grant("B", "A", RECIPE.reference, 1, extent, 10)
        self.assertIsNone(read_notice(view, "A", TOMATO.ingredient, extent, source))
        self.assertIsNone(read_notice(view, "A", TOMATO.ingredient, extent, notice_grant=notice))
        read = read_notice(view, "A", TOMATO.ingredient, extent, source, notice)
        self.assertEqual(read, {"ingredient": "ingredient/tomato", "unit": "g", "unmet": 0})
        self.assertEqual(read_notice(view, "A", TOMATO.ingredient, extent, source, notice), read)
        self.assertIsNone(read_notice(view, "C", TOMATO.ingredient, extent, source, notice))
        self.assertIsNone(read_notice(view, "A", TOMATO.ingredient, extent, source, notice, now=10))
        self.assertIsNone(read_notice(view, "A", TOMATO.ingredient, extent, replace(source, active=False), notice))
        self.assertIsNone(read_notice(view, "A", TOMATO.ingredient, extent, source, replace(notice, active=False)))
        self.assertIsNone(read_notice(regard(replace(B, revision=2)), "A", TOMATO.ingredient, extent, source, notice))
        self.assertEqual(regard(B), view)


if __name__ == "__main__":
    unittest.main()
