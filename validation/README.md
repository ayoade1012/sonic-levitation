# Physics cross-check

`cross_check.py` is an independent, dependency-free implementation of the
formulas in `lib/physics.dart`. It prints the wavelength, required SPL and
maximum liftable diameter for every object preset.

```sh
python3 validation/cross_check.py
```

The values it prints (40 kHz wavelength 0.008575 m, half-wavelength 0.0042875 m,
water-like SPL ~166 dB at 40 kHz and ~194 dB at 60 Hz, rock ceiling ~1 m) are
the same ones asserted by `test/physics_test.dart` in CI. If both pass, the
Dart model and this independent implementation agree.

`calibration.py` converts measured per-channel arrival phases into the `CAL:[...]`
command accepted by the firmware. See `firmware/CALIBRATION.md`.
