"""Surface decor (A2.5); geometry in assets/decor.py."""

from assets import decor, props

NAME = "pebbles"
BUDGET = props.static_budget(300)


def build(material):
    return decor.pebbles(material, NAME)
