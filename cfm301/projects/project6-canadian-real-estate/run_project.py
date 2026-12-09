"""Run the Project 6 pipeline end to end:
1. src/analysis.py        (data/*.csv -> outputs/*.csv + outputs/fig_*.png)
2. report/make_report.py  (outputs/*.csv -> report/report.pdf, 4 pages)
3. presentation/make_deck.py (outputs/*.csv -> presentation/deck.pptx, 7 slides)

The submission run uses only the trimmed files in data/ and works
offline; it does not need the raw downloads or the internet.

Optional:  .venv/bin/python run_project.py --rebuild-data
runs src/build_data.py first (data/raw/ -> data/*.csv). That step needs
the raw downloads (CREA zip, StatCan zips, BoC Valet, Yahoo pulls) and
is provenance only; the trimmed data files in data/ are the submission
files and are committed.

Run from the project root:  .venv/bin/python run_project.py
"""
import os
import subprocess
import sys

os.makedirs("outputs", exist_ok=True)
os.makedirs("report", exist_ok=True)
os.makedirs("presentation", exist_ok=True)
STEPS = [
    ["src/analysis.py"],
    ["report/make_report.py"],
    ["presentation/make_deck.py"],
]
if "--rebuild-data" in sys.argv:
    STEPS.insert(0, ["src/build_data.py"])
for step in STEPS:
    print(f"\n===== {' '.join(step)} =====")
    r = subprocess.run([sys.executable] + step)
    if r.returncode != 0:
        print(f"FAILED: {' '.join(step)} (exit {r.returncode})")
        sys.exit(r.returncode)
print("\nALL STEPS DONE")
