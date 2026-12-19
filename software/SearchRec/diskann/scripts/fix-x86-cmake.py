#!/usr/bin/env python3
"""Apply the x86_64-only CMake compatibility fix after the ARM patch.

The upstream x86_platform CMake install list references
range_search_disk_index even when FAST_DISKANN=OFF, where that target is not
created.  aarch64 builds take the FAST_DISKANN=ON branch and are untouched.
"""

from __future__ import annotations

import sys
from pathlib import Path

path = Path(sys.argv[1]) / "apps" / "CMakeLists.txt"
text = path.read_text(encoding="utf-8")
old = """install(TARGETS build_memory_index
            build_stitched_index
            search_memory_index
            build_disk_index
            search_disk_index
            range_search_disk_index
            test_streaming_scenario
            test_insert_deletes_consolidate"""
new = """install(TARGETS build_memory_index
            build_stitched_index
            search_memory_index
            build_disk_index
            search_disk_index
            test_streaming_scenario
            test_insert_deletes_consolidate"""
if old not in text:
    raise SystemExit("x86 CMake install block was not found; upstream patch changed")
path.write_text(text.replace(old, new, 1), encoding="utf-8")
print("[diskann] applied x86_64 CMake install-list compatibility fix")
