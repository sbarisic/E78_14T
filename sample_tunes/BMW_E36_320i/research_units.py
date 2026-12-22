"""Generate an optional, explicitly estimated physical-unit view of MS40.1 5112.

The normal XDF and both archive images are inputs only. See SCALING.md.
"""
import argparse
import math
import xml.etree.ElementTree as ET

import build_xdf as base
from checksum import u16

OUT = base.XDF.with_name(base.XDF.stem + "_ESTIMATES.xdf")
SPARK = 0.375
ZERO = 63
MS = 0.004
ADC = 5 / 256
# Through-origin fit to the hypothesized nominal voltage grid. Independent of
# 80C196 ADC scaling because the value arrives from shared memory at 01AE.
BATTERY = 0.1007
ECT_AXES = {0xD12A, 0xD131, 0xD138, 0xD5F2, 0xD63A, 0xD67E, 0xD96C,
            0xD982, 0xDA94, 0xDA9A}
IAT_AXES = {0xD040, 0xD144, 0xD992}
# Nominal NTC model from the centers of the Equiptech resistance bands.
R25, R80 = 5020, 629.5
BETA = math.log(R25/R80) / (1/298.15 - 1/353.15)
R20 = R25 * math.exp(BETA*(1/293.15 - 1/298.15))
PULLUP = R20 * (5/3 - 1)


def coolant(rom, code):
    if not 16 <= code <= 251:
        raise ValueError("Outside the ordinary CEF2/CEF3 coolant range")
    ticks = u16(rom, 0x2BC2 + 2*code)
    return (ticks - 1125)*0.1024 - 48


def intake(code):
    if not 0 < code < 255:
        raise ValueError("No IAT estimate at an ADC rail")
    resistance = PULLUP*code / (256-code)
    return 1/(1/298.15 + math.log(resistance/R25)/BETA) - 273.15


def axis_conversion(rom, axis):
    if axis in ECT_AXES:
        return "est. coolant deg C", lambda x: round(coolant(rom, x), 1)
    if axis in IAT_AXES:
        return "est. intake deg C", lambda x: round(intake(x), 1)
    if axis == 0xD050:
        return "est. battery V", lambda x: round(x*BATTERY, 2)
    if axis == 0xD602:
        return "est. pulse ms", lambda x: round(x*MS, 3)
    if axis == 0xCF65:
        return "est. V above TPS baseline", lambda x: round(x*ADC, 3)
    return None


# Scale relative to the stored integer, never the existing displayed value.
# Key -> units, step, zero in stored units, decimal places.
SCALES = {
    **{p: ("deg BTDC", SPARK, ZERO, 3) for p in (0xD32C, 0xD3F0, 0xDB8A, 0xDA50)},
    **{p: ("deg change", SPARK, 128, 3) for p in (0xD4B4, 0xDD98, 0xD846)},
    **{p: ("deg component", SPARK, 128, 3) for p in (0xD504, 0xD568)},
    0xD0C2: ("deg offset", SPARK, 0, 3),
    **{p: ("deg magnitude", SPARK, 0, 3)
       for p in (0xCF1C, 0xCF1F, 0xCF20, 0xCF21, 0xCF22)},
    0xE196: ("deg/sample", SPARK/256, 0, 5),
    0xD8FE: ("deg/pass", SPARK/256, 0, 5),
    **{p: ("ms", MS, 0, 3) for p in (0xD196, 0xDA0E, 0xDA3C, 0xCE14, 0xCEE2)},
    0xD0B8: ("ms", MS*8, 0, 3),
    0xD4EA: ("V above TPS baseline", ADC, 0, 4),
}


def set_units(node, text):
    units = node.find("units")
    if units is None:
        units = ET.Element("units")
        node.insert(1, units)
    units.text = text


