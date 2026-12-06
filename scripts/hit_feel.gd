class_name HitFeel
extends Resource
## How a landed melee hit feels: the hit stop, the camera shake, the white
## flash on the creature, the stagger / knockback scaling and the gamepad
## rumble. One resource per attacker (vfx/guardian_hit_feel.tres), read by the
## CombatFeel node that plays them; this holds values only, no logic
## (docs/vfx_style_guide.md, section 5).
##
## Every value is given twice: the value of the lightest hit (_min) and of the
## heaviest (_max). A hit passes its own strength (0-1) and each value is
## picked between the two, so one slider pair tunes the whole combo: a quick
## slash, the finisher and the Exposed kill only differ in their strength.

@export_group("Strength")
## The strength each kind of hit sends (0 = lightest, 1 = heaviest).
@export_range(0.0, 1.0) var quick_strength: float = 0.4
@export_range(0.0, 1.0) var finisher_strength: float = 0.75
@export_range(0.0, 1.0) var kill_strength: float = 1.0

@export_group("Hit Stop")
## Real seconds the game freezes on a hit. Kept short: above about 90 ms
## (CombatFeel.MAX_HIT_STOP, the hard cap) a combo stops reading as one
## movement. Hit stops never stack (CombatFeel).
@export_range(0.0, 0.09) var hit_stop_min: float = 0.03
@export_range(0.0, 0.09) var hit_stop_max: float = 0.085
## Engine time scale during the freeze (0 = a full stop).
@export_range(0.0, 1.0) var hit_stop_time_scale: float = 0.04

@export_group("Camera Shake")
## Offset in world units, and how long it settles (SharedCamera.shake_with).
@export var shake_min: float = 0.035
@export var shake_max: float = 0.18
@export var shake_time_min: float = 0.12
@export var shake_time_max: float = 0.3

@export_group("Enemy Flash")
## Seconds of the white flash on the creature that was hit (Creature.flash_hit).
@export var flash_time_min: float = 0.07
@export var flash_time_max: float = 0.16

@export_group("Stagger And Knockback")
## Multiplies the attack's own stagger time and knockback speed, so the whole
## feel can be tuned here without touching the sword's reach and damage.
@export var stagger_scale: float = 1.0
@export var knockback_scale: float = 1.0

@export_group("Rumble")
## Gamepad rumble on the attacker's own pad only (Input.start_joy_vibration).
## Kept light: the weak (high) motor carries the hit, the strong (low) one only
## joins in on the heaviest.
@export_range(0.0, 1.0) var rumble_weak_min: float = 0.1
@export_range(0.0, 1.0) var rumble_weak_max: float = 0.34
@export_range(0.0, 1.0) var rumble_strong_min: float = 0.0
@export_range(0.0, 1.0) var rumble_strong_max: float = 0.2
@export var rumble_time_min: float = 0.06
@export var rumble_time_max: float = 0.16


## Real seconds the game freezes for a hit of this strength.
func hit_stop_seconds(strength: float) -> float:
	return lerpf(hit_stop_min, hit_stop_max, clampf(strength, 0.0, 1.0))


func shake_strength(strength: float) -> float:
	return lerpf(shake_min, shake_max, clampf(strength, 0.0, 1.0))


func shake_seconds(strength: float) -> float:
	return lerpf(shake_time_min, shake_time_max, clampf(strength, 0.0, 1.0))


func flash_seconds(strength: float) -> float:
	return lerpf(flash_time_min, flash_time_max, clampf(strength, 0.0, 1.0))


## Weak motor, strong motor and seconds for a hit of this strength.
func rumble_for(strength: float) -> Vector3:
	var t: float = clampf(strength, 0.0, 1.0)
	return Vector3(lerpf(rumble_weak_min, rumble_weak_max, t),
		lerpf(rumble_strong_min, rumble_strong_max, t),
		lerpf(rumble_time_min, rumble_time_max, t))
