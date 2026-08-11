# dFC Tutorial

A **beginner-friendly** hands-on project for learning **dynamic functional connectivity (dFC)** analysis.

You will go from brain time-series data → brain “states” → a simple age × behavior result, using three Jupyter notebooks.

Works on **Windows, macOS, and Linux**.

---

## What is this?

Resting-state fMRI can be turned into a time series of connectivity patterns.  
Those patterns often fall into a few recurring **states**.  
This tutorial teaches one common pipeline:

1. Build windowed connectivity over time  
2. Cluster windows into states (k-means)  
3. Measure how often each person is in each state (**fractional occupancy**, FO)  
4. Test whether FO relates to behavior differently in younger vs older adults (LMM)

### The result you should recover

> **Older adults show a behavioral cost (worse accuracy / slower RT) when they spend more time in the young-adult–dominant brain state (State 4).**

Numbers will not match a published paper table bit-for-bit.  
The **story** above is what the pack is built to teach.

---

## What you need

| Thing | Notes |
|--------|--------|
| Computer | Windows / macOS / Linux |
| Python | 3.10 or newer |
| R | Any recent R, with `Rscript` available in the terminal |
| Disk space | About **3 GB** free |
| Memory | **8 GB** RAM minimum (**16 GB** is more comfortable) |
| Time | First full run: roughly **10–25 minutes** |

---

## Setup (first time only)

### 1. Get the project

```bash
git clone https://github.com/Paradeluxe/dfc-tutorial.git
cd dfc-tutorial
```

Or download the ZIP from GitHub and unzip it, then open a terminal **inside** the `dfc-tutorial` folder.

### 2. Install Python packages

```bash
python -m venv .venv
```

Activate the environment:

```bash
# Windows (PowerShell or cmd)
.venv\Scripts\activate

# macOS / Linux
source .venv/bin/activate
```

Then:

```bash
python -m pip install -U pip
python -m pip install -r requirements.txt
```

### 3. Install R packages

```bash
Rscript scripts/install_r_deps.R
```

If that fails, open R and run:

```r
install.packages(c("nlme", "MuMIn"), repos = "https://cloud.r-project.org")
```

(`nlme` is required. `MuMIn` is optional.)

### 4. Start Jupyter

```bash
jupyter notebook
```

Keep the terminal working directory inside `dfc-tutorial`.

---

## How to run the analysis

Open and run the notebooks **in this order**, top to bottom:

| Order | File | What it does | Time (approx.) |
|------:|------|----------------|----------------|
| 1 | `01_data.ipynb` | Load data, screen subjects/ROIs | 1–3 min |
| 2 | `02_dfc_cluster.ipynb` | Windowed FC + clustering into states | **5–15 min** |
| 3 | `03_stats_fig.ipynb` | Stats + figures | 2–5 min |

**Important**

- Do **not** skip notebooks.  
- Notebook 02 can look “stuck” while it computes — that is normal. Wait.  
- After a successful run, figures appear under:  
  `output/derived/figures/`

---

## What “success” looks like

After all three notebooks finish, you should roughly see:

- **69** participants in the analysis  
- **156** brain ROIs kept  
- **K = 4** states  
- State 4 is more common in younger than older adults  
- A significant FO_S4 × age effect on behavior (ER and RT)  
- Three main figures: Fig1 (behavior), Fig2 (state maps), Fig3 (FO × age slopes)

More detail: [START_HERE.md](START_HERE.md)

---

## Project map (simple)

```text
dfc-tutorial/
  README.md                 ← you are here
  START_HERE.md             ← fuller checklist
  01_data.ipynb
  02_dfc_cluster.ipynb
  03_stats_fig.ipynb
  rs_fmri/                  ← brain time series (sub-001.mat …)
  behav/                    ← behavior table
  scripts/                  ← R helpers
  output/derived/           ← created when you run
```

---

## Common problems

| Problem | What to try |
|---------|-------------|
| `Cannot find pack root` | Open Jupyter from inside the `dfc-tutorial` folder |
| `Rscript not found` | Install R and make sure `Rscript` works in a new terminal |
| `Need kneed` / missing Python package | Activate `.venv`, then `pip install -r requirements.txt` again |
| Notebook 02 is very slow | Normal. Close other heavy apps and wait |
| Paths with `E:/...` errors | Update/clone this repo version (paths are portable now) |

---

## About the data (please read)

- This pack uses **teaching / privacy-processed synthetic data**.  
- IDs look like `sub-001`, `sub-002`, …  
- **Do not** treat them as real identifiable research participants.  
- Details: [COPY_MANIFEST.md](COPY_MANIFEST.md)

---

## More documentation

| File | For |
|------|-----|
| [START_HERE.md](START_HERE.md) | Full setup + expected checks |
| [NOTEBOOKS_README.md](NOTEBOOKS_README.md) | Method details for each notebook |
| [COPY_MANIFEST.md](COPY_MANIFEST.md) | What is shared and privacy notes |

---

## License / use

For coursework and methods training.  
If you use this in teaching, a link to this repository is appreciated.
