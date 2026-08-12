# dFC Tutorial

Hands-on project for **dynamic functional connectivity (dFC)** analysis.

Pipeline: brain time series → connectivity states → fractional occupancy (FO) → age × behavior.

Works on Windows, macOS, and Linux.

[![Download ZIP](https://img.shields.io/badge/Download-ZIP-0A66C2?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Paradeluxe/dfc-tutorial/archive/refs/heads/main.zip)
[![Slides](https://img.shields.io/badge/Slides-PPTX-C43E1C?style=for-the-badge&logo=microsoftpowerpoint&logoColor=white)](https://github.com/Paradeluxe/dfc-tutorial/raw/main/slides/dFC_workshop_method_images.pptx)

- [Download ZIP](https://github.com/Paradeluxe/dfc-tutorial/archive/refs/heads/main.zip) — full project pack  
- [Slides (PPTX)](https://github.com/Paradeluxe/dfc-tutorial/raw/main/slides/dFC_workshop_method_images.pptx) — workshop method deck (image version)

---

## What you will do

1. Build windowed connectivity over time  
2. Cluster windows into states (k-means)  
3. Measure how often each person is in each state (FO)  
4. Test whether FO relates to behavior differently in younger vs older adults (LMM)

### Result this pack is built to recover

> Older adults show a behavioral cost (worse accuracy / slower RT) when they spend more time in the young-adult–dominant brain state (State 4).

Numbers will not match a published paper table bit-for-bit. The **story** above is the teaching target.

---

## Requirements

| Thing | Notes |
|--------|--------|
| OS | Windows / macOS / Linux |
| PyCharm | Recent PyCharm (Community or Professional) |
| Python | 3.10+ installed on the machine (PyCharm will use it as the base interpreter) |
| R | Recent R, with `Rscript` on PATH (needed for notebook 03) |
| Disk | ~3 GB free |
| RAM | 8 GB minimum (16 GB more comfortable) |
| Time | Full run ~10–25 minutes |

Official PyCharm docs (interpreter setup):  
https://www.jetbrains.com/help/pycharm/creating-virtual-environment.html

---

## Setup

### 1. Download the project

Use the **Download ZIP** button at the top of this page, or:

1. Open https://github.com/Paradeluxe/dfc-tutorial  
2. Click the green **Code** button  
3. Click **Download ZIP**  
4. Unzip the file (folder name may be `dfc-tutorial-main`)  
5. Optional: rename the folder to `dfc-tutorial`  

You do not need Git.

Workshop slides (optional): use the **Slides** button at the top, or open `slides/dFC_workshop_method_images.pptx` after unzip.

### 2. Open the folder in PyCharm

1. Start PyCharm  
2. **File → Open**  
3. Select the unzipped folder (the one that contains `requirements.txt` and `01_data.ipynb`)  
4. Trust the project if asked  

### 3. Create the Python environment and install packages

This project includes `requirements.txt`. Prefer the automatic path from current PyCharm help:

#### Recommended (uses `requirements.txt`)

When you open the folder, if no interpreter is set, PyCharm may show a banner/suggestion:

1. Click **Create a virtual environment using requirements.txt**  
2. Keep the suggested options, or set:  
   - **Base interpreter**: Python 3.10+  
   - **Location**: default project `.venv` is fine  
3. Click **OK**  

PyCharm creates the environment and installs the packages listed in `requirements.txt`.

#### Manual (if the banner does not appear)

Per [Configure a virtualenv environment](https://www.jetbrains.com/help/pycharm/creating-virtual-environment.html):

1. Open settings:  
   - Windows / Linux: **Ctrl+Alt+S** → **Python | Interpreter**  
   - macOS: **PyCharm | Settings** → **Python | Interpreter**  
   - Or click the **Python Interpreter** selector on the status bar → **Interpreter Settings**  
2. Click **Add Interpreter** → **Add Local Interpreter…**  
3. Select **Virtualenv**  
4. Choose a **base interpreter** (Python 3.10+)  
5. Set **Location** (empty folder; default `.venv` under the project is fine)  
6. Leave **Inherit packages from base interpreter** unchecked unless you know you need it  
7. Click **OK**  
8. Install packages from `requirements.txt`:  
   - Open the **Python Packages** tool window, or  
   - In the PyCharm **Terminal**, with this project interpreter active:

```bash
pip install -r requirements.txt
```

### 4. Install R packages (once per machine)

Notebook 03 calls `Rscript`. In a system terminal (or PyCharm Terminal if `Rscript` is on PATH):

```bash
Rscript scripts/install_r_deps.R
```

Or in R:

```r
install.packages(c("nlme", "MuMIn"), repos = "https://cloud.r-project.org")
```

`nlme` is required; `MuMIn` is optional.

Check:

```bash
Rscript -e "library(nlme); cat('ok\n')"
```

---

## Run the analysis

In PyCharm, open and run the notebooks **in order**:

| Order | File | Role | Time (approx.) |
|------:|------|------|----------------|
| 1 | `01_data.ipynb` | Load data, screen subjects/ROIs | 1–3 min |
| 2 | `02_dfc_cluster.ipynb` | Windowed FC + state clustering | 5–15 min |
| 3 | `03_stats_fig.ipynb` | Stats + figures | 2–5 min |

For each notebook:

1. Open the `.ipynb` file  
2. If asked for a kernel / interpreter, select the project virtualenv you just created  
3. Run all cells top to bottom (**Run All**, or Shift+Enter cell by cell)  

Notes:

- Do not skip notebooks  
- Notebook 02 may look idle while computing — wait  
- Figures go to `output/derived/figures/`  
- The opened project root must be the folder that contains `rs_fmri/` and `behav/`

---

## Expected checkpoints

After a clean run:

- 69 participants  
- 156 ROIs  
- K = 4 states  
- State 4 more common in younger than older adults  
- FO_S4 × age significant for ER and RT  
- Figures: Fig1 (behavior), Fig2 (centroids), Fig3 (FO × age)

Details: [START_HERE.md](START_HERE.md)

---

## Workshop slides

Image-based deck (method overview):

- [`slides/dFC_workshop_method_images.pptx`](slides/dFC_workshop_method_images.pptx)

---

## Layout

```text
dfc-tutorial/
  README.md
  START_HERE.md
  requirements.txt
  slides/                   # workshop PPT (image version)
  01_data.ipynb
  02_dfc_cluster.ipynb
  03_stats_fig.ipynb
  rs_fmri/                  # sub-001.mat …
  behav/
  scripts/
  output/derived/           # created when you run
```

---

## Troubleshooting

| Problem | Try |
|---------|-----|
| No interpreter / packages missing | Status bar **Python Interpreter** selector → set the project `.venv`, then install `requirements.txt` again |
| Banner never appeared | Use the manual virtualenv steps above |
| `Cannot find pack root` | **File → Open** the folder that directly contains `rs_fmri/` and `behav/` |
| Notebook kernel wrong | In the notebook toolbar, pick the project virtualenv |
| `Rscript not found` | Install R; add R `bin` to system PATH; restart PyCharm |
| Notebook 02 slow | Expected; wait 5–15 minutes |
| Invalid environment warning | Base Python path is wrong or unsupported — install Python 3.10+ and recreate the virtualenv |

---

## Data note

This pack uses **teaching / privacy-processed synthetic data** (`sub-001`, …).  
Do not treat IDs as identifiable research participants.  
See [COPY_MANIFEST.md](COPY_MANIFEST.md).

---

## More docs

| File | Content |
|------|---------|
| [START_HERE.md](START_HERE.md) | Full setup checklist |
| [NOTEBOOKS_README.md](NOTEBOOKS_README.md) | Method detail per notebook |
| [COPY_MANIFEST.md](COPY_MANIFEST.md) | Privacy / share notes |

PyCharm help:

- [Configure a virtualenv environment](https://www.jetbrains.com/help/pycharm/creating-virtual-environment.html)  
- [Configure a Python interpreter](https://www.jetbrains.com/help/pycharm/configuring-python-interpreter.html)

---

## License / use

For coursework and methods training.  
A link to this repository is appreciated if you use it in teaching.
