class_name KillBurstStyle
extends Resource
## The look of an Exposed kill (KillBurst, vfx/guardian_kill_burst.tres): one
## thin ring close round the spot and a few embers rising from it. Small and
## short on purpose: the hit stop, the shake and the sound carry the weight,
## and the players beside the kill must stay in view.

@export_group("Ring")
@export var color: Color = Color(1.0, 0.76, 0.3)
@export var ring_energy: float = 0.9
## Radius at the start and at the end (units).
@export var ring_from: float = 0.35
@export var ring_to: float = 0.95
@export var ring_time: float = 0.28

@export_group("Embers")
@export var ember_texture: Texture2D
@export var ember_color: Color = Color(1.0, 0.8, 0.4)
@export var ember_energy: float = 3.6
@export var ember_count: int = 14
@export var ember_size: float = 0.17
@export var ember_time: float = 0.55
@export var ember_speed_min: float = 0.8
@export var ember_speed_max: float = 2.4
## Upward pull (units / s²).
@export var ember_rise: float = 1.6
