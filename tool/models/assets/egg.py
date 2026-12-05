"""Egg (A1.5); geometry in assets/brood.py."""

from assets import brood

NAME = "egg"
BUDGET = {"tris": 300, "bones": 1, "animations": [], "nodes": []}


def build(material):
    return brood.egg(material, NAME)
