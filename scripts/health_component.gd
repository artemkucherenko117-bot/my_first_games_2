class_name HealthComponent
extends Node

signal health_changed(current: int, max_hp: int)
signal died

@export var max_health: int = 3
@export var invulnerability_duration: float = 1.0

var current_health: int = 0
var is_invulnerable: bool = false


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


func take_damage(amount: int = 1) -> void:
	if is_invulnerable or current_health <= 0 or amount <= 0:
		return
	current_health = maxi(0, current_health - amount)
	health_changed.emit(current_health, max_health)
	if current_health <= 0:
		died.emit()
		return
	_start_invulnerability()


func _start_invulnerability() -> void:
	is_invulnerable = true
	await get_tree().create_timer(invulnerability_duration).timeout
	is_invulnerable = false
