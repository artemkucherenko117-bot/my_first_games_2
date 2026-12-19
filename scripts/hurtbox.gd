class_name Hurtbox
extends Area2D

signal hit_received(damage: int, knockback_vector: Vector2)

@export var health_component: HealthComponent
var knockback_component: KnockbackComponent


func receive_hit(damage: int, knockback_vector: Vector2) -> bool:
	if not is_instance_valid(health_component):
		return false
	if not health_component.take_damage(damage):
		return false
	hit_received.emit(damage, knockback_vector)
	if is_instance_valid(knockback_component):
		knockback_component.receive_knockback(knockback_vector)
	return true
