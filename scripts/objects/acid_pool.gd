class_name AcidPool
extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		print("ВНИМАНИЕ: Игрок наступил в кислоту! Получение периодического урона.")


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		print("Игрок покинул зону кислоты. Угроза устранена.")
