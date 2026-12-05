"""Carried wood (A3.1); geometry in assets/props.py."""

from assets import props

NAME = "carried_wood"
BUDGET = props.static_budget(150)


def build(material):
    return props.carried_wood(material, NAME)
