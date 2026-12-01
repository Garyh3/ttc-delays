import csv
import io
from datetime import date

import requests

from s3_io import BUCKET, make_client, upload_bytes

TTC_SOURCES = {
    "subway_delays": "https://ckan0.cf.opendata.inter.prod-toronto.ca/dataset/996cfe8d-fb35-40ce-b569-698d51fc683b/resource/0b6e5c52-e993-46d6-8d74-8602ee224457/download/ttc-subway-delay-data-since-2025.csv",
    "delay_codes": "https://ckan0.cf.opendata.inter.prod-toronto.ca/dataset/996cfe8d-fb35-40ce-b569-698d51fc683b/resource/b2d8f5e0-0997-46b5-8abd-caa685a0290b/download/code-descriptions.csv",
}


def fetch_csv(url):
    response = requests.get(url, timeout=30)
    response.raise_for_status()
    return response.content


def count_rows(content):
    text = content.decode("utf-8-sig")
    rows = list(csv.reader(io.StringIO(text)))
    return len(rows) - 1


def build_ttc_key(dataset, run_date):
    return f"raw/ttc/{dataset}/{run_date.isoformat()}.csv"


if __name__ == "__main__":
    client = make_client()
    run_date = date.today()
    for dataset, url in TTC_SOURCES.items():
        content = fetch_csv(url)
        key = build_ttc_key(dataset, run_date)
        upload_bytes(client, BUCKET, key, content, "text/csv")
        print(f"{dataset}: {count_rows(content)} rows -> {key}")