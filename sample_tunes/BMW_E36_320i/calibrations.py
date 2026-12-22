"""MS40.1 5112 calibrations with traced consumers. Addresses are file offsets."""
from dataclasses import dataclass

FUEL = "Fueling"
KNOCK = "Knock control"
SPARK = "Ignition"

# Exact binary fractions. A single multiplication also gives TunerPro a
# straightforward inverse when the user edits a displayed percentage.
PCT32 = "X*3.125"
PCT64 = "X*1.5625"
PCT128 = "X*0.78125"
PCT256 = "X*0.390625"
PCT4096 = "X*0.0244140625"
PCT65536 = "X*0.00152587890625"


@dataclass(frozen=True)
class Setting:
    group: str
    title: str
    units: str
    detail: str
    equation: str = "X"
    width: int = 1


# The same step grid is shared by all three banks. Slots are ECU indices.
MAPS = {
    0xD4DA: Setting(SPARK, "Post-start correction weight", "% of correction",
        "B20A uses coolant to set 030E. C516 weights the magnitude of D4B4 by "
        "this percentage. The high byte rounds retard magnitude up to whole counts. "
        "Zero disables this contribution. Maximum weight is 255/256.", PCT256),
    0xDAEC: Setting(FUEL, "Start-state speed threshold", "RPM",
        "92EF and 9E09 use coolant to set 04DE. At 9446 the start-state check "
        "continues at 944F when fine speed R9C reaches this value. Otherwise it "
        "branches to 9538. Resolution is 8 RPM.", "X*8"),
    0xD846: Setting(FUEL, "Overrun request ramp target", "timing counts",
        "A4AC ramps 02E8 down to this target. Zero represents 0x8000, the neutral "
        "timing correction at 64BF. Reaching the target sets RC0.3 and requests "
        "stage 6. Higher targets can shorten the ramp. Angle scale unverified.", "X-128"),
    0xD8FE: Setting(FUEL, "Overrun request ramp decrement", "timing counts/pass",
        "5888 subtracts the RPM step from 02E8 with a floor at zero, doubled with "
        "RB6.3 set. A larger step reaches D846 earlier. One count equals 256 ramp units.",
        "X/256", width=2),
    0xD4EA: Setting(FUEL, "Full-load throttle threshold by RPM", "R33 raw",
        "528D subtracts 0C37 from R32 with a floor at zero. Above the initial CE56 gate, "
        "52C5 sets RC2.2 at or above this speed step. 968E then sets RB8.2. "
        "Higher values delay full-load recognition. Throttle angle conversion unverified."),
    0xD318: Setting(FUEL, "Full-load enrichment by RPM", "% enrichment",
        "Percentage added to the fuel multiplier at 602A on the eligible RB8.2 path. "
        "B959 interpolates by RPM, then scales by 16 into 0394. Raw 36 adds 14.0625% "
        "of base fuel. RC2.4 and RB9.7 together zero this term. Other corrections, "
        "inhibits and offsets affect the final pulse. This is not a target AFR.", PCT256),
    0xD756: Setting(FUEL, "Transient load and RPM weight", "% of transient",
        "2AB4 multiplies D76A by this weight. The display uses raw 128 as the 100% "
        "reference. A larger product can replace 039C and restart the transient. "
        "D7B2 shapes the addition at 60BE.", PCT128),
    0xD76A: Setting(FUEL, "Transient base enrichment by coolant and load change", "% enrichment",
        "Nominal addition at 100% D756 weight and 100% D7B2 envelope. Multiply by "
        "both displayed weights as fractions. 2AB4 uses coolant and magnitude 02D1 "
        "from 8F75. A larger product can select a different duration at D8C4.", PCT64),
    0xD8C4: Setting(FUEL, "Transient duration", "counter units",
        "A new larger amplitude selects a step by coolant and product high byte. "
        "0398 holds the duration and 039A starts one count lower. D8BC consumes it. "
        "Time per count unverified.", width=2),
    0xD7B2: Setting(FUEL, "Transient envelope", "% of transient",
        "2B56 indexes by remaining duration as a percentage. Scales the active D756 "
        "and D76A product. The ECU truncates to whole multiplier counts at 0396. "
        "Zero removes the transient addition.", PCT256),
    0xD8BC: Setting(FUEL, "Transient countdown decrement", "counter units",
        "2B88 subtracts the RPM step from 039A, doubled with RB6.3 set. Higher values "
        "shorten the transient. Zero can stall recovery."),
    0xD196: Setting(FUEL, "Base injection request", "pulse counts",
        "C389 uses load and RPM with word interpolation for both VANOS states. "
        "034C feeds 5EE5 before trims, minimum and voltage offset. Start logic can replace it. "
        "Increasing a cell raises the base request. Physical time per count unverified.", width=2),
    0xD0B8: Setting(FUEL, "Injector voltage offset", "pulse counts",
        "B55D interpolates battery signal 023F. 0388 adds this offset after the minimum "
        "at 62E3. Display includes the left shift. The input is raw, not volts.", "X*8"),
    0xD6B6: Setting(FUEL, "Injection phase command A - shifted", "command counts",
        "59C3 selects A with RC9.2 set and 0CFA.6 clear. RPM and pulse word 029E "
        "select the command. Corrected and limited to 119 before 01AF. Angle origin unverified."),
    0xD6DE: Setting(FUEL, "Injection phase command B - rest or fallback", "command counts",
        "59EE selects B at rest or on 0CFA.6. Shared brackets with A. Output to 0284 "
        "and 01AF after corrections. This is a separate command from pulse width."),
    0xD816: Setting(FUEL, "Base enrichment - RBB.5 clear", "% enrichment",
        "Nominal addition at 100% coolant weight. 1F72 scales this by D80A (038E). "
        "5F7C adds the result at 038C when eligible. Zero weight clears RB8.5.", PCT128),
    0xD7D0: Setting(FUEL, "Base enrichment - RBB.5 set", "% enrichment",
        "Nominal addition at 100% coolant weight. 1FB5 scales this by D800 (038F) "
        "or D7F6 (0390) with RB8.3 set. 5F7C adds the result at 038C.", PCT128),
    0xD7A0: Setting(FUEL, "Fuel multiplier change - RBB.5 set", "% change",
        "Change from the usual 2048 term at 5F35. BB98 stores this coolant lookup at "
        "0392. With RA2 neutral and no other corrections, -10% gives 90% of base fuel. "
        "Zero represents the normal term.", PCT4096+"-50", width=2),
    0xDA0E: Setting(FUEL, "Start injection base", "pulse counts",
        "A702 interpolates coolant and fine RPM into 0378. A78C multiplies by the start "
        "decay and an optional coolant factor before replacing 034C. Higher values add fuel.", width=2),
    0xD9EA: Setting(FUEL, "Start injection decay", "% retained",
        "A72D uses counter 037C and coolant. Multiply DA0E by this fraction and "
        "the coolant factor at A78C. A797 truncates the resulting pulse.", PCT256),
    0xDA34: Setting(FUEL, "Start injection coolant factor", "% retained",
        "A76B selects this weight with RBA.4 set, otherwise 255/256. A78C applies it "
        "with D9EA to DA0E. The separate 9E0C path uses (raw + 1)/256 with RBA.4 clear, "
        "one raw step above this display.", PCT256),
    0xD9FE: Setting(FUEL, "Post-start base enrichment", "% enrichment",
        "Nominal addition at 100% D9C2. 9F65 uses intake temperature 023D and coolant "
        "023E. A024 scales by D9C2. Added at 5F6B while RB8.6 is set.", PCT64),
    0xD9C2: Setting(FUEL, "Post-start enrichment decay", "% of enrichment",
        "9FB3 uses counter 037C with cached coolant brackets. A024 applies this "
        "percentage of D9FE to 037E. Zero removes the addition.", PCT256),
    0xDD1A: Setting(FUEL, "High-load enrichment correction", "% enrichment",
        "6889 combines 02EE, 02F0 and mean timing trim 0300 into index 02A6. "
        "At 6865 an active RB8.2 or both speed and load above CEA7 and CE94 permit lookup. "
        "When passed through 0368, 5F5D adds this percentage of base fuel to the "
        "multiplier. Other gates can inhibit or limit it.", PCT256),
    0xDD98: Setting(KNOCK, "Retard floor and fault fallback", "trim counts",
        "701F interpolates current RA1 and R9D. 0740 limits the minimum correction at 6E3D. "
        "6A4D also selects it on paired faults. Zero displayed means neutral. More negative "
        "allows deeper retard. No conversion to crank degrees verified.", "X-128"),
    0xDD8C: Setting(KNOCK, "Sensor gain command by RPM", "% digital gain",
        "7056 reuses DD98 speed brackets. The largest filtered channel influences 0308. "
        "70EF scales the gain high byte by this percentage and exports the truncated "
        "result to R17 and 030A, capped at 255. Physical amplifier response unverified.", PCT128),
    0xE162: Setting(KNOCK, "Minimum load for event comparison", "load index",
        "6C3E selects a step by held speed. RAA below this value takes the recovery "
        "branch at 6D83. Raising it excludes more load cells from detection."),
    0xE174: Setting(KNOCK, "Transient threshold", "RPM/s (estimated)",
        "5B5A estimates RPM/s as the change from the previous same-slot RPM times "
        "current RPM divided by 120. 6EC4 compares the magnitude at 02B8 with this step. "
        "At or above it, 0246 bit 0 selects CE73 instead of CE72. Bit 1 can also hold CE73.", width=2),
    0xE196: Setting(KNOCK, "Recovery per eligible quiet sample", "trim counts/sample",
        "6DC4 adds this step below the event threshold with recovery enabled. "
        "Recovery stops at neutral. Higher values return timing faster. The angle "
        "per trim count is unverified.", "X/256", width=2),
    0xD0C2: Setting(SPARK, "Shared timing and knock offset", "timing counts",
        "C4CD selects a speed step. 64D9 adds it to timing and 670C subtracts it in "
        "the diagnostic path. 6A04 also subtracts its upper nibble from both knock commands."),
    0xD504: Setting(SPARK, "Timing and enrichment input by speed", "raw counts",
        "C3D7 selects a load and RPM step into 02F0. Used at 6410 and 688E. "
        "Also affects the high-load enrichment index, not a standalone timing target."),
    0xD568: Setting(SPARK, "Timing and enrichment input by air temperature", "raw counts",
        "C3AA steps on intake air temperature and load into 02EE. Used by ignition at "
        "640B and in the combined enrichment index at 6889."),
}
for addr, dst, mode in ((0xD80A, "038E", "RBB.5 clear"), (0xD800, "038F", "RBB.5 set, RB8.3 clear"),
                        (0xD7F6, "0390", "RBB.5 and RB8.3 set")):
    base = "D816" if dst == "038E" else "D7D0"
    MAPS[addr] = Setting(FUEL, f"Coolant enrichment weight - {dst}", "% of enrichment",
        f"BB60 uses coolant to set {dst}. Active with {mode}. Scales {base} by this "
        "percentage at 1F72. Zero removes this addition at 5F7C.", PCT256)
