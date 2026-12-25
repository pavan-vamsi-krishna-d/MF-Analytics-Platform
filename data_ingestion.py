
import pandas as pd
from pathlib import Path

# Define project data directory
DATA_DIR = Path(__file__).resolve().parent / "data" / "raw"

# Load all 10 original CSV datasets
datasets = {}

for file_path in DATA_DIR.glob("*.csv"):

    # Skip the six separately fetched live NAV files
    if file_path.name.startswith("live_nav_"):
        continue

    dataset_name = file_path.stem
    datasets[dataset_name] = pd.read_csv(file_path)

    print(f"{dataset_name} loaded successfully!")
    print("Shape:", datasets[dataset_name].shape)
    print("-" * 50)

print("\nTotal original datasets loaded:", len(datasets))
