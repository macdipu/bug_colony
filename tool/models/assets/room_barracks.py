"""Room dressing (A2.3); geometry in assets/rooms.py."""

from assets import props, rooms

NAME = "room_barracks"
BUDGET = props.static_budget(800)


def build(material):
    return rooms.barracks(material, NAME)
