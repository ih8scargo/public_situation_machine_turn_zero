"""Read exact inherited registers, match every scoped row, and distinguish evidence coverage."""
from collections import Counter
import csv
from functools import lru_cache
import hashlib
import io
import json
import posixpath
from pathlib import Path
import re
import subprocess
import sys

ACCEPTED = "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"
AUDIT = "91b3c0ff0ce6dbfa244d9fde92e8cad45878658c"
ATLAS = "docs/architecture/inspectioning/one-working-machine/"
AUD = "docs/architecture/inspectioning/earline-encompassing-appliance/"
HEADERS = ["record family", "original id", "native or historical title", "originating register commit",
           "originating register path", "originating line or JSON field", "authority commit", "authority path",
           "authority locator", "authority Git object", "recorded standing", "matched packet Thing id",
           "successor disposition"]
EXPECTED = {"closure-ac":54, "closure-requirements":69, "closure-witnesses":16,
            "closure-earline":22, "closure-invariants":145}
WORKSHOP = {"workshop-register":22, "storybooking-station":12, "workshop-producer":53,
            "workshop-browser":55, "workshop-test":36}


@lru_cache(maxsize=None)
def blob(rev, path):
    return subprocess.check_output(["git", "show", f"{rev}:{path}"])


@lru_cache(maxsize=None)
def oid(rev, path):
    q = subprocess.run(["git","rev-parse","--verify",f"{rev}:{path}"],capture_output=True,text=True)
    return q.stdout.strip() if q.returncode == 0 else ""


def tsv(rev, path):
    return list(csv.DictReader(io.StringIO(blob(rev, path).decode()),delimiter="\t"))


def tables(path):
    return tsv(AUDIT, AUD+"evidence/"+path)


