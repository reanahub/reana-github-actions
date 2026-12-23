#!/usr/bin/env python3
#
# This file is part of REANA.
# Copyright (C) 2026 CERN.
#
# REANA is free software; you can redistribute it and/or modify it
# under the terms of the MIT License; see LICENSE file for more details.

"""Validate a REANA specification file like a REANA cluster does.

This script runs inside the REANA-Workflow-Validator image.

Usage: validate.py <reana-spec>
"""

import os
import shutil
import sys
import tempfile

from reana_commons.specification import load_reana_spec
from reana_commons.specification_paths import (
    CANONICAL_REANA_SPECIFICATION,
    gather_validation_members,
)
from reana_commons.validation.report import validate_serialized_spec

# Every site defines its own compute backends and workspace paths, so accept
# all of them here.
POLICY = {
    "supported_backends": ["kubernetes", "htcondorcern", "slurmcern", "compute4punch"],
    "workspace_paths": ["/"],
}


def load_specification(path):
    """Load a specification with only those files that it declares.

    REANA clients do not send any other files, so make sure that the loader
    does not find them either.
    """
    members, _, _ = gather_validation_members(path)
    bundle = tempfile.mkdtemp()
    for name, source in members.items():
        target = os.path.join(bundle, name)
        os.makedirs(os.path.dirname(target), exist_ok=True)
        shutil.copyfile(source, target)
    os.chdir(bundle)
    return load_reana_spec(
        os.path.join(bundle, CANONICAL_REANA_SPECIFICATION), workspace_path=bundle
    )


def main():
    """Validate the specification given on the command line."""
    try:
        report = validate_serialized_spec(load_specification(sys.argv[1]), POLICY)
    except (Exception, SystemExit) as error:
        sys.exit(f"Error: {error}")
    for warning in report["warnings"]:
        print(f"Warning: {warning['message']}", file=sys.stderr)
    for error in report["errors"]:
        print(f"Error: {error['message']}", file=sys.stderr)
    if not report["valid"]:
        sys.exit(f"Error: {sys.argv[1]} is not a valid REANA specification.")
    print("Valid REANA specification file.")


if __name__ == "__main__":
    main()
