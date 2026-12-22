"""Instruction-level checks of the specific MS40.1 routines used by the XDF.

Only the operations and flags used on these paths are implemented. The stack
models call/return flow. No peripherals, diagnostics or whole-ECU simulation.
"""
import unittest
from bisect import bisect_right
from functools import lru_cache

import checksum
import mcs96
import build_xdf

ORI = build_xdf.image("ori")
MOD = build_xdf.image("Mod")


@lru_cache(maxsize=4)
def decode_image(data):
    return mcs96.walk(data, strict=True)


CODE = decode_image(ORI)


class Trace:
    def __init__(self, data):
        self.code = decode_image(bytes(data))
        self.mem = bytearray(data)
        self.mem[:0x1C00] = bytes(0x1C00)
        self.mem[0x1B] = 128
        self.run(0x5811, None)  # Return R68 = active master pointer
        self.run(0x2501, 0x253B)
        self.run(0x256C, 0x2581)

    def word(self, p):
        return self.mem[p] | (self.mem[p+1] << 8)

    def write(self, p, value, size):
        if p < 2 or p + size > 0x1C00:
            raise ValueError(f"Unexpected write at {p:04X}")
        for i in range(size):
            self.mem[p+i] = (value >> (8*i)) & 255

    def addr(self, arg, size):
        if arg.startswith("R"):
            return int(arg[1:], 16)
        token = arg[1:arg.index("]")]
        if not token.startswith("R"):
            return int(token, 16)
        reg = int(token[1:3], 16)
        p = self.word(reg)
        if arg.endswith("+"):
            self.write(reg, p + size, 2)
        return (p + int(token[3:] or "0", 16)) & 65535

    def read(self, arg, size):
        if arg.startswith("#"):
            return int(arg[1:], 16)
        p = self.addr(arg, size)
        return self.mem[p] if size == 1 else self.word(p)

    def run(self, start, stop):
        pc, carry, zero = start, False, False
        stack = []
        for _ in range(300000):
            if pc == stop:
                return
            inst = self.code[pc]
            op, args, pc = inst.op, inst.args, inst.end
            if op == "NOP":
                continue
            if op in ("LCALL", "SCALL"):
                stack.append(pc)
                pc = inst.target
            elif op == "RET":
                if not stack:
                    if stop is not None:
                        raise ValueError("Early return")
                    return
                pc = stack.pop()
            elif op in ("JBS", "JBC"):
                reg, bit = args[0].split(".")
                if bool(self.read(reg, 1) & (1 << int(bit))) == (op == "JBS"):
                    pc = inst.target
            elif op == "BR":
                pc = self.word(int(args[0][2:4], 16))
            elif op in ("JC", "JNC", "JH", "JNH", "JE", "JNE", "SJMP", "LJMP"):
                if {"JC": carry, "JNC": not carry, "JH": carry and not zero, "JNH": not carry or zero,
                    "JE": zero, "JNE": not zero, "SJMP": True, "LJMP": True}[op]:
                    pc = inst.target
            elif op in ("SETC", "CLRC"):
                carry = op == "SETC"
            elif op in ("SHL", "SHR", "SHLB", "SHRB", "SHLL", "SHRL"):
                size = 1 if op.endswith("B") else 4 if len(op) == 4 else 2
                p = self.addr(args[0], size)
                v = int.from_bytes(self.mem[p:p+size], "little")
                n = self.read(args[1], 1) & 31
                if op.startswith("SHL"):
                    result = v << n
                    carry = bool(result & (1 << (size*8)))
                else:
                    result = v >> n
                    carry = n > 0 and bool(v & (1 << (n-1)))
                zero = (result & ((1 << (size*8))-1)) == 0
                self.write(p, result, size)
            elif op == "DJNZ":
                p = self.addr(args[0], 1)
                self.write(p, self.mem[p] - 1, 1)
                if self.mem[p]:
                    pc = inst.target
            elif op in ("LD", "ST", "LDB", "STB", "LDBZE"):
                width = 2 if op in ("LD", "ST", "LDBZE") else 1
                val = self.read(args[1], 1 if op == "LDBZE" else width)
                self.write(self.addr(args[0], width), val, width)
            elif op in ("MULU", "MULUB"):
                width = 1 if op == "MULUB" else 2
                val = self.read(args[-2], width) * self.read(args[-1], width)
                self.write(self.addr(args[0], width), val, 2 * width)
            elif op in ("DIVU", "DIVUB"):
                size = 1 if op == "DIVUB" else 2
                p = self.addr(args[0], size)
                dividend = int.from_bytes(self.mem[p:p+2*size], "little")
                q, r = divmod(dividend, self.read(args[1], size))
                if q >= 1 << (size*8):
                    raise OverflowError(f"Division overflow at {inst.pc:04X}")
                self.write(p, q, size)
                self.write(p+size, r, size)
            elif op in ("CLR", "CLRB", "DEC", "DECB", "INC", "INCB", "NEG", "NEGB", "NOTB"):
                size = 1 if op.endswith("B") else 2
                v = self.read(args[0], size)
                if op in ("DEC", "DECB"):
                    carry = v != 0
                elif op in ("INC", "INCB"):
                    carry = v == (1 << (8*size))-1
                result = {"CLR": 0, "CLRB": 0, "NEG": -v, "NEGB": -v, "NOTB": ~v,
                          "INC": v + 1, "INCB": v + 1}.get(op, v - 1)
                zero = result % (1 << (size*8)) == 0
                self.write(self.addr(args[0], size), result, size)
            elif op in ("ADD", "ADDC", "ADDB", "SUB", "SUBB", "CMP", "CMPB", "ORB", "AND", "ANDB"):
                size = 1 if op in ("ADDB", "SUBB", "CMPB", "ORB", "ANDB") else 2
                x, y = (self.read(arg, size) for arg in args[-2:])
                if op in ("ORB", "AND", "ANDB"):
                    result = x | y if op == "ORB" else x & y
                elif op.startswith("ADD"):
                    result = x + y + int(op == "ADDC" and carry)
                    carry = result >= 1 << (size*8)
                else:
                    result = x - y
                    carry = x >= y
                zero = result % (1 << (size*8)) == 0
                if not op.startswith("CMP"):
                    self.write(self.addr(args[0], size), result, size)
            else:
                raise ValueError(str(inst))
        raise ValueError(f"Instruction limit at {pc:04X}")


