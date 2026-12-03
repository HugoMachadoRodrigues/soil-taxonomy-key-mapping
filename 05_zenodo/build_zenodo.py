"""Build the Zenodo archive of the article.

Run from anywhere:  python3 05_zenodo/build_zenodo.py
Writes 05_zenodo/<NAME>.zip and 05_zenodo/<NAME>.zip.sha256.
Symlinks are stored as the files they point to; .DS_Store files are skipped.
"""
import hashlib
import pathlib
import zipfile

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
NAME = "key_ceiling_soil_taxonomy_v1.4"

INCLUDE = [
    "03_code",
    "04_results",
    "02_data/README.md",
    "02_data/derived",
    "02_data/prism",
    "02_data/raw/official/MLRA_52_2022",
    "01_manuscript/tables",
    "01_manuscript/figures",
    "environment.txt",
]
# files written for the archive, stored at its root
OWN = ["README.md", "LICENSE", "LICENSE-data.md", "CITATION.cff"]
# values extracted from the unofficial 1 km stack (see README)
EXCLUDE = {
    "04_results/B_direct_vs_hybrid/v2_unofficial_covariates/points_v2.rds",
    "04_results/B_direct_vs_hybrid/v2_unofficial_covariates/test_data_v2.rds",
}
SKIP_NAMES = {".DS_Store"}
# intermediate run folders (their merged results are kept) and the blind check, which is
# the authors' hand keying in progress, not a result of the article
EXCLUDE_PREFIX = (
    "04_results/A_key_ceiling/ablation/chunks/",
    "04_results/A_key_ceiling/review_runs/chunks/",
    "04_results/A_key_ceiling/review_runs/S_c03/",
    "04_results/A_key_ceiling/review_runs/label_isolation/c0",
    "04_results/A_key_ceiling/blind_check/",
)


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def files():
    out = []
    for item in INCLUDE:
        p = ROOT / item
        if not p.exists():
            raise SystemExit(f"missing: {item}")
        paths = [p] if p.is_file() else sorted(q for q in p.rglob("*"))
        for q in paths:
            rel = q.relative_to(ROOT).as_posix()
            if q.name in SKIP_NAMES or rel in EXCLUDE or rel.startswith(EXCLUDE_PREFIX) or q.is_dir():
                continue
            src = q.resolve()  # follows symlinks
            if not src.is_file():
                raise SystemExit(f"broken link: {rel}")
            out.append((rel, src))
    for name in OWN:
        out.append((name, HERE / name))
    return out


def main():
    entries = files()
    manifest = "".join(f"{sha256(src)}  {rel}\n" for rel, src in entries)
    zpath = HERE / f"{NAME}.zip"
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for rel, src in entries:
            z.write(src, f"{NAME}/{rel}")
        z.writestr(f"{NAME}/MANIFEST.sha256", manifest)
    digest = sha256(zpath)
    (HERE / f"{NAME}.zip.sha256").write_text(f"{digest}  {zpath.name}\n")
    size = sum(src.stat().st_size for _, src in entries)
    print(f"{len(entries)} files, {size / 1e6:.0f} MB in, "
          f"{zpath.stat().st_size / 1e6:.0f} MB zip, sha256 {digest}")


if __name__ == "__main__":
    main()
