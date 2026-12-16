"""Figure 1, the study design, drawn as SVG by hand (no plotting library).

Usage: python3 fig1_study_design.py   (from 03_code/; needs rsvg-convert for the PDF and PNG)
Writes 01_manuscript/figures/study_design.svg, .pdf and .png (600 dpi).

The drawing is 17 cm wide. One unit of the viewBox is 0.25 mm, so 680 units span the page;
a font size of 1.411 units is one typographic point.
"""
import pathlib
import subprocess

OUT = pathlib.Path(__file__).resolve().parents[1] / "01_manuscript" / "figures"
W, H = 680, 396
PT = 1.411

FONT = "Helvetica Neue, Helvetica, Arial, sans-serif"
INK, INK2, INK3, RULE, PALE = "#000000", "#6b6a64", "#9d9b93", "#d9d6cd", "#f4f2ed"
OUTC = {"correct": "#2f6db5", "earlier": "#e0913a", "failed": "#b8453a", "undecided": "#c9b04a"}
ACC, GAIN = "#1f4a7a", "#7ea6d6"
HORIZON = [("A", "#5b4433", 22), ("Bt", "#9a5b3c", 34), ("BC", "#b88a5e", 18), ("C", "#d8c3a0", 22)]

el = []


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def text(x, y, s, size=7, color=INK, weight="normal", anchor="start", style="normal", spacing=None):
    """One line of text; s may hold <b>..</b>, <i>..</i> and <sub>..</sub> runs."""
    size += .6                                         # text set larger for print
    color = INK if color in (INK2, INK3) else color    # all text in black
    ls = f' letter-spacing="{spacing}"' if spacing else ""
    body = esc(s)
    for tag, attr in (("b", 'font-weight="bold"'), ("i", 'font-style="italic"')):
        body = body.replace(f"&lt;{tag}&gt;", f"<tspan {attr}>").replace(f"&lt;/{tag}&gt;", "</tspan>")
    body = body.replace("&lt;sub&gt;", f'<tspan baseline-shift="sub" font-size="{size * .72 * PT:.2f}">').replace("&lt;/sub&gt;", "</tspan>")
    el.append(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size * PT:.2f}" fill="{color}" font-weight="{weight}" '
              f'font-style="{style}" text-anchor="{anchor}"{ls}>{body}</text>')


def lines(x, y, rows, size=7, color=INK, lead=1.32, **kw):
    for i, r in enumerate(rows):
        text(x, y + i * size * PT * lead, r, size, color, **kw)
    return y + len(rows) * size * PT * lead


def rect(x, y, w, h, fill="none", stroke="none", sw=.6, r=0, dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    el.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}/>')


def line(x1, y1, x2, y2, color=INK3, sw=.7, arrow=False, dash=None):
    a = ' marker-end="url(#arr)"' if arrow else ""
    d = f' stroke-dasharray="{dash}"' if dash else ""
    el.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="{sw}"{a}{d}/>')


def path(d, color=INK3, sw=.7, arrow=False, fill="none"):
    a = ' marker-end="url(#arr)"' if arrow else ""
    el.append(f'<path d="{d}" fill="{fill}" stroke="{color}" stroke-width="{sw}"{a}/>')


def circle(x, y, r, fill, stroke="none", sw=.6):
    el.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>')


def header(x, y, n, title):
    text(x, y, n, 9.5, INK, "bold")
    text(x + 13, y, title, 8.5, INK, "bold")


def step_title(x, y, s):
    text(x, y, s, 7, INK2, "bold")


def glyph(x, y, kind):
    """Outcome of one order test: passed (filled dot), failed (cross), undecided (open dot with a gap)."""
    if kind == "P":
        circle(x, y, 3.2, OUTC["correct"])
    elif kind == "F":
        line(x - 2.6, y - 2.6, x + 2.6, y + 2.6, INK2, 1.1)
        line(x - 2.6, y + 2.6, x + 2.6, y - 2.6, INK2, 1.1)
    elif kind == "U":
        circle(x, y, 2.9, "white", OUTC["undecided"], 1.3)
        text(x, y + 2.2, "?", 5.2, "#8c7a2a", "bold", "middle")
    else:
        circle(x, y, 1.3, RULE)


