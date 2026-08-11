# dFC analysis notebooks (reviewer path)

**New here?** Read `START_HERE.md` first (setup, run order, expected checks).

Run **in order**. Raw inputs: `rs_fmri/sub-*.mat`, `behav/All_Data_Cleaned.xlsx`.

**Privacy v3 (unlinkable):** BOLD is **synthetic** (perturbed group state templates + age-group FO);
behavior is **synthetic** post-cluster (FO_S4×Age OA-cost planted). IDs `sub-*`.
Even with lab source mats, individual linkage fails (series/FC fingerprints broken).
Teaching conclusion unchanged: **OA cost when occupying the YA-dominant state (S4)**.
See `COPY_MANIFEST.md`. Not bit-identical to manuscript tables.

**Paths (portable):** notebooks resolve the pack root automatically (folder that contains
`rs_fmri/` + `behav/`). No drive letters. Works on Windows / macOS / Linux.
Open Jupyter from this folder, or set the notebook working directory here.

**Teaching layout:** each notebook is sectioned with English markdown before every code step; fat multi-step cells are split so one cell ≈ one idea. Run top→bottom; do not skip.

| # | Notebook | Writes under `output/derived/` |
|---|----------|--------------------------------|
| 1 | `01_data.ipynb` | `ts.npy`, `subjects.csv`, `rois.csv`, `behav_long.csv`, screening logs |
| 2 | `02_dfc_cluster.ipynb` | `fc_z.npy`, `labels.npy`, `centroids_*.npy`, `fo_metrics.csv`, `k_selection.*` |
| 3 | `03_stats_fig.ipynb` | `lmm_input.csv`, `figures/`, LMM notes |

## Screening (01)
- Subject: mat AND complete AX/AY/BX/BY ACC+RT.
- ROI: after subjects fixed, drop AAL3 ROI if zero-var in ≥1 analysis subject.
- Current data expectation: N=69, R=156.

## Cluster (02)
- w=22, s=1, L2, no PCA, n_init=10, seed=42
- k via KneeLocator S=0.1 on inertia (k=2..7); final k = elbow (not hard-coded)

## Stats (03)
- LMM via `Rscript scripts/nb_lmm_run.R` — same protocol as `_all_states_fix.R` + `_paper_final.R`
- **DVs: ER (=1−ACC) and RT** — ACC is never the model DV
- Random `(1+Condition|Participant)`, REML, marginal ANOVA
- **Bonferroni**: α = 0.05/K per DV
- YA FO~0 → no Age; else full FO×Age×Condition
- Simple slopes + 95% CI + R²m/R²c
- Fig3 marginal preds: `Rscript scripts/nb_lmm_pred_s4.R`
- Needs `Rscript` on PATH (any OS). Install once: `Rscript scripts/install_r_deps.R` (`nlme` required, `MuMIn` optional).
- Optional: set env `DFC_PAPER_MEDIA` to copy Fig1–3 PNGs elsewhere.
- Outputs: `lmm_*`, `er_predicted_s4.csv`, `rt_predicted_s4.csv`, `figures/`

## Figures (canonical: `03_stats_fig.ipynb`; naming = paper figure id)

| File | Layout | Paper media |
|------|--------|-------------|
| `figures/Fig1_behavior_ER_RT.png` | 1×2 ER\|RT bars | `media/Fig1_behavior_ER_RT.png` |
| `figures/Fig2_centroids.png` | **2×2** State1–4 heatmaps | `media/Fig2_centroids.png` |
| `figures/Fig3_FO_S4_LMM.png` | 1×2 FO_S4→ER\|RT LMM | `media/Fig3_FO_S4_LMM.png` |
| `figures/fo_vs_ER.png` etc. | diagnostics | — |

Also callable: `scripts/plot_centroids.py` (Fig2 2×2 only).  
Do **not** use opaque `image6/12/16.png` names.

## Environment
- Python: `pip install -r requirements.txt` (or `conda env create -f environment.yml`)
- R: `Rscript scripts/install_r_deps.R`
- No machine-specific kernel path. See `START_HERE.md`.
- Clean zip: `python scripts/pack_release.py`
