#!/usr/bin/env python3
"""Assemble the manuscript from its parts and render it.

Run from anywhere:  python3 01_manuscript/build_manuscript.py

Inputs (all in 01_manuscript/):
  sections/0_abstract.md ... 5_conclusions.md   text, citations as [key; key]
  tables/table1..4_*.csv                         main tables
  figures/captions.md, figures/fig*.png|pdf      figures and captions
  references/references.bib                      bibliography
  references/data_records.json                   the two Zenodo records, as CSL-JSON (Copernicus "[dataset]" form)

Outputs (in 01_manuscript/):
  manuscript.md    single Markdown file with pandoc citations [@key]
  manuscript.docx  Word in the Copernicus Word template (template/), using only
                   its styles; citations and references in the Copernicus style
                   (template/copernicus-publications.csl, pandoc citeproc)
  manuscript.pdf   PDF of the Word file (LibreOffice), with the template's
                   page setup and line numbers

The section files stay the source; edit them, not manuscript.md.
Requires pandoc >= 3 and LibreOffice (soffice) for the PDF.
"""
import csv
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SEC = ROOT / "sections"
TAB = ROOT / "tables"
FIG = ROOT / "figures"
BIB = ROOT / "references" / "references.bib"
BIBDATA = ROOT / "references" / "data_records.json"   # CSL-JSON: the bib reader cannot set the CSL "archive" variable

BIBKEYS = set(re.findall(r"^@\w+\{([^,\s]+),", BIB.read_text(encoding="utf-8"), re.M))
BIBKEYS |= {r["id"] for r in json.loads(BIBDATA.read_text(encoding="utf-8"))}
MINUS = "−"


# ---------------------------------------------------------------- text ----
def cite(text):
    """[key1; key2] -> [@key1; @key2] when every part is a bibliography key."""
    def rep(m):
        parts = [p.strip() for p in m.group(1).split(";")]
        if all(p in BIBKEYS for p in parts):
            return "[" + "; ".join("@" + p for p in parts) + "]"
        return m.group(0)
    out = re.sub(r"\[([^\[\]@\n]+?)\](?!\()", rep, text)
    left = [k for k in re.findall(r"\[([a-z][a-z0-9_]*)\]", out) if k in BIBKEYS]
    if left:
        sys.exit(f"unconverted citations: {left}")
    return out


def strip_notes(text):
    """Drop the authoring note 'Citations are keys of ...' (keep the rest of the line)."""
    out = []
    for line in text.splitlines():
        if line.startswith("Citations are keys of"):
            line = re.sub(r"^Citations are keys of `[^`]*`\.\s*", "", line)
            if not line.strip():
                continue
        out.append(line)
    return re.sub(r"\n{3,}", "\n\n", "\n".join(out)).strip() + "\n"


def inline_lists(text):
    """Abstract as one paragraph: 'intro:' + bullet list becomes one sentence."""
    blocks, out = text.split("\n\n"), []
    for b in blocks:
        lines = b.splitlines()
        if len(lines) > 1 and all(l.startswith("- ") for l in lines[1:]):
            items = [l[2:].rstrip(";.") for l in lines[1:]]
            body = "; ".join(items[:-1]) + "; and " + items[-1] if len(items) > 1 else items[0]
            out.append(lines[0] + " " + body + ".")
        else:
            out.append(b)
    # a paragraph that only continues the previous one is joined to it
    merged = []
    for b in out:
        if merged and b[:1].isupper() and merged[-1].endswith("."):
            merged.append(b)
        elif merged:
            merged[-1] += " " + b
        else:
            merged.append(b)
    return " ".join(merged)   # Copernicus abstracts are one paragraph


def read_abstract():
    t = (SEC / "0_abstract.md").read_text(encoding="utf-8")
    title = re.search(r"\*\*Title:\*\*\s*(.+)", t).group(1).strip()
    abstract = re.search(r"## Abstract\s*\n(.*?)\n## ", t, re.S).group(1).strip()
    return title, inline_lists(abstract)


# -------------------------------------------------------------- tables ----
def num(x, d):
    x = x.strip()
    if x == "":
        return "–"
    s = f"{float(x):.{d}f}"
    return s.replace("-", MINUS)


