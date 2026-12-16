#!/usr/bin/env python3
"""Assemble the manuscript from its parts and render it.

Run from anywhere:  python3 01_manuscript/build_manuscript.py

Inputs (all in 01_manuscript/):
  sections/0_abstract.md ... 5_conclusions.md   text, citations as [key; key]
  tables/table1, table2, table5_*.csv            main tables (table 5 is printed as table 3)
  figures/captions.md, figures/*.png|pdf         figures and captions
  references/references.bib                      bibliography
  references/data_records.json                   the two Zenodo records, as CSL-JSON ("[dataset]" form)

Outputs (in 01_manuscript/), for the Soil Science Society of America Journal (SSSAJ,
double-anonymous review):
  manuscript.md    single Markdown file with pandoc citations [@key]
  manuscript.docx  anonymous manuscript: title, Core Ideas, abstract, plain language summary,
                   abbreviations, text with tables and figures at first mention, data availability,
                   generative AI declaration, references. US Letter, 1 inch margins, 12 pt,
                   double spaced, continuous line numbers and page numbers; the paragraph styles
                   come from template/Copernicus_Word_template.docx, reset at build time. APA 7
                   author-year citations and references (template/apa.csl, pandoc citeproc)
  manuscript.pdf   PDF of the Word file (LibreOffice)
  title_page.docx  title page uploaded separately: author, affiliation, e-mail, acknowledgments,
                   funding, conflict of interest, author contributions, full data availability
  title_page.pdf   PDF of the title page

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
    return " ".join(merged)   # the abstract is one paragraph


def read_abstract():
    t = (SEC / "0_abstract.md").read_text(encoding="utf-8")
    sec = lambda h: re.search(rf"## {h}\s*\n(.*?)(?:\n## |\Z)", t, re.S).group(1).strip()
    title = re.search(r"\*\*Title:\*\*\s*(.+)", t).group(1).strip()
    core = [l[2:].strip() for l in sec("Core Ideas").splitlines() if l.startswith("- ")]
    assert 3 <= len(core) <= 5 and all(len(c) <= 115 for c in core), "Core Ideas: 3 to 5, at most 115 characters"
    abstract, pls, abbrev = sec("Abstract"), sec("Plain Language Summary"), sec("Abbreviations")
    assert len(abstract.split()) <= 250 and "[" not in abstract, "abstract: at most 250 words, no citations"
    assert len(pls) <= 1000, "plain language summary: at most 1000 characters"
    return dict(title=title, core=core, abstract=abstract, pls=pls, abbrev=abbrev)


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
    cap = ("The key on measured data: scenarios A to H, 26,726 pedons of the Kellogg Soil Survey Laboratory (KSSL). "
           "Order, suborder and great group: share of pedons (%) keyed to their recorded class. Balanced accuracy: mean "
           "of the per-order recalls (%). κ: Cohen's kappa at order level. Below each value, in brackets: 95% percentile "
           "intervals from a bootstrap of whole major land resource areas (2,000 resamples of 260 areas). NASIS: National "
           "Soil Information System. PRISM: the 1991–2020 PRISM climate normals, with potential evapotranspiration by "
           "Thornthwaite or by Hargreaves–Samani. D to F read the regimes from the recorded classification and are "
           "optimistic (oracle). The majority class (Mollisols) is 27.6% (22.0 to 33.6). Paired differences "
           "between scenarios are given in sections 3.1 and 3.5.")
    return pipe_table(["Scenario", "Attributes the key may read", "Order (%)", "Balanced accuracy (%)",
                       "κ", "Suborder (%)", "Great group (%)"],
                      body, [11, 23, 13, 11, 17, 12, 13], cap, 1, "LLRRRRR")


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
    cap = ("The attribute ladder: order accuracy as the groups of attributes that the Soil Landscapes of the United "
           "States (SOLUS) maps do not hold are given back one at a time (26,726 pedons). S reads the properties SOLUS "
           "maps, as measured in each pedon, and the climate-derived regimes of H; every later scenario adds to the one "
           "before. COLE: coefficient of linear extensibility; CEC: cation exchange capacity; NASIS: National Soil "
           "Information System; OC: organic carbon; BS: base saturation; NH4OAc: ammonium acetate at pH 7. Gain: paired difference from the "
           "previous scenario in percentage points, computed from unrounded accuracies, so it can differ by 0.1 "
           "from the difference of the rounded ones. All values are measured or recorded in the pedon, so the "
           "accuracies show what the key does with these attributes known without map error, not map accuracy. Z7 uses base saturation by sum of cations only where "
           "the NH4OAc value is missing and the sum gives 50% or more. The estimates of Z8 to Z12 apply only where "
           "the attribute is not recorded: dry Munsell value, moist value + 2 below a moist value of 4 and + 1 from "
           "4 up; dry chroma, the moist chroma (1 where it is 0); dry hue, the moist hue; the NASIS field texture "
           "class where clay and sand are not measured; the NASIS field clay estimate where laboratory clay is "
           "missing. Balanced accuracy, κ and intervals as in Table 1.")
    return pipe_table(["Scenario", "Attributes added", "Order (%)", "Gain (points)",
                       "Balanced accuracy (%)", "κ"],
                      body, [11, 35, 13, 13, 11, 17], cap, 2, "LLRRRR")


T5_SCHEME = [("random", "Random folds"), ("whole MLRAs", "Whole MLRAs"), ("ten regions", "Ten regions"),
             ("MLRA polygons v5.2", "MLRA polygons v5.2")]
T5_MODEL = {"direct": "Direct", "hybrid, classifier chain": "Hybrid, chain", "hybrid, independent": "Hybrid, independent",
            "hybrid, classifier chain, exact": "Hybrid, chain, exact", "hybrid, independent, exact": "Hybrid, independent, exact"}


def table3():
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
           "247 major land resource areas (MLRAs), official covariates; ten folds under each validation), in the order "
           "of Figure 11. Accuracy: share "
           "of pedons assigned their recorded order. \u03ba: Cohen's kappa. Mean recall: mean of the per-order recalls "
           "(balanced accuracy). Log loss: mean negative log probability of the recorded order, with probabilities "
           "floored at 0.001; lower is better. Difference: hybrid minus direct, paired, with its 95% interval from the "
           "bootstrap of whole MLRAs (of the ten regions for the regional validation) below it; a negative accuracy "
           "difference and a positive log-loss difference favor the direct model. Random folds are grouped by location; "
           "whole MLRAs and ten regions: each fold leaves out whole MLRAs or one region. Chain: classifier chain. Hybrid "
           "rows without \u201cexact\u201d take their probabilities from 25 draws, as fixed in the design (the planned "
           "analysis); rows marked exact sum over the diagnostic states instead (added after the results, section 3.7). "
           "MLRA polygons v5.2: folds and bootstrap units from the current MLRA polygons that contain the pedons, "
           "instead of the recorded codes; exact probabilities only.")
    return pipe_table(["Model", "Accuracy (%)", "\u03ba", "Mean recall (%)", "Log loss",
                       "Accuracy difference (points)", "Log-loss difference"],
                      body, [20, 13, 9, 11, 9, 19, 19], cap, 3, "LRRRRRR")


# ------------------------------------------------------------- figures ----
FIGFILES = {1: "study_design", 2: "pedon_map", 3: "attribute_ladder", 4: "key_outcomes", 5: "confusion_H",
            6: "missing_attributes", 7: "recall_ladder", 8: "ablation", 9: "regimes", 10: "expert_agreement",
            11: "direct_vs_hybrid", 12: "diagnostic_skill"}


def figures():
    t = (FIG / "captions.md").read_text(encoding="utf-8")
    caps = dict((int(n), c.strip()) for n, c in re.findall(r"\*\*Figure (\d+)\.\*\*\s*(.+)", t))
    if sorted(caps) != sorted(FIGFILES):
        sys.exit(f"captions found for figures {sorted(caps)}")
    return {n: f"![**Figure {n}.** {caps[n]}](figures/{FIGFILES[n]}.png)\n" for n in FIGFILES}


# --------------------------------------------------------- back matter ----
BACK = """
# Data availability statement

