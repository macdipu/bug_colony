"""Leaves pile (A3.1); geometry in assets/props.py."""

from assets import props

NAME = "leaves_pile"
BUDGET = props.static_budget(600)


def build(material):
    return props.leaves(material, NAME)
