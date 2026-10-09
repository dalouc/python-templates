# python-templates

Ready-to-use starting points for Python projects. Every template is a complete,
working project: copy one out, rename the package, and start writing code.

All four are verified in CI — linted, formatted, type-checked, hygiene-checked,
tested and (where relevant) built — so what you copy is known to work rather
than known to have worked once.

## The templates

| Template                                     | Layout | Lint + format | Type check | Tests | Packaging |
| -------------------------------------------- | ------ | ------------- | ---------- | ----- | --------- |
| [`basic-src`](templates/basic-src)           | `src/` | ✅            | ✅         | —     | —         |
| [`basic-flat`](templates/basic-flat)         | flat   | ✅            | ✅         | —     | —         |
| [`testing-src`](templates/testing-src)       | `src/` | ✅            | ✅         | ✅    | —         |
| [`packaged-src`](templates/packaged-src)     | `src/` | ✅            | ✅         | ✅    | ✅        |

Each one is a strict superset of the one above it, so moving up later is a
matter of copying in the sections you are missing, not rewriting what you have.

**Which one do I want?**

- Publishing to PyPI, or importing this from another project? → `packaged-src`
- An application or service with a test suite? → `testing-src`
- A script or experiment you want kept tidy? → `basic-src`
- The same, small enough that `src/` is ceremony? → `basic-flat`

When in doubt, take `testing-src`. Adding packaging later is easy; retrofitting
a test suite onto a codebase that never had one is not.

## Using a template

```bash
git clone https://github.com/dalouc/python-templates.git
cd python-templates
./use-template.sh testing-src ~/code/widgets
```

The script copies the template, renames the `my_package` placeholder after the
destination directory (or after a third argument, if you pass one), runs
`git init`, and prints the next steps. Nothing else in this repository comes
along for the ride.

Doing it by hand is equally fine:

```bash
cp -R python-templates/templates/testing-src ~/code/widgets
cd ~/code/widgets
mv src/my_package src/widgets
grep -rl my_package . | xargs sed -i 's/my_package/widgets/g'
```

Either way, the first steps inside the new project are the same:

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install --group dev   # add `--editable .` for packaged-src
pre-commit install
```

Each template's own `README.md` documents its layout and commands.

## What every template gives you

| Tool                                                   | Role                                       |
| ------------------------------------------------------ | ------------------------------------------ |
| [Ruff](https://docs.astral.sh/ruff/)                   | Linting **and** formatting, one dependency |
| [Pyright](https://microsoft.github.io/pyright/)         | Static type checking in strict mode        |
| [pre-commit](https://pre-commit.com/)                   | Both of the above, on every commit         |
| [GitHub Actions](https://docs.github.com/actions)       | The same checks on every push and PR       |

Alongside Ruff and Pyright, pre-commit runs a set of
[file-hygiene hooks](https://github.com/pre-commit/pre-commit-hooks) —
trailing whitespace, missing final newlines, mixed line endings, unresolved
merge conflicts, malformed TOML and YAML, oversized blobs. CI runs those in a
`hygiene` job that skips the Ruff and Pyright hooks, since Ruff has its own
job with inline annotations the hook cannot produce, and the Pyright hook is
`language: system`, so it would find no virtualenv on `PATH`.

`testing-src` adds [pytest](https://docs.pytest.org/) and
[coverage.py](https://coverage.readthedocs.io/); `packaged-src` adds
[Hatchling](https://hatch.pypa.io/latest/config/build/) plus a PyPI release
workflow.

There is no separate `requirements-dev.txt`, `setup.cfg`, `.flake8`,
`.isort.cfg` or `mypy.ini`: everything lives in `pyproject.toml` and a single
`.pre-commit-config.yaml`.

## The opinions behind the configuration

**Python 3.14 and nothing older.** `requires-python`, Ruff's `target-version`
and Pyright's `pythonVersion` all say 3.14, and CI runs that version only.
Lower them together if you need to support more.

**pip and venv, no extra package manager.** Dependencies are declared in
[PEP 735](https://peps.python.org/pep-0735/) `[dependency-groups]`, which
`pip install --group dev` understands natively (pip 25.1+). If you later adopt
uv, Poetry or PDM, the same declaration keeps working.

**One dependency group per CI job.** `lint`, `typecheck`, `test`, `build` and
`hygiene` each hold only what that job runs, so the lint job does not wait on
Pyright and pytest to download. `dev` is declared as the union of them all
(`include-group`), so a local virtualenv still gets everything from a single
`pip install --group dev` — the split is a CI optimisation, not extra
bookkeeping for you. Only the groups a template can actually use exist in it:
`basic-src` and `basic-flat` have no `test` group, and `build` is specific to
`packaged-src`.

**Ruff's rule set is an explicit list, not `select = ["ALL"]`.** Forty-six
rule families are enabled by name, each with a comment saying what it is for.
A new Ruff release therefore cannot fail your CI with rules you never chose,
and the config doubles as documentation. Missing docstrings (`D1`) are the one
notable omission — docstring *style* is enforced, their *presence* is not.

**Pyright runs in `strict`, plus seven checks that even strict leaves off.**
The aim is a fully typed codebase with no quiet holes: implicit overrides,
import cycles, uninitialised instance variables and unreachable code are all
errors. `# type: ignore` is disabled outright, so suppressions must name the
rule they suppress (`# pyright: ignore[reportUnknownMemberType]`), and stale
suppressions are themselves errors. The three checks left off are listed in
`pyproject.toml` with the reason for each — `typeCheckingMode = "all"` turns
them on if you disagree.

