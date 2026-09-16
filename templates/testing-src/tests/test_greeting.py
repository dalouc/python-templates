"""Tests for :mod:`my_package.greeting`."""

import pytest

from my_package import greet
from my_package.__main__ import main


def test_greet_uses_the_given_name() -> None:
    assert greet("Ada") == "Hello, Ada!"


@pytest.mark.parametrize("punctuation", ["!", "?", "."])
def test_greet_honours_custom_punctuation(punctuation: str) -> None:
    assert greet("Ada", punctuation=punctuation).endswith(punctuation)


def test_main_prints_a_greeting(capsys: pytest.CaptureFixture[str]) -> None:
    main()

    assert capsys.readouterr().out == "Hello, world!\n"
