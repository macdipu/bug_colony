"""Wood pile (A3.1); geometry in assets/props.py."""

from assets import props

NAME = "wood_pile"
BUDGET = props.static_budget(600)


def build(material):
    return props.wood(material, NAME)