for addr, bits, direction, gain in ((0xDCA4, "00", "increase", "CE7B"), (0xDCCC, "10", "increase", "CE7C"),
                                    (0xDC54, "11", "decrease", "CE7B"), (0xDC7C, "01", "decrease", "CE7C")):
    MAPS[addr] = Setting(FUEL, f"Lambda feedback {direction} - RA4 bits 1:0 = {bits}", "% fuel per gain unit",
        f"7645 interpolates load and speed. Multiply this magnitude by {gain} for the "
        f"nominal fuel multiplier {direction} per update. 7959 combines 025C with "
        "0288 to form RA2. Limits, other modes and truncation at 5F2C affect the "
        "delivered step. This is feedback sensitivity, not target AFR.", PCT65536)
for slot in range(6):
    label = f"slot {slot}"
    MAPS[0xDDBC + 52*slot] = Setting(KNOCK, f"Detection threshold - {label}", "% of reference",
        f"6CD1 dispatches by internal {label}. Step lookup on held load and speed. "
        "6D1E takes this percentage of reference 03CE, rounds down, then applies CE68 "
        "if 0246.1 is set. A higher threshold can mask knock. Slot order is ECU order.",
        PCT32)
    for start, bank, out in ((0xDEF4, "A", "0135/0136"), (0xE02C, "B", "0137/0138")):
        MAPS[start + 52*slot] = Setting(KNOCK, f"Sensor command {bank} - {label}", "command counts",
            f"6956 dispatches ahead by index (R99 + 1) modulo 6. Step lookup for {label}. "
            f"Subtract upper nibble of 02F1, floor at zero, then send to {out} by parity. "
            "Stored with its partner at 03C2 + twice the slot. Downstream units unverified.")

