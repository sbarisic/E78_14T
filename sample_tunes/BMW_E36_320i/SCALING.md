# MS40.1 5112 physical units

Open [the optional research XDF](BMW_E36_320i_MS40.1_5112_ESTIMATES.xdf)
for comparison. Every affected entry is marked **[EST]**. The
[standard XDF](BMW_E36_320i_MS40.1_5112.xdf) retains the verified internal scales.
Both are for this archived 5112 layout. Neither establishes the calibration
or physical timing of the installed ECU. Use the estimates for inspection only.

| Quantity | Working conversion | Evidence |
|---|---|---|
| Base ignition | (X − 63) × 0.375° BTDC | Good evidence for the step. The absolute zero is inferred. |
| Injection request | X × 0.004 ms | Plausible timer step. The receiving timer is unresolved. |
| Battery offset D0B8 | X × 0.032 ms | The shift by 3 is verified. Time uses the same pulse hypothesis. |
| Coolant | Nonlinear ROM table at 2BC2 | Strong shape and direction evidence. Celsius scale fitted to a diagnostic gate. |
| Intake air | Separate NTC curve | Estimated from sensor resistance bands and a voltage point. |
| Battery | X × 0.1007 V | Fit to likely calibration breakpoints. Actual divider unknown. |
| TPS change | X × 5/256 V | Approximate ADC change above learned baseline with a nominal 5 V reference. |

X is the stored unsigned integer unless specified. The angles and times displayed
to several decimals preserve the numeric step. Their physical accuracy is lower.

## Ignition

