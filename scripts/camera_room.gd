@tool
class_name CameraRoom
extends Area2D

@export var camera_target: Marker2D
@export var transition_speed: float = 6.0
@export var room_size: Vector2 = Vector2(480.0, 270.0):
	set(value):
		room_size = value
		queue_redraw()


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _draw() -> void:
	var rect: Rect2 = Rect2(-room_size * 0.5, room_size)
	draw_rect(rect, Color(0.25, 0.9, 0.75, 0.08), true)
	draw_rect(rect, Color(0.4, 1.0, 0.8, 0.85), false, 3.0)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and is_instance_valid(camera_target):
		GameCamera.lock_to_position(camera_target.global_position, transition_speed)


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		GameCamera.unlock_position(transition_speed)
