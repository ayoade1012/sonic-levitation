#!/usr/bin/env python3
"""Turn per-channel phase measurements into a firmware CAL:[...] command.

When only channel i is driven, a reference microphone at the trap reports the
phase of the arriving wave. Every channel should arrive with the same phase at
the target; the difference is that channel's calibration offset.

Input CSV (one row per channel, header optional):

    channel,phase_deg,amplitude
    0,123.4,0.91
    1,115.8,0.88
    ...

Run:

    python3 validation/calibration.py measurements.csv

Prints the CAL command to paste into the Teensy serial monitor. With no file it
prints a worked 19-channel example so you can see the format.
"""
import csv
import sys

CHANNELS = 19


def load_rows(path):
    rows = {}
    with open(path, newline="", encoding="utf-8") as handle:
        for row in csv.DictReader(handle):
            index = int(row["channel"])
            rows[index] = (float(row["phase_deg"]), float(row.get("amplitude", 1.0)))
    if len(rows) != CHANNELS:
        raise ValueError(f"expected {CHANNELS} channels, got {len(rows)}")
    return rows


def offsets_from(rows):
    # Reference is the circular mean of the measured phases, weighted by the
    # received amplitude so weak/noisy channels have less influence.
    sx = sy = 0.0
    for phase, amp in rows.values():
        import math
        rad = math.radians(phase)
        sx += amp * math.cos(rad)
        sy += amp * math.sin(rad)
    reference = math.degrees(math.atan2(sy, sx)) % 360.0

    result = []
    for index in sorted(rows):
        phase, _ = rows[index]
        offset = (reference - phase) % 360.0
        result.append(round(offset, 2))
    return result


def mock_rows():
    import math
    return {
        i: ((37.0 + 5.0 * math.sin(i * 0.7)) % 360.0, 0.9)
        for i in range(CHANNELS)
    }


def main():
    if len(sys.argv) > 1:
        rows = load_rows(sys.argv[1])
    else:
        rows = mock_rows()
        print("# No CSV given — showing worked example measurements.")

    offsets = offsets_from(rows)
    print("CAL:[" + ",".join(f"{v:.2f}" for v in offsets) + "]")


if __name__ == "__main__":
    main()