The [M50 trigger wheel](https://support.haltech.com/portal/en/kb/articles/m50-engine)
has 60 nominal positions. At 5DC1–5DFC, 16 subdivisions per period give
6° / 16 = 0.375° per phase count. CF15 contains 66, equivalent to 24.75°.
[BMW VANOS training material, M50B20TU row](https://www.kupca.cz/E65/PDF/BMW%20Vanos.pdf#page=9)
lists a 25° intake spread change. This supports the cam timing calculation.
The spark receiver could still use a different encoding.

The 16 low-speed DB8A cells all fall within 0.125° of whole degrees under
the proposed conversion. At load 31 and 680 rpm, raw 82 gives 7.125°.
The [MS40.1 service reference](https://en.oldbmw.ru/documentation/8-documentation-for-bmw-m50b20-m50b20tu-vanos-engines-with-siemens-dme-ms400-ms401.html)
lists 7.1° ± 3° at idle. This helps choose the zero but cannot uniquely fix
it. A [published MS41 definition](https://gist.github.com/efimowtuning/3aa1390f1af431bd93bc0598b37093ab)
also uses 0.375° corrections and an approximately 23.6° offset. That is a
different DME and only corroborates the plausibility of the convention.

* D32C, D3F0, DB8A and DA50 are base values. At 6687 the controller exports
  the complemented high byte. Applying the base formula directly to a packet
  byte at 0247 would reverse the direction. 66E6 also accounts for slot trim
  and the D0C2 offset before complementing the diagnostic byte.
* D4B4, DD98 and D846 use (X − 128) × 0.375° as a change. D504 and D568
  are paired components. With RA8.1 set and the archive range, 640B applies
  the negative part of their sum. They also affect high-load enrichment.
* CF20 and CF21 are positive magnitudes subtracted from timing. The ORI
  steps of 6 and 11 would correspond to 2.25° and 4.125°. Fractional steps
  E196 and D8FE include another divisor of 256.
* The working scale gives 0.75° for two counts and 1.125° for three.
  There is no exact one-degree increment. Neither change is recommended
  from these data. The 95 RON knock margin has not been measured.

## Injection

The [fueling trace](DISASSEMBLY.md#fueling) links D196 to 034C, the
voltage-compensated slot word at 021E and the 47ED diagnostic output.
DA0E can override the running base. A second coolant curve, DA3C, feeds
04E6 through 066A at 9DC8. The 9E2E path applies corrections and adds
0388 at 9E5E before publishing to 01DF/01E1. These paths support a common
time unit. The MS40 board drawing lists a main CPU and
[two auxiliary controllers](DISASSEMBLY.md#processor-communication).
The trace reaches the injection command words. The timing of the final
injector edges remains unverified.

Three checks support testing 4 microseconds per pulse count first.

1. CE14 = 125 gives a 0.500 ms minimum. The DA0E and DA3C starting values
   include multiples of 125. D602 breakpoints 550, 1350, 2150, 2950, 3750
   and 25000 would represent 2.2, 5.4, 8.6, 11.8, 15 and 100 ms.
2. The 6400 rpm row in D6B6 and D6DE falls from 42 to 20 across the first
   800-count pulse interval. If one phase step is one nominal crank tooth
   and the table approximately holds injection end angle, the change implies
   22 × 1000 / 6400 / 800 = 0.00430 ms/count. This is a weak check because
   injection phase itself varies, other rows have different slopes, and
   the 0–119 output alone cannot establish that phase convention.
3. At a **chosen** load index 31, 680 rpm, battery code 139 and neutral
   corrections, replay returns 728 + 120 = 848 counts, or 3.392 ms. The
   [service reference](https://en.oldbmw.ru/documentation/8-documentation-for-bmw-m50b20-m50b20tu-vanos-engines-with-siemens-dme-ms400-ms401.html)
   gives 3.5 ± 0.3 ms. [Equiptech's MS40 pin tests](https://e36-talk.com/index.php?attachment%2F129717-ms40-1-1-pdf%2F=)
   give 4.1 ± 0.5 ms running. A
   [separate live session on software 5014](https://en.oldbmw.ru/diagnostics/engines/26-computer-diagnostics-of-the-m50b20-vanos-engine-dme-siemens-ms401-on-bmw-e34.html)
   recorded 4.5 ms at 736 rpm. None pairs a known raw word with a measured
   edge on this 5112 DME. Idle duration alone cannot resolve the scale.

## Coolant

The [80C196KB guide, section 11](https://www.syndex.org/kernels/196/27065103.pdf)
describes the ratiometric ADC. The 1C10 routine starts conversion, and
1CC9 copies the result into 050E + twice the channel. B106 reads the high
byte at 0513 and B146/B192 update 023E subject to filtering and faults.

At 2F9F–2FAF the ECU indexes a 256-word little-endian table by 023E.
The result schedules a timed output with a 3750-count period. Code zero
also serves as a fault selection. The inferred Celsius relationship is

```text
ticks = word_le[0x2BC2 + 2 * coolant_code]
estimated_deg_C = (ticks - 1125) * 0.1024 - 48
```

The table spans 1125–3000 ticks for nonzero codes. Common increments of
about 9.77 ticks, including half and fractional steps, are consistent with
192 degrees over this span. At 3430, ignition diagnostics require a code
strictly below CEF8 = 58. The [MS40 diagnostic reference, ignition faults](https://en.oldbmw.ru/documentation/8-documentation-for-bmw-m50b20-m50b20tu-vanos-engines-with-siemens-dme-ms400-ms401.html)
specifies above 85°C. Setting code 58 (2424 ticks) to approximately 85°C
anchors the offset. This is a fit. The ECU does not explicitly calculate
degrees Celsius here. The original table has a small local reversal at codes
86–87, so the generator uses its actual values without fitting a straight line.

| Coolant code | 40 | 51 | 58 | 65 | 83 | 126 | 151 | 175 | 197 | 229 | 250 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Estimated °C | 100 | 90 | 85 | 80 | 70 | 50.5 | 40.3 | 30.5 | 20.5 | 1 | −27 |

As an independent check, codes 187 and 65 correspond to roughly 25 and
80°C. Using the [Equiptech resistance bands](https://forum.bmwland.ru/index.php?act=attach&id=13886&type=post)
and a simple divider gives an effective pull-up around 835 ohms at both
points. The nominal pin voltages from this model at 20 and 80°C are about
3.87 and 1.27 V. The [pin tests](https://e36-talk.com/index.php?attachment%2F129717-ms40-1-1-pdf%2F=)
give 3.7 and 1.0 V. This discrepancy warrants checking the actual input
circuit, reference and sensor ground before treating the estimates as exact.

The XDF keeps the original row order, so temperatures descend as codes
increase. CEE5, CEE7 and CEF4 retain their raw editable scalar values with
estimated archive temperatures in the descriptions. TunerPro cannot apply
this table through the generator's simple linear equations. At B767, codes
above CEFB = 73 select the cooler D704 curve. Codes at or below 73 select
the warmer D70E curve. The split is approximately 75.5°C.

## Intake air and voltage

A79F reads 0511, and A7DB updates 023D on the normal path. The
[MS40 resistance data](https://forum.bmwland.ru/index.php?act=attach&id=13886&type=post)
give intake sensor midpoints of 5020 ohms at 25°C and 629.5 ohms at 80°C.
These yield a two-point NTC beta of about 3975 K. Using the
[MS40 pin 85 test](https://e36-talk.com/index.php?attachment%2F129717-ms40-1-1-pdf%2F=)
of 3.0 V at 20°C with a nominal 5 V reference gives a modeled 4.20 kΩ pull-up.
For code X use R = 4201 × X / (256 − X) and T = 1 / (1/298.15 + ln(R/5020)/3975) − 273.15.
This is weakest outside the source temperature range, especially near either ADC rail.
It predicts 20.2°C at 153 and 58.3°C at 61.

* **Battery.** BC44 copies 01AE to 051E. B4A9 uses that byte to update 023F.
  D086, D0AA and D0B8 share D050. A fit through zero to assumed breakpoints
  6, 7, 8, 10, 12, 14, 16 and 25 V gives 0.10071 V/count. The research
  view uses 0.1007. Code 139 gives 14.00 V. The last point may be an
  extrapolation endpoint. These nominal voltages are inferred from the
  grid and do not establish divider gain or offset.
* **Throttle.** 5012 reads 050F. At 528D, R33 is the nonnegative difference
  between R32 and 0C37. At 5 V nominal, the 143-count D4EA threshold is
  about 2.79 V **above the learned baseline**. CFEC uses the same signal.
* **Oxygen sensor.** 710C reads 0515 into the 02A7 path. A first estimate
  at the ADC is 5X/256 V. Pin conditioning remains uncertain. CF0B and
  CF0C are fractions of a moving span and remain percentages.

## What would settle the remaining uncertainty

First compare two independent reads from the installed DME with the 5112
reference. An EPROM programmer alone can only verify contents.

| Signal | Measurement needed |
|---|---|
| Ignition | Pair timing bytes and corrections with indexed crank and cylinder-one spark capture at two or more distinct angles. Separate coil dwell from the spark edge. |
| Injection | Compare 021E and cylinder-one injector command duration at several pulse widths and battery voltages. Fit slope and intercept separately. |
| Temperatures | Pair 023E and 023D with known sensor resistances or independent temperatures at cold, room and warm points. Check the ADC reference and sensor ground. |
| Voltage | Compare 023F against measured DME supply at multiple points. Record 050F and 0C37 separately for the throttle. |

Rebuild with `python research_units.py` and check with `python research_units.py --check`.
The [tests](test_research_units.py) check file layout, equation inversion, lookup
examples and branch boundaries. They do not model hardware or test the TunerPro UI.
