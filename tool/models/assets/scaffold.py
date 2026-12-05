"""Construction scaffold (A2.4); geometry in assets/rooms.py."""

from assets import props, rooms

NAME = "scaffold"
BUDGET = props.static_budget(400)


def build(material):
    return rooms.scaffold(material, NAME)
