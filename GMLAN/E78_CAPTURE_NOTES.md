# E78 programming traffic in the archived recordings

## What was recorded

The strongest evidence in this workspace is in
`sources/hptuners_com_sniffing.zip`. Its April 2022 recording identifies
**USB Serial Device (COM9)** and **MPVI2+**. The serial stream names
**VCM Editor 4.10.7** and contains two E78 labels. The installed VCM Editor
Beta 5.3.102 is a different build. Its managed assembly references
`System.IO.Ports.SerialPort` and serial receive events. This establishes
serial capability but does not prove that the two versions use identical
protocols.

The recording is on the PC side of the interface. CAN IDs, bus timing and
the number of vehicle-side frames per serial message remain unverified.

```text
VCM Editor  <-- recorded serial traffic -->  MPVI2+  <-- vehicle CAN -->  E78
```

## Evidence of a read

| Archive member | Observation |
|---|---|
| recording.dmslog8 | Serial port properties, COM9, MPVI2+ boot text and two E78 labels |
| write.bin | 134,664 bytes. Includes VCM Editor identification and 6,144 consecutive 19-byte units with the same five-byte prefix in the bulk phase. |
| read.bin | 5,946,801 bytes. Includes MPVI2+ startup text. Grouping by a repeated nine-byte prefix gives 1,536 large intervals of 3,491–3,858 bytes. |
| tune.hpt | v13, a single group, three image records matching the compact E78 layout, and a final logical length of 2 |

The filenames appear to refer to reads and writes **at the serial port**.
The host sends small repeated units while much more data comes back.
This is consistent with reading an ECU. It does not show a confirmed ECU
erase or flash write. The counts are from byte patterns in the streams.
They are not validated protocol boundaries or counts of CAN frames.

The counts fit a possible 3 MiB read. 6,144 times 512 bytes and 1,536 times
2,048 bytes both equal 3,145,728 bytes. This arithmetic is a hypothesis.
Neither the payload sizes nor a complete physical read have been established.
The HPT file's presence in the same archive does not prove its origin.

## Evidence needed on the vehicle side

The two `GMLAN/**/test_capture.txt` files are identical after newline
normalization. They represent one capture of 53,534 frames. Neither it nor
the seven `ecumaster/can_logs/*.candump` files shows standard IDs in the
0x7E0–0x7EF range. That filter alone cannot rule out other addressing.
No synchronized CAN trace of the April 2022 serial session was identified.

For comparison, collect a timestamped listen-only CAN trace alongside a
serial recording of the same supported operation. Preserve bus channel,
identifier width, CAN ID, DLC, data and dropped-frame counts. A read is
sufficient to study transport. A separately identified programming trace
would be needed to establish the write sequence. The current Arduino sketch
has its receive loops and interrupt registration commented out.

Compare reassembled message lengths and timing with the serial intervals.
Where ISO-TP is present, distinguish First Frames, Flow Control and
Consecutive Frames before counting application messages. A serial unit
may span several CAN frames. The interface's startup bitrate message
describes defaults and cannot confirm the bitrate used in that session.

References include [HP Tuners' description of vehicle reads and writes](https://support.hptuners.com/support/solutions/articles/153000064356-how-to-read-license-and-flash-an-ecm)
and [ISO-TP framing and flow control](https://docs.kernel.org/networking/iso15765-2.html).
