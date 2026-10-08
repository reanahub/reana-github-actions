#!/usr/bin/env bash
#
# This file is part of REANA.
# Copyright (C) 2026 CERN.
#
# REANA is free software; you can redistribute it and/or modify it
# under the terms of the MIT License; see LICENSE file for more details.

# Validate REANA specification files without a REANA server, by using the same
# REANA-Workflow-Validator image that a REANA cluster uses.
#
# Usage: VALIDATOR_IMAGE=<image> validate.sh <reana-spec>...

set -o errexit
set -o nounset
set -o pipefail

image=${VALIDATOR_IMAGE:?"VALIDATOR_IMAGE is not set"}
script=$(cd "$(dirname "$0")" && pwd)/validate.py

if [ $# -eq 0 ]; then
    echo "==> ERROR: No REANA specification file to validate."
    exit 1
fi

# Loading a workflow may run its code, so give the validator a read-only copy
# of the sources without the Git credentials.
sources=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/reana-validate.XXXXXX")
trap 'rm -rf "$sources"' EXIT
tar -cf - --exclude=./.git . | tar -xf - -C "$sources"
chmod -R a+rX "$sources"

failed=0
for file in "$@"; do
    echo "==> Verifying REANA specification file... $file"
    docker run --rm \
        --volume "$sources:/sources:ro" \
        --volume "$script:/validate.py:ro" \
        --workdir /sources \
        --entrypoint python3 \
        "$image" /validate.py "$file" || failed=1
done

exit $failed
