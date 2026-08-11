# dFC tutorial (privacy v3)

Portable teaching pack: sliding-window dynamic FC → k-means states → fractional occupancy → behavior LMM.

**Start here:** [START_HERE.md](START_HERE.md)

## Story this pack recovers
Older adults show a **behavioral cost (higher ER / RT) when occupying the YA-dominant dFC state (State 4)**.

## Quick start
```bash
git clone https://github.com/Paradeluxe/dfc-tutorial.git
cd dfc-tutorial
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
Rscript scripts/install_r_deps.R
jupyter notebook
# Run 01_data → 02_dfc_cluster → 03_stats_fig
```

## Notes
- Data are **synthetic / unlinkable teaching data** (not raw lab participants). See [COPY_MANIFEST.md](COPY_MANIFEST.md).
- Paths are portable (Windows / macOS / Linux).
- Lab analysis source tree is **not** in this repository.

## License
Teaching materials — use for coursework and methods training. Do not treat `sub-*` series as identifiable research participants.
