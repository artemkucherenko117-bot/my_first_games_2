class_name Hitbox
extends Area2D

@export var damage: int = 1
@export var knockback_force: float = 220.0
@export var knockback_upward: float = -150.0
@export var active_by_default: bool = false

var hit_hurtboxes: Array[Hurtbox] = []
var shape_nodes: Array[CollisionShape2D] = []


func _ready() -> void:
	for child: Node in get_children():
		if child is CollisionShape2D:
			shape_nodes.append(child as CollisionShape2D)
	area_entered.connect(_on_area_entered)
	for shape_node: CollisionShape2D in shape_nodes:
		shape_node.set_deferred("disabled", not active_by_default)
	if active_by_default:
		for area: Area2D in get_overlapping_areas():
			_on_area_entered(area)


func enable_hitbox() -> void:
	hit_hurtboxes.clear()
	for shape_node: CollisionShape2D in shape_nodes:
		shape_node.set_deferred("disabled", false)
	for area: Area2D in get_overlapping_areas():
		_on_area_entered(area)


func disable_hitbox() -> void:
	for shape_node: CollisionShape2D in shape_nodes:
		shape_node.set_deferred("disabled", true)
	hit_hurtboxes.clear()


func _on_area_entered(area: Area2D) -> void:
	if not area is Hurtbox:
		return
	var hurtbox: Hurtbox = area as Hurtbox
	if hit_hurtboxes.has(hurtbox):
		return
	hit_hurtboxes.append(hurtbox)
	var direction: float = signf(hurtbox.global_position.x - global_position.x)
	if is_zero_approx(direction):
		direction = 1.0
	var knockback_vector: Vector2 = Vector2(direction * knockback_force, knockback_upward)
	hurtbox.receive_hit(damage, knockback_vector)