def rows(native, family_register, audit_findings, authority):
    result = []
    audit_path = AUD+"evidence/closure-crosswalk.tsv"
    coverage = Counter()
    names = {f"E{i:02}" for i in range(1,17)}
    ac = tables("ac-assessment.tsv")
    assert len(ac) == 54 and len({r["AC ID"] for r in ac}) == 54
    assert {r["finding"] for r in ac} <= names
    assert set(audit_findings) == names
    audits = {r["AC ID"]:r for r in ac}

    for index,r in enumerate(tables("closure-crosswalk.tsv"),2):
        family, item, commit, path, line, _, findings, standing = r.values()
        exact = list(csv.reader(io.StringIO(blob(commit,path).decode()),delimiter="\t"))
        row = exact[int(line)-1]
        assert row[0] == item, (row, item)
        coverage[family] += 1
        assert set(re.findall(r"E\d\d",findings)) <= names
        natural = row[1]
        if family == "closure-ac":
            assert audits[item]["finding"] == findings
        result.append([family,item,natural,AUDIT,audit_path,str(index),commit,path,line,oid(commit,path),
                       standing,"","E-findings "+findings])

    assert coverage == EXPECTED, coverage
    hashed = {}
    for r in tables("closure-registers.tsv"):
        register, count, commit, path, expected = r.values()
        content = blob(commit,path)
        assert hashlib.sha256(content).hexdigest() == expected
        assert len(tsv(commit,path)) == int(count)
        hashed[register] = {"count":int(count),"commit":commit,"path":path,"sha256":expected}

    workshop_counts = Counter()
    art_path = AUD+"evidence/workshop-artifacts.tsv"
    for line, r in enumerate(tables("workshop-artifacts.tsv"),2):
        cls, path, title, exemplar, _, profiles, _ = r.values()
        sha = oid(exemplar,path)
        assert sha
        workshop_counts[cls] += 1
        result.append([cls,path,title,AUDIT,art_path,str(line),exemplar,path,"",sha,
                       "source presence; "+profiles,"","retained discovery, consumer assessed in named audit"])
    assert workshop_counts == WORKSHOP
    for line,r in enumerate(tables("antecedent-offices.tsv"),2):
        item,office,consumer,standing,finding = r.values()
        assert finding in names
        p = AUD+"evidence/antecedent-offices.tsv"
        result.append(["workshop/Storybooking office",item,office,AUDIT,p,str(line),AUDIT,p,str(line),oid(AUDIT,p),
                       standing,consumer,"Named audit office "+finding])

    route_path = AUD+"evidence/workshop-routes.tsv"
    survey = tables("workshop-http.tsv")
    assert len(survey)==30
    assert {(r["port"],r["anonymous HTTP status"]) for r in survey} == {("4390","404"),("4351","404")}
    routes = tables("workshop-routes.tsv")
    assert len(routes)==15 and len({r["route"] for r in routes})==15
    for row_line,r in enumerate(routes,2):
        commit,path,line = r["exact exemplar"].split(":")
        router = blob(commit,path).decode().splitlines()
        exact_router_line = router[int(line)-1]
        literal = re.search(r'live "([^"]+)", ([A-Za-z0-9_.]+)', exact_router_line)
        assert literal and literal[2] == r["router consumer"]
        assert r["route"].endswith(literal[1])
        prefix = r["route"][:-len(literal[1])]
        if prefix:
            assert any(f'scope "{prefix}"' in line for line in router[:int(line)-1])
        result.append(["workshop-route",r["route"],r["router consumer"],AUDIT,route_path,str(row_line),
                       commit,path,line,oid(commit,path),"route source; 404 in two sampled anonymous profiles","",
                       "preserve consumer office independently of workshop URL"])

    prior = ATLAS+"architectural-accounting/architectural-inheritance-ledger.json"
    prior_records = json.loads(blob(ACCEPTED,prior))
    fresh = ATLAS+"architectural-inheritance.json"
    original_register = json.loads(blob(ACCEPTED,fresh))
    atlas_matches = {r["id"] for r in native["native_things"]}
    shell_matches = set(native["shell_thing_ids"])
    histories = Counter()
    unread = []
    named = {}
    for key, value in prior_records["sources"].items():
        rev, file = value.get("revision"), value.get("file")
        if rev and file:
            named[key] = {**value, "blob": oid(rev,file)}
        else:
            named[key] = {**value,"blob":oid(ACCEPTED,prior),
                          "evidence":"pinned public record of private-custody authority; no private bytes read"}
    assert len(named) == 43
    for document,path,family,expected in [
        (prior_records,prior,"thingRecords",207),(prior_records,prior,"toyBoxOfficeRecords",86),
        (prior_records,prior,"directedRelationRecords",57),(original_register,fresh,"things",175),
        (original_register,fresh,"relations",23)
    ]:
        entries = document[family]
        assert len(entries)==expected and len({e["id"] for e in entries})==expected, (family, len(entries))
        for index,row in enumerate(entries):
            item = row["id"]
            title = row.get("canonicalInscriptioning") or row.get("canonical") or row.get("directedOffice") or row.get("whatFor") or item
            recorded = row.get("disposition", row.get("status", "inherited relation"))
            status = "; ".join(recorded) if isinstance(recorded,list) else recorded
            ref = row.get("authoritativeSources",{}).get("pinned") or row.get("source") or {}
            if not isinstance(ref,dict): ref = {}
            locator = ref.get("fragment") or ""
            rev = ref.get("revision") or ""
            file, _, fragment = (ref.get("file") or ref.get("path") or "").partition("#")
            locator = locator or fragment
            family_ref = f"/{family}/{index}"
            exact = ""
            if file and re.fullmatch("[0-9a-f]{40}",rev):
                if not file.startswith(("docs/","priv/","lib/","assets/","giraffe/","scripts/","test/")):
                    file = posixpath.normpath(posixpath.join(posixpath.dirname(path),file))
                exact = oid(rev,file)
            keys = row.get("sourceKeys",[]) or row.get("authoritativeSources",{}).get("sourceKeys",[])
            if keys and not exact and all(named.get(k,{}).get("blob") for k in keys):
                rev,file = ACCEPTED,prior
                locator = "named keys: " + ", ".join(keys)
                exact = oid(rev,file)
            if not exact:
                unread.append({"family":family,"id":item,"attempted_revision":rev,"attempted_path":file,
                               "named_source_keys":keys,"exact_register":family_ref,
                               "disposition":"register retained; resolve original authority at first checkpoint"})
            native_id = row.get("thingKey") or row.get("thing") or ""
            matched = native_id if native_id in atlas_matches else ""
            state = "same-key Shell entry" if matched in shell_matches else ("same-key native Thing entry" if matched else "no same-key packet entry")
            action = "Carry lineage, name exact successor consumer at the primitive gate. "+state
            result.append([family,item,title,ACCEPTED,path,family_ref,rev,file,locator,exact,status,matched,action])
            histories[family]+=1

    if required := {r["authority key"] for r in family_register} - set(authority):
        raise ValueError(f"Missing primitive sources {required}")
    assert all(r["native producer address"] and r["scope or prerequisite for successor"] and r["accepted Shell consumer or registration"]
               for r in family_register)
    known_keys=set(native)|set(authority)
    for r in family_register:
        assert set(r["verified native key or retained witness"].split(";")) <= known_keys, r

    summary = {"closures":hashed,"closure_crosswalk_rows":sum(coverage.values()),"audit_AC_rows":len(ac),
        "audit_finding_ids":sorted(names), "independent_workshop_categories":workshop_counts,"workshop_route_pairs":len(routes),
        "audited_workshop_HTTP":{"rows":len(survey),"status_404_per_profile":{"4390":15,"4351":15}},
        "atlas_register_id_counts":histories,"source_addressed_primitive_families":len(family_register),
        "native_scene_things":len(atlas_matches),"shell_things":len(shell_matches),
        "primary_registration_carry_blockers": [
            "No calibrated World placement/cell-face and installed source-carrier join for all 25 native Letter Cages",
            "Native EIGHT cell and face census complete in its source scope; specific named face office, seam and stitch inputs unassigned",
            "ROUNDABOUT Groundworked exact earlier inscription, cylinder/axle mounting and finite conjoint receiver still open",
            "No registered actual four EIGHT corners' complete DOWN TOWARD / UP FROM assignment or material Slice THROUGH SEVENTH",
            "One HERE draft consumer and reciprocal readback are proposed; no verified new Shell authorization of both readings",
            "All inherited records retain their original held, contrary, survey and historical scopes"
        ],
        "historical_resolution_queue":unread,"atlas_named_source_register":named}
    return result,summary


