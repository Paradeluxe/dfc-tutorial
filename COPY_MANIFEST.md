# dfc-tutorial pack (privacy v3 — unlinkable)

## Layout (share this folder only)
- `START_HERE.md` — setup + run order (start here)
- `requirements.txt`, `environment.yml`, `scripts/install_r_deps.R`, `scripts/pack_release.py`
- `rs_fmri/sub-001.mat` … `sub-070.mat` — **synthetic** ROI BOLD (not lab subjects)
- `behav/All_Data_Cleaned.xlsx` — **synthetic** ACC/RT; Age_Grp YA/OA for teaching
- Notebooks `01_data` → `02_dfc_cluster` → `03_stats_fig`
- `AAL3/`, `data/`, `scripts/`, `NOTEBOOKS_README.md`
- Optional precomputed `output/derived/` via `pack_release.py --include-output`

## Paths
Portable: notebooks auto-detect pack root (`rs_fmri/` + `behav/`).  
No drive letters. Windows / macOS / Linux.

## Privacy method (v3)
1. BOLD from **perturbed group-level state covariances** + per-subject FO by age. No per-person source copy/affine.
2. Behavior synthesized **after** clustering (FO_S4 × Age OA-cost planted).
3. mat `source` = `privacy_unlinkable_v3:sub-xxx`.
4. Any legacy gng↔sub map is **not** a person link under v3 (private tooling only; not in this pack).

## Teaching conclusions locked
- K = 4
- FO_S4 YA-dominant
- LMM FO_S4×Age_Grp Bonferroni on ER and RT
- OA slope > YA (OA cost in YA-dominant state)

## Do not ship with this pack
- Lab source tree, private desense keys/logs, or any `id_map` / affine scale tables
