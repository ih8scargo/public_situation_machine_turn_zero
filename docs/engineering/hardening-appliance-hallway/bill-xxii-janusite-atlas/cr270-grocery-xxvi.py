"""Detached PRETEND study. Run from the CR-270 review checkout with Python 3."""
from dataclasses import dataclass, replace
from fractions import Fraction
import re
import subprocess

PRINT = "353a0b9da9d7148730e3ad64b22e426a7237e456:docs/correspondencing/conjoint-cr270-food-and-grocery-furnishing-0-1-out-reading-menting-appointed-relationings-deterministic-cob-all-six-2026-12-25.md"
RECIPE = (PRINT, "FIVE/preparation-table")
KEYS = ("fixture:tomato", "fixture:spinach")


@dataclass(frozen=True)
class Preparation:
    owner: str
    line: str
    recipe: tuple
    amount: tuple


@dataclass(frozen=True)
class Provision:
    owner: str
    line: str
    revisions: tuple
    amount: tuple


@dataclass(frozen=True)
class Grant:
    recipient: str
    occurrence: tuple
    scope: str
    expires: int
    withdrawn: bool = False


def eligible(grant, recipient, occurrence, scope, now):
    return grant is not None and (
        grant.recipient == recipient
        and grant.occurrence == occurrence
        and grant.scope == scope
        and now < grant.expires
        and not grant.withdrawn
    )


def regard_recipe(grant, recipient, now):
    if eligible(grant, recipient, RECIPE, "recipe-table", now):
        return RECIPE
    return None


def regard_notice(source_grant, notice_grant, recipient, notice, now):
    if regard_recipe(source_grant, recipient, now) and eligible(
        notice_grant, recipient, notice, "notice-only", now
    ):
        return notice
    return None


def grams(amount):
    if amount is None:
        return None
    value, unit = amount
    scale = {"g": Fraction(1), "kg": Fraction(1000)}
    if unit not in scale or value is None or value < 0:
        return None
    return value * scale[unit]


def resolve(owner, references, provision):
    if provision.owner != owner:
        raise ValueError("foreign provision")
    instances = {}
    for selected in references:
        if selected.owner != owner or selected.recipe != RECIPE:
            raise ValueError("foreign or stale preparation")
        previous = instances.setdefault(selected.line, selected)
        if previous != selected:
            raise ValueError("conflicting preparation")
    rows = {}
    for ingredient in KEYS:
        inputs = tuple(
            (line, grams(dict(prep.amount).get(ingredient)))
            for line, prep in instances.items()
        )
        available = grams(dict(provision.amount).get(ingredient))
        if available is None or any(value is None for _, value in inputs):
            rows[ingredient] = None
        else:
            rows[ingredient] = {
                "contributions": inputs,
                "provision": (f"{provision.line}/{ingredient}", dict(provision.revisions)[ingredient], available),
                "unmet_g": max(Fraction(0), sum(value for _, value in inputs) - available),
            }
    return {"recipe": RECIPE, "rows": rows, "operation_performed": False}


def main():
    source = subprocess.check_output(["git", "show", PRINT], text=True)
    def amounts(label):
        match = re.search(r"^\| " + re.escape(label) + r" \| (\d+) g \| (\d+) g \|$", source, re.M)
        return tuple((key, (Fraction(value), "g")) for key, value in zip(KEYS, match.groups()))

    first = Preparation("A", "A/preparation/1", RECIPE, amounts("Preparation instance 1"))
    second = Preparation("A", "A/preparation/2", RECIPE, amounts("Preparation instance 2"))
    stock = Provision("A", "A/provision", tuple((key, 1) for key in KEYS), amounts("A's elected available provisions"))
    revision, = re.findall(r"tomatoes from 200 g to (\d+) g", source)
    changed = replace(stock, revisions=((KEYS[0], 2), stock.revisions[1]), amount=(
        (KEYS[0], (Fraction(revision), "g")), stock.amount[1]
    ))
    b_demand, = re.findall(r"preparation demanding (\d+) g tomatoes", source)
    b_stock, = re.findall(r"stock observation of (\d+) g tomatoes", source)
    b_prep = Preparation("B", "B/preparation/1", RECIPE,
                         ((KEYS[0], (Fraction(b_demand), "g")), (KEYS[1], (None, "g"))))
    b_provision = Provision("B", "B/provision", ((KEYS[0], 1),),
                            ((KEYS[0], (Fraction(b_stock), "g")), (KEYS[1], (None, "g"))))
    original = (first, second, stock, b_prep, b_provision)
    a = resolve("A", (first, second), stock)
    assert resolve("A", (first, first, second), stock) == a
    assert resolve("A", (first,), stock)["rows"][KEYS[0]]["unmet_g"] == 100
    assert [row["unmet_g"] for row in a["rows"].values()] == [300, 200]
    revised = resolve("A", (first, second), changed)
    assert [row["unmet_g"] for row in revised["rows"].values()] == [150, 200]
    assert a["rows"][KEYS[1]] == revised["rows"][KEYS[1]]
    b = resolve("B", (b_prep,), b_provision)
    assert b["rows"][KEYS[0]]["unmet_g"] == 0 and b["rows"][KEYS[1]] is None
    assert grams((Fraction("0.35"), "kg")) == 350
    for bad in ((None, "g"), (Fraction(-1), "g"), (Fraction(100), "mL")):
        invalid = replace(stock, amount=((KEYS[0], bad), stock.amount[1]))
        assert resolve("A", (first, second), invalid)["rows"][KEYS[0]] is None
    for bad_refs, bad_provision in [
        ((b_prep,), stock),
        ((replace(first, recipe=(PRINT, "same-text/different-occurrence")),), stock),
        ((first,), b_provision),
        ((first, replace(first, amount=second.amount)), stock),
    ]:
        try:
            resolve("A", bad_refs, bad_provision)
        except ValueError:
            pass
        else:
            raise AssertionError("invalid selection admitted")

    source_grant = Grant("B", RECIPE, "recipe-table", 10)
    notice = ("A/exact-private-notice", 2)
    notice_grant = Grant("B", notice, "notice-only", 10)
    assert regard_recipe(source_grant, "B", 1) == RECIPE
    assert regard_notice(source_grant, None, "B", notice, 1) is None
    assert regard_notice(None, notice_grant, "B", notice, 1) is None
    assert regard_notice(source_grant, notice_grant, "B", notice, 1) == notice
    for bad_recipient, bad_notice, time in [
        ("A", notice, 1), ("B", (notice[0], 1), 1), ("B", notice, 10)
    ]:
        assert regard_notice(source_grant, notice_grant, bad_recipient, bad_notice, time) is None
    assert regard_notice(replace(source_grant, withdrawn=True), notice_grant, "B", notice, 1) is None
    assert regard_notice(source_grant, replace(notice_grant, withdrawn=True), "B", notice, 1) is None
    assert regard_notice(source_grant, replace(notice_grant, scope="whole-ledger"), "B", notice, 1) is None
    assert original == (first, second, stock, b_prep, b_provision)
    assert resolve("A", (first, second), stock) == a and resolve("B", (b_prep,), b_provision) == b
    assert all(result["operation_performed"] is False for result in (a, revised, b))
    for label, result in (("A initial", a), ("A revised provision", revised), ("B", b)):
        print(label, result["rows"], "operation_performed=false")
    print("Detached arithmetic, occurrence, visibility and Return assertions passed.")


if __name__ == "__main__":
    main()
