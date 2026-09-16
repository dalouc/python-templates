# my-project

> **Template: basic — flat layout.** Delete this quote block, rename
> `my_package`, and start writing code.

Linting, formatting and static typing, and nothing else — with the package
sitting at the repository root instead of under `src/`. Use it for small
single-package projects where the extra directory level is not worth it.

## What is included

| Tool               | Role                                       | Configured in             |
| ------------------ | ------------------------------------------ | ------------------------- |
| **Ruff**           | Linting **and** formatting                 | `pyproject.toml`          |
| **Pyright**        | Static type checking, strict               | `pyproject.toml`          |
| **pre-commit**     | Runs the above on every commit             | `.pre-commit-config.yaml` |
| **GitHub Actions** | Runs the same checks on push and PR        | `.github/workflows/ci.yml`|

## Getting started

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
python -m pip install --group dev
pre-commit install
```

`pre-commit install` is what makes the hooks run on `git commit`. The Pyright
hook uses the interpreter on your `PATH`, so keep the virtualenv activated
while you work.

## Layout

```
.
├── .github/workflows/ci.yml
├── .pre-commit-config.yaml
├── pyproject.toml            # every tool is configured here
└── my_package/
    ├── __init__.py
    ├── __main__.py           # python -m my_package
    └── greeting.py
```

The flat layout puts the package on `sys.path` whenever the repository root is
the working directory, so the code runs with no extra setup:

```bash
python -m my_package
```

The trade-off is that imports succeed from the checkout even when packaging is
broken. Prefer `src/` for anything you intend to distribute.

## Everyday commands

| Task                | Command                    |
| ------------------- | -------------------------- |
| Lint                | `ruff check .`             |
| Lint and autofix    | `ruff check --fix .`       |
| Format              | `ruff format .`            |
| Check formatting    | `ruff format --check .`    |
| Type-check          | `pyright`                  |
| Run every hook      | `pre-commit run --all-files` |
| Update hook pins    | `pre-commit autoupdate`    |

## Renaming the package

Do this first, before creating the virtualenv:

```bash
git mv my_package your_package
grep -rl my_package . | xargs sed -i 's/my_package/your_package/g'
```
