class_name InteractiveDoor
extends Node2D

@onready var detection_area: Area2D = $DetectionArea
@onready var blocker_shape: CollisionShape2D = $ClosedBlocker/CollisionShape2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var player_in_zone: bool = false
var opened: bool = false


func _ready() -> void:
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	animated_sprite.play(&"closed")


func _process(_delta: float) -> void:
	if player_in_zone and not opened and Input.is_action_just_pressed("interact"):
		opened = true
		animated_sprite.play(&"open")
		blocker_shape.set_deferred("disabled", true)
		print("Дверь открыта, путь свободен.")


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player_in_zone = true


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_in_zone = false


func _on_animation_finished() -> void:
	if opened and animated_sprite.animation == &"open":
		animated_sprite.play(&"opened")
