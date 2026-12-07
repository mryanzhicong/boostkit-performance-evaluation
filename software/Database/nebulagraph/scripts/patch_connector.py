#!/usr/bin/env python3
"""Fail the run on server errors in the pinned vendor connector."""
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
package = root / "nebula/src/main/java/org/ldbcouncil/snb/impls/workloads/nebula"
handlers = package / "operationhandlers"
for name in ("List", "Singleton", "Update", "MultipleUpdate"):
    path = handlers / f"Nebula{name}OperationHandler.java"
    source = path.read_text()
    pattern = r"(?m)^([ \t]*)if \(state\.isPrintErrors\(\) && !result\.isSucceeded\(\)\) \{\n[ \t]*System\.out\.println\(result\.getErrorMessage\(\)\);\n[ \t]*\}"
    def checked(match):
        pad = match[1]
        return (pad + 'if (!result.isSucceeded()) {\n' +
                pad + '    throw new DbException(operation.getClass().getSimpleName() + ": " + result.getErrorMessage());\n' +
                pad + '}')
    source, edits = re.subn(pattern, checked, source)
    if edits != 1:
        raise ValueError(f"unexpected result handling in {path.name}")
    if name == "Singleton":
        fallback = """            if (!result.isSucceeded()) {
                resultReporter.report(0, noResult(), operation);
                return;
            }
"""
        if source.count(fallback) != 1:
            raise ValueError("unexpected singleton error fallback")
        source = source.replace(fallback, "").replace("TOperationResult tuple = null;", "TOperationResult tuple = noResult();")
    path.write_text(source)