def eight_direction_comparison(native):
    prior = json.loads(blob("bb26e6f9cee549fc21b832e7a869f404df358575",
                            "docs/engineering/hardening-appliance-hallway/geometry-first/advancing.json"))
    above = native["upper_join"]["perch"]
    z_front, z_back = [plane[0][2] for plane in native["perch"]["aperture"]]
    courses=[]
    for row in prior["corners"]:
        p = row["bounded_optical_endpoint"]["A"]
        seat = row["Eye_origin"]["A"]
        d_up = [b-a for a,b in zip(seat,p)]
        d_down = [b-a for a,b in zip(above,p)]
        planes = [(z-above[2])/d_down[2] for z in (z_front,z_back)]
        assert d_up[1] > 0 and d_down[1] < 0 and max(planes) < 0
        courses.append({"address":row["native_face"],"label":row["corner"],"seat":seat,"upper_perch":above,
                        "endpoint":p,"lower_delta_A":d_up,"lower_delta_B":[d_up[0],d_up[2],-d_up[1]],
                        "upper_delta_A":d_down,"upper_delta_B":[d_down[0],d_down[2],-d_down[1]],
                        "upper_ray_vs_lower_NINTH_planes_t":planes,
                        "mounted_direction_office":"not yet registered; lower optical course and separate upper comparison"})
    return courses


def letter_world_control(native):
    """Test the deliberately wrong identification of two independently registered charts."""
    lower, upper = native["world"]["eight"]
    samples = [
        point
        for cage in native["letters"]["cages"]
        for point in cage["centerline_in_letter_source_chart"]
    ]
    inside = sum(
        all(lo <= value <= hi for lo, value, hi in zip(lower, point, upper))
        for point in samples
    )
    assert (len(samples), inside) == (225, 62)
    return {
        "chart_control": "identity identification of the letter-local chart with World EIGHT",
        "local_sample_occurrences": len(samples),
        "inside_world_bounds_under_identity": inside,
        "mounted_join": None,
    }


def csv_file(name):
    with open(name,encoding="utf-8") as f:
        return list(csv.DictReader(f, delimiter="\t"))


if __name__ == "__main__":
    read = json.load(sys.stdin)
    registry = csv_file("primitives.tsv")
    findings = {r["finding"]:r for r in csv_file("findings.tsv")}
    source_rows = csv_file("sources.tsv")
    source_keys = {r["office"]:(r["commit"],r["path"]) for r in source_rows}
    for r in source_rows:
        assert oid(r["commit"],r["path"]) == r["blob"]
    ledger, summary = rows(read, registry, findings, source_keys)
    read["upper_and_lower_EIGHT_comparisons"] = eight_direction_comparison(read)
    read["letters"]["world_chart_control"] = letter_world_control(read)
    with open("lineage.tsv","w",newline="",encoding="utf-8") as file:
        f = csv.writer(file,delimiter="\t",lineterminator="\n")
        f.writerow(HEADERS)
        f.writerows(ledger)
    with open("coverage.json","w",encoding="utf-8") as file:
        print(json.dumps(summary,indent=2,sort_keys=True),file=file)
    with open("native.json","w",encoding="utf-8") as file:
        print(json.dumps(read,indent=2,sort_keys=True),file=file)
