class_name Chest
extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var opened: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	animated_sprite.animation_finished.connect(_on_animation_finished)


func _on_body_entered(body: Node2D) -> void:
	if opened or not (body is Player):
		return
	opened = true
	animated_sprite.play(&"open")
	print("Сундук открыт! Получена награда!")


func _on_animation_finished() -> void:
	if opened and animated_sprite.animation == &"open":
		animated_sprite.play(&"idle")
