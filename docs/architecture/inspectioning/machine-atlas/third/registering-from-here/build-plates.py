"""Render the five static Inspectioning plates. Geometry is schematic unless dimensioned."""

from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parent / "plates"

STYLE = """
text{font:17px system-ui,sans-serif;fill:#e4eeef}
.title{font-size:31px;font-weight:700}
.heading{font-size:19px;font-weight:700}
.small{font-size:14px;fill:#bed3da}
.cyan{fill:#90d8dd}
.gold{fill:#f6c583}
.panel{fill:#142932;stroke:#3d5c67;stroke-width:1.4}
.trace{fill:none;stroke:#90d8dd;stroke-width:2}
.trial{fill:none;stroke:#f6c583;stroke-width:2;stroke-dasharray:7 5}
.subtle{fill:none;stroke:#71959f;stroke-width:1.5}
.arrow{fill:none;stroke:#90d8dd;stroke-width:2;marker-end:url(#tip)}
.alt-arrow{fill:none;stroke:#f6c583;stroke-width:2;marker-end:url(#amber)}
"""


def svg(name, title, description, body):
    content = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1050 620" role="img" aria-labelledby="title desc">
  <title id="title">{escape(title)}</title>
  <desc id="desc">{escape(description)}</desc>
  <defs>
    <marker id="tip" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">
      <path d="M0 0L10 5L0 10Z" fill="#90d8dd"/>
    </marker>
    <marker id="amber" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">
      <path d="M0 0L10 5L0 10Z" fill="#f6c583"/>
    </marker>
  </defs>
  <style>{STYLE}</style>
  <rect width="1050" height="620" rx="15" fill="#0c1c24"/>
  <text x="40" y="38" class="small gold">PUBLIC-SITUATION-MACHINE- · Third Special Architectural RE-Inspectioning</text>
  <text x="40" y="81" class="title">{escape(title)}</text>
  {body.strip()}
