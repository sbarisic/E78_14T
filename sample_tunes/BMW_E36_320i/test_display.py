"""Cross-check TunerPro display units against the archived images and ECU arithmetic."""
import unittest
from xml.etree import ElementTree as ET

import build_xdf
from test_controls import running
from test_ms401 import ORI, MOD


class Display(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        root = ET.parse(build_xdf.XDF)
        cls.fields = {}
        for node in root.getroot():
            if node.tag in ("XDFTABLE", "XDFCONSTANT"):
                value = node if node.tag == "XDFCONSTANT" else node.find("XDFAXIS[@id='z']")
                cls.fields[int(node.get("uniqueid"), 0)] = value

    def scaled(self, address, raw):
        equation = self.fields[address].find("MATH").get("equation")
        scale, bias = build_xdf.linear_scale(equation)
        return raw*scale + bias

    def percent(self, address, raw):
        self.assertIn("%", self.fields[address].findtext("units"))
        return self.scaled(address, raw)/100

    def test_round_trip_display_precision(self):
        tested = set()
        for address, field in self.fields.items():
            raw = field.find("EMBEDDEDDATA")
            size = int(raw.get("mmedelementsizebits"))//8
            eq = field.find("MATH").get("equation")
            scale, bias = build_xdf.linear_scale(eq)
            places = int(field.findtext("decimalpl"))
            maximum = 128 if address == 0xD4B4 else 256**size-1
            key = (maximum, eq, places)
            if key in tested or eq == "X":
                continue
            tested.add(key)
            # D4B4 only permits the nonpositive portion of its encoding.
            for code in range(maximum+1):
                value = code*scale+bias
                self.assertLessEqual(float(field.findtext("min")), value)
                self.assertGreaterEqual(float(field.findtext("max")), value)
                self.assertEqual(round((round(value, places)-bias)/scale), code, key)

    def test_full_load_and_high_load_percentages(self):
        for image in ORI, MOD:
            for i, rpm in enumerate(image[0xD10C:0xD11C]):
                t = running(image, rpm_bin=rpm)
                t.mem[0xB8] = 4
                t.run(0xB959, 0xA692)
                addition = self.percent(0xD318, image[0xD318+i])
                self.assertEqual(addition, t.word(0x394)/4096)
                t.run(0x5EE5, 0x6328)
                self.assertEqual(t.word(0x34A), int(t.word(0x34C)*(1+addition)))
            for i, index in enumerate((85, 96, 107, 117)):
                t = running(image)
                t.mem[0x2EE], t.mem[0x2F0], t.mem[0x300] = 128, 128, index
                t.run(0x6889, None)
                self.assertEqual(self.percent(0xDD1A, image[0xDD1A+i]), (t.word(0x36A) >> 4)/4096)
        self.assertEqual(self.scaled(0xD318, ORI[0xD322]), 14.0625)
        self.assertEqual(self.scaled(0xD318, ORI[0xD323]), 9.765625)

    def test_weighted_contributions(self):
        # The displayed fractions must reproduce the ECU's combined terms
        # before final truncation, including the selected reference weights.
        for a, b, c in ((111, 14, 255), (128, 64, 128), (255, 255, 255)):
            for base, weight in ((0xD816, 0xD80A), (0xD7D0, 0xD800), (0xD7D0, 0xD7F6)):
                self.assertEqual(self.percent(base, a)*self.percent(weight, b), a*b/32768)
            self.assertEqual(self.percent(0xD9FE, a)*self.percent(0xD9C2, b), a*b/16384)
            self.assertEqual(self.percent(0xD9EA, a)*self.percent(0xDA34, b), a*b/65536)
            addition = self.percent(0xD756, a)*self.percent(0xD76A, b)*self.percent(0xD7B2, c)
            self.assertEqual(int(4096*addition), a*b*c >> 9)
        self.assertEqual(self.percent(0xCEE1, 128), 1)
        self.assertEqual(self.percent(0xD7A0, 2048), 0)
        self.assertEqual(self.percent(0xD7A0, 1229), (1229-2048)/4096)
        self.assertEqual(self.percent(0xDCA4, 37)*ORI[0xCE7B], 111/65536)

    def test_knock_and_ignition_units(self):
        self.assertEqual(self.percent(0xDE58, 74)*32, 74)
        self.assertEqual(self.percent(0xCE68, 38), 38/32)
        self.assertEqual(self.percent(0xCE72, 16), 1/16)
        self.assertEqual(self.percent(0xDD8C, 128), 1)
        self.assertEqual(self.scaled(0xE196, 29), 29/256)
        self.assertEqual(self.percent(0xD4DA, 255), 255/256)
        self.assertEqual(self.scaled(0xD846, 90), -38)
        self.assertEqual(self.scaled(0xD8FE, 74), 74/256)

    def test_start_speed_threshold(self):
        for coolant, rpm in ((40, 664), (151, 664), (250, 880)):
            t = running()
            t.mem[0x23E] = coolant
            t.run(0x92EF, 0x930D)
            self.assertEqual(self.scaled(0xDAEC, t.mem[0x4DE]), rpm)
            for value, stop in ((rpm//8-1, 0x9538), (rpm//8, 0x944F)):
                t.mem[0x9C] = value
                t.run(0x9446, stop)
