from datetime import date

from ingest_ttc import build_ttc_key, count_rows


def test_build_ttc_key():
    assert build_ttc_key("subway_delays", date(2026, 12, 1)) == "raw/ttc/subway_delays/2026-12-01.csv"


def test_count_rows_ignores_bom_header_and_quoted_commas():
    content = '\ufeffDate,Station\n2025-01-01,"BLOOR, YONGE"\n2025-01-02,UNION\n'.encode("utf-8")
    assert count_rows(content) == 2