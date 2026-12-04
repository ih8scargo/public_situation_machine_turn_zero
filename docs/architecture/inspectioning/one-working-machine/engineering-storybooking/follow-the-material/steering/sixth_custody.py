"""Disposable, loopback-only Tuple Ship custody for the ordinary Sixth witness."""

from base64 import b64decode
from contextlib import closing
from hashlib import sha256
from hmac import compare_digest
import json
import re
import sqlite3


class CustodyRefusal(Exception):
    def __init__(self, status):
        self.status = status


SCHEMA = "sixth-ordinary-standing/1"
PROJECTIONING = "CI-139 · directed quarter-circle/1"
MAX_STANDING_BYTES = 8 * 1024 * 1024


def encode(value):
    return json.dumps(value, allow_nan=False, ensure_ascii=False, separators=(",", ":"))


def require(condition, status=422):
    if not condition:
        raise CustodyRefusal(status)


def secured_terms(state):
    return {
        term["id"]: term
        for file in state["towardStanding"].values()
        for term in file["terms"]
        if term.get("secured")
    }


def qualified(snapshot):
    """Bind a checkpoint to the actual ordinary TERM, TURN, and placement office."""
    state = snapshot["state"]
    last = state["computing"]["last"]
    pocket = last["pocket"]
    target = state["grounding"][pocket]
    file = state["towardStanding"][pocket]
    term = next((term for term in file["terms"] if term["id"] == last["term"]), None)
    require(snapshot["schema"] == SCHEMA and state["aboard"] is True and state["held"] is None)
    require(state["inhabitation"]["departed"] is False and state["embodied"]["phase"] == "table")
    require(state["computing"]["operation"] is None and last["status"] == "secured-pretend")
    require(term and term["status"] == "SEVENTH · secured computational PRETEND")
    secured, seal = term["secured"], last["ordinarySeal"]
    placement, extent = secured["placement"], term["extent"]
    require(last["kind"] == "stringing" and last["route"] == "computational")
    require(last["station"] == len(last["path"]) - 1 and last["receiving"] == term["fashioning"])
    require(state["cob"]["ready"] is True and state["cob"]["side"] == "HERE ALONGSIDE")
    require(seal["nativeRefusal"]["solid"] == "cb:seat" and abs(seal["nativeRefusal"]["margin"] + .15) < 1e-8)
    require(all(item["receipt"] is None and item["actualAcquisitionDelta"] == 0 for item in (last, secured, term)))
    require(last["payout"] is None and term["payout"] is None)
    require(file["grounding"] == target["key"] == pocket and target["room"] in state["inhabitation"]["rooms"])
    require(term["source"]["id"] == last["source"] == placement["source"])
    require(placement["term"] == term["id"] and placement["material"] == term["material"] and placement["pocketing"] == pocket)
    require(term["text"].strip() and term["revisions"][-1] == {"revision": term["revision"], "text": term["text"]})
    require(placement["revision"] == last["revision"] == term["revision"] and term["embodiedOrigin"]["pin"] == "zeroeth:xt-toward-yt")
    require(placement == seal["projection"] == term["localProjection"])
    chart = placement["chart"]
    require(chart["law"] == PROJECTIONING and chart["head"] == extent["head"]["point"] and chart["tail"] == extent["interimTail"]["point"])
    require(placement["head"]["point"] == chart["head"] and placement["tail"]["point"] == chart["tail"])
    require(secured["turn"] == seal["turn"] and secured["frame"] == seal["frame"] == state["framework"]["registers"]["current"]["id"])
    local_footing = seal["footing"]
    if local_footing:
        next_pocket = local_footing["nextPocketing"]
        require(secured["localFooting"] == local_footing["id"] and local_footing["pocket"] == pocket)
        require(local_footing["term"] == term["id"] and local_footing["revision"] == term["revision"])
        require(local_footing["turn"] == secured["turn"] and local_footing["framing"]["id"] == secured["frame"])
        require(local_footing["rooming"]["id"] == next_pocket["room"] == target["room"])
        require(local_footing["actualAcquisitionDelta"] == 0 and local_footing["receipt"] is None)
        require(local_footing in state["embodied"]["localSuccessions"] and state["grounding"][next_pocket["key"]] == next_pocket)
    else:
        require(secured.get("localFooting") is None)
    require(any(turn["id"] == secured["turn"] and turn["target"] == pocket for turn in state["theatre"]["turns"]))
    ids = [term["id"] for file in state["towardStanding"].values() for term in file["terms"]]
    require(len(set(ids)) == len(ids) and all(term["status"] != "held" for file in state["towardStanding"].values() for term in file["terms"]))
    return term


def requires_prefix(prior, current):
    require(len(prior) <= len(current) and prior == current[:len(prior)], 409)


