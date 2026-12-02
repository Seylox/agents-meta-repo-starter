"""Test bootstrap: put this repo and the repos it depends on onto sys.path.

In the real world these are separate packages pulled in by the build system
(a submodule for the core, a published artifact for an SDK). Here they are
sibling folders in the workspace, found by walking up to the folder that
holds core/handback-core.
"""
import os
import sys

_HERE = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(_HERE)


def _workspace_root():
    d = REPO_ROOT
    while d != os.path.dirname(d):
        if os.path.isdir(os.path.join(d, "core", "handback-core", "src")):
            return d
        d = os.path.dirname(d)
    raise RuntimeError("workspace root not found: core/handback-core must be present")


WORKSPACE_ROOT = _workspace_root()

DEPENDENCIES = [
    "core/handback-core",
    "car/sdks/car-sdk-android",
    "car/sdks/car-sdk-ios",
]

for _rel in DEPENDENCIES:
    _p = os.path.join(WORKSPACE_ROOT, _rel, "src")
    if not os.path.isdir(_p):
        raise RuntimeError(f"dependency not present in workspace: {_rel}")
    if _p not in sys.path:
        sys.path.insert(0, _p)

_own = os.path.join(REPO_ROOT, "src")
if _own not in sys.path:
    sys.path.insert(0, _own)
