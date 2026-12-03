"""Command line entry: build the President's Summary Report as a Word document.

    python -m app.database.tools.report_export.presidents_summary --year 2025-2026 --campus csueb
    python -m app.database.tools.report_export.presidents_summary --year 2025-2026 --json

Without --campus, one document per campus that has a campus plan for the year. --json
also writes the model beside each document. Output goes to ./out next to the
report_export package unless --out says otherwise; that folder is ignored by git.
"""
from __future__ import annotations

import argparse
import json
import logging
import sys
import time
from pathlib import Path

DEFAULT_OUT = Path(__file__).resolve().parents[1] / "out"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="ATI President's Summary Report, as .docx.")
    ap.add_argument("--year", required=True, help="academic year, e.g. 2025-2026")
    ap.add_argument("--campus", help="campus abbreviation (sfsu, ssu, csueb); default: every campus")
    ap.add_argument("--out", help=f"output directory (default: {DEFAULT_OUT})")
    ap.add_argument("--json", action="store_true", help="also write the report model as JSON")
    args = ap.parse_args(argv)

    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")
    logging.getLogger("neo4j.notifications").setLevel(logging.ERROR)
    logging.getLogger("neo4j").setLevel(logging.ERROR)

    # Boot the Flask app once, as the annual report does: the read path lives in a
    # queries module, and importing one outside a Flask boot trips the data_api
    # circular import (CLAUDE.md, Known gotchas). create_app() also configures the
    # neomodel connection from the config gateway.
    from app import create_app
    create_app()
    from app.database.graph_schema import set_connection
    set_connection()

    from . import model as M
    from .docx_renderer import render
    from ..annual_report import model as annual

    out_dir = Path(args.out) if args.out else DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)

    campuses = [args.campus] if args.campus else [c["abbreviation"] for c in annual.list_campuses()]
    written = []
    for campus in campuses:
        try:
            report = M.build_presidents_summary(args.year, campus)
        except ValueError as exc:
            print(f"{campus} {args.year}: skipped, {exc}")
            continue
        stem = f"ati_presidents_summary_{campus}_{args.year}"
        try:
            path = render(report, str(out_dir / f"{stem}.docx"))
        except PermissionError:
            stamped = f"{stem}-{time.strftime('%H%M%S')}"
            path = render(report, str(out_dir / f"{stamped}.docx"))
            print(f"  {stem}.docx is open in another program; wrote {stamped}.docx instead")
            stem = stamped
        written.append(path)
        if args.json:
            (out_dir / f"{stem}.json").write_text(
                json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8"
            )
        empty = [k for k in ("executive_summary", "support_requested") if not report[k]] + [
            f"{a['abbrev']}.{f}" for a in report["areas"] for f in ("milestones", "priorities")
            if not a[f]
        ]
        print(f"{campus} {args.year} -> {path}")
        if empty:
            print(f"  empty boxes: {', '.join(empty)}")

    if not written:
        print("Nothing written.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
