"""Pupa cocoon (A1.5); geometry in assets/brood.py."""

from assets import brood

NAME = "pupa"
BUDGET = {"tris": 300, "bones": 1, "animations": [], "nodes": []}


def build(material):
    return brood.pupa(material, NAME)
