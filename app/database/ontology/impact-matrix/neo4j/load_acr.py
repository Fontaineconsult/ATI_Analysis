"""Fill a copy of a stub graph from one ACR.

Clones the stub, reads the document and passes the reading to the write
functions in acr_graph.py. The stub is never changed.

Usage: python load_acr.py <acr.pdf> <stub.rl> <out.rl> <report-id>
"""
import os
import subprocess
import sys

import acr_graph
import read_acr_pdf


def load(pdf, stub, out, report_id):
    if os.path.exists(out):
        raise SystemExit(f"{out} exists. Remove it first.")
    reading = read_acr_pdf.read(pdf)
    subprocess.run([acr_graph._relate(), "clone", stub, out], check=True, capture_output=True)

    g = acr_graph
    g.begin_report(out, report_id, reading["source"])
    g.set_front_page(out, report_id, reading["labels_found"], reading["front"])
    g.set_vendor_name(out, report_id, reading["vendor_name"])
    g.set_product(out, report_id, {"description": reading["product_description"]})
    g.disclose_test_process(out, report_id, reading["test_process_text"], 1 if reading["test_process_text"] else None)
    edition = g.link_edition(out, report_id)

    for s in reading["standards"]:
        g.record_standard(out, report_id, s["name"], s["page"], s["included_text"], s["flags"])
    for t in reading["tables"]:
        g.record_table(out, report_id, t["heading_text"], t["page"], t["notes_label_found"], t["notes"])
    reported, unmatched, not_evaluated, _ = g.record_results(out, report_id, reading["rows"])
    g.finish_report(out, report_id)
    g.run(out, ".checkpoint")
    deviations = g.run(out, "MATCH (d:Deviation) RETURN d.kind AS kind, count(*) AS n ORDER BY kind")
    return {"rows_read": len(reading["rows"]), "criteria_with_result": reported,
            "criteria_declared_not_evaluated": not_evaluated, "rows_unmatched": unmatched,
            "edition_linked": bool(edition), "deviations": {d["kind"]: d["n"] for d in deviations}}

if __name__ == "__main__":
    for key, value in load(*sys.argv[1:5]).items():
        print(f"{key}: {value}")
