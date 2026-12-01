#!/usr/bin/env python3
"""Prove that the optimized OpenCV build is the patched Kunpeng build.

Compilation success is not enough: this probe imports the installed cv2 module
and checks the loaded build, then exercises a code path that only the patched
cv::norm implements.  The Kunpeng core patch rejects a non-contiguous CV_8U
matrix (CV_Assert(src.isContinuous())) while the stock implementation accepts
it, so the rejection is a functional fingerprint of the patch being active.
"""

import argparse
import sys


def fail(message):
    print(f"ERROR: {message}", file=sys.stderr)
    return 1


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--install-dir", required=True)
    parser.add_argument("--expected-version", required=True)
    args = parser.parse_args()

    sys.path.insert(0, f"{args.install_dir}/python")
    import numpy as np
    import cv2

    if not cv2.__version__.startswith(args.expected_version):
        return fail(f"cv2 reports {cv2.__version__}, expected {args.expected_version}")

    build = cv2.getBuildInformation()
    if "-fopenmp" not in build:
        return fail("the build does not carry -fopenmp (WITH_OPENMP=ON expected)")
    parallel = ""
    for line in build.splitlines():
        if "Parallel framework:" in line:
            parallel = line.split(":", 1)[1].strip()
            break
    if "openmp" not in parallel.lower():
        return fail(f"parallel framework is {parallel!r}, expected OpenMP")
    if cv2.ipp.useIPP():
        return fail("IPP is active; the benchmark contract requires it off")

    gray = (np.arange(1920 * 1080, dtype=np.uint32) % 251).astype(np.uint8).reshape(1080, 1920)
    expected = int(gray.sum(dtype=np.uint64))
    value = cv2.norm(gray, cv2.NORM_L1)
    if abs(value - expected) > 0.5:
        return fail(f"cv2.norm returned {value}, expected {expected}")

    # The patched kcv_norm_L1 asserts continuity.  A stock norm would happily
    # compute this strided view, so an exception proves the patched entry point
    # is the code the library actually runs.
    try:
        cv2.norm(gray[:, ::2], cv2.NORM_L1)
    except cv2.error:
        rejected = True
    else:
        rejected = False
    if not rejected:
        return fail("patched cv::norm did not reject a non-contiguous CV_8U Mat")

    print("OPENCV_OPTIMIZED_ACTIVE")
    print(f"cv2={cv2.__version__}")
    print(f"parallel={parallel}")
    print(f"norm_l1_gray8={value:.0f} expected={expected}")
    print("non_contiguous_norm=rejected")
    return 0


if __name__ == "__main__":
    sys.exit(main())
