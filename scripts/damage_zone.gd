class_name DamageZone
extends Area2D

@export var damage: int = 1

var overlapping_players: Array[Player] = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	get_tree().create_timer(0.15).timeout.connect(_damage_overlapping_players)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		var player: Player = body as Player
		if not overlapping_players.has(player):
			overlapping_players.append(player)
		_damage_player(player)


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		overlapping_players.erase(body as Player)


func _damage_overlapping_players() -> void:
	for player: Player in overlapping_players:
		if is_instance_valid(player):
			_damage_player(player)
	if is_inside_tree():
		get_tree().create_timer(0.15).timeout.connect(_damage_overlapping_players)


func _damage_player(player: Player) -> void:
	if is_instance_valid(player.health):
		player.health.take_damage(damage)
