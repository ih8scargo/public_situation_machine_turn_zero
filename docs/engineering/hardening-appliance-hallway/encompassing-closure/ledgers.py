"""Reproduce the source inventories, inherited IDs and exact gate comparison."""
import argparse
import csv
import io
import json
import re
from collections import Counter
from pathlib import Path
from subprocess import CalledProcessError, check_output

ROOT = Path(__file__).resolve().parent
BASE = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob"
SOURCE = "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"
VIEW_B = "11643b9aa1a506ec9bdd71df797140e2bce7ad56"
ORIGINAL = "93caf75ecd1dca6981ed7a83b95364f9d067280c"
RECOVERY = "1e35bbfe6582ae5dfdcf288a8db9e69bc5f79d98"
SEAT_BASE = "b7626d36a3605f56e293aa49ecbb50a5939eebc4"
SEAT_END = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
INV = "docs/architecture/constitutional-invariants"
REQ = "docs/engineering/bill-fourteen/thirtieth-pinning"
EAR = "docs/engineering/bill-fourteen/thirtieth-furnishing/earline.md"

# Direct links below identify affected AC obligations, not blanket current pass claims.
REQUIREMENTS = {
    "VWR": ["02", "02/53", "02", "02/03", "02", "02/03", "03/04", "02/03", "02/05", "06/19/52",
            "02/03/05", "12/19/21", "21/41", "21/41", "16/21", "01/03/12/51", "05/18", "21/54", "04/43",
            "03/04", "04/11", "02/03/05", "16/22/49", "04/05/43", "04/05", "04/05", "04/05/07", "22/27/53",
            "08/28", "19/22/30", "28/51", "27/28/54", "04/49/52", "22/23/27"],
    "APL": ["01/12", "03/05/14", "22/23", "12/13", "27/30/54", "04/05/54", "03/04/43", "02/04/27/50",
            "01", "01/04", "19/21", "06/29", "19/27", "23/24/33", "08/43", "21/25/40", "04/43/49", "16/18/21", "01/15/50"],
    "HU": ["01/15/50", "01/04/49", "01/04/05", "04/13", "08/12", "11/12/14", "08/16/18", "07/21/33",
           "25/26/39", "16/17/20", "28/33/51", "31/51", "21/36/40/54", "15/50/54"],
}
EXCEPTIONS = {"HU-Y1":"28/30/31/37/54", "HU-H1":"15/16/47/48/50"}
WITNESSES = [
    ("01", "Centered rendered square and single persistent consumer across desktop and physical touch"),
    ("03/05/27", "Recover named local hold and release; compare ordered frame changed only by appointed operation"),
    ("03/14/24", "Separate CENTER, finite XT and full TWO, with direct finite hit and intentional Lock"),
    ("23/24", "Signed full TWO vector √2 survives resize and inverse; finite XT has its own extent"),
    ("08/22/30", "Seat-local HALF and raw distance retain named datum; refuse physical stock rescaling"),
    ("21/33/54", "Exact ZERO/held Tail with nil mount; matching authorized identity required for finite receipt"),
    ("26/33/40", "Reading preserves directed YT FROM THERE, receipt-bound prior terminal and finite Bar miss"),
    ("02/05/06", "Centered TWO and local OUT with source/zoom/range distinct and exact contextual Return"),
    ("04/05", "Actual deliberate long press and keyboard alternative survive portrait interception, cancel and resize"),
    ("24/27/35", "Carry four points, Head/Tail and directed normals; refuse opposite-axis or duplicate transform"),
    ("27/29/53", "Registered Rail and separate TENTH alternatives; one distinct native contact is not two"),
    ("28/30/37/54", "Preserve native finite obstruction and compare a source-matched receiver before occupancy"),
    ("24/27/28", "Same positive/negative incidence and owner in A/B; mirrored appearance grants no operation"),
    ("15/16/18/20", "Authentic owner/profile and exact held File, section, draft and TURN return across restart"),
    ("12/14/21/54", "Exact ordinary enabled flow and differentiated native refusal; no acquisition from mere view"),
    ("01/02/16/50", "LiveView patch/reconnect while orbit then staged, retain native source, focus and one canvas"),
]
EARLINE = {
    "B01": ("12/13/14","Unaided arrival, eligible Door and writer, signed SWIRL; distinguish wrong owner and unready geometry"),
    "B02": ("03/04/13","Recognizable Door on its own actual face; overlap, focus and keyboard alternative"),
    "B03": ("04/12/22","Separate standing HERE and transient/elected viewpoint; no forced introductory sequence"),
    "B04": ("14/21/24","Draft vs elected vs authored vs acquired locality; same bare text cannot silently bind a claim"),
    "B05": ("03/05/14/21","Prove C1 optical Purchase Return and distinct C2 unstaged refusal; interruption, repeat and stale token"),
    "B06": ("16/17/18/20","Exact File to earlier String in its own Holding across same text, explicit selection and restart"),
    "B07": ("16/20/48","Keep voluntary original-byte source authority separate; local safe text and digest preview"),
    "B08": ("20/47/48/51","Visible outbound rehearsal distinct from changed authority; explicit consent and reciprocal transfer guard"),
    "B09": ("01/03/04/50","One accountable scene through sign and native controls; compare source snapshot and actual values"),
    "B10": ("27/28/30/54","Explain obstruction at its location; prove signed controls and selected reversible route"),
    "B11": ("16/18/20/48","Interrupted commit, same-byte retry and no unsigned discoverability in synthetic custody"),
    "P01": ("02/22/41","Held HERE, Eye and Landinging through actual pose and Pedal release"),
    "P02": ("03/04/13","Visible jamb, actual finite threshold and available operation through the same Door"),
    "P03": ("19/21/23/33","Read Table, Cross, Crossing and signed SEVENTH independently alongside local writing"),
    "P04": ("14/18/21","Free view and generic Return preserve actual prospect; distinguish specific withdrawal"),
    "P05": ("16/21/25/40","Prior and current ordered TERM, curves and receipt-bound Head survive camera and reconnect"),
    "P06": ("02/24/27","Compare clicked and projected Thing with native A/B/A and exact predecessor"),
    "P07": ("27/28/30/54","Carry the named Pan and finite opposite signed obstructions while fitting selected course"),
    "P08": ("16/17/20/48","Current owner, predecessor and nested exact file addresses retain independent scope"),
    "P09": ("16/48/51","Keep original-byte resource permissions separate from browse and preview. No camera access by implication"),
    "P10": ("04/18/49","Durable Thing and source spellings and canonical identifiers through revisions"),
    "P11": ("08/22/25/33","Read physical chest vs local ZERO; maintain finite Cup/String/Sailcloth measurements and transfer refusal"),
}
# Original register subjects, including later discrete laws, resolve to the affected current offices.
CI_SUBJECTS = [
    (1,13,"06/22/23/53"),(14,25,"08/22/30/32"),(26,42,"06/27/28/29/53"),(43,57,"12/13/14/19/37"),
    (58,73,"08/20/31/42"),(74,90,"21/25/26/33/40"),(91,107,"01/15/16/48/50"),(108,124,"09/10/11/43/51/54"),
    (125,125,"01/03/05"),(126,126,"06/27/29"),(127,127,"22/25/33"),(128,128,"12/13/14"),(129,129,"21/27/33"),
    (130,131,"22/28/29/42"),(132,132,"08/25/30"),(133,134,"08/25/26/33"),(135,135,"21/43/49"),
    (136,136,"23/25/33/38"),(137,138,"04/05/19"),(139,139,"23/27/28"),(140,140,"08/14/54"),
    (141,141,"16/21/40"),(142,142,"05/06/27"),(143,143,"01/21/25"),(144,144,"25/28/33"),(145,145,"18/21/54"),
]


