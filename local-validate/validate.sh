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

# Output helpers shared by all REANA shell scripts; keep them identical.
# shellcheck disable=SC2317,SC2329
{
    if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then STDOUT_COLOUR=true; else STDOUT_COLOUR=false; fi
    if [ -t 2 ] && [ -z "${NO_COLOR:-}" ]; then STDERR_COLOUR=true; else STDERR_COLOUR=false; fi

    print_arrow() {
        if [ "$STDOUT_COLOUR" = true ]; then
            printf '\033[%s;1m==>\033[0m \033[1m%s\033[0m\n' "$1" "$2"
        else
            printf '==> %s\n' "$2"
        fi
    }

    print_label() {
        if [ "$STDERR_COLOUR" = true ]; then
            printf '\033[%s;1m%s:\033[0m %s\n' "$1" "$2" "$3" >&2
        else
            printf '%s: %s\n' "$2" "$3" >&2
        fi
    }

    print_heading() { print_arrow 34 "$*"; }
    print_command() { print_arrow 32 "$*"; }
    print_success() { printf '%s\n' "$*"; }
    print_warning() { print_label 33 Warning "$*"; }
    print_error() { print_label 31 Error "$*"; }

    format_command() {
        local arg display="" quote="'" escaped="'\\''"
        for arg in "$@"; do
            case $arg in
            "{}") ;;
            "" | *[!A-Za-z0-9_./=:,+@%-]*)
                arg="'${arg//$quote/$escaped}'"
                ;;
            esac
            display="$display $arg"
        done
        printf '%s' "${display# }"
    }

    # Not for shell functions (set -e does not apply inside them) or captured
    # output (announce such commands with print_command instead).
    run_cmd() {
        local display status=0
        display=$(format_command "$@")
        print_command "$display"
        "$@" || status=$?
        if [ "$status" -ne 0 ]; then
            print_error "Command \`$display\` exited with status $status."
        fi
        return "$status"
    }
}

image=${VALIDATOR_IMAGE:?"VALIDATOR_IMAGE is not set"}
script=$(cd "$(dirname "$0")" && pwd)/validate.py

if [ $# -eq 0 ]; then
    print_error "No REANA specification file to validate."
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
    print_heading "Verifying REANA specification file... $file"
    docker run --rm \
        --volume "$sources:/sources:ro" \
        --volume "$script:/validate.py:ro" \
        --workdir /sources \
        --entrypoint python3 \
        "$image" /validate.py "$file" || failed=1
done

exit $failed