# ------------------------------------------------------------------ panel a
header(0, 14, "a", "The key on measured data")
text(0, 27, "26,726 pedons of the KSSL characterization database, each keyed once per scenario", 6.8, INK2)

# 1. a pedon and its three sources
X1, Y0 = 0, 50
step_title(X1, Y0, "1  A pedon and its sources")
px, py, pw = X1 + 4, Y0 + 12, 30
yy = py
for name, col, h in HORIZON:
    rect(px, yy, pw, h, col)
    text(px + pw / 2, yy + h / 2 + 2.6, name, 6.5, "white" if name in ("A", "Bt") else INK, "bold", "middle")
    yy += h
rect(px, py, pw, yy - py, stroke=INK2, sw=.5)
src = [("KSSL laboratory", ["particle size, organic C, pH,", "CEC, bases, oxalate Al and Fe"], py + 10),
       ("NASIS description", ["Munsell color, structure, clay", "films, slickensides, horizons"], py + 46),
       ("PRISM 1991–2020", ["temperature and moisture", "regimes from fixed rules"], py + 82)]
for title, rows, sy in src:
    line(px + pw + 2, sy - 3, px + pw + 9, sy - 3, INK3, .6)
    text(px + pw + 12, sy, title, 7, INK, "bold")
    lines(px + pw + 12, sy + 9.5, rows, 6.4, INK2, 1.25)

# 2. scenarios: nested attribute sets
X2 = 180
step_title(X2, Y0, "2  What the key may read")
ladder = [("S", "13 SOLUS properties", 22), ("V", "+ base saturation, color", 4),
          ("W", "+ structure", 8), ("X", "+ clay films", 8), ("Y", "+ Na, designations", 8),
          ("Z–Z12", "+ all the rest", 14)]
by, bx, bh, gap = Y0 + 12, X2 + 26, 8.2, 4.6
cum = 0
for i, (code, what, w) in enumerate(ladder):
    y = by + i * (bh + gap)
    rect(bx, y, cum * .8, bh, "#dfe8f3")
    rect(bx + cum * .8, y, w * .8, bh, GAIN if i else ACC)
    cum += w
    text(bx - 4, y + 6.4, code, 6.5, INK, "bold", "end")
    text(bx + 64 * .8 + 5, y + 6.4, what, 6.3, INK2)
yb = by + len(ladder) * (bh + gap) + 4
lines(X2, yb + 4, ["Nested: each scenario adds one group", "of attributes to the one before. A–H:",
                   "all measured data, with regimes recorded", "(D–F) or derived from climate (G, H)."], 6.2, INK2, 1.25)

# 3. the key: first match
X3 = 382
step_title(X3, Y0, "3  The key: first match")
orders = [("Gelisols", "F"), ("Histosols", "F"), ("Spodosols", "F"), ("Andisols", "U"), ("Oxisols", "F"),
          ("Vertisols", "F"), ("Aridisols", "F"), ("Ultisols", "F"), ("Mollisols", "P"),
          ("Alfisols", "-"), ("Inceptisols", "-"), ("Entisols", "-")]
oy, step = Y0 + 13, 9.6
line(X3 + 5, oy, X3 + 5, oy + 8 * step, RULE, 1.4)
for i, (o, k) in enumerate(orders):
    y = oy + i * step
    glyph(X3 + 5, y, k)
    col = INK if k in ("P",) else (INK2 if k != "-" else INK3)
    text(X3 + 14, y + 2.4, o, 6.6, col, "bold" if k == "P" else "normal")
