"""Generate the proposed extension against the exact inherited blob. Never write the register."""
import difflib
import json
import subprocess
from pathlib import Path

path = 'docs/architecture/constitutional-invariants/register.json'
blob = 'fdd906f1a20ed1e527e398b93149864167841756'
old = subprocess.check_output(['git', 'cat-file', 'blob', blob]).decode()
assert Path(path).read_text() == old
doc = json.loads(old)
records = {r['id']: r for r in doc['records']}
source = '1f2558457dcee9c90268dae198816f80ea744634'
root = 'docs/engineering/hardening-appliance-hallway/'
authority = root + 'addenda/cr134-bill-twentieth-bodily-groundward-re-registrationing.md'
proof = 'f0878f40dc18ebe9a4c84905abaa40c11860146f'
doc['authoritySources']['CR134'] = dict(
    path=authority, revision=source, lines='1-36',
    sourceScope='Bodily and directed Filing registration only. No loaded or granting office.',
    pinnedUrl='https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/'+source+'/'+authority)
extensions = {
    'CI-011': ('Groundward foot → Seat ONE through the square axle comparison. Machine ZERO is separate.',
               'Wrong foot, missing axle stock or coincident ZERO refuses.'),
    'CI-014': ('Seat (+X,−Z,+Y). Central sacral pin at 3/4 rearward. XT upper rear (+u,+v), YT (−u,+v). XT reservation offset (+.35,+.175,0) Seat-local for this stock. Regarding only.',
               'Reject reflected sign, missing offset, center substitution, wrong chart, stale source and loaded inference.'),
    'CI-015': ('Civic left XT and right YT keep signed corner correspondence through pose, with separate hip sections and historical contact patches.',
               'Reject swapped hips, corner coincidence by substitution and displaced sacral pivot.'),
    'CI-096': ('The authorized originating Folder read can reference the same Seat and bodily source under the current Holding.',
               'Wrong root, scope, Standing or resource revision must refuse.'),
    'CI-097': ('Bind the TOWARD File File Filing to the same bodily reference only for the exact elected acquired occurrence and current receiver.',
               'Reject prospective-only, foreign File, retired view and changed material. Regarding never writes a TURN.')
}
for name,(rule,adverse) in extensions.items():
    r=records[name]
    r['authority']['sources'].append(dict(id='CR134',revision=source))
    r['constitutionalOffice']+=' CR-134 · '+rule
    r['existingNegativeControls']+=' CR-134 · '+adverse
    r['existingVerification']+=' CR-134 isolated review '+proof+' · '+root+'bill-cr134/registration_test.exs and filing_test.exs. No production or physical qualification.'
    r['originatingReference']+=' CR-134 · fbb0167857668e2629fd8c2796956a9f7351d5d4 civic registration, lawful relationings and seated body. Directed Filing ancestry 7c10250011bb79784f18f52d5438ae78712b8282.'
for key in ('CI-014','CI-015'):
    target=records['CI-096']
    assert key not in target['supportingThings']
    target['supportingThings'].append(key)
    target['directedRelationings'].append(key)
    target['directedDependencyEdges'].append(dict(
        **{'from':key},toward='CI-096',scope='CR-134 elected bodily comparison only. No prerequisite for ordinary Folder access.'))
    records[key]['dependentThings'].append('CI-096')
assert 'CI-096' in records['CI-097']['supportingThings']
new = json.dumps(doc,ensure_ascii=False,indent=2)+'\n'
diff=difflib.unified_diff(old.splitlines(True),new.splitlines(True),'a/'+path,'b/'+path)
Path(__file__).with_name('registry.patch').write_text(''.join(diff))