SCALARS = {
    0xCEF4: Setting(KNOCK, "Coolant gate for knock comparison", "coolant raw",
        "B22D enables RA8.3 only when 023E is strictly below this byte. Otherwise "
        "6C67 takes the recovery path. Raising the gate includes more raw coolant values. "
        "Temperature conversion unverified."),
    0xCEE5: Setting(KNOCK, "Learning window lower bound", "coolant raw",
        "B243 sets RA8.4 only within CEE5 through CEE7 inclusive. Raising this value "
        "narrows the raw coolant range for the phase-one learning path at 6F52. "
        "This window does not gate every per-slot write."),
    0xCEE7: Setting(KNOCK, "Learning window upper bound", "coolant raw",
        "B23C compares 023E against this inclusive maximum. RA8.4 is required at 6F52 "
        "in addition to the learning gates at 6E75. Increasing it extends the raw range."),
    0xCF0B: Setting(FUEL, "Lambda upper switching fraction", "% of span",
        "7331 sets 0352 to 0351 plus this fraction of the nonnegative signal span "
        "034F minus 0351. RA4.0 sets when 02A7 reaches 0352. Higher values raise the "
        "rising threshold. Keep above CF0C to preserve hysteresis.", PCT256),
    0xCF0C: Setting(FUEL, "Lambda lower switching fraction", "% of span",
        "7337 sets 0353 to 0351 plus this fraction of the nonnegative signal span "
        "034F minus 0351. RA4.0 clears at or below 0353. Increasing this narrows "
        "the switching gap for fixed CF0B. This is a relative signal level.", PCT256),
    0xCE16: Setting(FUEL, "Overrun recovery accumulation limit", "counter units",
        "A505 bounds 03AA while RC0.3 is set. A higher limit can allow more additions "
        "to 03AE before the restart correction. Time per count unverified.", width=2),
    0xCEE2: Setting(FUEL, "Overrun recovery increment", "pulse counts",
        "A531 adds to 03AE when 03B1 reaches six before CE16. Larger values raise the "
        "reopening correction added to a coolant step at 9ABB, 9AEA, 9B65 or 9BA2."),
    0xCE14: Setting(FUEL, "Minimum scaled injection request", "pulse counts",
        "62C2 clamps the scaled request to at least this value before the voltage offset. "
        "Separate fuel inhibits can still suppress injection.", width=2),
    0xCEE1: Setting(FUEL, "Global pulse multiplier", "% of pulse",
        "9DB7 expands the byte to 0386. 62B3 applies it before the minimum and voltage offset. "
        "100% leaves the pulse unchanged. Also used for the positive transient at 6202.", PCT256+"+50"),
    0xCE94: Setting(FUEL, "High-load correction boundary", "load index",
        "686F checks RA1 strictly above this boundary together with CEA7 unless RB8.2 "
        "is set. Also used at 67CE and 684B. Raising this narrows the region."),
    0xCEA7: Setting(FUEL, "High-speed correction boundary", "RPM",
        "6868 compares R9D strictly above this value in the CE94 path. Also used at "
        "67D7 and 6839. The next 32 RPM bin is the first above the threshold.", "X*32"),
    0xCE7B: Setting(FUEL, "Lambda feedback step multiplier", "gain units",
        "7673 and 76CF multiply DCA4 or DC54 by this value. Also affects the fixed-step path."),
    0xCE7C: Setting(FUEL, "Lambda feedback transition multiplier", "gain units",
        "7692 and 76EE multiply DCCC or DC7C by this value. Also affects fixed steps. "
        "Excessive gains can cause oscillation."),
    0xCE98: Setting(KNOCK, "Load index update gap", "load index",
        "691F updates RAA only when absolute load change reaches this gap on a fresh grid pass."),
    0xCEBF: Setting(KNOCK, "Speed index update gap", "RPM",
        "6906 updates RA9 when the speed difference reaches this gap. RA9 also feeds VANOS.", "X*32"),
    0xCE68: Setting(KNOCK, "Conditional threshold multiplier", "% of threshold",
        "6D2F applies this percentage of the threshold with 0246 bit 1 set. 100% is "
        "neutral. Integer truncation follows each multiplication. Increasing this can mask knock.", PCT32),
    0xCE71: Setting(KNOCK, "Minimum reference level", "sample counts",
        "6B33 floors the filtered high byte used for 03CE. Low values enter the sensor "
        "diagnostic path above the speed gate. Changes affect detection and diagnostics."),
    0xCEA6: Setting(KNOCK, "Sensor diagnostic speed gate", "RPM",
        "6B46 runs low signal checks at or above this speed when RCC is zero. "
        "This does not set the event detection speed.", "X*32"),
    0xCE70: Setting(KNOCK, "Reference filter ceiling", "sample counts",
        "6F2E caps the filtered high byte before saving the reference for this channel."),
    0xCE72: Setting(KNOCK, "Reference filter gain", "% of error",
        "6EEA selects this factor for smaller speed changes unless overridden. 5724 moves "
        "the filtered word toward the current sample. Higher values follow faster.", PCT256),
    0xCE73: Setting(KNOCK, "Transient reference filter gain", "% of error",
        "6EE0 selects this gain when the E174 threshold is met. Also selected at 6F0D.", PCT256),
    0xCF1C: Setting(KNOCK, "Learned correction reload limit", "trim counts",
        "6CAA and 6CBD limit the jump to a stored correction when entering another cell."),
    0xCF1F: Setting(KNOCK, "Recovery below load gate", "trim counts",
        "6D9B adds this many high-byte counts when eligible below E162. Also read at 65F7 "
        "in ignition logic. Shared setting."),
    0xCF20: Setting(KNOCK, "Event retard step", "trim counts",
        "6D70 subtracts this step when the sample reaches the threshold but stays below "
        "twice it. Also used on the 6D66 fallback. Subsequent limits apply."),
    0xCF21: Setting(KNOCK, "Strong event retard step", "trim counts",
        "6D5F subtracts this step at or above twice the threshold. Subsequent limits apply."),
    0xCF22: Setting(KNOCK, "Maximum deviation from mean trim", "trim counts",
        "6DF7 limits high-byte deviation from 0300 before the DD98 floor. 0300 is "
        "the truncated six-channel mean refreshed when R99 is zero."),
}