</svg>
"""
    clean_content = "\n".join(line.rstrip() for line in content.split("\n"))
    (ROOT / f"{name}.svg").write_text(clean_content, encoding="utf-8")


def square(x, y, label):
    return f"""
    <text x="{x}" y="{y - 20}" class="heading">{escape(label)}</text>
    <rect x="{x}" y="{y}" width="190" height="190" class="panel"/>
    <path d="M{x} {y + 190}L{x + 187} {y + 3}" class="arrow"/>
    <path d="M{x} {y}L{x + 187} {y + 187}" class="alt-arrow"/>
    <circle cx="{x + 95}" cy="{y + 95}" r="5" fill="#e4eeef"/>
    <text x="{x + 16}" y="{y + 215}" class="small">Ordered square chart · FOUR × FOUR</text>"""


ROOT.mkdir(parents=True, exist_ok=True)
svg("a-four-and-four", "FOUR and FOUR", "Both Square charts have the canonical crossed pair. FOUR CUBICAL, SIX and EIGHT's half-depths retain different offices. This does not register their relative mount.", f"""
  <text x="40" y="112" class="small">Appointed dimensions and separate source frames · diagram shows chart offices</text>
  {square(60, 182, "THIS HERE Square")}
  {square(365, 182, "TOWARD Square")}
  <path d="M263 275h86" class="arrow"/>
  <text x="260" y="253" class="small">OVER ACROSS</text>
  <rect x="627" y="154" width="380" height="258" rx="9" class="panel"/>
  <text x="650" y="187" class="heading">The enclosing references</text>
  <text x="650" y="226" class="cyan">EIGHT · FOUR + FOUR depths</text>
  <path d="M650 244h303m-151 -7v14" class="trace"/>
  <text x="650" y="283" class="small">Rigid SIX · RE-STEPPING frame</text>
  <text x="650" y="311" class="small">FOUR CUBICAL · Quadrangling locality</text>
  <text x="650" y="339" class="small">Invariant Looking THROUGHING</text>
  <text x="650" y="362" class="small">THROUGHING Glass · separate chart</text>
  <text x="60" y="467" class="cyan">A · lower left TO upper right</text>
  <text x="60" y="498" class="gold">B · upper left TO lower right</text>
  <text x="60" y="558" class="small">THE LAWFUL QUADRANGLING MENTING · shared center, directed Pivoting and qualified PITTONING</text>
  <text x="60" y="586" class="small">The five ordered Relationings retain their own register. The physical transform between the charts remains YELLOW.</text>""")

svg("b-the-seam", "The constitutional transverse SEAM", "The full-width cursor is directed toward XT across HERE, with TOWARD above and FROM below. The seated offset and ordinate remain unknown. Monitor and throat have separate registers.", """
  <text x="40" y="112" class="small">Two independent readings · front chart at left, Seat relationship at right</text>
  <rect x="55" y="164" width="345" height="345" class="panel"/>
  <text x="72" y="197" class="heading">THIS HERE Square</text>
  <text x="72" y="230" class="small">FOUR by FOUR</text>
  <text x="112" y="265" class="cyan">TOWARD above</text>
  <path d="M55 303H392" class="arrow"/>
  <text x="285" y="287" class="small cyan">Head TOWARD XT</text>
  <text x="112" y="365" class="cyan">FROM below</text>
  <text x="72" y="473" class="small">(0,h) → (4,h) · h unset</text>
  <rect x="472" y="164" width="526" height="345" rx="9" class="panel"/>
  <circle cx="518" cy="306" r="7" fill="#90d8dd"/>
  <text x="490" y="268" class="small">Seat datum</text>
  <path d="M530 306H924" class="arrow"/>
  <text x="547" y="337" class="small">Fixed OVER ACROSS · d remains unset</text>
  <path d="M687 217V392M716 217V392" class="trial"/>
  <text x="640" y="411" class="small gold">Adjustable monitor</text>
  <path d="M936 226V290m0 43v55" class="trace"/>
  <text x="846" y="211" class="small">SEAM address</text>
  <path d="M935 313l-59 112" class="subtle"/>
  <text x="762" y="450" class="small">Finite throat · its own fit and mounting</text>
  <text x="55" y="565" class="small">The cursor span is FOUR. Drawn Y-position, monitor distance and throat proportions are schematic.</text>""")

svg("c-inaugural-regarding", "Inaugural Regarding through the monitor", "Public arrival, tab and ordinary Regarding precede the qualified Camera Eye passage and INNER FACE. These are separate occasions of one Machine.", """
  <text x="40" y="112" class="small">Ordinary first practice and a later qualified passage</text>
  <rect x="40" y="161" width="278" height="335" rx="10" class="panel"/>
  <rect x="387" y="161" width="278" height="335" rx="10" class="panel"/>
  <rect x="734" y="161" width="278" height="335" rx="10" class="panel"/>
  <path d="M324 317h54" class="arrow"/>
  <path d="M671 317h54" class="alt-arrow"/>
  <text x="61" y="199" class="heading">Public arrival</text>
  <text x="61" y="228" class="small">SituationMachine.Systems</text>
  <path d="M96 267h165v142H96Z M173 409h25v29h-25Z" class="trace"/>
  <text x="105" y="320" class="small">YOUR VERY OWN</text>
  <text x="105" y="345" class="small">SITUATIONING</text>
  <text x="105" y="370" class="small">DOLLHOUSE THEATRE</text>
  <text x="61" y="475" class="small cyan">Pull the Toy Box tab</text>
  <text x="408" y="199" class="heading">Regarding TOWARD</text>
  <text x="408" y="228" class="small">The composed Machine stands AT REST</text>
  <rect x="441" y="265" width="165" height="165" class="subtle"/>
  <path d="M441 352h165M463 307l38 -24 75 0 10 55M460 399h119v-30" class="trace"/>
  <text x="460" y="337" class="small">TOWARD</text>
  <text x="460" y="389" class="small">FROM</text>
  <text x="408" y="475" class="small cyan">Full-width aperture · ordinary Return</text>
  <text x="755" y="199" class="heading">FROM WITHIN</text>
  <text x="755" y="228" class="small gold">Later PUFFING and qualified RE-STEP</text>
  <path d="M780 281h117m-76 29l140 88m-100 -7v-38m0 38h99v-30" class="trace"/>
  <circle cx="821" cy="310" r="6" fill="#f6c583"/>
  <text x="755" y="438" class="small">Camera Eye UP OVER the Diorama</text>
  <text x="755" y="475" class="small cyan">FROM THE INNER FACE OF NINE</text>
  <text x="40" y="564" class="small">The actual Human remains at the monitor. The accepted scope of the first qualified passage remains for Human Inspectioning.</text>""")

svg("d-transverse-support", "The extended transverse swinging support", "The earlier bar trial is a line segment with two end supports. A side view compares its offset to Eye TWO and Ribbon shown down through the apparatus. No mounted bracket is claimed.", """
  <text x="40" y="112" class="small">Earlier +X bar and raised alternative in their World trial frame</text>
  <rect x="43" y="153" width="494" height="359" rx="10" class="panel"/>
  <rect x="566" y="153" width="444" height="359" rx="10" class="panel"/>
  <text x="65" y="191" class="heading">Across the actual span</text>
  <path d="M106 266H470" class="trial"/>
  <path d="M106 329H470" class="trace"/>
  <path d="M106 329l0 78M470 329l0 78" class="subtle"/>
  <circle cx="106" cy="329" r="6" fill="#90d8dd"/><circle cx="470" cy="329" r="6" fill="#90d8dd"/>
  <text x="152" y="248" class="small gold">Raised trial y=2.10 · extent .70</text>
  <text x="65" y="439" class="small">Left (2.65,1.75,−3.40)</text>
  <text x="295" y="439" class="small">Right (3.35,1.75,−3.40)</text>
  <text x="65" y="477" class="small">Candidate support at Seat-back · endpoints in World</text>
  <text x="587" y="191" class="heading">From the side</text>
  <circle cx="651" cy="341" r="6" fill="#90d8dd"/>
  <text x="595" y="380" class="small">Eye TWO</text>
  <circle cx="721" cy="306" r="6" fill="#f6c583"/>
  <path d="M656 338l59 -29" class="trial"/>
  <text x="646" y="274" class="small gold">Eye-to-bar .417612 extent</text>
  <path d="M724 305h227v134h-116l-111 -134" class="subtle"/>
  <path d="M725 303h182v112" class="arrow"/>
  <text x="748" y="338" class="small cyan">Ribbon OVER ACROSS</text>
  <text x="807" y="464" class="small cyan">Ribbon DOWN THROUGH</text>
  <text x="43" y="565" class="small">Trial only. Brackets, loading, Ribbon incidence and the mounted relationship to the cursor SEAM remain YELLOW.</text>""")

svg("e-reciprocal-re-step", "The reciprocal Groundward RE-STEP", "Ordered dependencies distinguish the Groundward ramp and Human down from the COB up onto the next Footing and rear Square up. Table placement is a qualified consequence.", """
  <text x="40" y="112" class="small">Established constitutional dispositions · schematic placement</text>
  <rect x="41" y="151" width="968" height="381" rx="10" class="panel"/>
  <path d="M95 463H949" class="subtle"/>
  <path d="M365 344L170 451" class="arrow"/>
  <text x="89" y="497" class="small cyan">HERE Square folds DOWN toward feet</text>
  <circle cx="311" cy="259" r="16" fill="none" stroke="#90d8dd" stroke-width="2"/>
  <path d="M312 275v44H354M359 315v29H302m10 -20v117" class="subtle"/>
  <path d="M272 261v91" class="arrow"/>
  <text x="96" y="207" class="heading">Human RE-STEPS DOWN</text>
  <text x="96" y="233" class="small">Actual body remains seated at monitor</text>
  <path d="M526 280v131" class="arrow"/>
  <text x="452" y="247" class="small">Contraption DOWN the Landinging</text>
  <path d="M626 400h101m-22 -23h82m-23 -24h82" class="subtle"/>
  <path d="M650 391l85 -48" class="arrow"/>
  <text x="601" y="310" class="heading">COB UPON next Footing</text>
  <path d="M906 391v-95" class="arrow"/>
  <text x="848" y="276" class="small cyan">Rear Square UP</text>
  <path d="M681 207h260" class="subtle"/>
  <text x="672" y="190" class="small gold">Table · qualified material OVER ACROSS</text>
  <text x="41" y="571" class="small">Keep each disposition, source and receipt distinct. Finite ramp, actual supports and a mounted transform remain YELLOW.</text>""")
