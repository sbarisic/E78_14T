"""Audit MS40.1 5112 byte sums. Optionally correct a separate calibration copy."""
import argparse
from dataclasses import dataclass
from hashlib import sha256
from pathlib import Path

HERE = Path(__file__).resolve().parent
ORI = HERE / "Bmw 320 5wk9 002.ori"
MOD = HERE / "Bmw 320 5wk9 002.Mod"
ORI_HASH = "9da9f2e67b5df0a0cd121eeab616dec8fb3d0f7ffccee75f39c23ee4979b9968"


@dataclass(frozen=True)
class Check:
    start: int
    end: int
    stored: int
    computed: int

    @property
    def valid(self):
        return self.stored == self.computed


def u16(data, at):
    return int.from_bytes(data[at:at + 2], "little")


def layout(data):
    """Use only the original 5112 index layout. Never follow untrusted write offsets."""
    if len(data) != 65536:
        raise ValueError("Expected a complete 65536-byte image")
    ref = ORI.read_bytes()
    if sha256(ref).hexdigest() != ORI_HASH:
        raise ValueError("Missing or altered original reference")
    # Reject code/identity changes, other index generations and changed boundaries.
    if (data[:0xC52A] != ref[:0xC52A] or data[0xFCB0:] != ref[0xFCB0:]
            or data[0xE2DE:0xFCAE] != ref[0xE2DE:0xFCAE]):
        raise ValueError("Image is outside the supported 5112 calibration layout")
    starts = [0xFC8E] + [u16(ref, i) - 2 for i in range(0xFC90, 0xFCAC, 2)]
    # 579A checks the program separately. 57B9 iterates the index and 14 sections.
    ranges = [(0x1C00, 0xC528)]
    for start in starts:
        end = u16(ref, start)
        if u16(data, start) != end:
            raise ValueError(f"Changed section boundary at 0x{start:04X}")
        ranges.append((start, end))
    return ranges


def audit(data):
    # 5789 accumulates zero-extended bytes modulo 2^16, excluding the stored word.
    return [Check(lo, hi, u16(data, hi), sum(data[lo:hi]) & 0xFFFF)
            for lo, hi in layout(data)]


def corrected(data):
    result = bytearray(data)
    for check in audit(data):
        if not check.valid:
            result[check.end:check.end + 2] = check.computed.to_bytes(2, "little")
    if not all(c.valid for c in audit(result)):
        raise ValueError("Recheck failed")
    return bytes(result)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path, nargs="?", help="Default: audit both files")
    parser.add_argument("--out", type=Path, help="Write a new file, preserving all non-checksum bytes")
    args = parser.parse_args()
    if args.out and not args.file:
        parser.error("--out requires one input file")
    failed = False
    for path in [args.file] if args.file else [ORI, MOD]:
        data = path.read_bytes()
        checks = audit(data)
        print(f"{path.name}  {sum(c.valid for c in checks)}/{len(checks)} checks match")
        for c in checks:
            if not c.valid:
                print(f"  {c.start:04X}..{c.end-1:04X}  @{c.end:04X}  "
                      f"stored {c.stored:04X}, expected {c.computed:04X}")
                failed = True
        if args.out:
            result = corrected(data)
            with args.out.open("xb") as f:
                f.write(result)
            if args.out.read_bytes() != result:
                raise ValueError("Output verification failed")
            print(f"Verified {args.out}  SHA-256 {sha256(result).hexdigest()}")
    return int(failed and not args.out)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError) as exc:
        raise SystemExit(str(exc)) from exc
