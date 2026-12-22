"""Reproduce the MS40.1 comparison XDF from this specific ORI / MOD pair."""
import argparse
import hashlib
import re
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from pathlib import Path
from checksum import audit
from calibrations import FUEL, KNOCK, SPARK, MAPS, SCALARS

HERE = Path(__file__).resolve().parent
XDF = HERE / "BMW_E36_320i_MS40.1_5112.xdf"
IMAGES = {
    "ori": "9da9f2e67b5df0a0cd121eeab616dec8fb3d0f7ffccee75f39c23ee4979b9968",
    "Mod": "101dfbf7be5ced92def006e268737507e12cca2b15384d5ca40bae1fdd7c0ddf",
}
LIMIT_CURVE = 0xCFEC
LIMITER = {
    0xCE9D: ("Normal rev limit",
             "At or above this limit the ECU requests stage 1 of 6. While active, it adds "
             "one stage per pass at 6592 RPM or above (CEA2). With stock settings, it steps "
             "up on a timer at 6464 to 6591 RPM, holds the stage and timer at 6432 to 6463 RPM "
             "and steps down below 6432 RPM. Normal entry is 6496 RPM in both files. "
             "Other modes can select CE9E, CE9F or CFEC instead. See A0CF and A196. "
             "Changing this to 6592 does not create an immediate ignition cut. Nonzero "
             "combined stages can also bypass fuel corrections at 5F40."),
    0xCE9E: ("Reduced rev limit",
             "A0B2 selects this limit under specific fault or mode conditions. Stock 2496 RPM. "
             "It replaces the normal entry threshold and uses the same hysteresis."),
    0xCE9F: ("Alternate rev limit",
             "A0B9 selects this threshold when bit 6 of 0C78 or 0CFF is set, after higher "
             "priority checks. Stock 6496 RPM. Independent of CE9D even when both read alike."),
    0xCEA1: ("Release hysteresis",
             "A119 subtracts this gap from the selected limit, clamping at zero. Stock gap "
             "64 RPM. With the normal limit, 6432 to 6463 RPM holds the stage and timer. "
             "Below 6432 RPM the first decrease is immediate, then the delay applies. "
             "Shared across normal, alternate, reduced and fallback modes. Holding across "
             "the entire gap is experimental and unavailable on the factory program."),
    0xCEA2: ("Rapid escalation threshold",
             "A112 bypasses the stage delay at or above this absolute speed while limiting. "
             "The request rises by one stage per pass up to six. Stock 6592 RPM. "
             "Entry still uses the selected limit."),
    0xCDFE: ("Stage delay reload",
             "A17D and A1A9 reload this unsigned little-endian word after a stage change. "
             "Stock 14 counts. A184 consumes two counts per pass when RB6.3 is set, otherwise "
             "one. The next eligible pass after zero changes the stage. No fixed ms conversion."),
}
FOCUS = {
    LIMIT_CURVE: "Fallback rev limit by R33",
    0xD32C: "Base ignition A - VANOS shifted",
    0xD3F0: "Base ignition B - VANOS rest or fallback",
    0xD4B4: "Post-start ignition correction",
    0xD4DA: "Post-start correction weight",
    0xD4FC: "Post-start duration counter high byte",
    0xD704: "VANOS load threshold - cooler",
    0xD70E: "VANOS load threshold - warmer",
    0xDA50: "Start ignition curve",
    0xDB8A: "Low-speed ignition",
    0xCD00: "Padding changes (comparison only)",
}
DETAILS = {
    LIMIT_CURVE: "A099 interpolates an alternate entry limit using raw R33. "
                 "Stock outputs are 1504, 3488 and 6016 RPM. Use multiples of 32 RPM. "
                 "The same hysteresis, stage delay and rapid escalation settings apply.",
    0xD32C: "C367 selects A when RC9.2 is set and 0CFA.6 is clear. "
            "Output to 02D6. Raw timing counts, absolute BTDC offset unverified.",
    0xD3F0: "C367 selects B when RC9.2 is clear or 0CFA.6 is set. "
            "Output to 02D6. Raw timing counts, absolute BTDC offset unverified.",
    0xD4B4: "C4EC. Display = raw - 128 before coolant weighting. Zero is neutral. "
            "Negative values retard. Raw above 128 wraps in the ECU. See D4DA and D4FC.",
    0xD4FC: "936E. Coolant step lookup to 04F5. Task 14h subtracts 10 from word "
            "04F4 each pass. Time per pass unverified.",
    0xD704: "B753. If raw coolant code > byte[CEFB] (cooler), compare load against this curve. "
            "RA9 follows RPM with hysteresis. Other enable gates also apply.",
    0xD70E: "B78B. If raw coolant code <= byte[CEFB] (warmer), use this load threshold. "
            "RA9 follows RPM with hysteresis. Other enable gates also apply.",
    0xDA50: "A6C8 uses R9C speed and writes 02D6. Raw timing counts.",
    0xDB8A: "8C66 uses the finer R9C speed axis and RA1 load. Alternate output to 02D6.",
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def image(ext):
    data = (HERE / f"Bmw 320 5wk9 002.{ext}").read_bytes()
    require(hashlib.sha256(data).hexdigest() == IMAGES[ext], f"Unexpected {ext} image")
    return data


def word(data, pos):
    return int.from_bytes(data[pos:pos + 2], "little")


@dataclass(frozen=True)
class Axis:
    address: int
    values: tuple


@dataclass(frozen=True)
class Table:
    group: int
    address: int
    width: int
    x: Axis
    y: Axis

    @property
    def end(self):
        return self.address + self.width * len(self.x.values) * len(self.y.values)


SINGLE = Axis(0, (0,))


def read_axis(data, pos, end):
    count = data[pos]
    # Word axes use a 16-bit count. Byte axes can have one alignment byte.
    if end - pos == 2 + 2 * count:
        require(data[pos + 1] == 0, f"Bad axis count at {pos:04X}")
        values = tuple(word(data, i) for i in range(pos + 2, end, 2))
    else:
        require(end - pos in (count + 1, count + 2), f"Axis size at {pos:04X}")
        values = tuple(data[pos + 1:pos + 1 + count])
    require(count and sorted(values) == list(values), f"Axis order at {pos:04X}")
    return Axis(pos, values)


def read_group(data, start, end):
    count = word(data, start + 2)
    lo = start + 4 + 2 * count
    addresses = [word(data, i) for i in range(start + 4, lo, 2)]
    require(addresses == sorted(set(addresses)) and lo < addresses[0] < addresses[-1] < end,
            f"Bad directory at {start:04X}")

    # A curve has one pointer before its cells, a surface has two (X then Y).
    refs = []
    for pos in addresses:
        last = word(data, pos - 2)
        first = word(data, pos - 4)
        require(lo <= last < addresses[0], f"Missing axis at {pos:04X}")
        refs.append((first, last) if lo <= first < addresses[0] else (last,))
    headers = [pos - 2 * len(ref) for pos, ref in zip(addresses, refs)]
    keys = sorted({q for ref in refs for q in ref})
    require(keys[0] == lo and keys[-1] < headers[0], f"Axis bounds at {start:04X}")
    axes = {q: read_axis(data, q, stop)
            for q, stop in zip(keys, keys[1:] + [headers[0]])}

    for pos, ref, stop in zip(addresses, refs, headers[1:] + [end]):
        x = axes[ref[0]]
        y = axes[ref[1]] if len(ref) == 2 else SINGLE
        cells = len(x.values) * len(y.values)
        size = stop - pos
        require(size in (cells + cells % 2, 2 * cells), f"Payload size at {pos:04X}")
        yield Table(start, pos, 2 if size == 2 * cells else 1, x, y)


def tables(data):
    # The master index points to each count field, two bytes after its section start.
    starts = [word(data, i) - 2 for i in range(0xFC98, 0xFCAC, 2)]
    for start, next_start in zip(starts, starts[1:] + [word(data, 0xFCAC)]):
        end = word(data, start)
        require(end + 2 == next_start, f"Section boundary at {start:04X}")
        yield from read_group(data, start, end)
    yield Table(0xD0C6, 0xCD00, 1, Axis(0, tuple(range(13))), SINGLE)


def sums(data):
    return [(s.start, s.stored, s.computed) for s in audit(data) if not s.valid]


def field(parent, tag, value):
    ET.SubElement(parent, tag).text = str(value)


def math_node(axis, equation="X"):
    ET.SubElement(ET.SubElement(axis, "MATH", equation=equation), "VAR", id="X")


def display(axis):
    axes = {0xD050: "Battery raw", 0xD602: "Pulse counts", 0xD144: "Intake temp raw",
            0xD992: "Intake temp raw", 0xD974: "Counter 037C", 0xD988: "Counter 037C",
            0xDC3C: "Index 02A6", 0xDD74: "Held load RAA", 0xD641: "Change 02D1",
            0xD68C: "Product high byte"}
    if axis.address == 0xD64B:
        return "% duration remaining", tuple(round(v*100/256, 2) for v in axis.values)
    if axis.address in axes:
        return axes[axis.address], axis.values
    if axis.address == 0xCF65:
        return "R33 raw", axis.values
    if axis.address in (0xD10B, 0xD123, 0xD610, 0xD065, 0xD5FB, 0xD663, 0xDC27, 0xDD66, 0xDD78,
                        0xD635, 0xD687, 0xD674, 0xD698):
        return "RPM", tuple(v * 32 for v in axis.values)
    if axis.address in (0xD968, 0xDACD):
        return "RPM", tuple(v * 8 for v in axis.values)
    if axis.address in (0xD0FE, 0xD11C, 0xDAC8, 0xD13D, 0xD65C, 0xDC20, 0xDD6F, 0xD630):
        return "Load (RA1)", axis.values
    if axis.address in (0xD12A, 0xD131, 0xD138, 0xD5F2, 0xD96C, 0xD982, 0xD63A, 0xDA9A):
        return "Coolant raw", axis.values
    return "", axis.values


def limiter_constants(root, category):
    for pos, (title, desc) in LIMITER.items():
        delay = pos == 0xCDFE
        node = ET.SubElement(root, "XDFCONSTANT", uniqueid=hex(pos))
        field(node, "title", f"0x{pos:04X} {title}")
        field(node, "description", desc if delay else desc + " Resolution is 32 RPM per count.")
        ET.SubElement(node, "CATEGORYMEM", index="0", category=category)
        ET.SubElement(node, "EMBEDDEDDATA", mmedaddress=f"0x{pos:04X}",
                      mmedtypeflags="0x02" if delay else "0x00",
                      mmedelementsizebits="16" if delay else "8")
        field(node, "units", "counts" if delay else "RPM")
        field(node, "outputtype", 1)
        field(node, "datatype", 0)
        field(node, "unittype", 0)
        field(node, "decimalpl", 0)
        field(node, "min", 0)
        field(node, "max", 65535 if delay else 8160)
        ET.SubElement(node, "DALINK", index="0")
        math_node(node, "X" if delay else "X*32")


def linear_scale(equation):
    """Only positive linear conversions used by this XDF, with an optional bias."""
    number_pattern = r"[0-9]+(?:[.][0-9]+)?"
    match = re.fullmatch(rf"X(?:([*/])({number_pattern}))?([+-]{number_pattern})?", equation)
    require(match is not None, f"Unsupported display equation {equation}")
    op, number, bias = match.groups()
    value = float(number or 1)
    require(value > 0, "Display scale must be positive")
    offset = float(bias) if bias and "." in bias else int(bias or 0)
    return (1/value if op == "/" else value), offset


def scaled_output(node, setting):
    scale, lo = linear_scale(setting.equation)
    hi = lo + scale*(256**setting.width-1)
    # Keep whole units integral. For fine steps show enough digits to distinguish
    # neighboring stored values. Only the label is rounded, never the equation.
    decimals = 0 if scale.is_integer() else 4 if scale < 0.01 else 2
    if hi.is_integer():
        hi = int(hi)
    for tag, val in (("units", setting.units), ("decimalpl", decimals),
                     ("min", lo), ("max", hi), ("outputtype", 1)):
        field(node, tag, val)
    if node.tag == "XDFCONSTANT":
        ET.SubElement(node, "DALINK", index="0")
    math_node(node, setting.equation)


def definition(entries, ori, mod):
    root = ET.Element("XDFFORMAT", version="1.50")
    hdr = ET.SubElement(root, "XDFHEADER")
    field(hdr, "flags", "0x1")
    field(hdr, "fileversion", "0.5")
    field(hdr, "deftitle", "BMW E36 320i Siemens MS40.1 - 1738775 / 5112")
    field(hdr, "description", "MS4001644090293. Factory firmware. Static labels. Internal slot numbers "
          "are not physical cylinder numbers. Knock and fueling changes require independent validation. "
          "The supplied MOD has a section sum mismatch at 0xD598. No checksum correction.")
    field(hdr, "baseoffset", 0)
    ET.SubElement(hdr, "DEFAULTS", datasizeinbits="8", sigdigits="2", outputtype="1",
                  signed="0", lsbfirst="0", float="0")
    ET.SubElement(hdr, "REGION", type="0xFFFFFFFF", startaddress="0x0", size="0x10000",
                  regionflags="0x0", name="Binary File", desc="Full 64 KiB flash")
    groups = sorted({t.group for t in entries}, key=lambda g: (g != 0xD0C6, g))
    for idx, group in enumerate(groups):
        name = "Changed tables and related data" if idx == 0 else f"Directory 0x{group:04X}"
        ET.SubElement(hdr, "CATEGORY", index=hex(idx), name=name)
    ET.SubElement(hdr, "CATEGORY", index=hex(len(groups)), name="Rev limiter")
    limit_category = str(len(groups) + 1)  # CATEGORYMEM uses one-based positions.
    limiter_constants(root, limit_category)
    categories = {}
    for name in (FUEL, KNOCK, SPARK):
        index = len(hdr.findall("CATEGORY"))
        ET.SubElement(hdr, "CATEGORY", index=hex(index), name=name)
        categories[name] = str(index+1)
    for pos, spec in SCALARS.items():
        node = ET.SubElement(root, "XDFCONSTANT", uniqueid=hex(pos))
        suffix = f" ({spec.units})" if "%" in spec.units else ""
        field(node, "title", f"0x{pos:04X} {spec.title}{suffix}")
        field(node, "description", spec.detail)
        ET.SubElement(node, "CATEGORYMEM", index="0", category=categories[spec.group])
        ET.SubElement(node, "EMBEDDEDDATA", mmedaddress=f"0x{pos:04X}",
                      mmedtypeflags="0x02" if spec.width == 2 else "0x00",
                      mmedelementsizebits=str(8*spec.width))
        field(node, "datatype", 0)
        field(node, "unittype", 0)
        scaled_output(node, spec)

    for t in sorted(entries, key=lambda t: (t.address not in FOCUS, t.address == 0xCD00, t.address)):
        pos = t.address
        cols, rows = len(t.x.values), len(t.y.values)
        bits = 8 * t.width
        spec = MAPS.get(pos)
        title = spec.title if spec else FOCUS.get(pos, "Curve" if rows == 1 else "Surface")
        if spec and "%" in spec.units:
            title += f" ({spec.units})"
        table = ET.SubElement(root, "XDFTABLE", uniqueid=hex(pos), flags="0x30")
        field(table, "title", f"0x{pos:04X} {title} - {cols}x{rows} U{bits}")
        delta = [y - x for x, y in zip(ori[pos:t.end], mod[pos:t.end]) if x != y]
        if pos == 0xCD00:
            desc = "Outside the table directories. The byte sum drops by 3188 here. Do not tune."
        else:
            refs = " ".join(f"{key}=0x{axis.address:04X}" for key, axis in
                            (("X", t.x), ("Y", t.y)) if axis.address)
            desc = f"Directory 0x{t.group:04X}. Breakpoint pointers {refs}. "
            desc += spec.detail if spec else DETAILS.get(pos, "Raw cells. Function unconfirmed.")
            if delta:
                desc += (f" MOD changes {len(delta)} cells. Raw delta {min(delta):+d} to "
                         f"{max(delta):+d}. Section sum mismatch in MOD.")
            if pos in (0xD32C, 0xD3F0):
                desc += " The paired MOD surfaces agree in 191 of 192 cells."
        field(table, "description", desc)
        category = limit_category if pos == LIMIT_CURVE else str(groups.index(t.group) + 1)
        if spec and pos != 0xD4DA:  # D4DA also belongs with the changed ignition tables.
            category = categories[spec.group]
        ET.SubElement(table, "CATEGORYMEM", index="0", category=category)
        if pos in (0xD32C, 0xD3F0, 0xD4B4, 0xD4DA, 0xD4FC, 0xDA50, 0xDB8A):
            ET.SubElement(table, "CATEGORYMEM", index="1", category=categories[SPARK])
        for key, axis in (("x", t.x), ("y", t.y)):
            node = ET.SubElement(table, "XDFAXIS", id=key, uniqueid="0x0")
            ET.SubElement(node, "EMBEDDEDDATA", mmedelementsizebits="8",
                          mmedmajorstridebits="0" if key == "x" else "-32", mmedminorstridebits="0")
            units, labels = display(axis)
            if units:
                field(node, "units", units)
            field(node, "indexcount", len(labels))
            field(node, "datatype", 0)
            field(node, "unittype", 0)
            ET.SubElement(node, "DALINK", index="0")
            for idx, value in enumerate(labels):
                ET.SubElement(node, "LABEL", index=str(idx), value=str(value))
            math_node(node)
        z = ET.SubElement(table, "XDFAXIS", id="z")
        ET.SubElement(z, "EMBEDDEDDATA", mmedtypeflags="0x02" if bits == 16 else "0x00",
                      mmedaddress=f"0x{pos:04X}", mmedelementsizebits=str(bits),
                      mmedrowcount=str(rows), mmedcolcount=str(cols),
                      mmedmajorstridebits="0", mmedminorstridebits="0")
        if spec:
            scaled_output(z, spec)
            continue
        if pos == LIMIT_CURVE:
            field(z, "units", "RPM")
        elif pos in (0xD32C, 0xD3F0, 0xD4B4, 0xDB8A, 0xDA50):
            field(z, "units", "delta counts" if pos == 0xD4B4 else "timing counts")
        field(z, "decimalpl", 0)
        field(z, "min", -128 if pos == 0xD4B4 else 0)
        field(z, "max", {0xD4B4: 0, LIMIT_CURVE: 8160}.get(pos, 2**bits - 1))
        field(z, "outputtype", 1)
        math_node(z, {0xD4B4: "X-128", LIMIT_CURVE: "X*32"}.get(pos, "X"))
    ET.indent(root)
    return ET.tostring(root, encoding="utf-8") + b"\n"


def verify_limiter(root, ori, mod):
    expected = {0xCE9D: (6496,), 0xCE9E: (2496,), 0xCE9F: (6496,), 0xCEA1: (64,),
                0xCEA2: (6592,), 0xCDFE: (14,), 0xCFEC: (1504, 3488, 6016)}
    categories = root.findall("XDFHEADER/CATEGORY")
    category = str(1 + [el.get("name") for el in categories].index("Rev limiter"))
    covered = set()
    for node in [root.find(f"XDFCONSTANT[@uniqueid='{hex(p)}']") for p in LIMITER] + [
            root.find("XDFTABLE[@uniqueid='0xcfec']")]:
        require(node is not None and node.find("CATEGORYMEM").get("category") == category
                and node.findtext("description"), "Limiter category or description missing")
        curve = node.tag == "XDFTABLE"
        value = node.find("XDFAXIS[@id='z']") if curve else node
        data = value.find("EMBEDDEDDATA")
        pos = int(data.get("mmedaddress"), 0)
        if curve:
            labels = node.findall("XDFAXIS[@id='x']/LABEL")
            require(pos == 0xCFEC and [int(v.get("value")) for v in labels] == [3, 11, 64],
                    "Fallback curve changed")
        size = 2 if pos == 0xCDFE else 1
        scale = 1 if size == 2 else 32
        require(int(data.get("mmedelementsizebits")) == size * 8 and
                int(data.get("mmedtypeflags"), 0) == (2 if size == 2 else 0) and
                value.findtext("units") == ("counts" if size == 2 else "RPM") and
                value.find("MATH").get("equation") == ("X" if size == 2 else "X*32"),
                f"Limiter encoding at {pos:04X}")
        values = expected.pop(pos)
        for buf in (ori, mod):
            actual = tuple(int.from_bytes(buf[i:i+size], "little") * scale
                           for i in range(pos, pos + size * len(values), size))
            require(actual == values, f"Limiter values at {pos:04X}")
        if not curve:  # Table spans are checked during the regular table walk.
            covered.update(range(pos, pos + size))
    require(not expected and len(covered) == 7, "Missing or overlapping limiter settings")
    return covered


def verify(xml, entries, ori, mod):
    root = ET.fromstring(xml)
    # Independent byte checks at known grid coordinates, including a 16-bit cell.
    samples = {
        0xD196: (12, 416, 322, 322),
        0xD32C: (42, 1216, 146, 158),
        0xD3F0: (42, 1504, 130, 176),
        0xD4B4: (74, 2336, -48, -33),
        0xD0B8: (118, 0, 184, 184),
        0xD318: (4000, 0, 14.0625, 14.0625),
        0xD4DA: (119, 0, 99.609375, 99.609375),
        0xDAEC: (151, 0, 664, 664),
        0xD4EA: (2496, 0, 143, 143),
        0xDD98: (92, 2176, -43, -43),
        0xDE58: (92, 2496, 231.25, 231.25),
        0xE196: (2496, 0, 29/256, 29/256),
    }
    remaining = {t.address: t for t in entries}
    require(len(remaining) == 144, "Directory count changed")
    covered = verify_limiter(root, ori, mod)
    ids = [node.get("uniqueid") for node in root if node.tag != "XDFHEADER"]
    require(len(ids) == len(set(ids)) == len(entries)+len(LIMITER)+len(SCALARS), "Invalid XDF IDs")
    cats = [el.get("name") for el in root.findall("XDFHEADER/CATEGORY")]
    for pos, spec in {**MAPS, **SCALARS}.items():
        scalar = pos in SCALARS
        tag = "XDFCONSTANT" if scalar else "XDFTABLE"
        node = root.find(f"{tag}[@uniqueid='{hex(pos)}']")
        require(node is not None and spec.detail in node.findtext("description")
                and spec.title in node.findtext("title")
                and str(1+cats.index(spec.group)) in
                {item.get("category") for item in node.findall("CATEGORYMEM")},
                f"Bad name, description or group at {pos:04X}")
        out = node if scalar else node.find("XDFAXIS[@id='z']")
        raw = out.find("EMBEDDEDDATA")
        require(int(raw.get("mmedaddress"), 0) == pos and
                int(raw.get("mmedelementsizebits")) == 8*spec.width and
                int(raw.get("mmedtypeflags"), 0) == 2*(spec.width-1) and
                out.findtext("units") == spec.units and
                out.find("MATH").get("equation") == spec.equation, f"Bad conversion at {pos:04X}")
        if scalar:
            span = range(pos, pos+spec.width)
            require(covered.isdisjoint(span) and pos+spec.width <= len(ori), f"Overlap at {pos:04X}")
            covered.update(span)
    changed = {}
    for node in root.findall("XDFTABLE"):
        x, y, z = node.findall("XDFAXIS")
        payload = z.find("EMBEDDEDDATA")
        pos = int(payload.get("mmedaddress"), 0)
        t = remaining.pop(pos)
        for key, axis, values, dim in (("x", x, display(t.x)[1], "mmedcolcount"),
                                       ("y", y, display(t.y)[1], "mmedrowcount")):
            labels = tuple(float(el.get("value")) for el in axis.findall("LABEL"))
            require(axis.get("id") == key and labels == values and
                    len(labels) == int(axis.findtext("indexcount")) == int(payload.get(dim)),
                    f"Labels or dimensions at {pos:04X}")
        require(int(payload.get("mmedelementsizebits")) == t.width * 8 and
                int(payload.get("mmedtypeflags"), 0) == (2 if t.width == 2 else 0),
                f"Encoding at {pos:04X}")
        if pos in samples:
            xval, yval, before, after = samples.pop(pos)
            col = int(x.find(f"LABEL[@value='{xval}']").get("index"))
            row = int(y.find(f"LABEL[@value='{yval}']").get("index"))
            offset = pos + t.width * (row * int(payload.get("mmedcolcount")) + col)
            pair = tuple(int.from_bytes(buf[offset:offset + t.width], "little") for buf in (ori, mod))
            scale, bias = linear_scale(z.find("MATH").get("equation"))
            pair = tuple(value*scale+bias for value in pair)
            require(pair == (before, after), f"Spot check at {pos:04X}")
        span = range(pos, t.end)
        require(t.end <= len(ori) and covered.isdisjoint(span), f"Bounds/overlap at {pos:04X}")
        covered.update(span)
        count = sum(ori[i] != mod[i] for i in span)
        if count:
            changed[pos] = count
    require(not remaining and not samples and
            changed == {0xCD00: 13, 0xD32C: 90, 0xD3F0: 171, 0xD4B4: 20},
            "Unexpected change distribution")
    require(sum(changed.values()) == sum(x != y for x, y in zip(ori, mod)), "Uncovered edits")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Check the existing XDF without writing")
    args = parser.parse_args()
    ori, mod = map(image, IMAGES)
    entries = list(tables(ori))
    require(entries == list(tables(mod)), "Different table layouts or axis values")
    require(sums(ori) == [] and sums(mod) == [(0xD0C6, 0xFAE0, 0x0754)], "Unexpected section sums")
    xml = definition(entries, ori, mod)
    verify(xml, entries, ori, mod)
    if args.check:
        require(XDF.read_text(encoding="utf-8") == xml.decode(), "XDF differs from generator")
    else:
        XDF.write_bytes(xml)
    print(f"Verified {len(LIMITER)+len(SCALARS)} constants, 143 tables and a padding view, "
          f"including {sum('%' in item.units for item in MAPS.values())} percentage tables. "
          "All 294 changed bytes covered once.")
    print("Including program sum: ORI 16/16, MOD 15/16. MOD at 0xD598 stores 0xFAE0, computed 0x0754.")


if __name__ == "__main__":
    main()