text(X3 + 66, oy + 3 * step + 2.4, "undecided: go on", 6, "#8c7a2a", style="italic")
text(X3 + 64, oy + 8 * step + 2.4, "passes: assigned", 6, OUTC["correct"], "bold")
text(X3 + 68, oy + 10 * step + 2.4, "not tested", 6, INK3, style="italic")
# legend of the glyphs
ly = oy + 12 * step + 3
for j, (k, lab) in enumerate([("P", "pass"), ("F", "fail"), ("U", "undecided")]):
    glyph(X3 + 5 + j * 34, ly, k)
    text(X3 + 11 + j * 34, ly + 2.3, lab, 6, INK2)

# 4. compared with the recorded order
X4 = 528
step_title(X4, Y0, "4  Against the record")
lines(X4, Y0 + 14, ["The trace says where the path", "left the recorded order (Eq. 14):"], 6.4, INK2, 1.25)
cats = [("correct", "keyed to the recorded order"), ("earlier", "another order passed first"),
        ("failed", "recorded order failed"), ("undecided", "recorded order undecided")]
for j, (k, lab) in enumerate(cats):
    y = Y0 + 42 + j * 17
    rect(X4, y - 7, 11, 11, OUTC[k], r=1.5)
    text(X4 + 16, y + 1.6, lab, 6.7, INK)
lines(X4, Y0 + 118, ["Scored as accuracy, kappa and", "recall, with 95% intervals from", "a bootstrap of whole MLRAs."], 6.4, INK2, 1.25)

for xa in (X2, X3, X4):
    line(xa - 16, Y0 - 2.5, xa - 5, Y0 - 2.5, INK3, .8, arrow=True)

# ------------------------------------------------------------------ panel b
YB = 226
line(0, YB - 14, W, YB - 14, RULE, .6)
header(0, YB, "b", "Mapping the order: direct or through the diagnostics?")
text(0, YB + 13, "12,660 pedons with recorded diagnostic features in 247 MLRAs; models fitted on nine folds, scored on the tenth", 6.8, INK2)
Y1 = YB + 36

step_title(0, Y1, "Covariates, 1 km grid")
lines(0, Y1 + 14, ["<b>climate</b>  PRISM normals, aridity", "<b>relief</b>  GMTED2010, terrain",
                   "<b>vegetation</b>  MODIS EVI", "<b>geology</b>  SGMC lithology",
                   "<b>land cover</b>  Annual NLCD"], 6.5, INK, 1.42)
text(0, Y1 + 88, "SOLUS and SSURGO not used:", 6.1, INK2, style="italic")
text(0, Y1 + 97, "they were made with these pedons", 6.1, INK2, style="italic")

def box(x, y, w, h, title, rows, accent):
    rect(x, y, w, h, "white", RULE, .7, r=3)
    rect(x, y, 2.4, h, accent)
    text(x + 8, y + 11, title, 7, INK, "bold")
    lines(x + 8, y + 21, rows, 6.3, INK2, 1.25)

# lanes
DX, DY, HY = 150, Y1 - 4, Y1 + 46
text(DX, DY - 4, "Direct", 7, INK2, "bold")
box(DX, DY, 166, 30, "Random forest", ["order probabilities p̂(c | z)"], INK2)
text(DX, HY - 4, "Hybrid", 7, OUTC["correct"], "bold")
box(DX, HY, 166, 62, "Eight binary forests", ["organic, spodic, andic, slickensides,", "argillic-type, mollic, Inceptisol-",
                                               "type, low base saturation; in a", "chain or independent"], OUTC["correct"])
box(DX + 182, HY, 142, 62, "First-match rule ρ(d, α)", ["organic → Histosols", "spodic → Spodosols", "…", "otherwise → Entisols"], OUTC["correct"])
line(DX + 167, HY + 31, DX + 180, HY + 31, INK3, .8, arrow=True)
for yy in (DY + 15, HY + 31):
    path(f"M 132 {Y1 + 44} C 140 {Y1 + 44}, 136 {yy}, {DX - 2} {yy}", INK3, .8, arrow=True)
