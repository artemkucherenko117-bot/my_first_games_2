class_name GameCamera
extends Camera2D

static var instance: GameCamera

var follow_target: Node2D
@export var start_target: Node2D
@export var follow_speed: float = 6.0


enum Mode { FOLLOW_PLAYER, FOLLOW_NODE, LOCKED_TO_POINT }

var current_mode: Mode = Mode.FOLLOW_PLAYER
var target_node: Node2D
var locked_position: Vector2 = Vector2.ZERO


func _enter_tree() -> void:
	instance = self
	top_level = true


func _ready() -> void:
	if start_target != null:
		current_mode = Mode.FOLLOW_NODE
		target_node = start_target
	global_position = _get_destination()
	position_smoothing_enabled = false


func _physics_process(delta: float) -> void:
	var destination: Vector2 = _get_destination()
	global_position = global_position.lerp(destination, 1.0 - exp(-follow_speed * delta))


func _get_destination() -> Vector2:
	match current_mode:
		Mode.FOLLOW_NODE:
			if is_instance_valid(target_node):
				return target_node.global_position
		Mode.LOCKED_TO_POINT:
			return locked_position
	return follow_target.global_position if is_instance_valid(follow_target) else global_position


static func lock_to_node(node: Node2D, speed: float = 6.0) -> void:
	if not is_instance_valid(instance):
		return
	instance.target_node = node
	instance.follow_speed = speed
	instance.current_mode = Mode.FOLLOW_NODE


static func unlock_node(speed: float = 6.0) -> void:
	if not is_instance_valid(instance):
		return
	instance.target_node = null
	instance.follow_speed = speed
	instance.current_mode = Mode.FOLLOW_PLAYER


static func lock_to_position(target_pos: Vector2, speed: float = 6.0) -> void:
	if not is_instance_valid(instance):
		return
	instance.locked_position = target_pos
	instance.follow_speed = speed
	instance.current_mode = Mode.LOCKED_TO_POINT


static func unlock_position(speed: float = 6.0) -> void:
	if not is_instance_valid(instance):
		return
	instance.follow_speed = speed
	instance.current_mode = Mode.FOLLOW_PLAYER
