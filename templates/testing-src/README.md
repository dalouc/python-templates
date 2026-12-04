# my-project

> **Template: testing — `src` layout.** Delete this quote block, rename
> `my_package`, and start writing code.

Everything in the basic `src` template, plus a test suite. Use it for
applications and services that are run from a checkout — if you also need to
publish the project to an index, start from `packaged-src` instead.

## What is included

| Tool               | Role                                       | Configured in              |
| ------------------ | ------------------------------------------ | -------------------------- |
| **Ruff**           | Linting **and** formatting                 | `pyproject.toml`           |
| **Pyright**        | Static type checking, strict               | `pyproject.toml`           |
| **pytest**         | Test runner                                | `pyproject.toml`           |
| **coverage.py**    | Branch coverage, 100% threshold            | `pyproject.toml`           |
| **pre-commit**     | Runs Ruff and Pyright on every commit      | `.pre-commit-config.yaml`  |
| **GitHub Actions** | Lint, type-check, test, hygiene on push/PR | `.github/workflows/ci.yml` |

## Getting started

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
python -m pip install --group dev
pre-commit install
```

Pyright resolves your dependencies through the interpreter it finds on `PATH`,
so keep the virtualenv activated while you work — otherwise it reports
third-party imports as unresolved. (`venvPath`/`venv` are in `pyproject.toml`,
commented out, if you would rather pin it to `.venv` explicitly.)

## Dependency groups

`pyproject.toml` declares one [PEP 735](https://peps.python.org/pep-0735/)
dependency group per CI job, so each job installs only the tools it runs
instead of the whole toolchain:

| Group       | Contents             | CI job          |
| ----------- | -------------------- | --------------- |
| `lint`      | Ruff                 | Lint and format |
| `test`      | pytest, coverage.py  | Tests           |
| `typecheck` | Pyright, plus `test` | Type check      |
| `hygiene`   | pre-commit           | File hygiene    |
| `dev`       | all of the above     | —               |

`dev` includes all of the others, so `python -m pip install --group dev` stays
the one command you need locally.

## Layout

```
.
├── .github/workflows/ci.yml
├── .pre-commit-config.yaml
├── pyproject.toml            # every tool is configured here
├── src/
│   └── my_package/
│       ├── __init__.py
│       ├── __main__.py       # python -m my_package
│       └── greeting.py
└── tests/
    └── test_greeting.py
```

The package is not installed. `tool.pytest.ini_options.pythonpath = ["src"]`
puts it on the path for the test run, and `PYTHONPATH=src python -m my_package`
does the same when you want to run it by hand. `tests/` deliberately has no
`__init__.py`: pytest's `importlib` import mode does not need one.

## Everyday commands

| Task                | Command                                        |
| ------------------- | ---------------------------------------------- |
| Lint                | `ruff check .`                                 |
| Lint and autofix    | `ruff check --fix .`                           |
| Format              | `ruff format .`                                |
| Type-check          | `pyright`                                      |
| Tests               | `pytest`                                       |
| Tests with coverage | `coverage run -m pytest && coverage report`    |
| Coverage as HTML    | `coverage html` then open `htmlcov/index.html` |
| Run every hook      | `pre-commit run --all-files`                   |

Coverage is wired to run coverage.py directly rather than through a pytest
plugin: `coverage run -m pytest` measures the interpreter from the outside, so
it also sees code that runs at import time.

`fail_under = 100` in `pyproject.toml` is deliberate. The template starts at
100%, which makes every drop a visible decision rather than a slow slide.
Lower it if that is not the bargain you want.

## Renaming the package

Do this first, before creating the virtualenv:

```bash
git mv src/my_package src/your_package
git grep -l my_package | xargs sed -i 's/my_package/your_package/g'
```

`git grep` only touches files git tracks, so `.git/` itself and any
virtualenv are left alone.
