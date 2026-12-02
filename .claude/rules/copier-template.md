---
paths:
  - "template/**/*"
  - "copier.yml"
---

# Review: Copier template (`template/`, `copier.yml`)

These files are **rendered into consumer repositories** by `copier copy` and merged by `copier update`. Every change reaches adopters on their next update.

## `copier.yml`

- `_skip_if_exists` lists **bootstrap-only** files (`pyproject.toml`, agent guidance); everything else under `template/` is updated on `copier update`. `_skip_if_exists` only protects files that exist: a file a consumer deletes is re-created on update, so optional files use a question-gated filename (`agent_guidance`). The starter `src/` package and `tests/` are created by a `_tasks` entry gated on `_copier_operation == 'copy'`, never as template files, so `copier update` cannot add them to existing consumers; the task skips a repo that already has a Python package. A file removed from the template is deleted from consumers, local edits included.
- Renaming or removing a question is **breaking** for existing `.copier-answers.yml` files; document it in **`CHANGELOG.md`** and **`docs/migration-guide.md`**.

## `template/baselines/ruff.toml`

- Canonical org Ruff rule set. **`[lint] select`** should keep **`UP`** so **`UP042`** / `StrEnum` guidance in `docs/string-enums.md` matches enforcement.

## `template/pyproject.toml.jinja`

- Keep **`requires-python`**, **`baselines/ruff.toml` `target-version`**, and **`[tool.mypy]` `python_version`** coherent (baseline targets **3.12**).
- **`[tool.ruff]`** should remain a thin overlay: **`extend = "baselines/ruff.toml"`** only.
- **Dev dependencies** should remain **exactly pinned**. Include **`pytest-cov`** in dev extras as documented in the README.

## `template/.pre-commit-config.yaml`

- Ruff and mypy are **local hooks** run with `uv run --frozen python -m`, so their versions come from the consumer's `uv.lock`; do not reintroduce mirrored `rev:` pins. Remote hooks keep a pinned **`rev:`**.
- **`fail_fast: true`** is intentional baseline behavior unless policy changes.

## `template/.github/workflows/`

See **`.agents/rules/github-actions.md`** for the managed caller workflow and its pins.