def interpolate(buf, pos, load, speed, width=1):
    """Independent model with clamping and truncation toward the first cell."""
    def axis(p):
        return buf[p+1:p+1+buf[p]]

    def lerp(values, x, f):
        if x <= values[0]:
            return f(0)
        if x >= values[-1]:
            return f(len(values)-1)
        i = bisect_right(values, x) - 1
        delta = f(i+1) - f(i)
        step = abs(delta) * (x-values[i]) // (values[i+1]-values[i])
        return f(i) + (step if delta >= 0 else -step)

    xs = axis(checksum.u16(buf, pos-4))
    ys = axis(checksum.u16(buf, pos-2))
    def cell(row, col):
        p = pos + width * (row * len(xs) + col)
        return int.from_bytes(buf[p:p+width], "little")

    return lerp(ys, speed, lambda row: lerp(xs, load, lambda col: cell(row, col)))


class Checks(unittest.TestCase):
    def test_instruction_source(self):
        buf = bytearray(ORI)
        self.assertEqual(CODE[0xA19E].raw, bytes.fromhex("b1 01 6a"))
        buf[0xA19F] = 4
        for data, expected in ((ORI, 1), (buf, 4), (ORI, 1)):
            t = Trace(data)
            t.run(0xA19E, 0xA1A1)
            self.assertEqual(t.mem[0x6A], expected)
        with self.assertRaises(ValueError):
            mcs96.decode(b"\xb1", 0)

    def test_limiter_transitions(self):
        for data in ORI, MOD:
            t = Trace(data)
            t.mem[0x10] = 0x40  # Shared-memory write acknowledged.
            t.mem[0xB6] = 8

            def step(rpm):
                t.mem[0x9D] = rpm // 32
                t.run(0xA056, 0xA1B6)
                self.assertEqual(t.mem[0x3B6], t.mem[0x1D3])
                return t.mem[0x3B6], t.word(0x3B4)

            self.assertEqual(step(6495), (0, 0))
            self.assertEqual(step(6496), (1, 14))
            self.assertEqual(step(6591), (1, 12))
            for stage in range(2, 7):
                self.assertEqual(step(6592), (stage, 14))
            self.assertEqual(step(6592), (6, 14))
            self.assertEqual(step(6464), (6, 12))
            self.assertEqual(step(6463), (6, 12))
            self.assertEqual(step(6432), (6, 12))
            self.assertEqual(step(6431), (5, 14))
            for timer in range(12, -1, -2):
                self.assertEqual(step(6400), (5, timer))
            self.assertEqual(step(6400), (4, 14))
            t.mem[0xB6] = 0
            self.assertEqual(step(6400), (4, 13))

    def test_limiter_selection(self):
        for data in ORI, MOD:
            t = Trace(data)
            for flags, input_byte, expected in [
                ({}, 0, 6496), ({0xC5: 0x60}, 0, 2496), ({0xC78: 0x40}, 0, 6496),
                ({0xCE1: 0x41}, 3, 1504), ({0xCE1: 0x41}, 7, 2496),
                ({0xCE1: 0x41}, 11, 3488), ({0xCE1: 0x41}, 64, 6016),
            ]:
                for addr in (0xC5, 0xC78, 0xCE1):
                    t.mem[addr] = flags.get(addr, 0)
                t.mem[0x33] = input_byte
                t.run(0xA056, 0xA0D4)
                self.assertEqual(t.mem[0x6C] * 32, expected)

    def test_listing(self):
        prev = 0
        for p, inst in CODE.items():
            self.assertGreaterEqual(p, prev)
            self.assertEqual(MOD[p:inst.end], inst.raw)
            prev = inst.end
        self.assertTrue(mcs96.NOTES.keys() <= CODE.keys())
        listing = "\n".join(mcs96.listing(CODE, True)) + "\n"
        self.assertEqual((checksum.HERE / "MS401_5112_focus.asm").read_text(), listing)

    def test_master_and_pointers(self):
        trace = Trace(ORI)
        self.assertEqual(trace.word(0x746), 0xFC8D)
        self.assertEqual(trace.mem[0x78F], 0x18)
        addresses = [t.address for t in build_xdf.tables(ORI) if t.address != 0xCD00]
        self.assertEqual(addresses, [trace.word(0x5D8 + 2*i) for i in range(143)])

    def test_checksum_flags(self):
        repaired = checksum.corrected(MOD)
        self.assertEqual([i for i in range(65536) if MOD[i] != repaired[i]], [0xD598, 0xD599])
        self.assertEqual(repaired[0xD598:0xD59A], b"\x54\x07")
        self.assertEqual(checksum.corrected(ORI), ORI)
        self.assertEqual(checksum.corrected(repaired), repaired)
        for buf, status in [(ORI, 0), (MOD, 2), (repaired, 0)]:
            trace = Trace(buf)
            trace.run(0x5797, 0x57E3)
            self.assertEqual(trace.mem[0xD32], status)
            self.assertEqual(all(c.valid for c in checksum.audit(buf)), status == 0)

    def test_speed(self):
        trace = Trace(ORI)
        for period in (100, 154, 625, 1000, 1300, 2404):
            trace.write(0x6C, period, 2)
            trace.run(0x5AB3, 0x5AE2)
            expected = min(8191, 1000000 // period)
            self.assertEqual(trace.word(0x9A), expected)
            self.assertEqual(trace.mem[0x9D], expected // 32)

    def test_layout_guard(self):
        for addr in [0x4000, 0xD0C6, 0xFC9C, 0xFD54]:
            changed = bytearray(ORI)
            changed[addr] ^= 1
            with self.assertRaises(ValueError):
                checksum.corrected(changed)

    def test_selection_and_interpolation(self):
        for data in ORI, MOD:
            trace = Trace(data)
            for phase, fault, pos in [(4, 0, 0xD32C), (0, 0, 0xD3F0), (4, 64, 0xD3F0)]:
                trace.mem[0xC9], trace.mem[0xCFA] = phase, fault
                for load in [0, *data[0xD0FF:0xD10B], 45, 99, 255]:
                    for speed in [0, *data[0xD10C:0xD11C], 29, 98, 255]:
                        trace.mem[0xA1], trace.mem[0x9D] = load, speed
                        trace.run(0xC349, 0xC389)
                        self.assertEqual(trace.mem[0x2D6], interpolate(data, pos, load, speed))

    def test_correction(self):
        for data in ORI, MOD:
            trace = Trace(data)
            for load in [0, *data[0xD11D:0xD123], 48, 255]:
                for speed in [0, *data[0xD124:0xD12A], 70, 255]:
                    trace.mem[0xA1], trace.mem[0x9D] = load, speed
                    raw = interpolate(data, 0xD4B4, load, speed)
                    for weight in [0, 93, 255]:
                        trace.mem[0x30E] = weight
                        trace.run(0xC4EC, 0xC524)
                        self.assertEqual(trace.word(0x30C), 0x8000 - (128 - raw)*weight)
                        trace.mem[0xB9], trace.mem[0xBB] = 2, 8
                        trace.mem[0x69] = 100
                        trace.run(0x64E6, 0x6529)
                        self.assertEqual(trace.mem[0x69], 100 - ((128-raw)*weight + 255)//256)

    def test_temperature_and_recovery(self):
        trace = Trace(ORI)
        for coolant, weight in [(0, 93), (111, 174), (163, 255), (175, 85), (197, 0)]:
            trace.mem[0x23E] = coolant
            trace.run(0xB20A, 0xB228)
            self.assertEqual(trace.mem[0x30E], weight)
        trace.mem[0xB9] = 2
        trace.write(0x30C, 0x7F80, 2)
        trace.run(0x64E6, 0x6529)
        self.assertEqual(trace.word(0x30C), 0x7FC4)
        trace.run(0x64E6, 0x6529)
        self.assertEqual(trace.word(0x30C), 0x8000)
        self.assertFalse(trace.mem[0xB9] & 2)


if __name__ == "__main__":
    unittest.main()
