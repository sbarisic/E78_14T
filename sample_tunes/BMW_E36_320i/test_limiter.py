"""Exercise actual trial instructions and stock side effects, without image writes."""
import unittest
from unittest.mock import patch

import checksum
import limiter
from test_ms401 import ORI, MOD, Trace


def setup(data):
    t = Trace(data)
    t.mem[0x10] = 64
    return t


def step(t, rpm):
    m = t.mem
    m[0x9D] = rpm//32
    t.run(0xA056, 0xA1B6)
    return (m[0x3B6], t.word(0x3B4), m[0x3B9], m[0x1D3], m[0xC8] & 4)


class Request(unittest.TestCase):
    def check_pass(self, t, rpm, stage, delay):
        self.assertEqual(step(t, rpm), (stage, delay, stage, stage, 4 if stage == 6 else 0))

    def test_hold_resume_and_reentry(self):
        for limit, gap in ((6592, 64), (6592, 96), (6496, 64), (6592, 0)):
            t = setup(limiter.trial(ORI, rpm=limit, gap=gap))
            release = limit-gap
            self.check_pass(t, limit-1, 0, 0)
            self.check_pass(t, limit, 6, 14)
            if gap:
                self.check_pass(t, release, 6, 14)
            self.check_pass(t, release-1, 5, 14)
            self.check_pass(t, release-1, 5, 13)
            if gap:
                for _ in range(20):
                    self.check_pass(t, limit-32, 5, 13)
            self.check_pass(t, release-1, 5, 12)
            self.check_pass(t, limit, 6, 14)
            self.check_pass(t, release-1, 5, 14)
            self.check_pass(t, limit+192, 6, 14)
            self.check_pass(t, 900, 0, 14)  # low-speed reset preserves old timer

    def test_delay_rates(self):
        for delay in 0, 3, 14:
            image = limiter.trial(ORI, delay=delay)
            for rate in 1, 2:
                t = setup(image)
                t.mem[0xB6] = 8 if rate == 2 else 0
                self.check_pass(t, 7000, 6, delay)
                for stage in range(5, -1, -1):
                    self.check_pass(t, 6400, stage, delay)
                    timer = delay
                    while timer:
                        timer = max(0, timer-rate)
                        self.check_pass(t, 6400, stage, timer)
                self.check_pass(t, 6400, 0, delay)
                self.assertEqual(t.mem[0xBB] & 3, 0)

    def test_live_calibration_operands(self):
        image = limiter.trial(ORI)
        t = setup(image)
        self.check_pass(t, 6592, 6, 14)
        # Test fixture only. Alter the data operands between calls without rebuilding code.
        t.mem[limiter.GAP] = 3
        self.check_pass(t, 6496, 6, 14)
        t.mem[limiter.GAP] = 2
        t.mem[limiter.DELAY] = 7
        self.check_pass(t, 6496, 5, 7)
        t.mem[limiter.LIMIT] = 203
        self.check_pass(t, 6496, 6, 7)

    def test_apply_closed_even_for_matching_reads(self):
        with patch("sys.argv", ["limiter.py", "apply", "first.bin", "second.bin"]), \
                patch("pathlib.Path.samefile", return_value=False), \
                patch("pathlib.Path.read_bytes", return_value=ORI), \
                patch("builtins.print"), self.assertRaisesRegex(ValueError, "Application disabled"):
            limiter.main()

    def test_factory_mode_takeover(self):
        # Deliberately use the same threshold for alternate and normal.
        buf = limiter.trial(ORI, rpm=6496)
        for flags in ({0xC5: 0x60}, {0xC78: 64}, {0xCFF: 64}, {0xCFA: 64, 0xC7D: 64},
                      {0xCE1: 65, 0x33: 7}, {0xC5: 16, 0xCDC: 2, 0x33: 64}):
            for active in (False, True):
                trial, stock = setup(buf), setup(ORI)
                if active:
                    self.check_pass(trial, 6600, 6, 14)
                    # Compare with stock *from the same state* at handoff.
                    stock.mem[:0x1C00] = trial.mem[:0x1C00]
                for addr, value in flags.items():
                    stock.mem[addr] = trial.mem[addr] = value
                for rpm in (6496, 6432, 5500, 2496, 2304, 1792, 800, 7000):
                    self.assertEqual(step(stock, rpm), step(trial, rpm))
                    self.assertEqual(stock.mem[:0x1C00], trial.mem[:0x1C00])

    def test_competing_requests(self):
        for image in (ORI, limiter.trial(ORI)):
            for stage in range(7):
                for extra, expected, signal in (
                    ({}, stage, 4 if stage == 6 else 0),
                    ({0xBC: 4, 0x3B8: 4}, max(stage, 4), 4 if stage == 6 else 0),
                    ({0xC0: 8}, 6, 0), ({0xBB: 5}, 6, 4), ({0xB6: 1}, 6, 0)):
                    t = setup(image)
                    m = t.mem
                    m[0xBB], m[0x3B6] = 1, stage
                    for addr, value in extra.items():
                        m[addr] = value
                    t.run(0xB0A7, None)
                    self.assertEqual((m[0x3B9], m[0x1D3], m[0xC8] & 4),
                                     (expected, expected, signal))

    def test_patch_scope_checksums_and_undo(self):
        image = limiter.trial(ORI)
        delta = {p for p in range(len(image)) if image[p] != ORI[p]}
        self.assertEqual(delta - set(range(0xA056, 0xA0D4)), {0xC528, 0xC529, 0xCE9D, 0xCF2A})
        t = setup(image)
        t.run(0x5797, 0x57E3)
        self.assertEqual(t.mem[0xD32], 0)
        self.assertEqual(limiter.remove(ORI, image), ORI)
        with self.assertRaises(ValueError):
            checksum.corrected(image)
        for p in (0xA0CF, 0xC528, 0xD32C, 0xCEA1, 0xCF20, 0xD196):
            tampered = bytearray(image)
            tampered[p] ^= 1
            with self.assertRaises(ValueError):
                limiter.remove(ORI, tampered)
        with self.assertRaises(ValueError):
            limiter.remove(ORI, limiter.trial(ORI, gap=96))

    def test_preflight(self):
        for data in (MOD, checksum.corrected(MOD), ORI[:-1], limiter.trial(ORI)):
            with self.assertRaises(ValueError):
                limiter.trial(data)
            with self.assertRaises(ValueError):
                limiter.compare_reads(data, data)
        with self.assertRaises(ValueError):
            limiter.compare_reads(ORI, MOD)
        for opts in (dict(gap=-32), dict(gap=6592), dict(gap=8000), dict(delay=-1),
                     dict(rpm=6591), dict(rpm=7008), dict(delay=65536), dict(rpm=1792)):
            with self.assertRaises(ValueError):
                limiter.trial(ORI, **opts)