text(DX + 182, HY + 73, "probabilities from 25 draws (Eq. 22)", 6.1, INK2)
text(DX + 182, HY + 82, "or summed over 256 states (Eq. 27)", 6.1, INK2)

# validation schemes: three small fold diagrams, one fold held out in blue
VX = 494
step_title(VX, Y1, "Scored on held-out pedons")
grid_cols = [["#e9e6de", "#dcd8ce", "#cfcabd"], ["#e9e6de", "#dcd8ce", "#cfcabd"]]
import random
rnd = random.Random(7)
schemes = [("random", "by location"), ("whole MLRAs", "by MLRA"), ("ten regions", "by k-means")]
for j, (name, unit) in enumerate(schemes):
    sx, sy, cw, ch = VX + j * 62, Y1 + 10, 52, 38
    rect(sx, sy, cw, ch, "#f4f2ed")
    if j == 0:
        for _ in range(70):
            x, y = sx + 2 + rnd.random() * (cw - 4), sy + 2 + rnd.random() * (ch - 4)
            circle(x, y, 1.1, OUTC["correct"] if rnd.random() < .1 else "#b7b2a5")
    elif j == 1:
        n = 0
        for gx in range(6):
            for gy in range(4):
                w_, h_ = cw / 6, ch / 4
                held = (gx, gy) in ((1, 1), (4, 2), (2, 3))
                rect(sx + gx * w_ + .4, sy + gy * h_ + .4, w_ - .8, h_ - .8, OUTC["correct"] if held else ["#d8d3c7", "#c9c3b5", "#e2ded4"][(gx + 2 * gy) % 3])
    else:
        rect(sx, sy, cw * .38, ch * .55, "#c9c3b5"); rect(sx + cw * .38, sy, cw * .62, ch * .45, "#d8d3c7")
        rect(sx, sy + ch * .55, cw * .55, ch * .45, OUTC["correct"]); rect(sx + cw * .55, sy + ch * .45, cw * .45, ch * .55, "#e2ded4")
    text(sx + cw / 2, sy + ch + 10, name, 6.4, INK, "bold", "middle")
    text(sx + cw / 2, sy + ch + 18.5, unit, 5.9, INK2, anchor="middle")
lines(VX, Y1 + 84, ["Hybrid minus direct: Δ accuracy and", "Δ log loss, paired, with a cluster",
                    "bootstrap; the win rule (Eq. 26) was", "fixed before the run."], 6.3, INK2, 1.25)
for yy in (DY + 16, HY + 29):
    pass
path(f"M {DX + 168} {DY + 15} L {VX - 30} {DY + 15} L {VX - 30} {Y1 + 30} L {VX - 8} {Y1 + 30}", INK3, .8, arrow=True)
path(f"M {DX + 326} {HY + 31} L {VX - 30} {HY + 31} L {VX - 30} {Y1 + 30} L {VX - 8} {Y1 + 30}", INK3, .8, arrow=True)

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="170mm" height="{H * .25:.1f}mm" viewBox="0 0 {W} {H}" font-family="{FONT}">
<defs><marker id="arr" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="5" markerHeight="5" orient="auto-start-reverse">
<path d="M 0 0.6 L 7.4 4 L 0 7.4 z" fill="{INK3}"/></marker></defs>
<rect width="{W}" height="{H}" fill="white"/>
{chr(10).join(el)}
</svg>
'''
f = OUT / "study_design.svg"
f.write_text(svg, encoding="utf-8")
subprocess.run(["rsvg-convert", "-f", "pdf", "-o", str(OUT / "study_design.pdf"), str(f)], check=True)
subprocess.run(["rsvg-convert", "-f", "png", "-d", "600", "-p", "600", "-b", "white", "-o", str(OUT / "study_design.png"), str(f)], check=True)
print("wrote", f)
