# Project Brief — Sonic Levitation

## 1. Concept

A 90° arc of 19 instruments — **13 drums** and **6 trumpets** — surrounds a small object. The instruments drive an acoustic levitation system: a transducer emits a wave, a reflector returns it, and the resulting standing wave holds the object at a pressure node. The visible performance is musical; the invisible mechanism is ultrasonic.

## 2. What the original sketch specified

| Element | Given | Interpretation |
|---|---|---|
| Instruments | 19 total = 13 drums + 6 trumpets | Counts are consistent: 13 + 6 = 19 |
| Placement | 90° arc from the object | Sources occupy a quarter-circle, not a full surround |
| Transducer | "like a speaker" | Wave emitter; in practice an ultrasonic piezoelectric transducer |
| Reflector | helps focus waves on the object | Rigid boundary that returns the wave to form a standing wave |
| Gap rule | distance = multiple of λ/2 | Standing-wave resonance condition; trap sites are λ/2 apart |

## 3. Side view — standing wave

```
   transducer                                              reflector
   (emitter)                                               (rigid wall)
      |))))))))))))))))))))))))))))))))))))))))))))))))))))))|
      |         |         |         |         |         |  |
    x=0       λ/4       3λ/4      5λ/4      7λ/4      9λ/4   x=L=n·λ/2
   antinode    ●         ●         ●         ●         ●    antinode
               ↑         ↑         ↑
            node      node      node   ← pressure nodes (trap sites)
                                  ↑
                              object held here

   L = n · λ/2        n = 1, 2, 3, ...
   node positions:    x = (2m+1) · λ/4     m = 0, 1, ..., n-1
```

The object sits at a **pressure node**, where the time-averaged acoustic radiation force balances gravity. For a rigid reflector the wall is a pressure antinode; the emitter face is approximately one too.

## 4. Top view — 90° instrument arc

```
                         6 trumpets: +20° … +45° (5° steps)
                              ▲ ▲ ▲ ▲ ▲ ▲
       13 drums: -45° … +15°  ● ● ● ● ● ● ● ● ● ● ● ● ●
              (5° steps)       ╲        │        ╱
                                ╲       │       ╱
                                 ╲      │      ╱
                                  ╲     │     ╱
                                   ╲    ●    ╱     ● = object at focus
                                    ╲   │   ╱
   ┌─────────────────────────────────╲──│──╱
   │  REFLECTOR                       ╲ │ ╱
   └───────────────────────────────────●─╱──────────────────
                                       emitter plane (arc)

   Standing-wave axis: emitter arc midpoint → object → reflector
   Gap L = n·λ/2 measured along this axis.
```

See [setup-diagram.svg](setup-diagram.svg) for a scalable vector version.

## 5. Subsystems

| Subsystem | Role | Practical implementation |
|---|---|---|
| Source array | Generate the levitation field | 19 phase-locked ultrasonic emitters co-located with the visible instruments, or one emitter driven by the instrument mix |
| Reflector | Return the wave; set the resonance | Flat rigid plate on a micrometer stage, perpendicular to the axis, opposite the arc midpoint |
| Trap zone | Hold the object | Pressure node nearest the geometric focus; object size must be smaller than λ/2 |
| Control layer | Play the instruments | Audio interface + FPGA/DDS generating per-channel amplitude and phase from drum/trigger signals |
| Sensing | Keep the trap stable | SPL monitor, position sensor (camera/photodiode), feedback loop adjusting phase/gap |

## 6. Definition of a working prototype

1. Standing wave established with measured gap `L = n·λ/2` at a single carrier frequency.
2. A light object (≤ λ/2) captured at a pressure node for ≥ 10 s.
3. All 19 channels phase-locked to a master oscillator; trap remains stable while instruments trigger.
4. Reflector adjustable in steps of λ/4 so the focus can be moved between nodes.
5. SPL at the trap measured and logged; enclosure interlock active.

## 7. Scale continuum — feather to mountain

The intended object ranges from a feather to a mountain. That is not one regime:

```
d_max ≈ 126 / ρ_p   metres   (at the 194 dB air ceiling, Φ = 2/3)
f_suggest = 0.8 · c / (2d)   (so the object fits one node)
```

| Object | d | ρ_eff | Suggested f | SPL needed | Verdict |
|---|---:|---:|---:|---:|---|
| Feather | 10 cm | 30 | 1.37 kHz | 165 dB | Feasible, enclosed |
| EPS bead | 4 mm | 50 | 34.3 kHz | 153 dB | Standard levitator |
| Water droplet | 2 mm | 1000 | 40 kHz | 166 dB | Feasible, high power |
| Rock sphere | 10 cm | 2700 | 1.37 kHz | 185 dB | Extreme, near limit |
| Mountain | 1 km | 2700 | 0.137 Hz | 225 dB | Impossible |

The simulator lets you move continuously across this range with the diameter and density sliders. Porous objects such as feathers have a lower acoustic contrast factor than the rigid-sphere assumption, so treat their numbers as optimistic.

## 8. Open questions

- Object material and size? (Determines carrier frequency and SPL budget.)
- Should instruments be literal sound sources, or controllers for hidden ultrasonic emitters?
- Full 90° arc on one side only — is a second reflector needed for lateral confinement?
- Is the installation intended for an audience? If yes, the SPL and enclosure design dominate everything else.
