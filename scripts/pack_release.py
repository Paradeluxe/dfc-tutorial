#!/usr/bin/env python3
"""Build a clean shareable zip of the dfc-tutorial pack.

Excludes local junk, IDE metadata, venvs, and anything that must stay private.

Usage (from anywhere):
  python scripts/pack_release.py
  python scripts/pack_release.py --out D:/share/dfc-tutorial.zip
  python scripts/pack_release.py --include-output    # keep precomputed derived/
  python scripts/pack_release.py --dry-run
"""
from __future__ import annotations

import argparse
import fnmatch
import zipfile
from datetime import date
from pathlib import Path

# Pack root = parent of scripts/
PACK_ROOT = Path(__file__).resolve().parent.parent

# Directory/file names skipped anywhere in the tree
EXCLUDE_NAMES = {
    ".git",
    ".idea",
    ".vscode",
    ".venv",
    "venv",
    "__pycache__",
    ".ipynb_checkpoints",
    ".mypy_cache",
    ".pytest_cache",
    ".Rproj.user",
    "uv.lock",  # local lock; requirements.txt is the portable pin
}

# Glob patterns (matched against path relative to pack root, posix style)
EXCLUDE_GLOBS = [
    "**/*.pyc",
    "**/*.pyo",
    "**/.DS_Store",
    "**/Thumbs.db",
    "**/*_private*",
    "**/id_map*",
    "**/mat_affine*",
    "**/privacy_*_meta.json",
    # never ship lab/private tooling even if copied by mistake
    "_private_dfc_desense/**",
]

# Top-level dirs always excluded from release
EXCLUDE_TOP = {
    "venv",
    ".venv",
    ".idea",
    ".git",
}


def should_skip(rel: Path, include_output: bool) -> bool:
    parts = rel.parts
    if not parts:
        return True
    if parts[0] in EXCLUDE_TOP:
        return True
    if any(p in EXCLUDE_NAMES for p in parts):
        return True
    rel_posix = rel.as_posix()
    for g in EXCLUDE_GLOBS:
        if fnmatch.fnmatch(rel_posix, g):
            return True
    if not include_output:
        # drop heavy/recomputable derived products by default
        if rel_posix.startswith("output/"):
            return True
    return False


def iter_files(include_output: bool):
    for p in sorted(PACK_ROOT.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(PACK_ROOT)
        if should_skip(rel, include_output=include_output):
            continue
        yield p, rel


def main() -> None:
    ap = argparse.ArgumentParser(description="Zip a clean dfc-tutorial release")
    ap.add_argument(
        "--out",
        type=Path,
        default=None,
        help="Output zip path (default: ../dfc-tutorial-release-YYYY-MM-DD.zip)",
    )
    ap.add_argument(
        "--include-output",
        action="store_true",
        help="Include output/derived (large; students can skip 01–02)",
    )
    ap.add_argument("--dry-run", action="store_true", help="List files only")
    args = ap.parse_args()

    assert (PACK_ROOT / "rs_fmri").is_dir(), PACK_ROOT
    assert (PACK_ROOT / "START_HERE.md").is_file(), "START_HERE.md missing"

    out = args.out
    if out is None:
        out = PACK_ROOT.parent / f"dfc-tutorial-release-{date.today().isoformat()}.zip"
    out = out.resolve()

    files = list(iter_files(include_output=args.include_output))
    n_mat = sum(1 for _, r in files if r.as_posix().startswith("rs_fmri/") and r.suffix == ".mat")
    print(f"pack root: {PACK_ROOT}")
    print(f"files: {len(files)}  mats: {n_mat}  include_output={args.include_output}")
    if args.dry_run:
        for _, r in files[:80]:
            print(" ", r.as_posix())
        if len(files) > 80:
            print(f"  ... {len(files) - 80} more")
        return

    out.parent.mkdir(parents=True, exist_ok=True)
    # zip arcnames under dfc-tutorial/
    prefix = "dfc-tutorial"
    with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for abs_p, rel in files:
            zf.write(abs_p, arcname=f"{prefix}/{rel.as_posix()}")
    mb = out.stat().st_size / (1024 * 1024)
    print(f"wrote {out}  ({mb:.1f} MB)")


if __name__ == "__main__":
    main()
