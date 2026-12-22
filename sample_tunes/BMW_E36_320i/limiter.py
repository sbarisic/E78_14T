"""MS40.1 5112 request experiment. No image output or verified spark-only actuator."""
import argparse
from hashlib import sha256
from functools import lru_cache
from pathlib import Path

import checksum
import mcs96

START, END = 0xA056, 0xA0D4
LIMIT, GAP, RAPID, DELAY = 0xCE9D, 0xCEA1, 0xCEA2, 0xCDFE
BLOCK = ("Application disabled. 01D3 stage 6 is a shared request. 03B9 affects fueling "
         "and independent ignition suppression has not been established.")


def digest(data):
    return sha256(data).hexdigest()


def inspect(data):
    checks = checksum.audit(data)
    bad = [f"{c.end:04X}" for c in checks if not c.valid]
    if bad:
        raise ValueError("Checksum mismatch at " + ", ".join(bad))
    return (f"5112 layout, {len(checks)} checks valid, SHA-256 {digest(data)}\n"
            f"Normal {32*data[LIMIT]} rpm, hysteresis {32*data[GAP]} rpm, "
            f"delay {checksum.u16(data, DELAY)} counts, rapid {32*data[RAPID]} rpm")


def compare_reads(first, second):
    if first != second:
        raise ValueError("Reads differ. Preserve both and resolve the discrepancy.")
    report = inspect(first)
    if digest(first) != checksum.ORI_HASH:
        raise ValueError("Matching reads differ from the supported ORI. Review calibration first.")
    return report


@lru_cache(maxsize=1)
def controller(ref):
    """Relocate only the selector. The common reset/recovery and output routines stay stock."""
    if digest(ref) != checksum.ORI_HASH:
        raise ValueError("Expected the exact archived 5112 ORI, without any prior edits")
    code = mcs96.walk(ref, strict=True)
    for p, inst in code.items():
        if not START <= p < END and inst.target and START < inst.target < END:
            raise ValueError("External branch into the selector")
    # Replace ten leading NOPs with the selector, shortening two indexed loads.
    # Relative internal branches retain their displacement except for moved targets.
    buf = bytearray(ref[0xA060:0xA0B2])
    for old, dest in ((0xA07D, 0xA0AE), (0xA090, 0xA0B4), (0xA093, 0xA0B4),
                      (0xA0B0, END)):
        off = code[old].end - 0xA060
        buf[off-1] = dest - (START + off)
    for old in (0xA0A5, 0xA0AD):
        off = code[old].end - 0xA060
        buf[off-2:off] = ((code[old].target - START - off) & 65535).to_bytes(2, "little")
    buf.extend(bytes.fromhex(
        "b384586c 2026 "  # A0A8 reduced -> A0D4
        "b384596c 2020 "  # A0AE alternate -> A0D4
        "b384576c "       # A0B4 normal only, load CE9D
        "986c9d db0f "    # >= limit -> A0CC
        "30bb14 "         # inactive -> A0D4
        "5b845b6c68 "     # R68 = limit - CEA1 (preflight rejects wrap)
        "98689d d30a "    # below release -> stock low-speed reset and recovery
        "20ea "           # in band -> A1B6 without consuming delay
        "9103bb b1066a "  # A0CC mark active and request stage 6
        "20cd"))          # -> A1A1, combine, reload CDFE and clear RA4.6
    if len(buf) != END-START:
        raise ValueError("Selector length changed")
    return bytes(buf)


def trial(base, rpm=6592, gap=None, delay=None):
    """Apply the request experiment to a copy in RAM. Never export as a tune."""
    replacement = controller(bytes(base))
    spans = checksum.layout(base)
    gap = 32*base[GAP] if gap is None else gap
    delay = checksum.u16(base, DELAY) if delay is None else delay
    if rpm % 32 or gap % 32 or not 0 <= gap < rpm or not 0 <= delay <= 65535:
        raise ValueError("Use 32 rpm bins, a smaller nonnegative gap and a 16-bit delay")
    # The unmodified recovery path first compares CEA2. Keep the release region
    # below rapid escalation and the hold band above the stock low-speed reset.
    if rpm > 32*base[RAPID] or rpm-gap <= 32*base[0xCEBD]:
        raise ValueError("Outside the tested reset/rapid threshold envelope")
    buf = bytearray(base)
    buf[START:END] = replacement
    buf[LIMIT], buf[GAP] = rpm//32, gap//32
    buf[DELAY:DELAY+2] = delay.to_bytes(2, "little")
    # The calibration-only checksum tool still rejects ALL program edits.
    for lo, hi in spans:
        buf[hi:hi+2] = (sum(buf[lo:hi]) & 65535).to_bytes(2, "little")
    mcs96.walk(bytes(buf), strict=True)
    return bytes(buf)


def verify(base, candidate, **options):
    expected = trial(base, **options)
    if candidate != expected:
        raise ValueError("Unknown, partial or subsequently edited trial. Refusing operation.")
    for lo, hi in checksum.layout(base):
        if checksum.u16(candidate, hi) != (sum(candidate[lo:hi]) & 65535):
            raise ValueError(f"Trial checksum mismatch at {hi:04X}")


def remove(base, candidate, **options):
    verify(base, candidate, **options)
    restored = bytearray(candidate)
    for pos, original in enumerate(base):
        if original != candidate[pos]:
            restored[pos] = original
    compare_reads(base, restored)
    return bytes(restored)


def preview(base, **options):
    buf = trial(base, **options)
    restored = remove(base, buf, **options)
    print("In-memory request experiment only. No output file.")
    print(f"Normal {32*buf[LIMIT]} rpm, release below {32*(buf[LIMIT]-buf[GAP])} rpm, "
          f"delay {checksum.u16(buf, DELAY)} counts")
    for p, (old, new) in enumerate(zip(base, buf)):
        if old != new:
            print(f"{p:04X}  {old:02X} -> {new:02X}")
    print(f"Verified trial {digest(buf)}\nRestored {digest(restored)}")
    print(BLOCK)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    sub.add_parser("inspect").add_argument("image", type=Path)
    for action in ("compare-reads", "apply"):
        cmd = sub.add_parser(action)
        cmd.add_argument("first", type=Path)
        cmd.add_argument("second", type=Path)
    for action in ("preview", "verify", "remove"):
        cmd = sub.add_parser(action, help="In-memory only")
        cmd.add_argument("base", type=Path)
        if action != "preview":
            cmd.add_argument("candidate", type=Path)
        cmd.add_argument("--rpm", type=int, default=6592)
        cmd.add_argument("--gap", type=int, help="RPM, omitted uses the base value")
        cmd.add_argument("--delay", type=int, help="Counts, omitted uses the base value")
    args = parser.parse_args()
    if args.action == "inspect":
        print(inspect(args.image.read_bytes()))
    elif args.action in ("compare-reads", "apply"):
        if args.first.samefile(args.second):
            raise ValueError("Supply two distinct independently acquired files")
        print(compare_reads(args.first.read_bytes(), args.second.read_bytes()))
        if args.action == "apply":
            raise ValueError(BLOCK)
    else:
        base = args.base.read_bytes()
        options = dict(rpm=args.rpm, gap=args.gap, delay=args.delay)
        if args.action == "preview":
            preview(base, **options)
        elif args.action == "verify":
            verify(base, args.candidate.read_bytes(), **options)
            print("Exact request experiment verified. " + BLOCK)
        else:
            restored = remove(base, args.candidate.read_bytes(), **options)
            print("In-memory removal verified. Restored SHA-256 " + digest(restored))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        raise SystemExit(str(error))
