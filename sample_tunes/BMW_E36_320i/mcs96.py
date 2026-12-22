"""Small 80C196KB listing tool for the 64 KiB MS40.1 image. Intel destination first."""
from dataclasses import dataclass
import re
from pathlib import Path
import argparse

ROM = Path(__file__).with_name("Bmw 320 5wk9 002.ori")
ALU = ("AND ADD SUB MULU ANDB ADDB SUBB MULUB " * 2 +
       "OR XOR CMP DIVU ORB XORB CMPB DIVUB LD ADDC SUBC LDBZE LDB ADDCB SUBCB LDBSE "
       "ST STB PUSH POP").split()
COND = "JNST JNH JGT JNC JNVT JNV JGE JNE JST JH JLE JC JVT JV JLT JE".split()
SIMPLE = "RET ? PUSHF POPF PUSHA POPA IDLPD TRAP CLRC SETC DI EI CLRVT NOP ? RST".split()
LOW = ("SKIP CLR NOT NEG XCH DEC EXT INC SHR SHL SHRA ? SHRL SHLL SHRAL NORML "
       "? CLRB NOTB NEGB XCHB DECB EXTB INCB SHRB SHLB SHRAB ? ? ? ? ?").split()


@dataclass(frozen=True)
class Insn:
    pc: int
    raw: bytes
    op: str
    args: tuple
    target: int = None

    @property
    def end(self):
        return self.pc + len(self.raw)

    def __str__(self):
        return f"{self.pc:04X}  {self.raw.hex(' '):20} {self.op:6} {', '.join(self.args)}".rstrip()


