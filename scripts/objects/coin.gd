class_name Coin
extends Area2D

signal collected_coin

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var collected: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	animated_sprite.animation_finished.connect(_on_animation_finished)


func _on_body_entered(body: Node2D) -> void:
	if collected or not (body is Player):
		return
	collected = true
	var player: Player = body as Player
	if is_instance_valid(player.wallet):
		player.wallet.add_coins(1)
	collected_coin.emit()
	collision_shape.set_deferred("disabled", true)
	animated_sprite.play(&"pickup")


func _on_animation_finished() -> void:
	if collected and animated_sprite.animation == &"pickup":
		queue_free()
