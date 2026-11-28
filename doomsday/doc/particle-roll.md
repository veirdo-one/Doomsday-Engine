# Particle roll

Billboard particles in a Generator definition can rotate. This is available in
Doomsday 2.3.3 (build 3870) and later.

*Roll* is rotation around the viewing direction: the particle's texture turns in
the screen plane, like a sprite spinning on the spot. It applies to the point and
texture particle types (`pt_point`, `pt_texNN`). It does not apply to line
particles (`pt_line`) or 3D model particles (`pt_modelNN`); model particles are
rotated with the older `Spin` key (yaw and pitch).

## Stage keys

These keys go inside a `Stage` block of a `Generator` definition.

| Key               | Value                  | Default | Description |
|-------------------|------------------------|---------|-------------|
| `Roll`            | degrees per second     | 0       | Roll speed of the particle while it is in this stage. |
| `Roll resistance` | 0 to 1                 | 0       | Fraction of the roll speed lost on every tic. `0.05` slows the spin by 5% each tic. |

## Stage flags

Use these in the stage's `Flags`. The `ptf_` prefix can be left out.

| Flag                          | Description |
|-------------------------------|-------------|
| `ptf_rndroll` (`ptf_randomroll`) | Choose a random starting angle when the particle enters the stage. |
| `ptf_zeroroll`                | Reset the angle to 0 when the particle enters the stage. |

## How it behaves

- **Angle:** every particle has its own roll angle. Without `ptf_rndroll` or
  `ptf_zeroroll` it starts at 0 when spawned.
- **Speed:** the roll speed is taken from the stage when the particle enters it,
  then decays by `Roll resistance` on every tic. The angle carries over from
  stage to stage, so the speed changes in steps between stages. Use several short
  stages for a smoother change.
- **Direction:** like `Spin`, the direction alternates between particles, so about
  half of them turn clockwise and half counter-clockwise. A positive value is
  counter-clockwise for one half and a negative value swaps which half that is.
  It is not possible to make all particles turn the same way.
- **Random angle per stage:** `ptf_rndroll` is applied every time a particle enters
  a stage that has it. Put it on the first stage only if you want a random angle
  at spawn and a smooth spin afterwards. Put it on later stages to give the
  particle a new random angle there, which appears as an instant jump.
- **Flat particles:** with `ptf_flat` (`ptf_hflat`, `ptf_vflat`) a particle that
  rests on a floor or ceiling rotates in that plane, and one on a wall rotates in
  the wall's plane.
- **Lifetime:** the roll angle is a plain angle with no limit; it wraps around.

## Examples

A particle that starts at a random angle and spins at half a turn per second:

```
Generator {
    Mobj = "ZWALLTORCH"
    Flags = static | blendadd
    Speed = 0.5
    Vector { 0, 0, 1 }
    Spawn Age = -1
    Max Age = -1
    Particles = 100
    Spawn Rate = 0.3
    Stage {
        Type = tex11
        Tics = 35
        Color { 1.0, 1.0, 1.0, 1.0 }
        Radius = 20.0
        Roll = 180
        Flags = bright | rndroll
    }
    Stage {
        Type = tex11
        Color { 1.0, 1.0, 1.0, 0.0 }
        Radius = 20.0
        Flags = bright
    }
}
```

A spin that eases out, starting at one turn per second:

```
Stage {
    Type = tex11
    Tics = 35
    Roll = 360
    Roll resistance = 0.05
    Flags = bright | rndroll
    ...
}
```

A particle that is fast at first and then slows down in steps:

```
Stage { Type = tex11  Tics = 12  Roll = 360  Flags = bright | rndroll  ... }
Stage { Type = tex11  Tics = 12  Roll = 120  Flags = bright             ... }
Stage { Type = tex11  Tics = 11  Roll = 0    Flags = bright             ... }
```

A new random angle in every stage (instant jumps):

```
Stage { Type = tex11  Tics = 12  Flags = bright | rndroll  ... }
Stage { Type = tex11  Tics = 12  Flags = bright | rndroll  ... }
Stage { Type = tex11  Tics = 11  Flags = bright | rndroll  ... }
```

## Notes for developers

- The new keys are in `ded_ptcstage_t` (`dedtypes.h`) and are read by the DED
  parser in `dedparser.cpp`.
- The flags `ptf_zeroroll` (0x2000) and `ptf_rndroll` (0x4000) are defined in
  `net.dengine.base.pack/defs/flags.ded` and match `Generator::ParticleStage::ZeroRoll`
  and `RandomRoll` in `generator.h`.
- Each particle keeps its roll angle and roll speed in `ParticleInfo`. They are
  updated in `Generator::spinParticle` and initialised in `setParticleAngles`
  (`generator.cpp`).
- The rotation is applied when the particle quads are drawn, in `drawParticles`
  (`rend_particle.cpp`).
- The flags live in a definition pack, which is regenerated when CMake runs its
  configure step. After changing `flags.ded`, re-run the whole
  `doomsday/build/macx/build_arm64.sh`, not just `ninja`, or the engine will not
  know the new flags.
