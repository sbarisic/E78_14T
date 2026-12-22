# BMW E36 320i • Siemens MS40.1

Open [BMW_E36_320i_MS40.1_5112.xdf](BMW_E36_320i_MS40.1_5112.xdf) in TunerPro.
Use [the ORI](Bmw%20320%205wk9%20002.ori) as the base and
[the MOD](Bmw%20320%205wk9%20002.Mod) as the comparison. Select **All files**
if the file picker hides either extension. Start in **Changed tables and related data**.

**Use this definition for analysis.** The supplied MOD fails a firmware section
check. Neither file was read from the photographed ECU or verified on a car.
The [firmware analysis](DISASSEMBLY.md) explains the ignition selection,
scaling, conditional corrections and checksums. The [annotated listing](MS401_5112_focus.asm)
contains the relevant 80C196KB instructions.

## Rev limiter

Open **Rev limiter** in TunerPro. Both files have the same settings. The ECU
compares speed in steps of **32 rpm**. Each RPM value in the XDF is the stored
byte multiplied by 32.

| Setting | File offset | ORI and MOD |
|---|---|---:|
| Normal entry | `0xCE9D` | 6,496 rpm |
| Reduced entry | `0xCE9E` | 2,496 rpm |
| Alternate entry | `0xCE9F` | 6,496 rpm |
| Fallback entry curve at raw R33 values 3, 11 and 64 | `0xCFEC` | 1,504 / 3,488 / 6,016 rpm |
| Release hysteresis | `0xCEA1` | 64 rpm |
| Rapid escalation threshold | `0xCEA2` | 6,592 rpm |
| Stage delay reload | `0xCDFE` | 14 counts |

The ECU requests stage 1 of 6 when speed reaches the selected entry limit.
With the normal limit active, the next step depends on engine speed.

| Engine speed | What the limiter requests |
|---|---|
| 6,592 rpm and above | Increase by one stage each pass, up to six. |
| 6,464–6,591 rpm | Increase by one stage after the delay, even if speed has fallen slightly below entry. |
| 6,432–6,463 rpm | Hold both the current stage and the countdown. |
| Below 6,432 rpm | Drop one stage immediately, then continue stepping down after each delay. |

The hold band starts at the selected entry limit minus the hysteresis. Rapid
escalation has its own absolute threshold. The delay counts down by one or two
per eligible pass, so a fixed millisecond value would be misleading. The
[firmware trace](DISASSEMBLY.md#rev-limiter) establishes the requested stage.
How the ECU applies that request to fuel or spark remains unverified.

After editing, [check the section sums](#reproduce) on the saved copy.

## What changed

Both 65,536-byte files contain `MS4001644090293`, `1738775`, `6577015112`
and `6577015012`. They came from the `Ori` and `Mod` subfolders of
`E:\Torrents\ECU ORIGINAL MAPS 2001 TO 2019\BMW\Serie 3 E36\2.0 24V`.
The original names and contents are preserved. The ORI designation comes from the archive.

| File offsets | View | Columns × rows | Changed bytes | MOD minus ORI, byte sum |
|---|---|---:|---:|---:|
| `0xD32C–0xD3EB` | Base ignition A, shifted VANOS phase | 12 × 16 | 90 | +479 |
| `0xD3F0–0xD4AF` | Base ignition B, rest or fallback | 12 × 16 | 171 | +2,532 |
| `0xD4B4–0xD4D7` | Post-start ignition correction | 6 × 6 | 20 | +177 |
| `0xCD00–0xCD0C` | Padding outside the directories | 13 × 1 | 13 | −3,188 |

A and B agree in 29 of 192 cells in the ORI and 191 of 192 in the MOD.
The sole remaining difference in the MOD is the last cell at load index 192,
6496 rpm. A reads 147 and B reads 146. The unchanged 16-bit surface at
`0xD196` uses the same lookup coordinates and writes a separate result.

### Spot checks in TunerPro

| Table | Load index | RPM | ORI display | MOD display |
|---|---:|---:|---:|---:|
| `0xD196` | 12 | 416 | 322 | 322 |
| `0xD32C` | 42 | 1216 | 146 | 158 |
| `0xD3F0` | 42 | 1504 | 130 | 176 |
| `0xD4B4` | 74 | 2336 | −48 | −33 |

## How the definition was derived

The master index at `0xFC8E` contains ten table-directory pointers starting
at `0xFC98`. Each points at a little-endian count followed by absolute
cell-data offsets. One or two axis pointers immediately precede each payload.
The generator treats the first axis as columns and the second as rows. For
example, the bytes `FE D0 0B D1` before `0xD32C` point to the 12 and 16
breakpoints at `0xD0FE` and `0xD10B`.

The XDF contains six constants, 83 curves and 60 surfaces, plus a separate padding view.
The 122 byte tables and 21 little-endian word tables fit their record boundaries,
including alignment after odd-length byte arrays. Axis labels are static copies
of the breakpoints shared by these images. Version 0.3 scales the limiter and traced speed axes,
centers `0xD4B4` at 128 and retains absolute ignition in counts. Most other
tables are still raw. The definition does not automatically update checksums.

## Section checks

For each indexed section, the opening word points to the stored little-endian
sum. Adding the bytes from the opening word up to, but excluding, the stored
sum and keeping the low 16 bits reproduces all 14 section values and the
master index value in the ORI. The MOD matches 14 of these 15 checks.

For `0xD0C6–0xD597`, the MOD computes to `0x0754`. The word at `0xD598`
still reads `0xFAE0`. The padding change balances the whole-file byte sum
but falls outside this section. The separate program sum also matches in both
images. The decoded routine reports status `0x02` for the supplied MOD with
the image's section checks enabled. Physical ECU behavior remains untested.

## Reproduce

From this directory with Python 3.9 or later, use the standard library tools below.

```powershell
python build_xdf.py --check
python -m unittest -v
python checksum.py
```

The checksum audit intentionally returns exit code 1 for the mismatched MOD.
To recalculate a copy, supply a new output name. The tool refuses overwrites,
program changes and other firmware layouts. It preserves all padding.

```powershell
python checksum.py "Bmw 320 5wk9 002.Mod" --out "MS401_5112_recalculated.bin"
python checksum.py "MS401_5112_recalculated.bin"
```

To rebuild the XDF or generate listings, run the relevant command below.

```powershell
python build_xdf.py
python mcs96.py --focus --output MS401_5112_focus.asm
python mcs96.py --output MS401_5112_full.asm
```
