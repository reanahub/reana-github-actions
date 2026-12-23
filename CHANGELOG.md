<!-- markdownlint-disable MD013 -->

# Changelog

## 1.4.0 (2026-12-23)

- Changes the `local-validate` action to show each specification file as a heading, warnings and errors as `Warning:` and `Error:` lines, and the verdict as a regular line, harmonising output formatting with `reana-client validate`.

## 1.3.0 (2026-12-21)

- Changes the `local-validate` and `local-run` actions to update the Checkout and Python sub-actions to their latest versions due to Node 20 deprecation.
- Removes the `release-docker` action, because REANA component image releases are usually handled via the `reana-dev` helper script.

## 1.2.0 (2026-12-11)

- Changes the `local-validate` action to validate workflow specifications with the REANA-Workflow-Validator image, so that no REANA server is needed. Adds an optional `validator_image` input to select the image.
- Changes the `local-run` and `release-docker` actions to use Python 3.12.

## 1.1.2 (2024-03-18)

- Changes the `local-validate`, `local-run` and `release-docker` actions to update the sub-actions to their latest versions due to Node 16 deprecation.

## 1.1.1 (2023-12-06)

- Changes the `release-docker` action to disable provenance and SBOM attestations.

## 1.1.0 (2023-11-15)

- Adds the `release-docker` action to automatically publish Docker images.

## 1.0.1 (2023-08-16)

- Changes the `local-validate` and `local-run` actions to update the dependent Checkout and Python sub-actions to their latest versions.

## 1.0.0 (2021-10-11)

- Adds the `local-validate` action to validate REANA specification files.
- Adds the `local-run` action to run workflows.
