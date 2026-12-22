# MS40.1 ignition, knock control, fueling and rev limiter

The three modified tables feed ignition calculations. Their values do not directly specify the final spark angle. The ECU selects one of two base maps, applies conditional corrections and limits, and sends a complemented byte to a shared-memory interface. In this MOD the two base maps agree almost everywhere. That removes most of the stock difference between cam states, including the fallback path.

## Locating the maps

The [physical unit investigation](SCALING.md) gives provisional conversions
for spark, pulse duration, temperatures and voltages in a separate XDF.

Code addresses are hexadecimal file offsets in the 64 KiB 5112 images. The reset code at `2080`, interrupt vectors at `2000` and little-endian data agree with the [Intel 80C196KB guide](https://www.syndex.org/kernels/196/27065103.pdf). The [decoder](mcs96.py) walks direct control flow and selected interrupt, task and state entry points. The [focused listing](MS401_5112_focus.asm) omits intervening routines. Unreached bytes may include data or more code.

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

## Knock control

The [diagnostic reference](https://en.oldbmw.ru/documentation/8-documentation-for-bmw-m50b20-m50b20tu-vanos-engines-with-siemens-dme-ms400-ms401.html)
identifies faults 64 and 63 as sensors 1 and 2, covering cylinders 1–3 and 4–6.
The low-signal handlers at `6B95` and `6BF4` load those IDs. This connects the
sensor samples to a per-slot timing correction. The actual electronics, analog
filter, acquisition angles and physical cylinder order remain unverified.

| Phase R99 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|---:|
| Command slot from 68CE | 1 | 2 | 3 | 4 | 5 | 0 |
| Sample and trim slot from 5A54 | 3 | 4 | 5 | 0 | 1 | 2 |

1. **Commands.** On a fresh pass, `68F7` updates RA9 on a speed change of at least
   3 bins (96 rpm) and RAA on a load change of at least 8. RB6.3 and RB6.6 together
   reuse a cached grid. `6956` selects a pair of 16×3 step tables at `DEF4` and
   `E02C`, each advancing 52 bytes per slot including the next header. `6A04`
   subtracts the upper nibble of `02F1` with a floor at zero, writes the pair to
   `0135/0136` and `0137/0138` by slot parity and saves it at `03C2 + 2*slot`.
   The command units and whether either sets a sampling window are open questions.
2. **Reference.** `5B31` copies `0139 + slot` to `026F + slot`. With RCC zero,
   `6B33` floors the high byte of the filtered word at `0276 + 2*slot` to 3.
   At speeds from 1,792 rpm, low values enter diagnostics. The resulting reference
   is stored at `03CE`. After processing, `6EBD` uses the magnitude of `02B8`
   against `E174` to select 16/256 or 64/256 smoothing, subject to override.
   The high byte is capped at 90. At reference 32 and sample 64 the two gains
   produce 34 and 40. When RCC is nonzero this reference update is skipped.
3. **Eligibility.** Both `0CFA.6` and `0C7D.6` together send the command slot to
   the `DD98` floor. Either RB8.7 or RB8.0 skips normal event processing.
   Below the `E162` held-load gate or with RA8.3 clear, control goes to recovery.
   `B22D` sets RA8.3 for coolant raw below 175. `0C82.6` or RA8.6 selects the
   conservative CF20 fallback without a fresh comparison. RA8.6 reflects either
   sensor fault when the diagnostic path runs.
4. **Learning.** Cell index = 3 × held speed row + held load column.
   A pending refresh or changed cell can reload `0B00 + 48*slot + cell` at
   `6C97` instead of comparing this sample. CF1C limits the change to 8 whole
   counts. `6E75–6EB5` gates writes on operating flags, faults, transient state
   and RA8 bits 1–3. CE69 bit 0 bypasses this reload and write. The separate
   phase-one path at `6F41` also tests RA8.4, set at coolant raw 19 through 65.
5. **Threshold.** `6CD1` selects the byte at `DDBC + 52*slot + cell`.
   `6D1E` computes `T = floor(byte * reference / 32)`. When `0246.1` is set,
   apply `floor(T * 38 / 32)` next. At or above T the event bit `0245.3` sets.
   Subtract 6 high-byte counts below 2T or 11 at and above 2T. The correction
   starts from the internal accumulator at `024E + 2*slot` and includes an offset
   from `0C20` in the effective value. Neutral in the examples is 128.
6. **Recovery and bounds.** A quiet eligible sample adds the speed step from
   `E196` in 1/256 count units. The below-gate branch adds 4 whole counts.
   RC4.6 or RC4.7 holds recovery. Recovery stops at neutral. `6DF7` limits the
   effective high byte to within 13 of the six-channel mean refreshed at phase
   zero. `6E3D` then enforces the interpolated DD98 floor from current speed and
   load. The effective word is saved at `02F2 + 2*slot`.
7. **Timing.** `6699` combines the centered high byte and a static trim unless
   RB8.7 bypasses the dynamic part. `66D4` stores the signed result at
   `0301 + slot`, then exports its negative to `012E + slot`. For the current
   R99, `66E6` applies that slot's trim to `02D9`, subtracts `02F1` with limits,
   and complements the result for `0247 + R99`. The two indices differ in one pass.

**Replay example.** At 2,496 rpm, load 92, phase zero and reference 32,
slot 3 uses `DE58` cell 22. Its raw 74 means 2.3125 times reference.
Samples 73, 74, 147 and 148 give 0, 6, 6 and 11 counts of retard from neutral.
At this speed E196 gives 29/256 count back per eligible quiet sample.
Repeated events in slot 4 with the mean held at 128 give 122, 116 and 115.
With the mean refreshed to 117, the limit moves too. CF22 alone is not an
absolute retard limit. No degrees-per-count conclusion follows from this trace.

## Fueling

The [diagnostic packet description](https://en.oldbmw.ru/documentation/8-documentation-for-bmw-m50b20-m50b20tu-vanos-engines-with-siemens-dme-ms400-ms401.html)
and the write at `47ED` link the first injection field to `021E`. The preceding
word at `47E2` comes from airflow `0296`. Following `021E` backward leads to
`62EE`, then `034A` and the word `034C` read at `5EE5`. This establishes a
fuel consumer for the previously unnamed D196 surface.

| Operation | Evidence and units |
|---|---|
| Running base | `C389` uses the same RA1 and R9D brackets as ignition for a 16-bit D196 lookup via `558B`. Both cam states use this surface. |
| Start override | `A702–A79B` uses DA0E, D9EA and DA34 or 255. The high word of 2,881 × 255 × 255 is 2,858 pulse counts. |
| First trim | `5EF9` multiplies by `(0C24 >> 4) + 2048` in Q12, then adds signed `026C` with limits. Q12 unity is 4096. |
| Second trim | `5F2C` starts with `(RA2 >> 4) + 2048`. RBB.5 substitutes the coolant lookup D7A0 at `0392` for 2048. Eligible additions below change this multiplier before `60E7`. |
| Cold and post-start | `9F65–A024` combines D9FE and D9C2 divided by 4 into `037E` for RB8.6. `1F72` combines D816 or D7D0 and a coolant weight divided by 8 into `038C`. RB8.5 and other gates control that term. |
| Full load | `528D` subtracts `0C37` from R32 with a floor of zero. After CE56, `52C5` sets RC2.2 at or above D4EA. `968E` sets RB8.2. `B959` uses saved speed brackets for D318 × 16 to `0394`, zeroed with RC2.4 and RB9.7 together. `602A` adds it on an eligible path. |
| High load | `6865` permits DD1A with RB8.2 or both load > 92 and speed bin > 149. `6889` uses D568, D504 and mean trim `0300`. The result can feed `0368 >> 4` at `5F5D`. The limiter and RC0.3 also divert `67BF`. |
| Transient | `2AB4` multiplies D756 and D76A. A larger product reloads the D8C4 duration. D7B2 shapes the `0396` term by remaining fraction, with D8BC decrement. In replay 111 × 14 gives 1,554, duration 700 and first addition 773 at `60BE`. |
| Final pulse | Signed `03AC` enters after the second multiplication at `60F4`. Other gates precede `034A`. `6258` sends a separate slot difference via `01B5 + 5*slot`. `62B3` applies `(CEE1 + 128)/256`, minimum CE14 and battery offset D0B8 × 8. |

**Worked running case.** Load 92 at 2,496 rpm gives 2,064 counts in both images
and cam states. With neutral trims and battery input 118, offset 184 gives 2,248.
R33 stepping from 142 to 143 permits 416 extra Q12 counts on the tested path,
giving `floor(2064 * 4512 / 4096) + 184 = 2457`. The minimum acts before the
offset, so a request of 10 becomes 125 + 184 = 309. `62EE–6323` stores the
slot word at `021E + 2*slot`, alternates `01B1` and `01B3` via `01B0` and saves
`029E`. `59C3` uses that word and speed for a separate phase command at `01AF`.
Pulse duration per count, actual injector opening and phase origin remain unknown.

**Lambda.** `7323` uses fractions 115/256 and 105/256 of the positive span
between `0351` and `034F`, measured above `0351`. The signal at `02A7` sets
RA4.0 at or above the upper threshold and clears it at or below the lower one.
`73D2` checks faults and mode flags. Nonzero `03B9` diverts the feedback path at
`73EC`. In the tested branch at `7645`, RA4 bits 1:0 select the following steps
at load 92 and speed 2,496 rpm.

| Bits | Lookup | Change to 025C |
|---|---|---:|
| 00 | DCA4 × CE7B | +111 |
| 10 | DCCC × CE7C | +644 |
| 11 | DC54 × CE7B | −123 |
| 01 | DC7C × CE7C | −1,403 |

The controller limits the result against `0362/0364`. At `7959`, neutral
`0288 = 8000` hex passes the result through to RA2. These are feedback
steps. Deriving an AFR target or a sensor voltage would require calibration data.

**Overrun and restart.** `99A3–9A0F` tests speed, `03A6 + 03A7`, flags and a
conditional speed-change gate before setting RB9.2. `9C05` queues `A4AC`.
The D8FE decrement drives `02E8` to the D846 target. RC0.3 then requests six,
clears RA4.6 and resets the six knock accumulator pairs. Starting at 32768,
speed bin 78 and the single decrement rate takes 132 calls to reach 23040.
CE16 bounds recovery accumulation and CEE2 contributes to `03AE`. Throttle
reopening at `9A6F`, speed below `03A6` or alternate exits clear RC0.3 and
recompute the combined request. Coolant steps D886, D898 and D8AA contribute
to signed `03AC` on different restart branches. Physical fuel suppression
and resumption need injector captures.

## Display conversions

The equations below use the raw cell value X. `D318` and `DD1A` both yield
an addition of X × 16 to a multiplier where 4096 is unity. The XDF displays
100 × X / 256 percent. At 4,000 rpm the raw byte 36 adds 576/4096, or 14.0625%.
The ECU interpolates and truncates in its original units. The XDF keeps the
exact scale and rounds only the displayed value.

For products of several tables, the firmware establishes the **combined**
scale. The reference weights below are display conventions. Divide each
displayed percentage by 100 before multiplying. The reference point of a
weight can be conceptual, since a byte can reach 255 but cannot store 256.

| Active contribution | Displayed fractions, before multiplying by 100 | Firmware result in multiplier counts |
|---|---|---|
| Coolant enrichment | D816 or D7D0 divided by 128, selected coolant weight divided by 256 | `floor(base * weight / 8)` at 1FA1 or 1FEC |
| Post-start | D9FE divided by 64, D9C2 divided by 256 | `floor(base * decay / 4)` at A02A |
| Transient | D76A divided by 64, D756 divided by 128, D7B2 divided by 256 | `floor(base * weight * envelope / 512)` at 2B77–2B83 |
| Full and high load | D318 or DD1A divided by 256 | `X * 16` via 0394 or 0368 |
| RBB.5 base change | (D7A0 minus 2048) divided by 4096 | Replaces the usual 2048 at 5F35 |

For example, the transient replay uses raw D76A = 14, D756 = 111 and
D7B2 = 255. Their displayed values are 21.88%, 86.72% and 99.61%. Using
unrounded factors and truncating gives 773/4096, about 18.87% added when
that term is selected. Different factorizations could represent the same
firmware product. The XDF uses the same convention for every cell.

* **Start injection** uses D9EA/256 and DA34/256 at A78C. The separate
  9E0C branch increments the coolant byte before multiplication. At 92EF
  and 9DF0, pointer 0678 selects DAEC. The comparison at 9446 uses the
  fine R9C scale of 8 rpm per count.
* **Feedback** uses 100 × X / 65536 percent per gain unit. The correction
  to 025C reaches RA2 through 7959 and loses four fractional bits at 5F2C
  before contributing to the Q12 multiplier. Bounds and modes can change
  the step. CF0B and CF0C instead express fractions of the signal span.
* **Knock control** uses X/32 of reference or threshold, X/256 of filter
  error and X/128 of the digital gain word's high byte. E196 uses X/256
  trim counts per eligible sample. E174 compares an estimated absolute
  rpm/s value. At 5B5A the same-slot RPM delta is multiplied by current RPM
  and divided by 120, consistent with two crank revolutions between samples.
  The slot history is updated at 5C01. This estimate depends on phase tracking.
* **Timing** uses D4DA/256 of the post-start correction. The overrun ramp
  at 02E8 is neutral at 0x8000. D846 displays the target relative to neutral
  and D8FE displays the step in matching timing counts per single-rate pass.
  No conversion to crank degrees is assumed.

The [display tests](test_display.py) exercise the speed thresholds and fuel
curves, check combined factors and verify that the displayed precision
distinguishes adjacent stored values using nearest-integer conversion.

## Rev limiter

At `9C88` the scheduler queues `A056`. The selector puts the entry limit in R6C in the same 32 rpm units as R9D. With R84 pointing to `CE46`, the normal load at `A0CF` reads `CE9D`. The reduced and alternate branches at `A0B2` and `A0B9` read `CE9E` and `CE9F`. The fallback path at `A099` uses RAM pointer `05DE` to interpolate `CFEC` against R33. Its physical input units remain unknown.

* `A196` starts the request at stage 1 when R9D reaches R6C. RBB.0 marks the limiter active. The requested stage is at `03B6`.
* `A112` checks the independent rapid threshold first. At or above `CEA2`, execution jumps directly to the increment at `A139`, capped at six.
* `A119` computes `max(0, R6C - byte[CEA1])`. Equality freezes the stage and timer for one 32 rpm bin. Above it the timer controls increases. Below it RBB.1 permits the first immediate decrease, then the timer controls further decreases. A separate low-speed reset at `A0D4` clears active requests when R9D is below the shared `CEBD` threshold and R6C is above it.
* `A17D` and `A1A9` load the little-endian word at `CDFE` into `03B4`. At `A184` the counter falls by two if RB6.3 is set, otherwise by one. A timed step occurs on the next eligible pass after zero.
* `B0A7` combines the limiter with other requests and writes the result to `03B9` and `01D3`. The replay covers selection and stage transitions. It does not establish a cylinder cut pattern or distinguish fuel from spark intervention.

## Processor communication

The [MS40 board drawing](https://www.e34.de/tips_tricks/motronic/ms40.pdf)
lists an Intel 80C196KB (DD1) and two 87C51GBs (DD2 and DD3). Both auxiliary
chips have EA high and [8 KiB of internal program memory each](https://www.keil.com/dd/docs/datashts/intel/8xc51gb_ds.pdf).
Reading the AM28F512 alone does not read those memories. This board layout
has yet to be verified against the installed 5WK9 002.

The archived 5112 startup code tests two interfaces independently. At
`21BB–220D` it writes `18 24 42 81` to data addresses `0180–0183` and
`81 42 24 18` to `0100–0103`. At `229F–233F` it checks the bitwise inverses
at `0184–0187` and `0104–0107`, checks each status byte and records separate
fault bits at `0725`.

| Data addresses | Main CPU reads | Main CPU writes |
|---|---|---|
| `0100` group | Speed interval (`0127–012B`), knock samples (`0139–013E`) | Timing (`012D` at `6691`) and cylinder trims |
| `0180` group | Phase (`01A6`), airflow sample count and sum (`01A7–01AD`) | Alternating injection durations (`01B0–01B4` at `62F6–631B`), intervention stage (`01D3` at `B0FD`) |

The drawing and [MS40/40.1 pinout](https://e36-talk.com/index.php?attachment%2F129717-ms40-1-1-pdf%2F=)
suggest DD2 handles airflow (pin 68, `2ACH0`) and DD3 handles knock
(pins 63–66, DD10, `3ACH0`). Matching these signals to the two groups is
an inference. The data addresses alone cannot identify the physical outputs
affected by `01D3`.

## Output evidence

The [limiter tests](test_limiter.py) run the stock combiner at `B0A7` with
RBB.0 set and no other requests. Each row reflects a single call. `B0E4`
or `B0EF` updates the port shadow, then `B0F5–B105` saves the combined
stage and retries the shared write until R10.6 acknowledges it.

| 03B6 | 03B9 and 01D3 | RC8.2 at R0F | Next 5F40 test | Physical coil and injector events |
|---:|---:|---:|---|---|
| 0 | 0 | 0 | Continue to other gates | Unmeasured |
| 1 | 1 | 0 | Bypass to 60CB | Unmeasured |
| 2 | 2 | 0 | Bypass to 60CB | Unmeasured |
| 3 | 3 | 0 | Bypass to 60CB | Unmeasured |
| 4 | 4 | 0 | Bypass to 60CB | Unmeasured |
| 5 | 5 | 0 | Bypass to 60CB | Unmeasured |
| 6 | 6 | 1 | Bypass to 60CB | Unmeasured |

* RB6.0 takes priority and writes six without updating RC8.2 in this routine.
  RBB.2 forces six with RC8.2 set. With RBC.2 active, `B0C1` uses the higher
  of `03B6` and `03B8` if both requests are active. `B44D/B475` step the latter.
* RC0.3 can force six with RC8.2 **clear** at `B0EC`. `C017` can set the
  output again under its own conditions. `4F5B` also writes six directly.
  These observations leave the electrical meaning of the separate bit open.
* At load 92 and 2,496 rpm, with RB8.6 set and `037E = 512`, the replay yields
  2,322 counts at `034A` for stage zero and 2,064 at stages one and six.
  The corresponding buffered commands are 2,506 and 2,248. This is a controlled
  comparison with forced inputs, independent of how often that combination
  occurs in a car. `3416`, `73EC` and `A8BB` also branch on the combined value.

### Request experiment and deployment decision

[limiter.py](limiter.py) packs the selector into the leading NOPs at `A056`,
relocates the branches and two lookup calls and shortens the two constant
loads for reduced and alternate modes. Both normal branches reach `A0B4`.
The trial loads CE9D, compares R9D, and at or above the limit jumps through
`A0CC` to the factory combine and reload at `A1A1` with stage six. Below the
limit an inactive request follows stock logic. An active request uses CEA1
on each comparison. In the hold band it exits at `A1B6` without changing the
stage or timer. Below the band it reuses the factory reset and recovery.
The low-speed reset, rapid threshold and all non-normal paths remain in place.

| In-memory check | Observed result |
|---|---|
| 6,591 then 6,592 rpm | Inactive then stage 6 on the first eligible call, delay 14 |
| Gap 64 or 96 rpm | Hold at 6,528 or 6,496 respectively. One rpm lower starts stage 5. |
| Rise to 6,560 during recovery | Stage 5 and countdown 13 hold for 20 calls, then resume at 12 below the band |
| Re-enter or overshoot | Stage 6 with fresh delay |
| Delay 0, 3 or 14 | One or two counts consumed per eligible pass, no underflow |
| Normal limit 6,496, identical to alternate | Normal immediately requests six. Alternate follows stock. |
| Reduced, alternate or fallback takeover | From identical starting RAM, the tested calls match stock RAM byte for byte |

The experiment rejects fractional bins, subtraction wrap, release at or below
the low-speed reset, and entry above the rapid threshold. These limits bound
the test implementation. The stock subtraction itself clamps at zero. With
default parameters, the only changes outside `A056–A0D3` are CE9D, its
section sum at CF2A and the program sum at C528 (F10B to E4DE). The stock
checksum routine returns success in replay. Exact regeneration is required
for reversal, so any later calibration edits cause refusal.

**Deployment remains disabled.** Neither the stage number nor RC8.2 proves
that a specific cylinder loses spark. There is no verified independent ignition
command in this trace. How the [auxiliary controllers](#processor-communication)
respond to these commands and whether fuel suppression follows remain
unresolved. The instruction harness covers only the
specified paths, flags and calls. It supplies the shared-memory acknowledgement
and test inputs. It does not model interrupts, scheduling latency, external
logic, dwell, injection edges or combustion.

1. Compare two independent installed-chip reads against the archived ORI.
   Preserve the original and hash. A different program requires a new trace.
2. Obtain receiving-side firmware or trace the interface on a simulated crank
   and cam bench. Capture all six coil and injector commands together with
   the trigger signals, starting with factory behavior. Check entry, sustained
   demand, delayed fuel changes, release, re-entry and competing faults.
   Confirm coils finish charging safely and check for missed or duplicate events.
   An EPROM programmer alone cannot observe these outputs. With spark suppressed,
   unburned fuel can damage the catalyst or ignite in the exhaust, as described in
   [Adaptronic's guidance](https://s3.amazonaws.com/adaptronicupdaterfiles/Image/Support/EN/EN_MOD_014_ENGINEPROTECTION.html).
3. Before considering a one-degree advance on 95 RON, measure crank angle against
   the timing byte at two or more points. Compare torque, wideband lambda, knock
   and temperatures under matched load for each VANOS state. These files supply
   no measured knock margin. The experiment leaves all timing tables unchanged.

## Checksums

The loop at `5789` adds zero-extended bytes into a 16-bit register. The word at the end address is excluded. It is stored little-endian. The [calculator](checksum.py) checks exactly these ranges on the paired layout.

1. `579A` checks `[1C00,C528)` against the word at `C528` (both images give `F10B`).
2. `57AE` skips the other checks if RC3.4 is set or bit 4 of `078F` is clear. Normal pointer initialization copies `0x18` from `CDA7` to `078F`, so bit 4 is set.
3. `57B9` runs 15 iterations. The first checks the index at `FC8E`. The rest use the fourteen words at `FC90–FCAB`. Subtract two from each pointer to get the section start. Read its first word to get the exclusive end. The index word at `FCAC` is a boundary and is not another section.
4. The value is `sum(image[start:end]) & 0xFFFF`. At `57F0` a mismatch sets a status bit. The result reaches `0D32` and is read by `28F9`. A separate incremental check calls the same section verifier at `4DCD`.

For the changed section `[D0C6,D598)`, ORI totals `1FAE0` and MOD totals `20754`. The stored MOD word is still `FAE0`. The recalculated bytes at `D598–D599` are **54 07**. The compensating padding at `CD00` is outside every checked section. Nothing here establishes a need to preserve the whole-file sum.

[Instruction tests](test_ms401.py) execute selected decoded instructions using a limited register and memory model. With normal check gates, status at `0D32` is 0 for ORI, 2 for MOD and 0 for the recalculated copy. The tests stop before the diagnostic handler. They do not predict whether the vehicle will start or how it will react to a fault.
