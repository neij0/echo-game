class_name FaceLight
extends OmniLight3D
## A soft light that lights only the character's own model (its cull mask is
## the model's render layer, CharacterModel.model_layers), carried a little in
## front of and above the face along the player's facing. The player's own
## PlayerLight leaves that layer out: at the top of her head it blew out the
## head and left the face dark, and close enough to light the face it turned
## it white. The world is lit exactly as before; this light reaches nothing
## else, casts no shadow and puts no glow in the fog.
## The Brightness setting (Game.brightness) scales it like the player lights.

## Distance in world units where the light has faded to nothing (it only
## needs to cover the character).
@export var radius: float = 2.6
@export var base_energy: float = 2.2
@export var light_color_tint: Color = Color(0.82, 0.91, 1.0)
## How fast the light falls off with distance (1 = natural).
@export var falloff: float = 1.0
## How far in front of the player (along their facing) the light is carried,
## in world units. Its height is the node's own y.
@export var forward_offset: float = 0.55
## How fast the light swings round when the player turns (1/s).
@export var follow_rate: float = 8.0

@onready var _player: Player = get_parent() as Player
var _height: float = 0.0
var _direction: Vector3 = Vector3.BACK


func _ready() -> void:
	omni_range = radius
	omni_attenuation = falloff
	light_color = light_color_tint
	light_energy = base_energy
	shadow_enabled = false
	light_volumetric_fog_energy = 0.0
	_height = position.y
	if _player:
		var facing: Vector3 = Vector3(_player.facing.x, 0.0, _player.facing.z)
		if facing.length_squared() > 0.0001:
			_direction = facing.normalized()
	_place(1.0)


func _physics_process(delta: float) -> void:
	_place(1.0 - exp(-follow_rate * delta))


func _process(_delta: float) -> void:
	# Looked up by path (not the Game global), like PlayerLight.
	var game := get_node_or_null("/root/Game") as GameState
	light_energy = base_energy * (game.brightness if game else 1.0)


## Moves the light towards its spot in front of the player (share: 1 = at
## once). It turns round the player, never across them.
func _place(share: float) -> void:
	if _player:
		var facing: Vector3 = Vector3(_player.facing.x, 0.0, _player.facing.z)
		if facing.length_squared() > 0.0001:
			var turn: float = _direction.signed_angle_to(facing.normalized(), Vector3.UP)
			_direction = _direction.rotated(Vector3.UP, turn * share).normalized()
	position = Vector3(_direction.x * forward_offset, _height, _direction.z * forward_offset)
