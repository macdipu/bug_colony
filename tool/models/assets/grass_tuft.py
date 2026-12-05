"""Surface decor (A2.5); geometry in assets/decor.py."""

from assets import decor, props

NAME = "grass_tuft"
BUDGET = props.static_budget(300)


def build(material):
    return decor.grass_tuft(material, NAME)