The data that support the findings of this study are openly available. The KSSL characterization database was used in its GeoPackage release of 13 January 2023 [kssl_database] and the NASIS morphology in its snapshot of 14 September 2021 [nasis_morph]. The soil climate regimes were derived from the PRISM 1991–2020 normals [prism_normals]. The MLRA boundaries [usdanrcs2022mlra] and the covariate layers of section 2.8 are the published versions cited there. soilKey is on CRAN [soilkey]. The scripts, the source of soilKey 0.9.450 as used (with and without the glossic correction), the design document of the direct-against-hybrid test with its amendments, the derived tables and covariates, the PRISM normals, the per-pedon results and key traces of every scenario, and the tables and figures of this article are archived in a public Zenodo record, with the code under the MIT license and the data and results under CC BY 4.0. A companion Zenodo record holds unchanged copies of the two source databases under CC0, because their online versions change. The identifiers of both records and the address of the code repository are withheld from this anonymized version for double-anonymous review and are given on the title page.

# Generative AI declaration

During the preparation of this work the author used Claude Opus 5.5 (Anthropic) to support writing and checking the analysis code, running the analyses under the author's direction, drawing the figures, searching and screening the literature, and drafting and editing the text. After using this tool, the author reviewed, validated and edited the content as needed and takes full responsibility for the content of the publication.