def set_scale(node, pos):
    unit, scale, zero, places = SCALES[pos]
    top = 128 if pos == 0xD4B4 else 2**int(node.find("EMBEDDEDDATA").get("mmedelementsizebits"))-1
    equation = f"X*{scale}" + (f"-{zero*scale}" if zero else "")
    node.find("MATH").set("equation", equation)
    set_units(node, "est. " + unit)
    node.find("decimalpl").text = str(places)
    node.find("min").text = str(-zero*scale if zero else 0)
    node.find("max").text = str((top-zero)*scale)
    return f"Estimated {unit} = {equation} from stored X."


def generate():
    rom, mod = base.image("ori"), base.image("Mod")
    tables = list(base.tables(rom))
    source = base.definition(tables, rom, mod)
    base.verify(source, tables, rom, mod)
    base.require(base.XDF.read_text(encoding="utf-8") == source.decode(),
                 "Regenerate or review the standard XDF first")
    root = ET.fromstring(source)
    header = root.find("XDFHEADER")
    header.find("deftitle").text = "ESTIMATES ONLY - MS40.1 5112 - research"
    header.find("description").text = (
        "UNVERIFIED conversions. For comparison only. See SCALING.md. "
        "Use the standard definition for confirmed internal units. " + header.findtext("description"))
    indexed = {t.address: t for t in tables}
    seen = set()
    for item in root:
        if item.tag == "XDFHEADER":
            continue
        pos = int(item.get("uniqueid"), 0)
        notes = []
        if item.tag == "XDFTABLE":
            table = indexed[pos]
            for key, axis in (("x", table.x), ("y", table.y)):
                conversion = axis_conversion(rom, axis.address)
                if conversion is None:
                    continue
                unit, convert = conversion
                node = item.find(f"XDFAXIS[@id='{key}']")
                set_units(node, unit)
                labels = node.findall("LABEL")
                values = [convert(v) for v in axis.values]
                base.require(len(values) == len(labels) == len(set(values)),
                             f"Missing or ambiguous labels at {pos:04X}")
                for label, value in zip(labels, values):
                    label.set("value", str(value))
                notes.append(f"{key.upper()} in {unit}. Raw grid " + ", ".join(map(str, axis.values)) + ".")
        if pos in SCALES:
            target = item.find("XDFAXIS[@id='z']") if item.tag == "XDFTABLE" else item
            notes.append(set_scale(target, pos))
            seen.add(pos)
        if pos == 0xDA3C:
            item.find("title").text = "0xDA3C Initial injection base by coolant - 6x1 U16"
            notes.append("9DC8 reads this word curve to 04E6. 9E2E applies corrections "
                         "and 9E5E adds the voltage offset before the 01DF/01E1 buffer.")
        if pos in (0xD504, 0xD568):
            notes.append("For the stock cell range with RA8.1 set, 640B applies the "
                         "sum of the two centered components only when negative. "
                         "The enrichment path still uses the original bytes.")
        if pos in (0xD704, 0xD70E):
            notes.append(f"Archive CEFB switch point about {coolant(rom, rom[0xCEFB]):.1f} deg C.")
        if pos in (0xCEF4, 0xCEE5, 0xCEE7):
            notes.append(f"Stored ADC code retained. Archive value {rom[pos]} is about "
                         f"{coolant(rom, rom[pos]):.1f} deg C. Lower code means hotter.")
        if notes:
            item.find("title").text = f"0x{pos:04X} [EST] " + item.findtext("title").split(" ", 1)[1]
            item.find("description").text = (
                "Research estimate only. " + " ".join(notes) +
                " Standard definition notes in original units follow. " + item.findtext("description"))
    base.require(seen == SCALES.keys(), "Missing scaled fields")
    ET.indent(root)
    return ET.tostring(root, encoding="utf-8") + b"\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    output = generate()
    if args.check:
        base.require(OUT.read_text(encoding="utf-8") == output.decode(), "Research XDF out of date")
    else:
        OUT.write_bytes(output)
    print(f"{OUT.name} - {len(SCALES)} value conversions, "
          f"{output.count(b'[EST]')} annotated entries. Estimates only.")


if __name__ == "__main__":
    main()
