"""Chapter decor (A4); geometry in assets/decor.py."""

from assets import decor, props

NAME = "roots"
BUDGET = props.static_budget(400)


def build(material):
    return decor.roots(material, NAME)
