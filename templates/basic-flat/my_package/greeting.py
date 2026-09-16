"""Example module showing the typing style these templates enforce."""


def greet(name: str, *, punctuation: str = "!") -> str:
    """Build a greeting for ``name``.

    Args:
        name: Name of the person to greet.
        punctuation: Trailing punctuation to append to the greeting.

    Returns:
        The rendered greeting.
    """
    return f"Hello, {name}{punctuation}"
