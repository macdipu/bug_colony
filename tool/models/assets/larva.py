"""Larva (A1.5); geometry in assets/brood.py."""

from assets import brood

NAME = "larva"
BUDGET = {"tris": 500, "bones": 3, "animations": ["wiggle"], "nodes": []}


def build(material):
    return brood.larva(material, NAME)
