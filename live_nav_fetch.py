
import requests
import pandas as pd
from pathlib import Path

# Project data directory
DATA_DIR = Path(__file__).resolve().parent / "data" / "raw"

# Six assigned AMFI scheme codes
scheme_codes = [
    118632,
    119092,
    119551,
    120503,
    120841,
    125497
]

# Fetch NAV data for all six schemes
for code in scheme_codes:

    api_url = f"https://api.mfapi.in/mf/{code}"

    print(f"\nFetching NAV data for scheme: {code}")

    try:
        response = requests.get(api_url, timeout=30)
        response.raise_for_status()

        json_data = response.json()
        print("Scheme name:", json_data["meta"]["scheme_name"])
        print("Scheme code:", json_data["meta"]["scheme_code"])

        nav_data = json_data["data"]

        nav_df = pd.DataFrame(nav_data)

        output_file = DATA_DIR / f"live_nav_{code}.csv"

        nav_df.to_csv(output_file, index=False)

        print("NAV data saved successfully!")
        print("Dataset shape:", nav_df.shape)

    except Exception as error:
        print(f"Error fetching scheme {code}: {error}")

print("\nLive NAV fetching process completed!")
