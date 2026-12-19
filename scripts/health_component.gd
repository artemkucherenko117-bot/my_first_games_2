class_name HealthComponent
extends Node

signal health_changed(current: int, max_hp: int)
signal died

@export var max_health: int = 3
@export var invulnerability_duration: float = 1.0

var current_health: int = 0
var is_invulnerable: bool = false
var damage_lock_token: int = 0


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


func take_damage(amount: int = 1) -> bool:
	if is_invulnerable or current_health <= 0 or amount <= 0:
		return false
	current_health = maxi(0, current_health - amount)
	health_changed.emit(current_health, max_health)
	if current_health <= 0:
		died.emit()
	else:
		_start_invulnerability()
	return true


func _start_invulnerability() -> void:
	damage_lock_token += 1
	var lock_id: int = damage_lock_token
	is_invulnerable = true
	await get_tree().create_timer(invulnerability_duration).timeout
	if lock_id == damage_lock_token and current_health > 0:
		is_invulnerable = false
