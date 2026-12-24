class_name PulseImpactStyle
extends Resource
## The look of a pulse leaving its source (PulseImpact): the energy gathers in
## the source's core (the Echo's chest crystal), then leaves it as a thin,
## translucent shell of light riding the sonar's front. Only the look: the
## front starts, travels and reveals as before. Nothing here may cover a
## character: the shell is drawn behind them and is clear in its middle.
## vfx/echo_pulse_impact.tres = the Echo's (her cyan-white, in every world).

@export_group("Colour")
@export var color: Color = Color(0.4, 0.86, 1.0)
## The thin highlight on the shell's edge and the glint in the core.
@export var edge_color: Color = Color(0.82, 0.97, 1.0)

@export_group("Gather")
## Seconds the energy takes to run into the core, and the glint's afterglow.
@export_range(0.0, 0.3) var gather_time: float = 0.07
@export var glint_time: float = 0.2
## Size of the gathering ring at its widest (units).
@export var gather_radius: float = 0.55
## Size and brightness of the glint in the core.
@export var glint_radius: float = 0.1
@export var glint_energy: float = 1.3
@export var ring_energy: float = 0.4

@export_group("Shell")
## How far the shell can be seen (units; never farther than the pulse).
@export var shell_reach: float = 6.5
## Height of the shell as a share of its width (it hugs the floor).
@export_range(0.1, 1.0) var shell_flatness: float = 0.55
## Brightness of its edge, how thin the edge is, and of its clear inside.
@export var edge_energy: float = 0.42
@export var edge_power: float = 5.0
@export var fill_energy: float = 0.012
## A second, fainter shell this share behind the first.
@export_range(0.0, 1.0) var echo_at: float = 0.74
@export_range(0.0, 1.0) var echo_share: float = 0.4
## Slow unevenness along the edge, so it reads as water, not as a circle.
@export_range(0.0, 1.0) var shimmer: float = 0.45
## Seconds the shell takes from the core to the sonar's front.
@export var catch_up_time: float = 0.1

@export_group("Light")
## The light the release throws on the world (it reveals nothing more).
@export var light_energy: float = 9.0
@export var light_range: float = 5.0
@export var light_time: float = 0.28
## Height above the core, so the floor right under it is not burnt white.
@export var light_lift: float = 0.5
