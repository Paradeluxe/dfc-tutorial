# dFC tutorial — START HERE

Teaching pack for the sliding-window + k-means dFC analysis path
(resting-state ROI time series → dynamic FC → states → FO → behavior LMM).

**One-line conclusion this pack is built to recover:**  
Older adults show a **behavioral cost (higher ER / RT) when occupying the YA-dominant dFC state (State 4)**.

Data are **synthetic / privacy-processed for teaching** (see `COPY_MANIFEST.md`).
Numbers will not bit-match a manuscript table; the **scientific story** should.

---

## 1. What you need

| Layer | Requirement |
|-------|-------------|
| OS | Windows, macOS, or Linux |
| Python | 3.10+ (3.11–3.12 recommended) |
| R | Any recent R with `Rscript` on `PATH` |
| Disk | ~3 GB free (mats ≈ 2.3 GB) |
| RAM | 8 GB minimum; 16 GB comfortable for notebook 02 |

### Python packages

Preferred: open this folder in **PyCharm** and create a virtualenv from `requirements.txt`
(see `README.md`).

CLI alternative:

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
python -m pip install -U pip
python -m pip install -r requirements.txt
```

Or with conda: `conda env create -f environment.yml && conda activate dfc-tutorial`

Notebook UI is handled by PyCharm (no jupyter packages in `requirements.txt`).

### R packages (required for notebook 03)

In R, or from a shell:

```r
install.packages(c("nlme", "MuMIn"), repos = "https://cloud.r-project.org")
```

- **nlme** — required (LMM)
- **MuMIn** — optional (R²m / R²c); analysis runs without it

Check: `Rscript -e "library(nlme); cat('ok\n')"`

---

## 2. Layout

```
dfc-tutorial/
  START_HERE.md          ← you are here
  NOTEBOOKS_README.md    ← method detail
  COPY_MANIFEST.md       ← privacy / what is shared
  requirements.txt
  environment.yml
  01_data.ipynb
  02_dfc_cluster.ipynb
  03_stats_fig.ipynb
  rs_fmri/sub-*.mat
  behav/All_Data_Cleaned.xlsx
  AAL3/  data/  scripts/
  output/derived/        ← created or refreshed when you run
```

Paths are **portable**: notebooks find the pack root (folder with `rs_fmri/` + `behav/`).  
Open Jupyter **from this folder** (or set the kernel cwd here).

---

## 3. Run order

| Step | Notebook | Wall time (rough) | Writes |
|------|----------|-------------------|--------|
| 1 | `01_data.ipynb` | 1–3 min | `output/derived/ts.npy`, `subjects.csv`, `rois.csv`, `behav_long.csv`, … |
| 2 | `02_dfc_cluster.ipynb` | **5–15 min** | `fc_z.npy`, `labels.npy`, `centroids_*`, `fo_metrics.csv`, k-selection |
| 3 | `03_stats_fig.ipynb` | 2–5 min | LMM tables, `figures/Fig1–3_*` |

Run **top → bottom**, do not skip.  
Notebook 02 spends most time on sliding-window FC — if it looks idle, wait.

Optional: if `output/derived/` is already complete, you can open 03 only to inspect figures; for a full audit, re-run 01→02→03.

---

## 4. Expected checkpoints

After a clean run you should see approximately:

| Check | Expected |
|-------|----------|
| Analysis N | **69** (70 mats; one incomplete BXRT dropped) |
| ROI kept | **156** (AAL3; zero-var parcels dropped) |
| T | **240** |
| Age | YA **42** / OA **27** |
| K (elbow) | **4** |
| FO State 4 | YA mean **>** OA mean (YA-dominant) |
| LMM | `FO_S4:Age_Grp` Bonferroni-significant for **ER** and **RT** |
| Slopes | OA slope **>** YA slope on FO_S4 (OA cost) |
| Figures | `output/derived/figures/Fig1_behavior_ER_RT.png`, `Fig2_centroids.png`, `Fig3_FO_S4_LMM.png` |

---

## 5. Optional env vars

| Variable | Effect |
|----------|--------|
| `DFC_PAPER_MEDIA` | If set to a folder path, notebook 03 may copy Fig1–3 PNGs there. Unset = skip. |

---

## 6. Packaging a clean share zip

From the pack root (or any cwd):

```bash
python scripts/pack_release.py
# → writes dfc-tutorial-release.zip next to this folder by default
```

Excludes local junk (`venv/`, `.idea/`, caches, private keys). See script `--help`.

---

## 7. Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Cannot find pack root` | `cd` into `dfc-tutorial` before launching Jupyter; ensure `rs_fmri/` and `behav/` exist |
| `Rscript not found` | Install R; add its `bin` to PATH; reopen terminal |
| `Need kneed` | `pip install kneed` |
| 02 very slow | Normal for full window FC; close other heavy apps |
| LMM singularity / Fig3 fail | Re-run 01→02→03 on the packaged data; do not mix partial outputs from another machine |
| macOS / Linux path errors | You should not need drive letters; update to this pack version if notebooks still hardcode `E:/...` |

---

## 8. Citation / use

For coursework and methods teaching.  
Do not treat individual `sub-*` series as identifiable research participants.
