class_name DamageZone
extends Hitbox


func _ready() -> void:
	damage = 1
	knockback_force = 220.0
	knockback_upward = -150.0
	active_by_default = true
	super._ready()
