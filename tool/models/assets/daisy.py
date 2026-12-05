"""Surface decor (A2.5); geometry in assets/decor.py."""

from assets import decor, props

NAME = "daisy"
BUDGET = props.static_budget(300)


def build(material):
    return decor.daisy(material, NAME)