# References

::: {#refs}
:::
"""

AUTHOR = "Hugo Rodrigues"
AFFIL = "University of Florida, IFAS, Range Cattle Research and Education Center, Ona, FL 33865, USA"
EMAIL = "rodrigues.h@ufl.edu"
TITLE_PAGE = """
# Author

{author}, {affil}. Corresponding author: {email}.

# Acknowledgments

The author thanks the soil scientists of the USDA-NRCS National Cooperative Soil Survey, who described and sampled the pedons, and the staff of the Kellogg Soil Survey Laboratory, who analyzed them and keep the characterization database public. The PRISM Group at Oregon State University provided the climate normals.

# Funding

This research received no external funding.

# Conflict of interest statement

The author develops the R package soilKey used in this study and declares no other conflict of interest.

# Author contributions

{author}: Conceptualization; Data curation; Formal analysis; Investigation; Methodology; Software; Validation; Visualization; Writing – original draft; Writing – review and editing.

# Data availability statement (identifiers withheld from the anonymized manuscript)

The scripts, the source of soilKey 0.9.450 as used (with and without the glossic correction), the design document of the direct-against-hybrid test with its amendments, the derived tables and covariates, the PRISM normals, the per-pedon results and key traces of every scenario, and the tables and figures of the article are archived on Zenodo, version 1.6: https://doi.org/10.5281/zenodo.24801150. The same material is kept on GitHub: https://github.com/HugoMachadoRodrigues/soil-taxonomy-key-mapping. The code is under the MIT license and the data and results under CC BY 4.0. The unchanged copies of the KSSL characterization database (13 January 2023) and of the NASIS morphology snapshot (14 September 2021) are in a companion record under CC0: https://doi.org/10.5281/zenodo.24771355. soilKey is on CRAN: https://doi.org/10.32614/cran.package.soilkey.

# Generative AI declaration

During the preparation of this work the author used Claude Opus 5.5 (Anthropic) to support writing and checking the analysis code, running the analyses under the author's direction, drawing the figures, searching and screening the literature, and drafting and editing the text. After using this tool, the author reviewed, validated and edited the content as needed and takes full responsibility for the content of the publication.
"""


# ---------------------------------------------------------------- build ----
def insert_floats(body, floats):
    """Put each float at the end of the subsection where it is first cited."""
    lines = body.split("\n")
    heads = [i for i, l in enumerate(lines) if re.match(r"#{1,2} ", l)] + [len(lines)]
    inserts = {}
    for key, md in floats:
        kind, n = key
        word = "[Tt]ables?" if kind == "T" else "[Ff]igures?"
        pat = re.compile(rf"\b{word} (?:[0-9]+[a-z]?(?:, | and ))*{n}[a-z]?\b")
        hit = next((i for i, l in enumerate(lines) if pat.search(l) and not l.startswith(("Table:", "!["))), None)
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


def pandoc_docx(md, out, citeproc=True):
    reference = ROOT / "reference_sssaj.docx"
    make_reference(TEMPLATE, reference)
    tmp = out.with_name(out.stem + "_pandoc.docx")
    cmd = ["pandoc", "--from", "markdown+lists_without_preceding_blankline", "-M", "lang=en-US",
           "--resource-path", str(ROOT), "--reference-doc", str(reference), "-o", str(tmp)]
    if citeproc:
        cmd[1:1] = ["--citeproc", "--bibliography", str(BIB), "--bibliography", str(BIBDATA), "--csl", str(CSL)]
    subprocess.run(cmd, input=md, text=True, check=True, cwd=ROOT)
    to_template_styles(tmp, out)
    tmp.unlink(); reference.unlink()
    subprocess.run(["soffice", "--headless", "--convert-to", "pdf", "--outdir", str(ROOT), str(out)],
                   check=True, capture_output=True)


def main():
    a = read_abstract()
    parts = [strip_notes((SEC / f).read_text(encoding="utf-8")) for f in
             ["1_introduction.md", "2_methods.md", "3_results.md", "4_discussion.md", "5_conclusions.md"]]
    body = "\n".join(parts) + BACK
    figs = figures()
    assert set(figs) == set(range(1, 13))
    floats = [(("F", 1), figs[1]), (("T", 1), table1()), (("T", 2), table2()), (("F", 2), figs[2]),
              *((("F", n), figs[n]) for n in range(3, 11)), (("T", 3), table3()), (("F", 11), figs[11]), (("F", 12), figs[12])]
    body = insert_floats(body, floats)
    # anonymous: nothing in the manuscript may name the author (title page is separate)
    for word in (AUTHOR, "Rodrigues, H", EMAIL, "github.com/HugoMachado", "24801150", "24771355", "Florida"):
        if word in body:
            sys.exit(f"identifying text in the anonymous manuscript: {word}")
    yaml = "\n".join(["---", f"title: \"{a['title']}\"", "lang: en-US", "---", ""])
    (ROOT / "manuscript.md").write_text(yaml + cite(body), encoding="utf-8")

    # Word file: title, Core Ideas, abstract, plain language summary and abbreviations, then the text;
    # no byline, affiliation or acknowledgments (double-anonymous review)
    front = "\n".join([
        '::: {custom-style="MS title"}', a["title"], ":::", "",
        "# Core Ideas", "", *("\u2022 " + c + "\n" for c in a["core"]),
        "# Abstract", "", a["abstract"], "",
        "# Plain Language Summary", "", a["pls"], "",
        "# Abbreviations", "", a["abbrev"], "", ""])
    pandoc_docx(front + cite(body), ROOT / "manuscript.docx")
    scrub_metadata(ROOT / "manuscript.docx")
    subprocess.run(["soffice", "--headless", "--convert-to", "pdf", "--outdir", str(ROOT),
                    str(ROOT / "manuscript.docx")], check=True, capture_output=True)

    tp = "\n".join(['::: {custom-style="MS title"}', a["title"], ":::", "",
                    TITLE_PAGE.format(author=AUTHOR, affil=AFFIL, email=EMAIL)])
    pandoc_docx(tp, ROOT / "title_page.docx", citeproc=False)
    words = len(re.sub(r"!\[.*?\]\(.*?\)|^\|.*$|^Table:.*$", "", cite(body), flags=re.M).split())
    print(f"built manuscript.md/.docx/.pdf (anonymous) and title_page.docx/.pdf; "
          f"about {words} words including back matter; abstract {len(a['abstract'].split())} words")


def scrub_metadata(path):
    """Blank the author fields of docProps/core.xml (double-anonymous review)."""
    import zipfile
    zin = zipfile.ZipFile(path)
    items = {i.filename: zin.read(i.filename) for i in zin.infolist()}
    infos = zin.infolist(); zin.close()
    core = items["docProps/core.xml"].decode("utf-8")
    core = re.sub(r"<dc:creator>.*?</dc:creator>", "<dc:creator></dc:creator>", core, flags=re.S)
    core = re.sub(r"<cp:lastModifiedBy>.*?</cp:lastModifiedBy>", "<cp:lastModifiedBy></cp:lastModifiedBy>", core, flags=re.S)
    items["docProps/core.xml"] = core.encode("utf-8")
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as zout:
        for i in infos:
            zout.writestr(i, items[i.filename])


TEMPLATE = ROOT / "template" / "Copernicus_Word_template.docx"
CSL = ROOT / "template" / "apa.csl"   # APA 7th edition, as SSSAJ asks; citation-style-language/styles, CC BY-SA 3.0
# pandoc paragraph styles -> template styles ("" = Normal, the template's text style)
STYLE_MAP = {"BodyText": "", "FirstParagraph": "", "Compact": "", "Bibliography": "", "BlockText": "",
             "ImageCaption": "Caption", "TableCaption": "Caption", "CaptionedFigure": "", "Figure": ""}


def make_reference(src, dst):
    """Reference docx for SSSAJ: the template's styles with Normal at 12 pt, double spaced and left
    aligned, captions at 11 pt and not bold, US Letter with 1 inch margins, continuous line numbers
    and the template's page-number footer; US English."""
    import zipfile
    zin = zipfile.ZipFile(src)
    sty = zin.read("word/styles.xml").decode("utf-8")
    doc = zin.read("word/document.xml").decode("utf-8")

    def patch(sid, f):
        nonlocal sty
        m = re.search(rf'<w:style [^>]*w:styleId="{sid}".*?</w:style>', sty, re.S)
        sty = sty[:m.start()] + f(m.group(0)) + sty[m.end():]
    patch("Normal", lambda x: x.replace('<w:szCs w:val="24"/>', '<w:sz w:val="24"/><w:szCs w:val="24"/>')
          .replace('<w:spacing w:line="360" w:lineRule="auto"/><w:jc w:val="both"/>', '<w:spacing w:line="480" w:lineRule="auto"/><w:jc w:val="left"/>'))
    patch("Caption", lambda x: x.replace("<w:b/><w:bCs/>", "").replace('w:val="18"', 'w:val="22"')
          .replace('w:line="240"', 'w:before="120" w:line="480"'))
    for sid, sz in (("Heading1", 28), ("Heading2", 24), ("Heading3", 24)):
        patch(sid, lambda x, sz=sz: re.sub(r'<w:szCs w:val="\d+"/>', f'<w:sz w:val="{sz}"/><w:szCs w:val="{sz}"/>', x))
    sty = sty.replace('w:val="en-GB" w:eastAsia="en-GB"', 'w:val="en-US" w:eastAsia="en-US"')
    doc = re.sub(r'<w:pgSz [^>]*/>', '<w:pgSz w:w="12240" w:h="15840"/>', doc)
    doc = re.sub(r'<w:pgMar [^>]*/>', '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" '
                 'w:header="720" w:footer="720" w:gutter="0"/>', doc)
    doc = re.sub(r'<w:lnNumType [^>]*/>', '<w:lnNumType w:countBy="1" w:distance="360" w:restart="continuous"/>', doc)
    assert 'w:countBy="1"' in doc and 'w:h="15840"' in doc and 'w:line="480"' in sty
    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = {"word/styles.xml": sty, "word/document.xml": doc}.get(item.filename)
            zout.writestr(item, data.encode("utf-8") if data else zin.read(item.filename))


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
        sz = SZ
        t = re.sub(r"<w:pPr>(?!\s*<w:spacing)", "<w:pPr>" + SP, t)
        t = re.sub(r"<w:p>(?!\s*<w:pPr>)", "<w:p><w:pPr>" + SP + "</w:pPr>", t)
        t = re.sub(r"<w:r>(?!\s*<w:rPr>)", "<w:r><w:rPr>" + sz + "</w:rPr>", t)
        t = re.sub(r"<w:rPr>(.*?)</w:rPr>", lambda q: add_sz(q, sz), t, flags=re.S)
        # an interval goes on its own line, one point smaller, so every cell breaks the same way (no colour: IOP)
        def split_ci(q):
            rpr, est, iv = q.group(1), q.group(2), q.group(3)
            small = re.sub(r'<w:sz w:val="\d+"/><w:szCs w:val="\d+"/>', '<w:sz w:val="18"/><w:szCs w:val="18"/>', rpr)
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
