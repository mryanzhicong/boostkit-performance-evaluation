#!/usr/bin/env python3
"""Check the rendered Geonames workload against the result contract."""

import argparse
from collections import Counter
from pathlib import Path

from parse_esrally import GEONAMES_QUERY_GROUPS, ParseError, load_json


SETUP_TASKS = {
    "delete-index", "create-index", "check-cluster-health", "refresh-after-index",
    "force-merge", "refresh-after-force-merge", "wait-until-merges-finish",
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("track", type=Path)
    parser.add_argument("challenge")
    parser.add_argument("document_count", type=int)
    parser.add_argument("compressed_bytes", type=int)
    parser.add_argument("uncompressed_bytes", type=int)
    args = parser.parse_args()

    try:
        track = load_json(args.track, "rendered track")
        corpora = [doc for corpus in track["corpora"] if corpus["name"] == "geonames" for doc in corpus["documents"]]
        expected_corpus = {
            "source-file": "documents-2.json.bz2",
            "document-count": args.document_count,
            "compressed-bytes": args.compressed_bytes,
            "uncompressed-bytes": args.uncompressed_bytes,
        }
        if len(corpora) != 1 or any(corpora[0].get(key) != value for key, value in expected_corpus.items()):
            raise ParseError("Geonames corpus name, size or document count differs from the benchmark contract")
        schedules = [challenge["schedule"] for challenge in track["challenges"] if challenge["name"] == args.challenge]
        if len(schedules) != 1:
            raise ParseError(f"expected one schedule for {args.challenge}, found {len(schedules)}")
        named_operations = {operation["name"]: operation for operation in track["operations"]}
        required_metrics = {"index-append", *(name for name, _ in GEONAMES_QUERY_GROUPS)}
        expected_tasks = required_metrics | SETUP_TASKS
        actual_tasks = Counter()
        for task in schedules[0]:
            operation = task["operation"]
            if isinstance(operation, str):
                operation = named_operations.get(operation, {"operation-type": operation})
            name = task.get("name") or operation.get("name") or operation["operation-type"]
            actual_tasks[name] += 1
            if name in required_metrics and operation.get("include-in-reporting") is False:
                raise ParseError(f"required task {name} is excluded from the Rally report")
        if actual_tasks != Counter(expected_tasks):
            raise ParseError(
                f"{args.challenge} schedule differs: missing={sorted(expected_tasks - actual_tasks.keys())}, "
                f"unexpected={sorted(actual_tasks.keys() - expected_tasks)}, "
                f"duplicates={sorted(name for name, count in actual_tasks.items() if count > 1)}"
            )
    except (KeyError, TypeError, ParseError) as exc:
        parser.exit(1, f"[elasticsearch] ERROR: {exc}\n")

    print(f"[elasticsearch] verified {len(actual_tasks)} scheduled tasks and Geonames corpus before benchmark")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