def ci(s, d=None):
    """'30.3 to 41.8' -> '[30.3, 41.8]' (compact and unambiguous with negative bounds)."""
    lo, hi = [p.strip() for p in s.split(" to ")]
    if d is not None:
        lo, hi = num(lo, d), num(hi, d)
    # no-break space inside the interval: a cell wraps only between estimate and interval
    return f"[{lo.replace('-', MINUS)},\u00a0{hi.replace('-', MINUS)}]"


def rows(name):
    with open(TAB / name, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def pipe_table(header, body, widths, caption, label, align):
    """Pandoc pipe table; dash counts set relative column widths, align is 'L'/'R' per column."""
    def esc(c):
        return str(c).replace("|", "\\|")
    lines = ["| " + " | ".join(esc(h) for h in header) + " |",
             "|" + "|".join(("-" * w if a == "L" else "-" * (w - 1) + ":") for w, a in zip(widths, align)) + "|"]
    lines += ["| " + " | ".join(esc(c) for c in r) + " |" for r in body]
    return f"Table: **Table {label}.** {caption}\n\n" + "\n".join(lines) + "\n"


T1_LABEL = {
    "A": "KSSL laboratory data",
    "B": "A + NASIS morphology",
    "C": "B + diagnostic horizons inferred from designations",
    "D": "C + recorded temperature regime (oracle)",
    "E": "C + recorded moisture regime (oracle)",
    "F": "C + both recorded regimes (oracle)",
    "G": "C + both regimes from PRISM (Thornthwaite)",
    "H": "C + both regimes from PRISM (Hargreaves)",
}


def table1():
    body = []
    for r in rows("table1_key_ceiling.csv"):
        body.append([r["scenario"], T1_LABEL[r["scenario"]],
                     f"{num(r['order_acc'], 1)} {ci(r['order_ci'], 1)}",
                     num(r["order_balacc"], 1),
                     f"{num(r['order_kappa'], 3)} {ci(r['kappa_ci'], 3)}",
                     f"{num(r['suborder_acc'], 1)} {ci(r['suborder_ci'], 1)}",
                     f"{num(r['gg_acc'], 1)} {ci(r['gg_ci'], 1)}"])
    cap = ("The key on measured data: scenarios A to H, 26,726 KSSL pedons. Order, suborder and great group: "
           "share of pedons (%) keyed to their recorded class. Balanced accuracy: mean of the per-order recalls (%). "
           "κ: Cohen's kappa at order level. Below each value, in brackets: 95 % percentile intervals from a bootstrap of whole "
           "MLRAs (2,000 resamples of 260 MLRAs). D to F read the regimes from the recorded classification and are "
           "optimistic (oracle). The majority class (Mollisols) is 27.6 % (22.0 to 33.6). Paired differences "
           "between scenarios are given in Sects. 3.1 and 3.5.")
    return pipe_table(["Scenario", "Attributes the key may read", "Order (%)", "Balanced accuracy (%)",
                       "κ", "Suborder (%)", "Great group (%)"],
                      body, [11, 29, 11, 11, 13, 12, 13], cap, 1, "LLRRRRR")


T2_LABEL = {
    "Y": "X + exchangeable sodium + horizon designations",
    "Z": "Y + slickensides, COLE, oxalate Al, Fe and Si, bases, CEC and acidity at pH 8.2",
    "Z7": "Z6 + base saturation by sum of cations as a lower bound",
}


def t2_label(scen, s):
    if scen in T2_LABEL:
        return T2_LABEL[scen]
    s = s.replace("estimated OC", "KSSL estimated organic carbon")
    return s.replace("0.02-2 mm", "0.02–2 mm").replace("pH NaF", "pH in NaF")


def table2():
    body = []
    for r in rows("table2_attribute_ladder.csv"):
        gain = "–" if not r["gain_pts"] else f"{num(r['gain_pts'], 1)} {ci(r['gain_ci'], 1)}"
        body.append([r["scenario"], t2_label(r["scenario"], r["label"]),
                     f"{num(r['order_acc'], 1)} {ci(r['order_ci'], 1)}", gain,
                     num(r["order_balacc"], 1),
                     f"{num(r['order_kappa'], 3)} {ci(r['kappa_ci'], 3)}"])
    cap = ("The attribute ladder: order accuracy as the groups of attributes that SOLUS does not map are given back "
           "one at a time (26,726 pedons). S reads the properties SOLUS maps, as measured in each pedon, and the "
           "PRISM regimes of H; every later scenario adds to the one before. Gain: paired difference from the "
           "previous scenario in percentage points, computed from unrounded accuracies, so it can differ by 0.1 "
           "from the difference of the rounded ones. All values are measured or recorded in the pedon, so the "
           "accuracies show what the key does with these attributes known without map error, not map accuracy. Z7 uses base saturation by sum of cations only where "
           "the NH4OAc value is missing and the sum gives 50 % or more. The estimates of Z8 to Z12 apply only where "
           "the attribute is not recorded: dry Munsell value, moist value + 2 below a moist value of 4 and + 1 from "
           "4 up; dry chroma, the moist chroma (1 where it is 0); dry hue, the moist hue; the NASIS field texture "
           "class where clay and sand are not measured; the NASIS field clay estimate where laboratory clay is "
           "missing. Balanced accuracy, κ and intervals as in Table 1.")
    return pipe_table(["Scenario", "Attributes added", "Order (%)", "Gain (points)",
                       "Balanced accuracy (%)", "κ"],
                      body, [9, 41, 12, 12, 11, 13], cap, 2, "LLRRRR")


ORDERS = ["alfisols", "andisols", "aridisols", "entisols", "gelisols", "histosols", "inceptisols",
          "mollisols", "oxisols", "spodosols", "ultisols", "vertisols"]


def big(v):
    """Thousands separator only from five digits."""
    return f"{v:,}" if v >= 10000 else str(v)


def table3():
    m = {r["ref_order"]: r for r in rows("table3_confusion_matrix_H.csv")}
    cols = [o for o in ORDERS if o in next(iter(m.values()))]
    assigned = {o: sum(int(m[r][o]) for r in m) for o in cols}
    body = []
    for r in [o for o in ORDERS if o in m]:
        n = sum(int(m[r][o]) for o in cols)
        cells = [f"**{big(int(m[r][o]))}**" if o == r else big(int(m[r][o])) for o in cols]
        body.append([r.capitalize(), *cells, big(n), f"{100 * int(m[r][r]) / n:.1f}"])
    body.append(["Assigned", *(big(assigned[o]) for o in cols), big(sum(assigned.values())), ""])
    body.append(["Precision (%)", *(f"{100 * int(m[o][o]) / assigned[o]:.1f}" if o in m and assigned[o] else
                                     ("0.0" if assigned[o] else "\u2013") for o in cols), "", ""])
    cap = ("Confusion matrix of scenario H (all laboratory and NASIS data, regimes from PRISM; 26,726 pedons). "
           "Rows: recorded order; columns: order assigned by the key (Alf, Alfisols; And, Andisols; Ari, Aridisols; "
           "Ent, Entisols; Gel, Gelisols; His, Histosols; Inc, Inceptisols; Mol, Mollisols; Oxi, Oxisols; "
           "Spo, Spodosols; Ult, Ultisols; Ver, Vertisols). Bold: correct. Recall: share of the pedons of a "
           "recorded order keyed to it (intervals in Fig. 4). Precision: share of the pedons assigned to an order "
           "that belong to it. Oxisols are absent from the reference set.")
    head = ["Recorded", *(o[:3].capitalize() for o in cols), "n", "Recall (%)"]
    return pipe_table(head, body, [12] + [6] * len(cols) + [7, 7], cap, 3, "L" + "R" * (len(cols) + 2))


def table4():
    body = []
    for r in rows("table4_ablation.csv"):
        body.append([r["group"].replace("Z8-Z10", "Z8–Z10"),
                     num(r["order_acc_without"], 1),
                     f"{num(r['loss_pts'], 2)} [{num(r['loss_lo'], 2)},\u00a0{num(r['loss_hi'], 2)}]",
                     f"{int(r['pedons_changed']):,}",
                     r["ladder_gain"],
                     f"{num(r['loss_without_flagged'], 2)} [{num(r['lo_without_flagged'], 2)},\u00a0"
                     f"{num(r['hi_without_flagged'], 2)}]"])
    cap = ("Ablation from Z12 (59.9 %; 26,726 pedons): order accuracy with one group of attributes removed at a "
           "time. Loss: Z12 minus the scenario without the group, in percentage points, with its paired 95 % "
           "interval from the bootstrap of whole MLRAs. Pedons changed: pedons whose assigned order changed. "
           "Gain on the ladder: the gain when the group was added in Table 2, for comparison. Last column: the "
           "loss without the 1,203 pedons with impossible coordinates (Sect. 3.6). Removing the designations "
           "leaves the inference from designations on, with nothing to read; removing the dry colour estimates "
           "keeps the recorded dry colour.")
    return pipe_table(["Group removed from Z12", "Order without it (%)", "Loss (points)", "Pedons changed",
                       "Gain on the ladder (points)", "Loss without flagged pedons (points)"],
                      body, [30, 9, 17, 9, 14, 17], cap, 4, "LRRRRR")


T5_SCHEME = [("random", "Random folds"), ("whole MLRAs", "Whole MLRAs"), ("ten regions", "Ten regions"),
             ("MLRA polygons v5.2", "MLRA polygons v5.2")]
T5_MODEL = {"direct": "Direct", "hybrid, classifier chain": "Hybrid, chain", "hybrid, independent": "Hybrid, independent",
            "hybrid, classifier chain, exact": "Hybrid, chain, exact", "hybrid, independent, exact": "Hybrid, independent, exact"}


def table5():
    allrows = rows("table5_direct_vs_hybrid.csv")
    body = []
    for key, title in T5_SCHEME:
        body.append([f"**{title}**", "", "", "", "", "", ""])
        for r in [r for r in allrows if r["scheme"] == key]:
            d_acc = "\u2013" if not r["acc_diff"] else f"{num(r['acc_diff'], 2)} [{num(r['acc_lo'], 2)},\u00a0{num(r['acc_hi'], 2)}]"
            d_ll = "\u2013" if not r["ll_diff"] else f"{num(r['ll_diff'], 3)} [{num(r['ll_lo'], 3)},\u00a0{num(r['ll_hi'], 3)}]"
            body.append([T5_MODEL[r["model"]], num(r["order_acc"], 1), num(r["kappa"], 3), num(r["mean_recall"], 1),
                         num(r["log_loss"], 3), d_acc, d_ll])
    assert len(body) == len(allrows) + len(T5_SCHEME)
    cap = ("Direct against hybrid prediction of the soil order on held-out pedons (primary run v3: 12,660 pedons in "
           "247 MLRAs, official covariates; ten folds under each validation), in the order of Fig. 6. Accuracy: share "
           "of pedons assigned their recorded order. \u03ba: Cohen's kappa. Mean recall: mean of the per-order recalls "
           "(balanced accuracy). Log loss: mean negative log probability of the recorded order, with probabilities "
           "floored at 0.001; lower is better. Difference: hybrid minus direct, paired, with its 95 % interval from the "
           "bootstrap of whole MLRAs (of the ten regions for the regional validation) below it; a negative accuracy "
           "difference and a positive log-loss difference favour the direct model. Random folds are grouped by location; "
           "whole MLRAs and ten regions: each fold leaves out whole MLRAs or one region. Chain: classifier chain. Hybrid "
           "rows without \u201cexact\u201d take their probabilities from 25 draws, as fixed in the design (the planned "
           "analysis); rows marked exact sum over the diagnostic states instead (added after the results, Sect. 3.7). "
           "MLRA polygons v5.2: folds and bootstrap units from the current MLRA polygons that contain the pedons, "
           "instead of the recorded codes; exact probabilities only.")
    return pipe_table(["Model", "Accuracy (%)", "\u03ba", "Mean recall (%)", "Log loss",
                       "Accuracy difference (points)", "Log-loss difference"],
                      body, [26, 10, 8, 9, 8, 19, 19], cap, 5, "LRRRRRR")


# ------------------------------------------------------------- figures ----
FIGFILES = {1: "fig1_study_design", 2: "fig2_pedon_map", 3: "fig3_attribute_ladder",
            4: "fig4_key_outcomes", 5: "fig5_expert_agreement", 6: "fig6_direct_vs_hybrid"}


def figures():
    t = (FIG / "captions.md").read_text(encoding="utf-8")
    caps = dict((int(n), c.strip()) for n, c in re.findall(r"\*\*Figure (\d)\.\*\*\s*(.+)", t))
    if sorted(caps) != sorted(FIGFILES):
        sys.exit(f"captions found for figures {sorted(caps)}")
    return {n: f"![**Figure {n}.** {caps[n]}](figures/{FIGFILES[n]}.png)\n" for n in FIGFILES}


# --------------------------------------------------------- back matter ----
BACK = """
# Code and data availability

The data are public. The KSSL characterization database was used in its GeoPackage release of 13 January 2023 [kssl_database] and the NASIS morphology in its snapshot of 14 September 2021 [nasis_morph]. The soil climate regimes were derived from the PRISM 1991–2020 normals [prism_normals]. The MLRA boundaries [usdanrcs2022mlra] and the covariate layers of Sect. 2.8 are the published versions cited there. soilKey is on CRAN [soilkey]. The scripts, the source of soilKey 0.9.450 as used (with and without the glossic correction), the design document of the direct-against-hybrid test with its amendments, the derived tables and covariates, the PRISM normals, the per-pedon results and key traces of every scenario, and the tables and figures of this article are archived on Zenodo [@rodrigues2026archive, https://doi.org/10.5281/zenodo.24797277]; the same material is kept on GitHub (https://github.com/HugoMachadoRodrigues/soil-taxonomy-key-mapping). The code is under the MIT licence and the data and results under CC BY 4.0. The archive's README shows which script produces each table and figure, and how to key the pedons again from the two source databases. Because the online versions of these databases change, the copies used here are deposited unchanged in a companion record under CC0 [@soilsurveystaff2026frozen, https://doi.org/10.5281/zenodo.24771355].

# Author contributions

HR conceived and designed the study, curated the data, wrote the software (including soilKey), carried out the analyses, made the figures and wrote the manuscript.

# Competing interests

The author develops the R package soilKey used in this study and declares no other competing interests.

# Acknowledgements

The author thanks the soil scientists of the USDA-NRCS National Cooperative Soil Survey, who described and sampled the pedons, and the staff of the Kellogg Soil Survey Laboratory, who analysed them and keep the characterization database public. The PRISM Group at Oregon State University provided the climate normals.

# Financial support

This research received no external funding.

# References

::: {#refs}
:::
"""


# ---------------------------------------------------------------- build ----
def insert_floats(body, floats):
    """Put each float at the end of the subsection where it is first cited."""
    lines = body.split("\n")
    heads = [i for i, l in enumerate(lines) if re.match(r"#{1,2} ", l)] + [len(lines)]
    inserts = {}
    for key, md in floats:
        kind, n = key
        pat = re.compile(rf"\b{'Table' if kind == 'T' else 'Figs?[.]'} (?:[0-9]+[a-z]?, )*{n}[a-z]?\b")
        hit = next((i for i, l in enumerate(lines) if pat.search(l) and not l.startswith("Table:")), None)
        if hit is None:
            sys.exit(f"{key} is never cited")
        end = next(h for h in heads if h > hit)
        inserts.setdefault(end, []).append(md)
    out = []
    for i, l in enumerate(lines + [""]):
        if i in inserts:
            out.extend(["", *("\n".join([m.rstrip(), ""]) for m in inserts[i])])
        if i < len(lines):
            out.append(l)
    return "\n".join(out)


def main():
    title, abstract = read_abstract()
    parts = [strip_notes((SEC / f).read_text(encoding="utf-8")) for f in
             ["1_introduction.md", "2_methods.md", "3_results.md", "4_discussion.md", "5_conclusions.md"]]
    body = "\n".join(parts) + BACK
    figs = figures()
    assert set(figs) == {1, 2, 3, 4, 5, 6}
    floats = [(("F", 1), figs[1]), (("T", 1), table1()), (("T", 2), table2()), (("F", 2), figs[2]),
              (("F", 3), figs[3]), (("F", 4), figs[4]), (("T", 3), table3()), (("T", 4), table4()), (("T", 5), table5()),
              (("F", 5), figs[5]), (("F", 6), figs[6])]
    body = insert_floats(body, floats)
    yaml = "\n".join([
        "---",
        f"title: \"{title}\"",
        "author: \"Hugo Rodrigues\"",
        "abstract: |",
        *("  " + l for l in cite(abstract).splitlines()),
        "lang: en-GB",
        "---", ""])
    md = yaml + cite(body)
    (ROOT / "manuscript.md").write_text(md, encoding="utf-8")

    # Word in the Copernicus template: title block in its styles, "Abstract." run-in,
    # captions "Figure 1:" / "Table 1:" in its Caption style.
    front = "\n".join([
        '::: {custom-style="MS title"}', title, ":::", "",
        '::: {custom-style="Authors"}', "Hugo Rodrigues", ":::", "",
        '::: {custom-style="Affiliation"}', "University of Florida, IFAS, Range Cattle Research and Education Center, Ona, FL 33865, USA", ":::", "",
        '::: {custom-style="Correspondence"}', "Correspondence to: Hugo Rodrigues (rodrigues.h@ufl.edu)", ":::", "",
        "**Abstract.** " + cite(abstract), "", ""])
    word_md = front + re.sub(r"\*\*(Table|Figure) (\d)\.\*\* ", r"\1 \2: ", cite(body))
    tmp = ROOT / "manuscript_pandoc.docx"
    subprocess.run(["pandoc", "--from", "markdown+lists_without_preceding_blankline", "--citeproc",
                    "--bibliography", str(BIB), "--bibliography", str(BIBDATA), "--csl", str(CSL), "--resource-path", str(ROOT), "-M", "lang=en-GB", "--reference-doc", str(TEMPLATE), "-o", str(tmp)],
                   input=word_md, text=True, check=True, cwd=ROOT)
    to_template_styles(tmp, ROOT / "manuscript.docx")
    tmp.unlink()
    # PDF of the Word file (LibreOffice), for reading and circulation
    subprocess.run(["soffice", "--headless", "--convert-to", "pdf", "--outdir", str(ROOT),
                    str(ROOT / "manuscript.docx")], check=True, capture_output=True)
    words = len(re.sub(r"!\[.*?\]\(.*?\)|^\|.*$|^Table:.*$", "", cite(body), flags=re.M).split())
    print(f"built manuscript.md/.docx/.pdf; about {words} words including back matter")


TEMPLATE = ROOT / "template" / "Copernicus_Word_template.docx"
CSL = ROOT / "template" / "copernicus-publications.csl"   # citation-style-language/styles, CC BY-SA 3.0
# pandoc paragraph styles -> template styles ("" = Normal, the template's text style)
STYLE_MAP = {"BodyText": "", "FirstParagraph": "", "Compact": "", "Bibliography": "", "BlockText": "",
             "ImageCaption": "Caption", "TableCaption": "Caption", "CaptionedFigure": "", "Figure": ""}


def to_template_styles(src, dst):
    """Use only the template's paragraph styles; tables single-spaced in 10 pt."""
    import zipfile
    zin = zipfile.ZipFile(src)
    doc = zin.read("word/document.xml").decode("utf-8")

    def restyle(m):
        new = STYLE_MAP.get(m.group(1), m.group(1))
        return f'<w:pStyle w:val="{new}"/>' if new else ""
    # reference list left-aligned (Normal is justified, which stretches long DOIs)
    doc = re.sub(r'(<w:pPr>\s*<w:pStyle w:val="Bibliography"\s*/>(?:(?!</w:pPr>).)*?)</w:pPr>',
                 r'\1<w:jc w:val="left"/></w:pPr>', doc, flags=re.S)
    doc = re.sub(r'<w:pStyle w:val="([^"]+)"\s*/>', restyle, doc)
    doc = re.sub(r"<w:pPr>\s*</w:pPr>", "", doc)

    SP = '<w:spacing w:before="0" w:after="0" w:line="240" w:lineRule="auto"/>'
    SZ = '<w:sz w:val="20"/><w:szCs w:val="20"/>'
    LATE = re.compile(r"<w:(highlight|u|effect|bdr|shd|fitText|vertAlign|rtl|cs|em|lang|eastAsianLayout|"
                      r"specVanish|oMath)\b")

    def add_sz(rpr, SZ=SZ):   # sz goes before the run properties that follow it in the schema
        body = rpr.group(1)
        if "<w:sz " in body:
            return rpr.group(0)
        k = LATE.search(body)
        body = body[:k.start()] + SZ + body[k.start():] if k else body + SZ
        return f"<w:rPr>{body}</w:rPr>"

    def table(m):
        t = m.group(0)
        # the confusion matrix (14 columns) is set in 9 pt, the other tables in 10 pt
        sz = SZ.replace('"20"', '"18"') if "Precision (%)" in t else SZ
        t = re.sub(r"<w:pPr>(?!\s*<w:spacing)", "<w:pPr>" + SP, t)
        t = re.sub(r"<w:p>(?!\s*<w:pPr>)", "<w:p><w:pPr>" + SP + "</w:pPr>", t)
        t = re.sub(r"<w:r>(?!\s*<w:rPr>)", "<w:r><w:rPr>" + sz + "</w:rPr>", t)
        t = re.sub(r"<w:rPr>(.*?)</w:rPr>", lambda q: add_sz(q, sz), t, flags=re.S)
        # an interval goes on its own line, in grey and one point smaller, so every cell breaks the same way
        def split_ci(q):
            rpr, est, iv = q.group(1), q.group(2), q.group(3)
            small = re.sub(r'<w:sz w:val="\d+"/><w:szCs w:val="\d+"/>', '<w:color w:val="666666"/><w:sz w:val="16"/><w:szCs w:val="16"/>', rpr)
            return (f'<w:r><w:rPr>{rpr}</w:rPr><w:t xml:space="preserve">{est}</w:t></w:r>'
                    f'<w:r><w:rPr>{small}</w:rPr><w:br/><w:t xml:space="preserve">{iv}</w:t></w:r>')
        t = re.sub(r'<w:r><w:rPr>((?:(?!</w:rPr>).)*)</w:rPr><w:t xml:space="preserve">([^<\[]+?) (\[[^<]*\])</w:t></w:r>', split_ci, t, flags=re.S)
        # rules: above and below the table, and under the header row
        RULE = '<w:{0} w:val="single" w:sz="{1}" w:space="0" w:color="000000"/>'
        t = t.replace("<w:tblLayout ", "<w:tblBorders>" + RULE.format("top", 8) + RULE.format("bottom", 8) + "</w:tblBorders><w:tblLayout ", 1)
        head_end = t.index("</w:tr>")
        t = t[:head_end].replace("<w:tcPr />", "<w:tcPr><w:tcBorders>" + RULE.format("bottom", 4) + "</w:tcBorders></w:tcPr>") + t[head_end:]
        t = t.replace('w:before="0" w:after="0" w:line="240"', 'w:before="20" w:after="20" w:line="240"')
        # Normal is justified; table cells without an alignment are set left
        t = re.sub(r"<w:pPr>((?:(?!</w:pPr>).)*?)</w:pPr>",
                   lambda q: q.group(0) if "<w:jc " in q.group(1) else
                   f'<w:pPr>{q.group(1)}<w:jc w:val="left"/></w:pPr>', t, flags=re.S)
        return t
    doc = re.sub(r"<w:tbl>.*?</w:tbl>", table, doc, flags=re.S)
    used = set(re.findall(r'<w:pStyle w:val="([^"]+)"\s*/>', doc))
    allowed = {"MStitle", "Authors", "Affiliation", "Correspondence", "Heading1", "Heading2", "Heading3", "Caption"}
    if used - allowed:
        sys.exit(f"styles outside the template: {sorted(used - allowed)}")
    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = doc.encode("utf-8") if item.filename == "word/document.xml" else zin.read(item.filename)
            zout.writestr(item, data)


if __name__ == "__main__":
    main()
