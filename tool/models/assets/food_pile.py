"""Food pile (A3.1); geometry in assets/props.py."""

from assets import props

NAME = "food_pile"
BUDGET = props.static_budget(600)


def build(material):
    return props.food(material, NAME)
