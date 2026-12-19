"""Tests for the model kit helpers (bevel, baked AO, palette lookups).

  blender --background --factory-startup --python tool/models/test_kit.py

Runs inside Blender because the helpers use bmesh and mathutils;
scripts/gen_assets.sh runs it before building the models.
"""

import math
import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from lib import kit, palette  # noqa: E402


def _tris(bm):
    return sum(len(f.verts) - 2 for f in bm.faces)


def _swatches(p):
    out = []
    for f in p.bm.faces:
        uv = f.loops[0][p.uv_layer].uv
        out.append(palette.swatch_at(uv.x, uv.y))
    return out


def _luma(name):
    r, g, b = palette.rgb(name)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


class PaletteTest(unittest.TestCase):
    def test_swatch_at_inverts_uv(self):
        for name, _ in palette.SWATCHES:
            self.assertEqual(palette.swatch_at(*palette.uv(name)), name)

    def test_swatch_at_empty_cell_is_none(self):
        self.assertIsNone(palette.swatch_at(0.99, 0.01))

    def test_darker_partners_exist_and_are_darker(self):
        names = {n for n, _ in palette.SWATCHES}
        for light, dark in palette.DARKER.items():
            self.assertIn(light, names)
            self.assertIn(dark, names)
            self.assertLess(_luma(dark), _luma(light), light)

    def test_ant_colours_never_darken(self):
        # The worker model is frozen (app icon); its swatches stay put.
        for name in ("ant_shell", "ant_shell_light", "ant_leg", "ant_eye",
                     "worker_accent", "soldier_accent", "queen_accent"):
            self.assertNotIn(name, palette.DARKER)


class HemisphereTest(unittest.TestCase):
    def test_unit_directions_in_upper_hemisphere(self):
        dirs = kit.hemisphere(32)
        self.assertEqual(len(dirs), 32)
        for x, y, z in dirs:
            self.assertAlmostEqual(x * x + y * y + z * z, 1.0, places=9)
            self.assertGreater(z, 0)

    def test_repeatable(self):
        self.assertEqual(kit.hemisphere(16), kit.hemisphere(16))


class ChamferTest(unittest.TestCase):
    def test_rings_cut_rims(self):
        rings = kit.chamfer_rings(0.1, 0.08, 1.0, 0.02)
        self.assertEqual(rings, [(0.08, -0.5), (0.1, -0.48), (0.08, 0.48), (0.06, 0.5)])

    def test_width_is_clamped(self):
        rings = kit.chamfer_rings(0.1, 0.1, 0.04, 1.0)
        # No more than half a radius or a quarter of the length.
        self.assertAlmostEqual(rings[0][0], 0.09)
        self.assertAlmostEqual(rings[1][1], -0.01)

    def test_bevelled_limb_costs_four_tris_per_side(self):
        plain, bevelled = kit.PartBuilder(), kit.PartBuilder()
        plain.limb("wood", "root", (0, 0, 0), (1, 0, 0), 0.1, 0.08, 6)
        bevelled.limb("wood", "root", (0, 0, 0), (1, 0, 0), 0.1, 0.08, 6, bevel=0.3)
        self.assertEqual(_tris(bevelled.bm) - _tris(plain.bm), 4 * 6)

    def test_bevelled_limb_spans_a_to_b(self):
        p = kit.PartBuilder()
        p.limb("wood", "root", (0, 0, 0), (0, 0, 1), 0.1, 0.1, 6, bevel=0.3)
        zs = [v.co.z for v in p.bm.verts]
        self.assertAlmostEqual(min(zs), 0.0, places=6)
        self.assertAlmostEqual(max(zs), 1.0, places=6)
        self.assertTrue(all(len(f.verts) in (4, 6) for f in p.bm.faces))
        # Faces point outwards: the side normals face away from the axis.
        p.bm.normal_update()
        for f in p.bm.faces:
            c = f.calc_center_median()
            radial = math.hypot(c.x, c.y)
            if radial > 0.05 and abs(f.normal.z) < 0.5:
                self.assertGreater(f.normal.x * c.x + f.normal.y * c.y, 0)


class BakeAoTest(unittest.TestCase):
    def _stack(self, swatch):
        p = kit.PartBuilder()
        # A ball resting on the floor with a second ball pressed against it.
        p.sphere(swatch, "root", (0, 0, 0.1), (0.1, 0.1, 0.1), 10, 7)
        p.sphere(swatch, "root", (0.15, 0, 0.08), (0.08, 0.08, 0.08), 10, 7)
        return p

    def test_contacts_darken_and_tops_stay_light(self):
        p = self._stack("rock")
        darkened = p.bake_ao(distance=0.1)
        self.assertGreater(darkened, 0)
        swatches = _swatches(p)
        self.assertEqual(swatches.count("rock_dark"), darkened)
        top = max(p.bm.faces, key=lambda f: f.calc_center_median().z)
        uv = top.loops[0][p.uv_layer].uv
        self.assertEqual(palette.swatch_at(uv.x, uv.y), "rock")

    def test_swatch_without_partner_is_untouched(self):
        p = self._stack("ant_shell")
        self.assertEqual(p.bake_ao(distance=0.1), 0)
        self.assertEqual(set(_swatches(p)), {"ant_shell"})

    def test_floor_counts_only_when_given(self):
        p, q = self._stack("rock"), self._stack("rock")
        self.assertGreater(p.bake_ao(distance=0.1), q.bake_ao(ground=None, distance=0.1))

    def test_repeatable(self):
        # bmesh face order can differ between builds in one process, so
        # compare by face position (the exporter canonicalizes order).
        def shaded(p):
            centres = [tuple(round(c, 5) for c in f.calc_center_median())
                       for f in p.bm.faces]
            return sorted(zip(centres, _swatches(p)))

        p, q = self._stack("rock"), self._stack("rock")
        p.bake_ao(distance=0.1)
        q.bake_ao(distance=0.1)
        self.assertEqual(shaded(p), shaded(q))


if __name__ == "__main__":
    result = unittest.main(argv=["test_kit"], exit=False).result
    # Blender ignores the script's exit code unless we force it.
    os._exit(0 if result.wasSuccessful() else 1)
