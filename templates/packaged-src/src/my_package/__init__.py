"""A minimal example package. Rename it and replace this docstring."""

from my_package.greeting import greet

__all__ = ["greet"]

# Read at build time by Hatchling (see [tool.hatch.version] in pyproject.toml).
__version__ = "0.1.0"
