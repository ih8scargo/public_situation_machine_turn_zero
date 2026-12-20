"""Run on 3ec878c9 with MIX_ENV=test and compiled dependencies. No source edits."""
import hashlib
from pathlib import Path
import subprocess
import tempfile

def run(*args):
    return subprocess.check_output(args)

def native(expr):
    return run("mix","run","--no-start","--no-compile","-e",
        "alias PublicSituationMachineTurnZero.Architecture.MorphologicalInspectioning, as: M; "+expr).decode().strip()

old="3927755744f9574b15c63ba0509185af26919314"
change="26f844d81b1b1920e1707c1a72a438ec1956bb11"
current="3ec878c980960026b01c45b19451530493448bb3"
assert run("git","rev-parse","HEAD").decode().strip()==current
paths=sorted(native('Enum.each(M.source_expectations(),fn {p,_}->IO.puts(p) end)').splitlines())
assert len(paths)==7
def read(ref,p):
    return run("git","show",ref+":"+p)
def digest(b):
    return hashlib.sha256(b).hexdigest()

with tempfile.TemporaryDirectory() as root:
    changed=[]
    for path in paths:
        prior=read(old,path)
        now=read(current,path)
        assert prior==read(change+"^",path)
        assert now==read(change,path)==Path(path).read_bytes()
        if prior!=now:
            changed.append(path)
        print(path,digest(prior),digest(now))
        dest=Path(root,path)
        dest.parent.mkdir(exist_ok=True,parents=True)
        dest.write_bytes(prior)
    assert len(changed)==2
    for mask in range(4):
        for i,p in enumerate(changed):
            Path(root,p).write_bytes(read(current if mask & (1<<i) else old,p))
        result=native(f'IO.puts(M.complete?(M.inspect_morphologies("{root}")))')
        print(mask,result)
        assert result==("true" if mask==0 else "false")
