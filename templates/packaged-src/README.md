# my-package

> **Template: packaged — `src` layout.** Delete this quote block, rename
> `my_package`/`my-package`, fill in `[project]`, and start writing code.

Everything in the testing `src` template, plus a complete packaging and release
setup: Hatchling as the build backend, a console-script entry point, PEP 561
typing metadata, and a tag-triggered PyPI release workflow using trusted
publishing.

## What is included

| Tool               | Role                                   | Configured in                   |
| ------------------ | -------------------------------------- | ------------------------------- |
| **Ruff**           | Linting **and** formatting             | `pyproject.toml`                |
| **Pyright**        | Static type checking, strict           | `pyproject.toml`                |
| **pytest**         | Test runner                            | `pyproject.toml`                |
| **coverage.py**    | Branch coverage, 100% threshold        | `pyproject.toml`                |
| **Hatchling**      | Build backend (sdist + wheel)          | `pyproject.toml`                |
| **pre-commit**     | Runs Ruff and Pyright on every commit  | `.pre-commit-config.yaml`       |
| **GitHub Actions** | Lint, type-check, test, build, hygiene | `.github/workflows/ci.yml`      |
| **GitHub Actions** | Publish to PyPI on a `v*` tag          | `.github/workflows/release.yml` |

## Getting started

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
python -m pip install --editable . --group dev
pre-commit install
```

Pyright resolves your dependencies through the interpreter it finds on `PATH`,
so keep the virtualenv activated while you work — otherwise it reports
third-party imports as unresolved. (`venvPath`/`venv` are in `pyproject.toml`,
commented out, if you would rather pin it to `.venv` explicitly.)

The editable install is what makes `import my_package` and the `my-package`
console script work anywhere in the virtualenv, with no `PYTHONPATH` juggling.

## Dependency groups

`pyproject.toml` declares one [PEP 735](https://peps.python.org/pep-0735/)
dependency group per CI job, so each job installs only the tools it runs
instead of the whole toolchain:

| Group       | Contents             | CI job             |
| ----------- | -------------------- | ------------------ |
| `lint`      | Ruff                 | Lint and format    |
| `test`      | pytest, coverage.py  | Tests              |
| `typecheck` | Pyright, plus `test` | Type check         |
| `build`     | build, twine         | Build distribution |
| `hygiene`   | pre-commit           | File hygiene       |
| `dev`       | all of the above     | —                  |

`dev` includes all of the others, so
`python -m pip install --editable . --group dev` stays the one command you
need locally.

## Layout

```
.
├── .github/workflows/
│   ├── ci.yml
│   └── release.yml
├── .pre-commit-config.yaml
├── CHANGELOG.md
├── LICENSE
├── pyproject.toml            # packaging metadata and every tool's config
├── src/
│   └── my_package/
│       ├── __init__.py       # holds __version__, read by Hatchling
│       ├── __main__.py       # python -m my_package / my-package
│       ├── greeting.py
│       └── py.typed          # PEP 561: ships the inline type information
└── tests/
    └── test_greeting.py
```

## Everyday commands

| Task                   | Command                                     |
| ---------------------- | ------------------------------------------- |
| Lint                   | `ruff check .`                              |
| Format                 | `ruff format .`                             |
| Type-check             | `pyright`                                   |
| Tests with coverage    | `coverage run -m pytest && coverage report` |
| Build sdist and wheel  | `python -m build`                           |
| Check the metadata     | `python -m twine check --strict dist/*`     |
| Run the console script | `my-package`                                |
| Run every hook         | `pre-commit run --all-files`                |

## Before the first release

1. Set `name`, `description`, `authors` and `[project.urls]` in
   `pyproject.toml`, and check the `classifiers`.
2. Confirm the distribution name is free on PyPI — it is separate from the
   import name (`my-package` on the index, `my_package` in your code).
3. Register the repository as a
   [Trusted Publisher](https://docs.pypi.org/trusted-publishers/) on PyPI, and
   create a GitHub environment named `pypi`. No API token is stored anywhere.
4. Release by bumping `__version__` in `src/my_package/__init__.py`, updating
   `CHANGELOG.md`, then pushing the matching tag:

   ```bash
   git tag -a v0.1.0 -m "v0.1.0" && git push origin v0.1.0
   ```

The version has a single source of truth: `__version__` in the package.
Hatchling reads it at build time, so there is nothing to keep in sync.

## Renaming the package

Do this first, before creating the virtualenv:

```bash
git mv src/my_package src/your_package
git grep -l my_package | xargs sed -i 's/my_package/your_package/g'
git grep -l my-package | xargs sed -i 's/my-package/your-package/g'
```

`git grep` only touches files git tracks, so `.git/` itself and any
virtualenv are left alone.
