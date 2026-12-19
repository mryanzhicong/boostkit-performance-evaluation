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

# The graphd occasionally rejects a burst of new sessions (its Snowflake
# session-id generator can collide after a backward clock step), and
# NebulaDbConnectionState.getSession() swallowed that failure and returned
# null, which crashed the whole workload with a NullPointerException in the
# first operation handler. Retry the session creation for up to ~30 s so a
# transient graphd hiccup cannot kill a multi-hour benchmark run.
conn_state = package / "NebulaDbConnectionState.java"
source = conn_state.read_text()
original = """    public Session getSession() {
        if (session.get() == null) {
            try {
                Session newSession = pool.getSession(user, password, false);
                // Currently we hard code to use sf300
                newSession.execute("USE " + spaceName);
                session.set(newSession);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return session.get();
    }"""
retried = """    public Session getSession() {
        // The graphd can transiently fail a burst of session creations
        // (Snowflake session-id collision after a backward clock step); a
        // retry lands on a fresh id, so keep trying before giving up.
        for (int attempt = 0; attempt < 30; attempt++) {
            if (session.get() == null) {
                try {
                    Session newSession = pool.getSession(user, password, false);
                    // Currently we hard code to use sf300
                    newSession.execute("USE " + spaceName);
                    session.set(newSession);
                } catch (Exception e) {
                    e.printStackTrace();
                    try {
                        Thread.sleep(1000);
                    } catch (InterruptedException ie) {
                        Thread.currentThread().interrupt();
                    }
                }
            }
            if (session.get() != null) {
                break;
            }
        }

        return session.get();
    }"""
if source.count(original) != 1:
    raise ValueError("unexpected getSession body in NebulaDbConnectionState.java")
conn_state.write_text(source.replace(original, retried))