**Pyright is a local pre-commit hook.** It needs to see the packages installed
in your virtualenv, which an isolated pre-commit environment cannot. The
trade-off is that the venv must be active when you commit.

**Coverage starts at 100% and `fail_under` says so.** The templates ship fully
covered; a threshold set at the number you already have makes every drop a
decision instead of a slow slide. Coverage.py is driven directly
(`coverage run -m pytest`) rather than through a pytest plugin, so code that
runs at import time is measured too.

**Warnings are errors** in pytest (`filterwarnings = ["error"]`), and unknown
markers and config keys are errors too. A deprecation warning you cannot see is
a migration you will do under time pressure later.

## How this repository is arranged

One branch, one directory per template:

```
templates/
├── basic-src/
├── basic-flat/
├── testing-src/
└── packaged-src/
```

A branch per template, or a chain of branches from basic to complete, was the
obvious alternative. Directories win on every axis that matters here:

- **You can see all four at once.** `diff -r templates/testing-src templates/packaged-src` answers "what does packaging actually add?" in one
  command. Across branches that is a three-dot diff you have to think about.
- **A fix lands in one commit.** Bumping a pinned hook or adding a Ruff rule
  touches four files in one PR, reviewed together. With branches it is four
  cherry-picks, and the drift between them is invisible until it bites.
- **CI can check every template on every push.** `.github/workflows/validate-templates.yml` runs each template's checks and also asserts that
  the files meant to be identical across templates really are.
- **One clone gets you everything**, which is exactly the workflow this
  repository is for: clone, pick, copy, delete the rest.

The cost is that you copy a subdirectory instead of cloning a branch. That is
one `cp -R`, or the `use-template.sh` call above.

The `.github/` directories inside the templates are inert here — GitHub only
runs workflows from the repository root — so they ship untouched and start
working the moment you push the copied project to its own repository.

## Maintaining the templates

```bash
pre-commit autoupdate                   # inside each template directory
```

Ruff's pin in `.pre-commit-config.yaml` and its floor in the `lint` dependency
group should move together. The `shared-config` CI job fails if `.gitignore`,
`.pre-commit-config.yaml` or the `[tool.ruff]` block stop matching across
templates, which is the mechanism that keeps four copies from becoming four
dialects.

## License

[MIT](LICENSE).
