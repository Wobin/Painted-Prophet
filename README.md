# Painted Prophet

Recolours the boss fight against Rodin Karnak, Prophet of Decay, in **Spillway** (the finale of
Terror In The Depths). The fight reads as two colours, and the mod gives each its own settings group:

- **Nurgle (green)**: the dance rings on the floor, the teeth indicator, the green projectile and
  its burst.
- **Warp (red)**: the moving walls, the barrier ring, the red projectile, its burst and
  impact, and the force-push with its warning.

It is client-side: only you see the colours, and it changes nothing about the fight itself.
Nothing is ever hidden, because these effects are the boss's attack telegraphs.

## Settings

Open the mod options. There are two colour groups, Nurgle and Warp, and each has:

- **Group colour**: Base (the game's own colour), Set colour, or Rainbow.
- **Set colour**: the colour picker used by Set colour.
- **Brightness**: 1 to 15, where 8 is the game's normal brightness.

A darker colour comes out dimmer. The darkest colours, and black, show at the lowest brightness rather than
disappearing.

Every part of a group can also have its own colour and brightness. A part starts on **Same as group**
and can be changed to Base, Set colour or Rainbow.

| Group | Parts |
|---|---|
| Nurgle | Dance rings, Ring splash, Teeth indicator, Green projectile |
| Warp | Shockwave warning, Force-push, Red projectile, Walls, Barrier ring |

**Base options**, at the end, holds **Debug logging**, which writes the `/pp_check` report to the console log.

A colour change shows on each effect the next time it appears; the dance rings follow it at once.
The fire in the middle of the rings appears once per dance and keeps its colour until that dance ends.
Rainbow cycles on the rings while they exist and picks a hue for everything else as it appears.

## What changes colour

**Yes** means it has been seen recoloured in game.

| What you see | Family | Recolours? |
|---|---|---|
| Dance rings on the floor (the four rings and the centre) | Nurgle | Yes |
| Big green splash of the ring slices | Nurgle | Yes, in the nearest of 24 colours or white |
| Spores, gas and sparks of the ring slices | Nurgle | Yes |
| Splash, gas and sparks at the centre of the rings | Nurgle | Yes; the splash uses the nearest of 24 colours or white |
| Spores on the teeth indicator and its burst | Nurgle | Yes |
| Gas, spray and droplets of the green projectile's burst and impact | Nurgle | Yes |
| Green core of the green projectile, its burst and its impact | Nurgle | Yes |
| Green core of the teeth indicator and its burst | Nurgle | Yes |
| Light on the ground from the teeth indicator's burst | Nurgle | Yes, in the nearest of 24 colours or white |
| Green projectile dense cloud | Nurgle | Yes |
| Flies around the green projectile | Nurgle | Yes |
| Lights of the green projectile, its burst and its impact | Nurgle | Yes, in the nearest of 24 colours or white |
| Shards of the green projectile's impact | Nurgle | Yes, in the nearest of 24 colours or white |
| Shockwave warning: pulse on the staff | Warp | Yes |
| Shockwave warning: large marking on the floor | Warp | Yes |
| Shockwave warning: light from the staff | Warp | Yes, in the nearest of 24 colours or white |
| Red projectile outer clouds | Warp | Yes |
| Red projectile core and inner glow | Warp | Yes, in the nearest of 24 colours or white |
| Lightning inside the red projectile and its burst | Warp | Yes, in the nearest of 24 colours or white |
| Red projectile burst cloud | Warp | Yes |
| Red projectile burst body | Warp | Yes |
| Red projectile burst sparks and embers | Warp | Yes |
| Lights of the red projectile, its burst and its impact | Warp | Yes, in the nearest of 24 colours or white |
| Red projectile impact cloud | Warp | Yes |
| Red projectile impact spray, sparks and flash | Warp | Yes |
| Walls (second dance phase): smoke | Warp | Yes |
| Walls (second dance phase): lightning | Warp | Yes |
| Barrier ring smoke (second dance phase) | Warp | Yes |
| Barrier ring flames | Warp | No |
| The force-push shockwave: final cloud | Warp | Yes |
| The force-push shockwave: sparks and core | Warp | Yes |
| The force-push shockwave: waves, embers and ground light | Warp | Yes, in the nearest of 24 colours or white |
| Teeth, screen effects, other light glows | either | No |

The barrier ring's smoke and the shockwave warning's floor marking are coloured directly on the game's own effects, and
the four dance rings on their own markings. Everything else in the table is a recoloured copy of the game's effect, which
the mod serves through `bin\asset-redirect.dll` and loads in missions while at least one part that uses copies is not
Base. The barrier ring is the only part that uses none.

The splash cannot be adjusted while the game runs, so it comes in 24 fixed colours plus white: it uses the nearest one at
full strength, and neither Brightness nor a darker colour changes it. The other rows marked "nearest of 24 colours or
white" work the same way. The rest take your colour and brightness.

If the copies cannot be used, the game's own effects appear instead. The splash then stays green, the gas only shifts
between red and green, only the final cloud of the force-push takes your colour, the shockwave warning's pulse and the
lightning in the walls stay red, and the projectiles keep the game's lights and sparks. Two patched game files keep the
green projectile's core and the red projectile's burst body in your colour in that case.

## After a game update

The mod checks the game's files before it uses its copies, and checks that every game resource the copies need still
exists. If an update changed either, the copies stay off until the mod is updated, and a notice in chat says so.

## Troubleshooting

Type `/pp_check` in chat. It shows whether the recoloured copies are in use, your current settings, and how many
effects were seen and coloured. The full report goes to the console log. Turn on **Debug logging** in the mod options to
write the same report at launch, and again after a mission in which the boss's effects appeared.

In the console log, the **effect copies** line gives the state of the copies:

- **files unpacking**: the copies are being written to `Painted Prophet` in the game's data folder, beside `console_logs`. This happens once after a new version is installed and takes a moment.
- **files pending**: the files are still being checked. This takes a moment after launch.
- **files active, package loaded**: ready.
- **files active, package loading**: the package is on its way.
- **files active, package not loaded**: normal in the hub, or while every part that uses copies is Base.
- **files in use** or **restart_required**: the game had already read the original file. Restarting the game clears it.
- **files refused** or **incomplete**: a game update changed a file or removed a resource. See After a game update.
- **files damaged**: a file of the mod is not what it should be. The copies are written again at the next game start. If it returns, reinstall the mod.
- **files unwritable**: the copies could not be written to disk. The reason is in the console log.
- **files displaced**: another mod replaces the same game file.
- **files unavailable**: `asset-redirect.dll` did not load.
- **files off**: the game's file format changed, or the redirect library did not load.

Each **redirect** line gives the state of one of the two patched files that stand in when the copies cannot be used:

- **pending**: still being checked.
- **armed**: installed, the game has not read it yet.
- **active**: the game has read it.
- **stale** or **restart**: the game had already read the original file. Restarting the game clears it.
- **refused**: a game update changed the original file.
- **displaced**: another mod replaces the same file.
- **unavailable**: `asset-redirect.dll` did not load.

## Install

Unzip into your `mods` folder so that you have `mods/Painted Prophet/Painted Prophet.mod`, then add
`Painted Prophet` to `mod_load_order.txt` (or let your mod manager do it). If you also use
Polychromatic, list Painted Prophet above it.

Nexus: https://www.nexusmods.com/warhammer40kdarktide/mods/1385
Source: https://github.com/Wobin/Painted-Prophet
