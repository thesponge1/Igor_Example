"""
fetch_layoffs.py

Pulls the full layoffs.fyi dataset and writes it to data/raw/layoffs_raw.csv.

What it does:

  1. Load the Airtable embed page 
  2. Call that signed URL -> get back all rows as JSON, plus the column
     metadata needed to turn Airtable's internal choice IDs (e.g. for
     Industry, Stage, Country) into readable labels.

No cleaning happens here -- raw pull only.

Usage:
    pip install -r requirements.txt
    python scrape/fetch_layoffs.py
"""

import csv
import re
from pathlib import Path

import requests

EMBED_URL = "https://airtable.com/embed/app1PaujS9zxVGUZ4/shroKsHx3SdYYOzeh"
APPLICATION_ID = "app1PaujS9zxVGUZ4"
OUTPUT_PATH = Path(__file__).resolve().parent.parent / "data" / "raw" / "layoffs_raw.csv"

BROWSER_HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/124.0 Safari/537.36"
    ),
}

# --- Step 1: load the embed page and pull out the signed data URL ---

embed_page = requests.get(EMBED_URL, headers=BROWSER_HEADERS, timeout=20).text

match = re.search(r'urlWithParams:\s*"(.*?)",\s*\n\s*earlyPrefetchSpan', embed_page, re.S)
if not match:
    raise RuntimeError("Couldn't find the signed data URL -- Airtable's embed markup may have changed")

signed_path = match.group(1).encode().decode("unicode_escape")
api_url = "https://airtable.com" + signed_path

# --- Step 2: call the real data API ---

response = requests.get(
    api_url,
    headers={
        **BROWSER_HEADERS,
        "Accept": "application/json",
        "x-time-zone": "America/New_York",   # required by the endpoint
        "x-requested-with": "XMLHttpRequest",
        "x-airtable-application-id": APPLICATION_ID,
        "Referer": EMBED_URL,
    },
    timeout=30,
)
response.raise_for_status()
table = response.json()["data"]["table"]

# --- Turn Airtable's internal IDs into readable column names ---

col_names = {col["id"]: col["name"] for col in table["columns"]}
choice_maps = {
    col["id"]: {cid: choice["name"] for cid, choice in col["typeOptions"]["choices"].items()}
    for col in table["columns"]
    if (col.get("typeOptions") or {}).get("choices")
}

rows = []
for row in table["rows"]:
    flat = {}
    for col_id, value in row["cellValuesByColumnId"].items():
        name = col_names[col_id]
        if col_id in choice_maps:
            value = (
                ", ".join(choice_maps[col_id].get(v, v) for v in value)
                if isinstance(value, list)
                else choice_maps[col_id].get(value, value)
            )
        flat[name] = value
    rows.append(flat)

# --- Write to CSV ---

OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
fieldnames = sorted({key for row in rows for key in row})
with open(OUTPUT_PATH, "w", newline="", encoding="utf-8") as f:
    writer = csv.DictWriter(f, fieldnames=fieldnames)
    writer.writeheader()
    writer.writerows(rows)

print(f"Pulled {len(rows)} rows -> {OUTPUT_PATH}")