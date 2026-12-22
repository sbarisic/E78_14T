# MS40.1 ignition, rev limiter and integrity checks

The three modified tables feed ignition calculations. Their values do not directly specify the final spark angle. The ECU selects one of two base maps, applies conditional corrections and limits, and sends a complemented byte to a shared-memory interface. In this MOD the two base maps agree almost everywhere. That removes most of the stock difference between cam states, including the fallback path.

## Locating the maps

Addresses are hexadecimal file offsets in the 64 KiB 5112 images. The [MS40 board reference](https://www.e34.de/tips_tricks/motronic/ms40.pdf) identifies an Intel 80C196KB and a separate 87C51GB. The reset code at `2080`, interrupt vectors at `2000` and little-endian data agree with the [Intel 80C196KB guide](https://www.syndex.org/kernels/196/27065103.pdf). The [decoder](mcs96.py) walks direct control flow and selected interrupt, task and state entry points. The [focused listing](MS401_5112_focus.asm) omits intervening routines. Unreached bytes may include data or more code.

At `5811` the active pointer list resolves to `FC90`. Code at `2501–253A` copies four base pointers, then flattens ten directories into consecutive RAM words beginning at `05D8`. The first two directories contain 5 and 11 entries. The third begins at `D0C6` and its count is at `D0C8`. This explains why searching the program for literal table addresses misses the callers.

| ROM pointer | Payload | RAM slot | Read site | Destination or role |
|---|---|---|---|---|
| D0CE | D196 | 05FC | C389 | Same brackets, word lookup to 034C |
| D0D2 | D32C | 0600 | C372 | Ignition A to 02D6 |
| D0D4 | D3F0 | 0602 | C37C | Ignition B to 02D6 |
| D0D6 | D4B4 | 0604 | C50A | Post-start correction to 030C |
| D0D8 | D4DA | 0606 | B20F | Temperature weight to 030E |
| D0DE | D4FC | 060C | 9373 | Duration counter high byte to 04F5 |

### Lookup and axes

* **Rows** use R9D. At `5A5A–5ADF` the ECU reads a period and computes `R9A = min(8191, floor(1000000 / period))` on the normal nonzero path. Shifting left three bits and keeping the high byte gives `R9D = floor(RPM / 32)`. Multiply each breakpoint by 32 for the lower edge of its RPM bin. R9C separately uses 8 rpm per count and saturates at 255.
* **Columns** use RA1, the high byte of RA0. At `5B95–5BFE` the selected input buffer supplies sample count N and 16-bit sum S. The ECU saves `floor(S / N)` at `0296`. It divides `S << 16` by `N * RPM`, halving both operands when the denominator exceeds 16 bits, then doubles the quotient with saturation. This is the unfiltered R9E. At `8EA0–8F8C` the ECU copies it directly in one mode or moves the previous value toward it by `floor(abs(error) * byte[02D2] / 256)`. The XDF displays the resulting load index, `floor(RA0 / 256)`. The input conversion to physical airflow is unresolved. The diagnostic path at `3018–308A` checks the filtered value against limits and reports ID 68, the air mass meter.
* **Interpolation** uses the pointer at payload minus 2 for Y and minus 4 for X. Routines `5380` and `53B9` clamp outside the breakpoints. At `5551` the byte address is `base + row * columns + column`. The code interpolates X in each row with `550A`, then Y with `54EE`. Each step truncates the magnitude toward zero before adding or subtracting. A single floating-point bilinear calculation can differ by a count.
* A and B span 416–6496 rpm. The smaller map spans 800–4512 rpm. All three share the same input signals but the smaller map has different breakpoints.

## D32C and D3F0 — base ignition

At `9BF1` the scheduler queues `C340`. The brackets are always read from B. A and B share axis addresses `D0FE` and `D10B`. The authoritative selection at `C367–C384` is

```text
if (RC9 & 0x04) and not (byte[0x0CFA] & 0x40):
    base = lookup8(0xD32C, RA1, R9D)
else:
    base = lookup8(0xD3F0, RA1, R9D)
byte[0x02D6] = base
```

**Why VANOS** — The phase calculation at `5DB7–5E7C` uses sixteenths of the crank period. The first valid window clears RC9.2. The second sets it and is offset by `byte[CF15] = 66` counts. Outside the windows, RC9.3 indicates an invalid phase and RC9.2 clears. At `B8EA`, the ECU compares the measured window with command bit RC9.0. Disagreement goes through diagnostic ID `CE` (206) and the result is written at `B94C` to `0CFA`. [MS40 diagnostic documentation](https://en.oldbmw.ru/documentation/8-documentation-for-bmw-m50b20-m50b20tu-vanos-engines-with-siemens-dme-ms400-ms401.html) identifies 206 as mechanical VANOS. A represents the shifted phase. B includes the rest position and fault fallback. Other operating modes can replace the base byte altogether.

The request logic at `B753–B807` uses thresholds `D704` or `D70E` against RA1 according to coolant input, plus enable conditions and hysteresis. RA9 tracks R9D with a dead band at `68FA–690D`. The command alone does not select map A.

**Why ignition** — Task `63AB` reads `02D6`, combines corrections and rate limits, saves the result at `02D8`, and writes the complemented high byte to `012D`. The following code applies six individual trims and exports a diagnostic result at `0247 + cylinder`. The packet at `47C4` contains speed, coolant, intake temperature, cylinder-one timing, airflow and injection data in sequence. Alternate producers of `02D6` include the low-speed table `DB8A` at `8C66` and start curve `DA50` at `A6C8`.

**Angle scale remains provisional.** The [M50 trigger wheel](https://support.haltech.com/portal/en/kb/articles/m50-engine) has 60 nominal positions. Six crank degrees per position divided by 16 gives 0.375° per phase count. This explains the 66-count cam separation of 24.75°. A plausible ignition conversion is `(raw - 63) * 0.375` degrees BTDC. It maps the low-speed table's 82-count cell at load 31 and 680 rpm to 7.125°, consistent with the diagnostic reference of 7.1° at idle. This is circumstantial. The phase calculation does not prove that the receiving processor uses the same step or the proposed zero point. The XDF keeps A and B in counts. A synchronized capture of the timing byte and measured crank angle at two different operating points would test both slope and offset.

## D4B4 — temperature-weighted post-start ignition correction

The start transition at `92DD–939C` sets RB9.1 and RBB.3. A step lookup of `D4FC` uses coolant at `023E` to initialize the high byte of `04F4`. Task `C1F8` subtracts ten from that word each pass. While it can do so without borrowing, it queues `C4EC`. The exact wall-clock duration has not been measured.

The `B20A` lookup interpolates `D4DA` against coolant into `030E`. Diagnostic ID `51` (81) at `B1D2` identifies this input as engine coolant. On both images `D4B4` is at most 128. For this range the instructions at `C512–C51F` give

```text
Z = lookup8(0xD4B4, RA1, R9D)
W = byte[0x030E]
word[0x030C] = 0x8000 - ((128 - Z) & 255) * W
initial delta in timing counts = high_byte(word[0x030C]) - 128
                               = -ceil((128 - Z) * W / 256)
```

The XDF displays **Z − 128** before weighting. Zero is neutral. Raw values above 128 wrap in the byte subtraction and cannot be treated as positive advance. At load 74 and 2336 rpm, the stock byte is 80 and the MOD byte is 95. With weight 255 the actual initial deltas are −48 and −33 counts. With weight 0 both are neutral.

At `64E6–6528` RB9.1 enables this path, RB8.7 skips it and RC2.2 inhibits application. Once RBB.3 clears, recovery adds `word[CE36] = 68` to the accumulator per eligible pass, limiting it to `0x8000`. The high-byte delta is combined with the running timing byte with saturation. This correction is conditional, so a change of 15 counts in the map is not a permanent 15-count change in spark timing.

## Rev limiter

At `9C88` the scheduler queues `A056`. The selector puts the entry limit in R6C in the same 32 rpm units as R9D. With R84 pointing to `CE46`, the normal load at `A0CF` reads `CE9D`. The reduced and alternate branches at `A0B2` and `A0B9` read `CE9E` and `CE9F`. The fallback path at `A099` uses RAM pointer `05DE` to interpolate `CFEC` against R33. Its physical input units remain unknown.

* `A196` starts the request at stage 1 when R9D reaches R6C. RBB.0 marks the limiter active. The requested stage is at `03B6`.
* `A112` checks the independent rapid threshold first. At or above `CEA2`, execution jumps directly to the increment at `A139`, capped at six.
* `A119` computes `max(0, R6C - byte[CEA1])`. Equality freezes the stage and timer for one 32 rpm bin. Above it the timer controls increases. Below it RBB.1 permits the first immediate decrease, then the timer controls further decreases. A separate low-speed reset at `A0D4` clears active requests when R9D is below the shared `CEBD` threshold and R6C is above it.
* `A17D` and `A1A9` load the little-endian word at `CDFE` into `03B4`. At `A184` the counter falls by two if RB6.3 is set, otherwise by one. A timed step occurs on the next eligible pass after zero.
* `B0A7` combines the limiter with other requests and writes the result to `03B9` and `01D3`. The replay covers selection and stage transitions. It does not establish a cylinder cut pattern or distinguish fuel from spark intervention.

## Checksums

The loop at `5789` adds zero-extended bytes into a 16-bit register. The word at the end address is excluded. It is stored little-endian. The [calculator](checksum.py) checks exactly these ranges on the paired layout.

1. `579A` checks `[1C00,C528)` against the word at `C528` (both images give `F10B`).
2. `57AE` skips the other checks if RC3.4 is set or bit 4 of `078F` is clear. Normal pointer initialization copies `0x18` from `CDA7` to `078F`, so bit 4 is set.
3. `57B9` runs 15 iterations. The first checks the index at `FC8E`. The rest use the fourteen words at `FC90–FCAB`. Subtract two from each pointer to get the section start. Read its first word to get the exclusive end. The index word at `FCAC` is a boundary and is not another section.
4. The value is `sum(image[start:end]) & 0xFFFF`. At `57F0` a mismatch sets a status bit. The result reaches `0D32` and is read by `28F9`. A separate incremental check calls the same section verifier at `4DCD`.

For the changed section `[D0C6,D598)`, ORI totals `1FAE0` and MOD totals `20754`. The stored MOD word is still `FAE0`. The recalculated bytes at `D598–D599` are **54 07**. The compensating padding at `CD00` is outside every checked section. Nothing here establishes a need to preserve the whole-file sum.

[Instruction tests](test_ms401.py) execute selected decoded instructions using a limited register and memory model. With normal check gates, status at `0D32` is 0 for ORI, 2 for MOD and 0 for the recalculated copy. The tests stop before the diagnostic handler. They do not predict whether the vehicle will start or how it will react to a fault.
