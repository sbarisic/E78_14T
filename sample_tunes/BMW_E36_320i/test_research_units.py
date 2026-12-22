"""Check the estimated view and its derivation. No physical observations implied."""
import unittest
from xml.etree import ElementTree as ET

import build_xdf as base
import research_units as units
from test_controls import running
from test_ms401 import ORI, MOD


class Research(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.root = ET.parse(units.OUT).getroot()

    def value(self, pos, raw):
        node = self.root.find(f"*[@uniqueid='{hex(pos)}']")
        if node.tag == "XDFTABLE":
            node = node.find("XDFAXIS[@id='z']")
        a, b = base.linear_scale(node.find("MATH").get("equation"))
        return raw*a+b

    def test_metadata_round_trip(self):
        self.assertEqual(units.OUT.read_text(encoding="utf-8"), units.generate().decode())
        standard = ET.parse(base.XDF).getroot()
        for tag in ("EMBEDDEDDATA", "CATEGORYMEM", "indexcount"):
            def signature(xml):
                return [(n.attrib, n.text) for n in xml.iter(tag)]
            self.assertEqual(signature(standard), signature(self.root))
        self.assertEqual([x.get("uniqueid") for x in standard], [x.get("uniqueid") for x in self.root])
        checked = set()
        for pos, (unit, step, zero, places) in units.SCALES.items():
            item = self.root.find(f"*[@uniqueid='{hex(pos)}']")
            self.assertIn("[EST]", item.findtext("title"))
            node = item if item.tag == "XDFCONSTANT" else item.find("XDFAXIS[@id='z']")
            self.assertEqual(node.findtext("units"), "est. "+unit)
            self.assertEqual(int(node.findtext("decimalpl")), places)
            bits = int(node.find("EMBEDDEDDATA").get("mmedelementsizebits"))
            top = 128 if pos == 0xD4B4 else 2**bits-1
            self.assertEqual(float(node.findtext("min")), self.value(pos, 0))
            self.assertEqual(float(node.findtext("max")), self.value(pos, top))
            self.assertAlmostEqual(self.value(pos, zero), 0)
            self.assertAlmostEqual(self.value(pos, zero+1), step)
            key = (top, zero, step, places)
            if key not in checked:
                for x in range(top+1):
                    self.assertEqual(round(round((x-zero)*step, places)/step + zero), x)
                checked.add(key)

    def test_timing_grid_and_phase(self):
        self.assertEqual(ORI[0xCF15]*6/16, 24.75)
        for rom in (ORI, MOD):
            cells = rom[0xDB8A:0xDB9A]
            self.assertEqual(cells[8], 82)
            self.assertEqual(self.value(0xDB8A, cells[8]), 7.125)
            self.assertTrue(all(abs((x-63)*0.375-round((x-63)*0.375)) <= 0.125 for x in cells))
        self.assertEqual(self.value(0xD4B4, 80), -18)
        self.assertEqual(self.value(0xCF20, ORI[0xCF20]), 2.25)
        self.assertEqual(self.value(0xCF21, ORI[0xCF21]), 4.125)

    def test_pulse_paths(self):
        t = running(load=31, rpm_bin=680//32)
        t.mem[0x23F] = 139
        t.run(0xB55D, 0xB580)
        t.run(0x5EE5, 0x6328)
        self.assertEqual(t.word(0x34C), 728)
        self.assertEqual(t.word(0x388), 120)
        self.assertEqual(t.word(0x29E), 848)
        self.assertAlmostEqual(self.value(0xD0B8, ORI[0xD0B8+5]), 0.480)
        self.assertAlmostEqual(self.value(0xD196, t.word(0x34C)), 2.912)
        t.mem[0x23E] = 51
        self.assertEqual(t.word(0x66A), 0xDA3C)
        t.run(0x9DC8, 0x9DE6)
        self.assertEqual(self.value(0xDA3C, t.word(0x4E6)), 10)
        t.run(0x9DE6, 0x9E9E)
        self.assertEqual(t.word(0x1E1), 2620)

    def test_vanos_and_thermal_correction(self):
        for code, stop, address, load in ((73, 0xB793, 0xD70E, 36), (74, 0xB776, 0xD704, 46)):
            t = running()
            t.mem[0x23E], t.mem[0xA9] = code, 100
            t.run(0xB753, stop)
            self.assertEqual((t.word(0x6E), t.mem[0x6C]), (address, load))
            label = self.root.find(f"XDFTABLE[@uniqueid='{hex(address)}']").findtext("title")
            self.assertIn("warmer" if code == 73 else "cooler", label)
        for air, speed in ((103, 128), (115, 141), (128, 144)):
            t = running()
            t.mem[0xA8], t.mem[0x69] = 2, 150
            t.mem[0x2EE], t.mem[0x2F0] = air, speed
            t.run(0x6408, 0x6432)
            adjusted = self.value(0xD568, air) + self.value(0xD504, speed)
            self.assertEqual((t.mem[0x69]-150)*0.375, min(0, adjusted))

    def test_temperature_and_voltage(self):
        for rom in (ORI, MOD):
            self.assertEqual(rom[0xCEF8], 58)
            for x, expected in ((40, 100), (51, 90), (58, 85), (65, 80), (187, 25)):
                self.assertAlmostEqual(units.coolant(rom, x), expected, delta=0.1)
            for code in (0, 15, 252, 255):
                with self.assertRaises(ValueError):
                    units.coolant(rom, code)
        self.assertAlmostEqual(units.intake(153.6), 20)
        self.assertAlmostEqual(self.value(0xD4EA, 143), 2.79296875)
        self.assertAlmostEqual(139*units.BATTERY, 14, delta=0.01)
        for code, stop in ((58, 0x3772), (57, 0x343A)):
            t = running()
            t.mem[0x23E] = code
            t.run(0x342B, stop)

    def test_axis_order(self):
        for pos, expected in ((0xDA0E, [90, 50.5, 17.5, 11, -11, -27]),
                              (0xD0B8, [6.04, 7.05, 8.06, 10.07, 11.88, 14, 16.01, 24.97]),
                              (0xD6B6, [2.2, 5.4, 8.6, 11.8, 15, 100])):
            node = self.root.find(f"XDFTABLE[@uniqueid='{hex(pos)}']/XDFAXIS[@id='x']")
            self.assertEqual([float(i.get("value")) for i in node.findall("LABEL")], expected)
