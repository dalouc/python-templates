"""Command-line entry point: ``python -m my_package``."""

from my_package.greeting import greet


def main() -> None:
    """Print a greeting to stdout."""
    print(greet("world"))


if __name__ == "__main__":
    main()