def decode(d, pc):
    i = pc

    def take(n=1, signed=False):
        nonlocal i
        i += n
        return int.from_bytes(d[i-n:i], "little", signed=signed)

    def reg(r):
        return f"R{r:02X}"

    def rel(n):
        off = take(n, True)
        return (i + off) & 65535

    op = take()
    signed = op == 0xFE
    if signed:
        op = take()
        if op & 0xEC not in (0x4C, 0x6C, 0x8C):
            raise ValueError(f"Bad signed prefix at {pc:04X}")
    dest = None
    args = []
    if op < 0x20:
        name = LOW[op]
        v = take()
        if op == 0:
            args = [f"#{v:02X}"]
        elif op in (4, 0x14, 0x0F):
            args = [reg(take()), reg(v)]
        elif op & 8:
            args = [reg(take()), reg(v) if v >= 32 else f"#{v:02X}"]
        else:
            args = [reg(v)]
    elif op < 0x30:
        name = "SJMP" if op < 0x28 else "SCALL"
        offset = ((op & 7) << 8) | take()
        dest = (i + (offset ^ 1024) - 1024) & 65535
    elif op < 0x40:
        name = "JBS" if op & 8 else "JBC"
        args = [f"{reg(take())}.{op & 7}"]
        dest = rel(1)
    elif op in (0xC1, 0xC5, 0xCD):
        name = {0xC1: "BMOV", 0xC5: "CMPL", 0xCD: "BMOVI"}[op]
        args = [reg(take()), reg(take())][::-1]
    elif op < 0xD0:
        name = ALU[(op - 0x40) // 4]
        if signed:
            name = name.replace("U", "", 1) if name.startswith("DIV") else name.replace("MULU", "MUL")
        mode = op & 3
        if mode == 0:
            src = reg(take())
        elif mode == 1:
            size = 1 if op & 16 or op == 0xAD else 2
            src = f"#{take(size):0{size*2}X}"
        elif mode == 2:
            r = take()
            src = f"[{reg(r & 254)}]" + ("+" if r & 1 else "")
        else:
            r = take()
            off = take(2) if r & 1 else take(1, True)
            src = f"[{off & 65535:04X}]" if r < 2 else f"[{reg(r & 254)}{off:+03X}]"
        args = [src] + [reg(take()) for _ in range(2 if op < 0x60 else int(op < 0xC8))]
        if name not in ("ST", "STB"):
            args.reverse()
    elif op < 0xE0:
        name = COND[op & 15]
        dest = rel(1)
    elif op in (0xE0, 0xE1):
        name = "DJNZ" if op == 0xE0 else "DJNZW"
        args = [reg(take())]
        dest = rel(1)
    elif op == 0xE3:
        name = "BR"
        args = [f"[{reg(take())}]"]
    elif op in (0xE7, 0xEF):
        name = "LJMP" if op == 0xE7 else "LCALL"
        dest = rel(2)
    elif op >= 0xF0:
        name = SIMPLE[op & 15]
    else:
        name = "?"
    if name == "?":
        raise ValueError(f"Unknown opcode {op:02X} at {pc:04X}")
    if dest is not None:
        args.append(f"{dest:04X}")
    return Insn(pc, d[pc:i], name, tuple(args), dest)


def entrypoints(d):
    """Image-specific computed branches, scheduled tasks, and return continuations."""
    yield 0x2080
    yield 0xA21C  # R74 continuation at A216
    for i in [*range(0x2000, 0x2014, 2), *range(0x2030, 0x2040, 2)]:
        yield int.from_bytes(d[i:i+2], "little")
    for base, count in ((0x1C00, 8), (0x1D88, 8), (0x3276, 6), (0x33DE, 6),
                        (0x3BD4, 16), (0x3BF4, 52), (0x4254, 4), (0x696A, 6),
                        (0x6AB6, 6), (0x6CD8, 6), (0x8D16, 8), (0xA2E2, 6),
                        (0xBBAC, 2), (0xBBB0, 33)):
        for i in range(base, base + 2 * count, 2):
            yield int.from_bytes(d[i:i+2], "little")
    # LD R24,#task / ST queue,R24 and LD R90,#state / later BR [R90].
    for m in re.finditer(rb"\xa1(..)(?:\x24\xc3(?:\x51\x5e|\x57\x9e)\x04\x24|\x90)",
                         d[0x1C00:0xC528], re.S):
        yield int.from_bytes(m[1], "little")


def walk(d, roots=()):
    todo = [*entrypoints(d), *roots]
    code = {}
    while todo:
        pc = todo.pop()
        while 0x1C00 <= pc < 0xC52A and pc not in code:
            try:
                ins = decode(d, pc)
            except ValueError:
                break
            code[pc] = ins
            if ins.target is not None:
                todo.append(ins.target)
            if ins.op in ("RET", "BR", "RST", "LJMP", "SJMP"):
                break
            pc = ins.end
    return dict(sorted(code.items()))


NOTES = {
    0x2344: "R1A = 0x8000, R1B = 0x80",
    0x24DA: "Resolve active index. ORI and MOD both select FC90.",
    0x2501: "Copy four base pointers, then flatten ten directories into RAM at 05D8",
    0x2526: "Each directory starts with count followed by absolute table pointers",
    0x5380: "Y bracket: R80 row, R7C / R7E fraction, R82 bit 1 clamps",
    0x53B9: "X bracket: R81 column, R78 / R7A fraction, R83 width, R82 bit 0 clamps",
    0x54EE: "Y interpolation. Truncate magnitude before applying sign.",
    0x550A: "X interpolation",
    0x5551: "Byte lookup: R6E + R80 * R83 + R81, interpolate X then Y",
    0x558B: "Same brackets reused for little-endian word lookup",
    0x5789: "R6C = sum of bytes [R68, R6A) modulo 65536",
    0x5797: "Program check, 1C00 through C527",
    0x57B1: "Bit 4 of 078F (copied from CDA7) gates section checks",
    0x57B9: "15 checks: index first, then 14 section pointers",
    0x57E7: "Input points two bytes past section start. First word gives checksum address.",
    0x5800: "Subsequent section mismatch sets R76 bit 1",
    0x5811: "Locate active master directory",
    0x5A5A: "Read period and cylinder index from shared memory",
    0x5AB3: "1,000,000 / period, limited to 8191",
    0x5ACE: "R9D = floor(RPM / 32)",
    0x5B95: "Read one of two sample buffers",
    0x5BD5: "0296 = sample sum / count. R6A still holds sum.",
    0x5BFE: "Unfiltered load word",
    0x5DC1: "Phase measurement in sixteenths of a period",
    0x690D: "RA9 follows R9D after the hysteresis test",
    0x8C66: "Alternate low-speed ignition table DB8A via 069C, axes R9C and RA1",
    0xB753: "VANOS thresholds D704 and D70E referenced to RA9",
    0x5E28: "Second phase window center adds 66 counts",
    0x5E51: "RC9.2 marks second phase window",
    0x63AB: "Consume base ignition byte, follow mode-specific corrections",
    0x64E6: "Post-start correction gates",
    0x64F4: "Recovery adds 0x0044 per eligible pass up to 0x8000",
    0x650F: "Apply high byte minus 128 with saturation",
    0x6687: "Save limited result, complement upper byte for shared 012D",
    0x6717: "Per-cylinder diagnostic byte, cylinder 1 read at 47DA",
    0x8EA0: "Load bypass and filter selection",
    0x8F8A: "RA1 = high byte of RA0",
    0x92DD: "Start state, branch at 32 rpm",
    0x9373: "D4FC start duration curve, step lookup",
    0x938C: "Set RBB.3 and RB9.1, schedule task 14h",
    0x9BF1: "Queue C340",
    0x9C88: "Queue rev limiter task A056",
    0xA060: "Select entry threshold in R6C, 32 rpm per count",
    0xA099: "Interpolate CFEC via RAM pointer 05DE using R33",
    0xA0B2: "CE9E reduced entry",
    0xA0B9: "CE9F alternate entry",
    0xA0CF: "CE9D normal entry",
    0xA0D4: "Check for low-speed reset using CEBD",
    0xA112: "CEA2 rapid escalation bypasses delay while active",
    0xA119: "Subtract CEA1 with a floor of zero. Equal bin holds stage and timer.",
    0xA139: "Raise request 03B6 by one, limited to six",
    0xA152: "First recovery step bypasses delay",
    0xA17D: "Reload the 16-bit counter from CDFE",
    0xA184: "Decrement once, twice when RB6.3 is set",
    0xA196: "Inactive. Request stage 1 at or above the selected limit.",
    0xB0A7: "Combine requests and send the resulting stage to 01D3",
    0xB1D2: "Diagnostic ID 81, engine temperature",
    0xB20A: "D4DA coolant weight to 030E",
    0xB8EA: "Check command RC9.0 against observed state RC9.2 and invalid RC9.3",
    0xB93C: "Diagnostic ID 206, VANOS mechanics",
    0xC09F: "Call program and calibration checks",
    0xC1F8: "Task 14h: decrement post-start counter, queue C4EC while active",
    0xC349: "RPM bracket from B, shared with A and D196",
    0xC358: "Load bracket from B",
    0xC367: "Select B unless RC9.2 set and 0CFA.6 clear",
    0xC372: "0600 -> D32C, second cam window",
    0xC37C: "0602 -> D3F0, first window or fallback",
    0xC384: "Ignition base to 02D6",
    0xC389: "05FC -> D196. Separate word result to 034C.",
    0xC4EC: "0604 -> D4B4, RPM then load",
    0xC512: "030C = 0x8000 - ((128 - raw) & 255) * byte[030E]",
}

# End addresses are exclusive. Retain the selector, lookup, and checksum paths
# in the checked-in extract. The CLI can emit all reached instructions.
FOCUS = ((0x2344, 0x2348), (0x24DA, 0x24DF), (0x2501, 0x253B), (0x256C, 0x2581),
         (0x28F9, 0x2917), (0x3006, 0x3094),
         (0x47C4, 0x47ED), (0x4D9F, 0x4E12), (0x5380, 0x53F3), (0x54EE, 0x5526),
         (0x5473, 0x548D), (0x5526, 0x553A), (0x5551, 0x55D5),
         (0x5789, 0x5888), (0x5A5A, 0x5AE2), (0x5B95, 0x5C01),
         (0x5DB7, 0x5E81), (0x63AB, 0x647C), (0x64D9, 0x6550), (0x6687, 0x671F),
         (0x8EA0, 0x8F90), (0x92DD, 0x93A4), (0x9BF1, 0x9C04), (0xB1BE, 0xB228),
         (0x68FA, 0x6910), (0x8C66, 0x8C95), (0x9C9D, 0x9CB0), (0xA6C8, 0xA6F5),
         (0x9C87, 0x9C9A), (0xA056, 0xA1B9), (0xB0A7, 0xB106),
         (0xB72E, 0xB80A), (0xB8EA, 0xB959), (0xC09F, 0xC0A2), (0xC1F8, 0xC22E),
         (0xC340, 0xC3AA), (0xC4EC, 0xC527))


def listing(code, focus=False):
    yield "; Intel 80C196KB, MS40.1 5112. Hex operands, destination first, file offsets."
    prev = None
    for pos, ins in code.items():
        if focus and not any(lo <= pos < hi for lo, hi in FOCUS):
            continue
        if pos != prev:
            yield ""
        if pos in NOTES:
            yield "; " + NOTES[pos]
        yield str(ins)
        prev = ins.end


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("addresses", nargs="*", type=lambda s: int(s, 16))
    parser.add_argument("--focus", action="store_true", help="Only key routines")
    parser.add_argument("--output", type=Path, help="Write a UTF-8 listing")
    opts = parser.parse_args()
    lines = "\n".join(listing(walk(ROM.read_bytes(), opts.addresses), opts.focus)) + "\n"
    if opts.output:
        if opts.output.suffix.lower() != ".asm":
            parser.error("Choose an .asm output file")
        opts.output.write_bytes(lines.encode())
    else:
        print(lines, end="")
