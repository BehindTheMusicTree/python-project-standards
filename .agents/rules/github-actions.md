# Review: GitHub Actions

## Workflows of this repository

- This repository publishes **no callable workflow**: Python CI callees live in github-workflows (see `docs/reusable-workflows.md`).
- **`release-tag.yml`** runs on pushes to `main`. On a version bump, its shared workflow creates the tag and publishes the GitHub Release. The calling job grants `contents: write` for publication. Its `release-please` job opens and maintains the release PR from conventional PR titles. See **`docs/versioning.md`**.

## Template caller workflow (`template/.github/workflows/ci.yml.jinja`)

- Managed by Copier and **public API**: job ids decide the required check contexts of every adopter, so renaming one is a breaking change.
- Every `uses:` of github-workflows is pinned to the same ref, bumped here and delivered by `copier update`; `scripts/tests/test_template_pins.py` enforces it. github-config must approve that ref for each called workflow before it is pinned here. This rule covers the template only, not this repository's own workflows.
- The `Tests success` program must stay identical to the scoped gate accepted by github-config `scripts/check-required-gates.sh`.
- Test logic stays in `scripts/check.sh`; do not add project-specific steps to the template.

## Review checklist

- **Action versions:** Prefer pinned major versions consistent with the rest of the file (avoid mixing very old and very new without reason).
- **Security and secrets:** Do not introduce secret logging; use GitHub‑supported patterns for credentials.
- **Inputs:** New `workflow_call` inputs need defaults or `required: true` as appropriate; document them for callers.