def append_only(previous, current, term):
    old_terms, new_terms = secured_terms(previous), secured_terms(current)
    require(all(new_terms.get(term_id) == term for term_id, term in old_terms.items()), 409)
    require(set(new_terms) - set(old_terms) == {term["id"]}, 409)
    for key, target in previous["grounding"].items():
        if key in previous["towardStanding"] and any(term.get("secured") for term in previous["towardStanding"][key]["terms"]):
            require(current["grounding"].get(key) == target, 409)
    old_rooms, new_rooms = previous["inhabitation"]["rooms"], current["inhabitation"]["rooms"]
    require(all(new_rooms.get(key) == room for key, room in old_rooms.items()), 409)
    requires_prefix(previous["theatre"]["turns"], current["theatre"]["turns"])
    requires_prefix(previous["framework"]["history"], current["framework"]["history"])
    requires_prefix(previous["embodied"].get("localSuccessions", []), current["embodied"].get("localSuccessions", []))


class SixthCustody:
    def __init__(self, location):
        location = location.resolve(strict=True)
        if not location.is_dir() or location.stat().st_mode & 0o077:
            raise ValueError("Use a private disposable custody directory with permissions 0700.")
        self.database = location / "standing.sqlite3"
        with (location / "registrations.json").open(encoding="utf-8") as source:
            registrations = json.load(source)
        self.registrations = {}
        ships, humans, keys = set(), set(), set()
        for registration in registrations:
            stand, human, ship, key = (registration[field] for field in ("stand", "human", "tupleShip", "key"))
            if (not re.fullmatch(r"[0-9]{12}", stand) or not human or not ship or not re.fullmatch(r"[A-Za-z0-9_-]{32,}", key)
                    or stand in self.registrations or human in humans or ship in ships or key in keys):
                raise ValueError("Each disposable Buckling requires a distinct Human, Tuple Ship, stand and private key.")
            self.registrations[stand] = ({"stand": stand, "human": human, "tupleShip": ship}, sha256(key.encode()).digest())
            ships.add(ship)
            humans.add(human)
            keys.add(key)
        if not self.registrations:
            raise ValueError("Furnish at least one disposable Buckling for the custody witness.")
        with closing(sqlite3.connect(self.database)) as connection, connection:
            connection.execute("""
                CREATE TABLE IF NOT EXISTS standing (
                    tuple_ship TEXT PRIMARY KEY,
                    human TEXT NOT NULL UNIQUE,
                    stand TEXT NOT NULL UNIQUE,
                    version TEXT NOT NULL,
                    payload TEXT NOT NULL
                )
            """)

    def authorize(self, authorization):
        try:
            method, encoded = (authorization or "").split(" ", 1)
            stand, key = b64decode(encoded, validate=True).decode("ascii").split(":", 1)
            identity, digest = self.registrations[stand]
        except (ValueError, KeyError):
            raise CustodyRefusal(403) from None
        require(method == "Basic" and compare_digest(sha256(key.encode()).digest(), digest), 403)
        return identity

    @staticmethod
    def read_row(connection, identity):
        row = connection.execute(
            "SELECT version, payload, human, stand FROM standing WHERE tuple_ship = ?", (identity["tupleShip"],)
        ).fetchone()
        if row:
            require((row[2], row[3]) == (identity["human"], identity["stand"]), 403)
        return row

    def read(self, identity):
        with closing(sqlite3.connect(self.database)) as connection:
            row = self.read_row(connection, identity)
            if row is None:
                return {"identity": identity, "version": None, "standing": None}
            standing = json.loads(row[1])
            require(standing["owner"] == identity, 403)
            return {"identity": identity, "version": row[0], "standing": standing}

    def commit(self, identity, envelope):
        require(envelope["identity"] == identity, 403)
        snapshot = envelope["standing"]
        require(snapshot["owner"] == identity, 403)
        term = qualified(snapshot)
        payload = encode(snapshot)
        version = sha256(payload.encode()).hexdigest()
        with closing(sqlite3.connect(self.database)) as connection, connection:
            connection.execute("BEGIN IMMEDIATE")
            row = self.read_row(connection, identity)
            if row and version == row[0]:
                return {"version": version}
            require(envelope["base"] == (row[0] if row else None), 409)
            if row:
                append_only(json.loads(row[1])["state"], snapshot["state"], term)
                connection.execute(
                    "UPDATE standing SET version = ?, payload = ? WHERE tuple_ship = ?", (version, payload, identity["tupleShip"])
                )
            else:
                require(set(secured_terms(snapshot["state"])) == {term["id"]})
                connection.execute(
                    "INSERT INTO standing VALUES (?, ?, ?, ?, ?)",
                    (identity["tupleShip"], identity["human"], identity["stand"], version, payload),
                )
        return {"version": version}
