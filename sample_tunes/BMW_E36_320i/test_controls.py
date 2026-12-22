"""Short instruction replays with specified inputs, without peripheral simulation."""
import unittest

from checksum import u16
from test_ms401 import ORI, MOD, Trace, interpolate


def running(image=ORI, cam=0, load=92, rpm_bin=78):
    t = Trace(image)
    m = t.mem
    m[0x10], m[0xC9], m[0x9D], m[0xA1] = 64, cam, rpm_bin, load
    t.run(0xC349, 0xC3AA)
    m[0xB4] = 32
    for p in (0xC24, 0xA2):
        t.write(p, 0x8000, 2)
    t.run(0x9DB7, 0x9DC8)
    m[0x23F] = 118
    t.run(0xB55D, 0xB580)
    return t


class Fuel(unittest.TestCase):
    def test_base_word_interpolation(self):
        for image in ORI, MOD:
            for cam in 0, 4:
                for x, y in ((12, 13), (92, 78), (83, 75), (192, 203), (210, 230)):
                    t = running(image, cam, x, y)
                    self.assertEqual(t.word(0x34C), interpolate(image, 0xD196, x, y, 2))

    def test_output_minimum_and_buffers(self):
        t = running()
        self.assertEqual((t.word(0x34C), t.word(0x386), t.word(0x388)), (2064, 4096, 184))
        for base, expected, index in ((2064, 2248, 1), (10, 309, 0)):
            t.write(0x34C, base, 2)
            t.run(0x5EE5, 0x6328)
            self.assertEqual(t.mem[0x1B0], index)
            for p in 0x29E, 0x224, 0x1B1 + 2*index:
                self.assertEqual(t.word(p), expected)

    def test_injection_diagnostic(self):
        t = running()
        t.mem[0x99] = 3  # Lookup at 5A54 returns slot 0
        t.run(0x5EE5, 0x6328)
        t.write(0x6A, 0x1000, 2)
        t.run(0x47C4, 0x47F8)
        self.assertEqual(t.word(0x21E), 2248)
        self.assertEqual(t.word(0x1007), 2248)

    def test_feedback_switch_and_inhibits(self):
        t = running()
        m = t.mem
        m[0x34F], m[0x351] = 220, 20
        t.run(0x7323, 0x735B)
        self.assertEqual((m[0x352], m[0x353]), (20+200*115//256, 20+200*105//256))
        m[0x352], m[0x353] = 120, 80
        for sample, state in ((119, 0), (120, 1), (81, 1), (80, 0)):
            m[0x2A7] = sample
            t.run(0x735B, 0x737E)
            self.assertEqual(m[0xA4] & 1, state)
        m[0xC69] = 64
        t.run(0x73D2, 0x78E4)
        m[0xC69], m[0xA7], m[0x3B9] = 0, 1, 1
        t.run(0x73D2, 0x7406)
        self.assertTrue(m[0xC1] & 16)

    def test_limiter_bypasses_enrichment(self):
        for stage, expected in ((0, 2322), (1, 2064), (6, 2064)):
            t = running()
            t.mem[0xBB] = 1
            t.mem[0x3B6] = stage
            t.run(0xB0A7, None)
            self.assertEqual(t.mem[0x3B9], stage)
            t.mem[0xB8] = 64
            t.write(0x37E, 512, 2)
            t.run(0x5EE5, 0x6328)
            self.assertEqual(t.word(0x34A), expected)
            self.assertEqual(t.word(0x29E), expected + 184)

    def test_full_load(self):
        for demand, inhibit, expected in ((142, False, 2064), (143, False, 2273), (143, True, 2064)):
            t = running()
            m = t.mem
            m[0x32] = demand
            t.run(0x528D, 0x52D6)
            self.assertEqual(m[0x2A8], 143)
            self.assertEqual(bool(m[0xC2] & 4), demand >= 143)
            t.run(0x968E, 0x9694 if demand >= 143 else 0x96D8)
            if inhibit:
                m[0xC2] |= 16
                m[0xB9] |= 128
            m[0xA4] = 64
            t.run(0xB959, 0xA692)
            self.assertEqual(t.word(0x394), 0 if inhibit else 26*16)
            t.run(0x5EE5, 0x6328)
            self.assertEqual(t.word(0x34A), expected)

    def test_start_and_transient(self):
        t = running()
        t.mem[0x9C], t.mem[0x23E] = 100, 151
        t.run(0xA6C8, 0xA79C)
        self.assertEqual(t.word(0x378), 2881)
        self.assertEqual(t.word(0x34C), 2881*255*255 >> 16)
        for flag, decrement in ((0, 3), (8, 6)):
            t = running()
            t.mem[0x23E], t.mem[0x2D1], t.mem[0xB6] = 151, 15, flag
            t.run(0x2AB4, 0xA692)
            self.assertEqual(t.word(0x39C), 111*14)
            self.assertEqual(t.word(0x398), 700)
            self.assertEqual(t.word(0x39A), 699-decrement)
            self.assertEqual(t.word(0x396), 111*14*255 >> 9)

    def test_lambda_direction_and_bounds(self):
        for state, pos, mult in ((0, 0xDCA4, 3), (2, 0xDCCC, 23), (3, 0xDC54, -3), (1, 0xDC7C, -23)):
            for span in (0x4000, 16):
                t = running()
                for p, offset in ((0x25C, 0), (0x364, span), (0x362, -span), (0x288, 0)):
                    t.write(p, 0x8000+offset, 2)
                t.mem[0xA4] = state
                t.run(0x7645, 0x772E)
                step = mult * interpolate(ORI, pos, 92, 78)
                expected = 0x8000 + min(span, max(-span, step))
                self.assertEqual(t.word(0x25C), expected)
                t.run(0x7959, None)
                self.assertEqual(t.word(0xA2), expected)

    def test_overrun_request_and_reopen(self):
        t = running()
        m = t.mem
        t.write(0x2E8, 0x8000, 2)
        for j in range(132):
            t.run(0xA4AC, 0xA550)
            self.assertEqual(m[0x1D3], 6 if j == 131 else 0)
        self.assertEqual((t.word(0x2E8), m[0xC0] & 8, m[0xC8] & 4), (90*256, 8, 0))
        m[0xC2] = 2
        t.run(0x9A6F, 0x9B46)
        self.assertEqual((m[0xC0] & 8, m[0x1D3]), (0, 0))


def knock(phase, sample, trim=128, flags=0, load=92, fault=0, ref=32):
    t = Trace(ORI)
    m = t.mem
    slot = (phase+3) % 6
    m[0x10], m[0x99], m[0x9D], m[0xA1] = 64, phase, 78, load
    m[0xA8], m[0xC20], m[0x300] = 10, 128, 128
    m[0x739+slot] = 22  # Same learned cell as load 92 and speed 78.
    m[0xC4], m[0xC82] = flags, fault
    for j in range(6):
        t.write(0x276+2*j, ref*256, 2)
        t.write(0x24E+2*j, trim*256, 2)
        t.write(0x2F2+2*j, trim*256, 2)
    m[0x139+slot] = sample
    t.run(0x5B31, 0x5B4B)
    t.run(0x701F, 0x704F)
    t.run(0x68E0, 0x6E75)
    return t


class Knock(unittest.TestCase):
    def test_coolant_gates(self):
        t = Trace(ORI)
        for coolant in (18, 19, 65, 66, 174, 175, 176):
            t.mem[0x23E] = coolant
            t.run(0xB228, 0xB26A)
            self.assertEqual(bool(t.mem[0xA8] & 8), coolant < 175)
            self.assertEqual(bool(t.mem[0xA8] & 16), 19 <= coolant <= 65)
            self.assertTrue(t.mem[0xA8] & 4)
        t.mem[0xC50] = 64
        t.run(0xB228, 0xB26A)
        self.assertFalse(t.mem[0xA8] & 4)

    def test_all_slots_thresholds_and_timing(self):
        for phase in range(6):
            slot, ahead = (phase+3) % 6, (phase+1) % 6
            threshold = ORI[0xDDBC+52*slot+22]  # 32 reference cancels divisor 32
            for sample, loss in ((threshold-1, 0), (threshold, 6), (2*threshold-1, 6),
                                 (2*threshold, 11)):
                t = knock(phase, sample)
                m = t.mem
                self.assertEqual(m[0x26F+slot], sample)
                self.assertEqual(m[0xAE], 22)
                self.assertEqual(bool(m[0x245] & 8), bool(loss))
                self.assertEqual(t.word(0x2F2+slot*2), (128-loss)*256)
                for bank, address in enumerate((0xDEF4, 0xE02C)):
                    self.assertEqual(m[0x3C2+2*ahead+bank], ORI[address+52*ahead+22])
                t.run(0x6699, 0x66E6)
                self.assertEqual((m[0x301+slot], m[0x12E+slot]), (-loss & 255, loss))
                m[0x99], m[0x2D9] = slot, 150
                t.run(0x66E6, 0x671C)
                self.assertEqual(m[0x247+slot], 255-(150-loss))

    def test_repeated_events_and_inhibits(self):
        t = knock(1, 80)
        self.assertEqual(t.mem[0x2FB], 122)
        for expected in 116, 115:
            t.run(0x68E0, 0x6E75)
            self.assertEqual(t.mem[0x2FB], expected)
        t.mem[0xB8] = 128
        t.run(0x6699, 0x66E6)
        self.assertEqual(t.mem[0x305], 0)
        t.mem[0xB8] = 0
        t.mem[0xCFA] = t.mem[0xC7D] = 64
        t.run(0x68E0, 0x701C)
        self.assertEqual(t.word(0x2F2+4), t.word(0x740))  # ahead slot 2

    def test_limits_and_recovery(self):
        p = 0x2F2+2*3
        # Phase zero refreshes the mean to 117, other phases retain the prior 128.
        self.assertEqual(knock(0, 200, 117).word(p), 106*256)
        self.assertEqual(knock(1, 200, 117).word(p+2), 115*256)
        self.assertEqual(knock(0, 200, 90).word(p), 86*256)  # DD98 floor
        self.assertEqual(knock(0, 0, fault=64).word(p), 122*256)
        self.assertEqual(knock(0, 0, 122).word(p), 122*256+u16(ORI, 0xE196+14))
        for flag in (64, 128):
            self.assertEqual(knock(0, 0, 122, flag).word(p), 122*256)
        self.assertEqual(knock(0, 0, 122, load=8).word(p), 126*256)
        self.assertEqual(knock(0, 74, ref=48).word(p), 128*256)

    def test_filter_and_grid_hysteresis(self):
        for change, gain in ((0, 16), (0x7000, 64)):
            t = knock(0, 64)
            t.write(0x2B8, change, 2)
            t.run(0x6EBD, 0x6F41)
            self.assertEqual(t.word(0x276+2*3), 32*256+32*gain)
        for dx, dy in ((7, 2), (8, 3)):
            t = knock(0, 64)
            t.mem[0xA1], t.mem[0x9D] = 92+dx, 78+dy
            t.run(0x68F7, 0x6929)
            self.assertEqual((t.mem[0xAA], t.mem[0xA9]), (92, 78) if dx == 7 else (100, 81))
