class_name KnockbackComponent
extends Node

@export var body: CharacterBody2D
@export var hurtbox: Hurtbox
@export var friction: float = 900.0
@export var knockback_duration: float = 0.2

var is_knocked_back: bool = false
var knockback_velocity: Vector2 = Vector2.ZERO
var knockback_timer: float = 0.0


func _ready() -> void:
	if is_instance_valid(hurtbox) and not hurtbox.hit_received.is_connected(_on_hit_received):
		hurtbox.hit_received.connect(_on_hit_received)


func configure(target_body: CharacterBody2D, target_hurtbox: Hurtbox) -> void:
	body = target_body
	hurtbox = target_hurtbox
	if is_inside_tree() and not hurtbox.hit_received.is_connected(_on_hit_received):
		hurtbox.hit_received.connect(_on_hit_received)


func receive_knockback(knockback_vector: Vector2) -> void:
	_on_hit_received(0, knockback_vector)


func reset() -> void:
	is_knocked_back = false
	knockback_velocity = Vector2.ZERO
	knockback_timer = 0.0


func _physics_process(delta: float) -> void:
	if not is_knocked_back or not is_instance_valid(body):
		return
	if body is Player and not (body as Player).movement_enabled:
		return
	knockback_timer = maxf(0.0, knockback_timer - delta)
	knockback_velocity.x = move_toward(knockback_velocity.x, 0.0, friction * delta)
	body.velocity.x = knockback_velocity.x
	body.velocity.y = knockback_velocity.y
	if knockback_timer <= 0.0:
		is_knocked_back = false
		knockback_velocity.x = 0.0


func _on_hit_received(_damage: int, knockback_vector: Vector2) -> void:
	if not is_instance_valid(body):
		return
	knockback_velocity = knockback_vector
	body.velocity = knockback_vector
	knockback_timer = knockback_duration
	is_knocked_back = true