def git(*args):
    return check_output(["git", *args], cwd=ROOT, text=True).rstrip("\n")


def source(rev, path):
    return git("show", f"{rev}:{path}")


def table(text):
    return list(csv.DictReader(io.StringIO(text)))


def ac_list(value):
    return "/".join("AC-" + n for n in value.split("/"))


def flat(value):
    return re.sub(r"\s+", " ", str(value)).strip()


def diff(first,last):
    return dict(line.split("\t",1)[::-1] for line in git("diff","--name-status","--no-renames",first,last,"--").splitlines())


def sha(rev, path):
    try:
        return git("rev-parse","--verify","--quiet",f"{rev}:{path}")
    except CalledProcessError:
        return "—"


def write(name, header, records, check):
    text = "\n".join("\t".join(flat(value) for value in row) for row in [header,*records]) + "\n"
    target = ROOT / name
    if check:
        assert target.read_text() == text, name
    else:
        target.write_text(text)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true")
    check = parser.parse_args().check
    ac = list(csv.DictReader((ROOT/"closure-ac.tsv").open(),delimiter="\t"))
    ac_names = {r["id"]:r["obligation"] for r in ac}
    prior_ac = source(VIEW_B,"docs/engineering/bill-fifteen/thirty-second-compose-menting/constructioning-continuity/register.md")
    assert ac_names == dict(re.findall(r"^\| \*\*(AC-\d+) · (.*?)\*\* \|",prior_ac,re.M))
    assert len(ac_names) == 54
    ac_gates = {r["id"]:r["release scope"] for r in ac}
    docket = set(re.findall(r'<a id="(.*?)"></a>',(ROOT/"sources.md").read_text()))
    assert all(set(row["source keys"].lower().split("/")) <= docket for row in ac)
    historical = {r["original_id"]: r for r in table(source(RECOVERY,"docs/architecture/inspectioning/gobbs-appliance-shell/retreading/requirements-crosswalk.csv"))}
    requirements = []
    for row in table(source(ORIGINAL,f"{REQ}/requirements.csv")):
        ident = row["original_id"]
        family, num = ident.split("-",1)
        keys = ac_list(EXCEPTIONS[ident] if ident in EXCEPTIONS else REQUIREMENTS[family][int(num)-1])
        earlier = historical[ident]
        requirements.append((ident,keys," · ".join(dict.fromkeys(ac_gates[k] for k in keys.split("/"))),
                             earlier["recovery_disposition"],earlier["recovery_scope"],row["pinned_source"]))
    assert len(requirements) == len(historical) == len({r[0] for r in requirements}) == 69
    write("closure-requirements.tsv", ("original id","current AC obligations","linked current release scopes",
        "earlier shell recovery","earlier shell evidence limit","exact original authority"),requirements,check)
    witnesses = re.findall(r"^\| (\d\d) · (.*?) \| (.*?) \| (.*?) \|$",source(ORIGINAL,f"{REQ}/witnesses.md"),re.M)
    assert len(witnesses) == len(WITNESSES) == 16
    write("closure-witnesses.tsv", ("id","scope","AC obligations","original positive","original refusal","current discriminant"),
          [(n,title,ac_list(links),positive,refusal,review) for (n,title,positive,refusal),(links,review) in zip(witnesses,WITNESSES)],check)
    earline = re.findall(r"^\| (EAR-(?:B|P)\d\d) \| (.*?) \| (.*?) \|$",source(VIEW_B,EAR),re.M)
    assert set(EARLINE) == {n[4:] for n,*_ in earline} and len(earline) == 22
    write("closure-earline.tsv", ("finding","historical requirements","original disposition","current AC obligations","independent candidate repeat"),
          [(n,req,history,ac_list(EARLINE[n[4:]][0]),EARLINE[n[4:]][1]) for n,req,history in earline],check)
    invariants = json.loads(source(SOURCE,f"{INV}/register.json"))["records"]
    assert [x["id"] for x in invariants] == [f"CI-{i:03d}" for i in range(1,146)]
    rows = []
    for entry in invariants:
        n = int(entry["id"][3:])
        links, = [ids for first,last,ids in CI_SUBJECTS if first <= n <= last]
        dis = entry.get("dispositions",{})
        inherited = " · ".join(dis.get(k,"") for k in ("registration","numericalMounting","executableConsumption","verification","humanUsing")) if dis else entry["state"]
        boundary = entry.get("requiredCorrectiveAction") or entry.get("unresolvedParticular") or entry.get("numericalAndPhysicalFitment") or entry["constitutionalOffice"]
        rows.append((entry["id"],entry["canonicalName"],inherited,boundary,ac_list(links)))
    write("closure-invariants.tsv",("id","protected office","inherited recorded evidence","inherited pending condition or fitment","current affected AC offices"),rows,check)

    expected = json.loads(source(SOURCE,f"{INV}/gobs-bill-fourteen-seat-sources.json"))
    historical = diff(SEAT_BASE,SEAT_END)
    assert expected["comparison"] == SEAT_BASE
    assert sorted(f"{status}\t{path}" for path,status in historical.items()) == sorted(expected["sources"])
    current = diff(SEAT_BASE,SOURCE)
    successor = diff(SEAT_END,SOURCE)
    paths = sorted(set(historical)|set(current)|set(successor))
    counts = Counter()
    rows = []
    for path in paths:
        old, new = sha(SEAT_END,path), sha(SOURCE,path)
        interval = successor.get(path,"—")
        office = "historical entry intact" if old == new else "review successor source"
        counts[office] += 1
        rows.append((path,historical.get(path,"—"),current.get(path,"—"),interval,old,new,office))
    write("verification-inventory.tsv",("path","closed historical status","active gate diff status","successor-only status","historical blob","served blob","disposition"),rows,check)
    assert diff(SOURCE,"ce05c47e877bddf340469f5889c296aa0aae0d07") and all(
        p.startswith("docs/") for p in diff(SOURCE,"ce05c47e877bddf340469f5889c296aa0aae0d07"))
    catalog_path = "docs/engineering/bill-fifteen/thirty-second-compose-menting/convergence-and-closure/evidence/yellow-at-convergence.tsv"
    catalog = list(csv.DictReader(io.StringIO(source(VIEW_B,catalog_path)),delimiter="\t"))
    assert len(catalog) == 162
    catalog_rows = []
    catalog_status = Counter()
    for entry in catalog:
        path = entry["path"]
        active_blob = sha(SOURCE,path)
        status = "source preserved" if active_blob == entry["historical_blob"] else "source changed; review exact successor"
        catalog_status[status] += 1
        if path.startswith("test/browser/"):
            scope = "Earlier browser route or fixture; carry named assertion at the applicable actual successor consumer."
        elif path.startswith("test/js/"):
            scope = "Exact shell Node suite exercised the current JS tests; UI and constituted authority require separate witnesses."
        elif path.startswith("test/"):
            scope = "Exact shell ExUnit suite exercised current standard tests; mode-specific assertion and actual consumer stay separate."
        else:
            scope = "Pinned verification/helper custody; match the original value and refusal before changing scope."
        catalog_rows.append((path,entry["historical_blob"],active_blob,status,entry["inherited_assertion_line_dispositions"],scope))
    write("historical-test-catalog.tsv",("path","historical blob","current shell blob","source disposition",
        "prior exact adjudications","scope and remaining verification"),catalog_rows,check)
    print(f"Historical 162-source review {dict(catalog_status)}.")
    print(f"54 AC, 69 requirements, 16 witnesses, 22 EARLINE, 145 invariants. Seat historical {len(historical)}, "
          f"active gate {len(current)}, successor {len(successor)}, {dict(counts)}.")


if __name__ == "__main__":
    main()
