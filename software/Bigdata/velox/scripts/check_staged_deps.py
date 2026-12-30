#!/usr/bin/env python3
"""Verify the offline dependency set read by this case.

Read-only: never copies, downloads or repairs.  Every required file is looked up
in the pre-staged package directory (default /home/runner/software/velox/packages/)
and compared against the pinned digest in assets.py.  Exit code 1 when anything is
missing or mismatched, so an operator can locate the gap before a build starts.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import assets  # noqa: E402


def requirements(arches: tuple[str, ...], variant: str = "base") -> list[dict]:
    """Return the de-duplicated file list required by the requested architectures."""
    required: dict[str, dict] = {}

    def add(key: str, arch: str, filename: str, algorithm: str, expected: str) -> None:
        required.setdefault(filename, {"key": key, "arch": arch, "filename": filename,
                                       "algorithm": algorithm, "expected": expected})

    sources = dict(assets.SOURCES)
    if variant == "optimized":
        sources.update(assets.OPTIMIZED_SOURCES)
    for key, (url, algorithm, expected) in sources.items():
        add(key, "common", url.rsplit("/", 1)[-1], algorithm, expected)
    for arch in arches:
        for key, (url, algorithm, expected) in assets.ARCH_SOURCES[arch].items():
            add(key, arch, url.rsplit("/", 1)[-1], algorithm, expected)
        for key, (filename, algorithm, expected) in assets.ARCH_STAGED[arch].items():
            add(key, arch, filename, algorithm, expected)
    return list(required.values())


def inspect(path: Path, algorithm: str, expected: str) -> tuple[str, str | None]:
    if not path.is_file():
        return "missing", None
    actual = assets.digest(path, algorithm)
    return ("ok" if actual == expected else "mismatch"), actual


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Check the offline Velox dependency packages (never downloads).")
    parser.add_argument("--arch", choices=("aarch64", "x86_64", "both"), default="both",
                        help="architecture set to require (default: both)")
    parser.add_argument("--variant", choices=("base", "optimized"), default="base",
                        help="build variant; optimized also needs the third-party archive")
    parser.add_argument("--packages-dir", default=str(assets.STAGED_CACHES[0]),
                        help="pre-staged package directory (default: %(default)s)")
    parser.add_argument("--cache-dir", default=str(assets.VELOX_CACHE_DIRS[0]),
                        help="runner cache the build reuses (default: %(default)s)")
    parser.add_argument("--json", action="store_true", help="emit a machine-readable report")
    args = parser.parse_args(argv)
    arches = ("aarch64", "x86_64") if args.arch == "both" else (args.arch,)
    packages_dir = Path(args.packages_dir)
    cache_dir = Path(args.cache_dir)
    files = []
    for requirement in requirements(arches, args.variant):
        # The build looks in the operator directory first and then in the cache it
        # wrote itself, so a file in either place satisfies the run.
        candidates = [packages_dir / requirement["filename"], cache_dir / requirement["filename"]]
        path = next((candidate for candidate in candidates if candidate.is_file()), candidates[0])
        status, actual = inspect(path, requirement["algorithm"], requirement["expected"])
        files.append({**requirement, "path": str(path), "actual": actual, "status": status,
                      "source": "packages" if path == candidates[0] else "cache"})
    missing = [item for item in files if item["status"] == "missing"]
    mismatched = [item for item in files if item["status"] == "mismatch"]
    ok = not missing and not mismatched
    if args.json:
        print(json.dumps({"packages_dir": str(packages_dir), "cache_dir": str(cache_dir),
                          "arch": args.arch, "variant": args.variant, "ok": ok,
                          "required": len(files), "missing": missing,
                          "mismatched": mismatched, "files": files},
                         indent=2, ensure_ascii=False))
    else:
        for item in files:
            if item["status"] == "ok":
                print(f"[deps] OK       {item['filename']} ({item['arch']}) "
                      f"{item['algorithm']}={item['expected']}")
            elif item["status"] == "missing":
                print(f"[deps] MISSING  {item['filename']} ({item['arch']}): {item['path']}")
                print(f"[deps]          expected {item['algorithm']}={item['expected']}")
            else:
                print(f"[deps] MISMATCH {item['filename']} ({item['arch']}): {item['path']}")
                print(f"[deps]          expected {item['algorithm']}={item['expected']}, "
                      f"got {item['actual']}")
        print(f"[deps] {len(files) - len(missing) - len(mismatched)}/{len(files)} required files "
              f"verified in {packages_dir} and {cache_dir}")
        if not ok:
            print(f"[deps] pre-stage the files above in {packages_dir}; this check never "
                  f"downloads, and a run that downloads a file writes it into {cache_dir}")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
