"""Run from the pinned native root with MIX_ENV=test and compiled dependencies."""
import subprocess as sp
from tempfile import TemporaryDirectory
from pathlib import Path
from hashlib import sha256

def elixir(expr):
    return sp.check_output(["mix","run","--no-start","--no-compile","-e",
        "alias PublicSituationMachineTurnZero.Architecture.MorphologicalInspectioning, as: M; "+expr],text=True)

old="040e259b9a2e7bdc5a96837ae33fe1a9f8c2219e"
paths=elixir("Enum.each(M.source_expectations(),fn {p,_}->IO.puts(p) end)").splitlines()
with TemporaryDirectory() as tmp:
    changed=[]
    for path in paths:
        prior=sp.check_output(["git","show",old+":"+path])
        dest=Path(tmp,path)
        dest.parent.mkdir(exist_ok=True,parents=True)
        dest.write_bytes(prior)
        if prior!=Path(path).read_bytes():
            changed.append(path)
            print(path,sha256(prior).hexdigest(),sha256(Path(path).read_bytes()).hexdigest())
    def check():
        return elixir(f'IO.puts(M.complete?(M.inspect_morphologies("{tmp}")))').strip()
    assert check()=="true"
    assert elixir('IO.puts(M.complete?(M.inspect_morphologies(".")))').strip()=="false"
    for path in changed:
        dest=Path(tmp,path)
        original=dest.read_bytes()
        dest.write_bytes(Path(path).read_bytes())
        assert check()=="false"
        dest.write_bytes(original)
    print(len(paths),"sources",len(changed),"independent substitutions rejected")
